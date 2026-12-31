extends RefCounted

var restoring = { }
var from_room = { }
var sandbox = false
var active = false
var fault = false
var stamp = ""
func path(lan):
	return "user://" + ("pruebas_" if sandbox else "") + ("brigada" if lan else "viaje") + "_10.sav"
func read_slot(lan):
	for suffix in ["", ".prev"]:
		var name = path(lan) + suffix
		if not FileAccess.file_exists(name): continue
		var f = FileAccess.open(name, FileAccess.READ)
		if not f or f.get_length() > 32000: continue
		var d = bytes_to_var(f.get_buffer(f.get_length()))
		if not d is Dictionary or d.get("version") != 10 or d.get("level") not in [1, 2, 4, 5, 8] or d.get("lan") != lan: continue
		if not d.has_all(["items", "team", "roles", "blade", "hard", "wallet", "troops", "flags", "seed", "convoy", "grenades"]): continue
		if not d.items.size() in ([2, 3, 4] if lan and d.has("ecos") else ([4] if lan else [1])): continue
		if d.level == 8 and (not d.has("ecos") or d.ecos.get("c", 0) not in range(3, 11)): continue
		return d
	return { }
func title(d):
	if d.is_empty(): return ""
	if d.level == 8: return "Ecos   ·   Cap. %02d" % d.ecos.chapter
	if d.level == 1: return "Bosque  ·  %d/3" % [0, 1, 0, 2, 0, 0, 0, 3][d.flags & 7]
	return { 2: "Metro", 4: "Bases", 5: "Guerra" }[d.level]
func save(g, shard = false):
	if not active or g.mode == "client" or g.practice or (g.in_test and not sandbox): return
	var lan = g.mode == "host"
	var items = g.settings.duplicate(true)
	if shard:
		for p in g.peers.values():
			items[p.slot] = [p.mags.duplicate(), p.stock.duplicate(), p.unlock, p.kit, p.weapon, p.kills, p.loot]
	if g.ecos.active and g.phase in [2, 8]:
		for k in items.keys():
			if k not in g.roster.values(): items.erase(k)
		for k in g.roster.values():
			if not items.has(k): items[k] = [g.CAP.duplicate(), [36, 96, 18, 0, 0, 0, 0, 0, 0, 0, 0], 7, 2, 1, 0]
	if items.size() != (g.ecos.count() if g.ecos.active else (4 if lan else 1)): return
	var state = { "version": 10, "classic": g.classic, "level": g.phase, "lan": lan, "items": items, "support": g.support10, "alma": g.keepsake, "team": g.team, "roles": g.roles, "blade": g.pack_blade, "difficulty": g.expedition.difficulty, "hard": g.veteran, "wallet": g.wallets, "troops": g.troops, "grenades": g.grenades, "seed": g.field_seed, "convoy": g.convoy, "flags": g.flags if shard else 0 }
	if g.ecos.active: state["ecos"] = g.ecos.checkpoint()
	var name = path(lan)
	fault = true
	var f = FileAccess.open(name + ".new", FileAccess.WRITE)
	if not f: return
	f.store_buffer(var_to_bytes(state))
	f.flush()
	if f.get_error() != OK: return
	f.close()
	var dir = DirAccess.open("user://")
	if dir.file_exists(name):
		if dir.file_exists(name + ".prev"): dir.remove(name + ".prev")
		if dir.rename(name, name + ".prev") != OK: return
	if dir.rename(name + ".new", name) != OK: return
	fault = false
	stamp = title(state)
func read_into(g):
	var d = restoring
	g.settings = d.items.duplicate(true)
	g.roles = d.roles
	g.support10 = d.get("support", [0, 0, 0, 0])
	g.keepsake = d.get("alma", false)
	g.veteran = d.hard
	g.expedition.difficulty = d.get("difficulty", 2 if d.hard else 1)
	g.pack_blade = d.blade
	g.wallets = d.wallet
	g.troops = d.troops
	g.grenades = d.grenades
	g.field_seed = d.seed
	g.convoy = d.convoy
	g.flags = d.flags
	active = true
	stamp = title(d)
