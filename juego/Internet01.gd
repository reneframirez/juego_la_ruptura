extends RefCounted


var s
var server = "tomfol.io"
var control = 8890
var registrar = 8809
var tcp
var udp
var oid = ""
var pid = ""
var dst = ""
var ip = ""
var host = false
var state = ""
var dns = -1
var buffer = ""
var time = 0.0
var interval = 0.0
var punches = []
var target = ""
var port = 0
var relay = false
var warning = ""
var mock = false
var burst = 0
var burst_time = 0.0
var local = 0
const HELLO = [255, 255, 76, 82, 48, 49, 65, 77, 73, 71, 79, 83]
func valid_code(t):
	if t.length() < 1 or t.length() > 95: return false
	for ch in t:
		if not ch in "abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789-_+./=": return false
	return true
func begin(is_host, other):
	close()
	host = is_host
	dst = other; oid = ""; pid = ""; ip = ""; warning = ""
	port = 0; target = ""; relay = false; burst = 0; burst_time = 0.0
	state = "dns"
	s.menu.message("Buscando el servicio gratuito de pruebas…")
	dns = IP.resolve_hostname_queue_item(server, IP.TYPE_IPV4)
	if dns < 0: error("No se pudo buscar el servicio. Prueba una sala LAN.")
func close():
	if dns >= 0:
		IP.erase_resolve_item(dns)
		dns = -1
	if tcp: tcp.disconnect_from_host()
	if udp: udp.close()
	pid = ""; tcp = null; udp = null; state = ""; buffer = ""; punches.clear(); time = 0.0; interval = 0.0
func error(msg):
	close()
	if s.g.mode == "client" or (s.g.mode == "host" and not s.waiting):
		warning = "Internet dejó de responder. Las conexiones existentes podrían seguir activas. Para invitar de nuevo, vuelve a crear la sala."
		s.menu.message(warning)
	elif s.active: s.failed(msg)
func send(msg):
	if tcp and tcp.get_status() == StreamPeerTCP.STATUS_CONNECTED:
		if tcp.put_data((msg + "\n").to_utf8_buffer()) != OK: error("Se interrumpió el registro de Internet.")
func public4(a):
	if not a.is_valid_ip_address() or ":" in a: return false
	if mock and a == "127.0.0.1": return true
	var p = a.split(".")
	if p.size() != 4: return false
	var x = int(p[0]); var y = int(p[1])
	if x in [0, 10, 127] or x >= 224: return false
	if x == 172 and y >= 16 and y <= 31: return false
	if x == 100 and y >= 64 and y <= 127: return false
	if (x == 192 and y in [0, 168]) or (x == 169 and y == 254) or (x == 198 and y in [18, 19]): return false
	return true
func line(raw):
	var cmd = raw.get_slice(" ", 0)
	var arg = raw.substr(cmd.length()).strip_edges()
	if cmd == "ping":
		send("pong")
		return
	if state == "keys":
		if cmd == "set-oid" and valid_code(arg): oid = arg
		if cmd == "set-pid" and arg.length() > 0 and arg.length() <= 250: pid = arg
		if oid != "" and pid != "":
			state = "register"
			udp = PacketPeerUDP.new()
			if udp.bind(24587 if host else 0, "0.0.0.0") != OK:
				error("No se pudo reservar el puerto de la sala.")
				return
			local = udp.get_local_port()
			interval = 0.0
			s.menu.message("Verificando conexión UDP…")
		return
	if cmd in ["error", "fail", "failed"] and not host:
		error("Código inválido, sala cerrada o servicio lleno. Verifica la invitación.")
		return
	if not cmd in ["connect", "connect-relay"] or state not in ["listen", "await", "punch"]: return
	if host and not s.available(): return
	if not host and ((cmd == "connect-relay") != relay or state != "await"): return
	var a = ip
	var value = arg
	if cmd == "connect":
		a = arg.get_slice(":", 0)
		value = arg.get_slice(":", 1)
	if not value.is_valid_int() or not public4(a): return
	var p = int(value)
	if p < 1024 or p > 65535: return
	if host:
		if punches.size() >= 18 or burst >= 20: return
		punches.append([a, p, 0.0, 0])
		burst += 1
	else:
		target = a; port = p
		state = "punch"; interval = 0.0
func registered():
	if host:
		udp.close(); udp = null
		state = "listen"
		s.start_host()
		if s.active: s.menu.message("Copia el código y envía la clave por separado. Beta gratuita sujeta a disponibilidad.")
	else: request(false)
func request(via):
	relay = via
	state = "await"; time = 0.0; interval = 0.0
	s.timeout = 14.0
	s.menu.message("Intentando el enlace de respaldo…" if via else "Intentando conexión directa entre jugadores…")
	send(("connect-relay " if relay else "connect ") + dst)
func update(dt):
	if state == "": return
	time += dt; interval -= dt; burst_time += dt
	if burst_time > 10.0: burst_time = 0.0; burst = 0
	if state == "dns":
		var result = IP.get_resolve_item_status(dns)
		if result == IP.RESOLVER_STATUS_WAITING: return
		ip = IP.get_resolve_item_address(dns) if result == IP.RESOLVER_STATUS_DONE else ""
		IP.erase_resolve_item(dns); dns = -1
		if not public4(ip):
			error("El servicio gratuito no está disponible. Prueba de nuevo más tarde o usa LAN.")
			return
		tcp = StreamPeerTCP.new()
		state = "tcp"
		if tcp.connect_to_host(ip, control) != OK:
			error("No se pudo contactar con el servicio de Internet.")
			return
	tcp.poll()
	if tcp.get_status() == StreamPeerTCP.STATUS_CONNECTING: return
	if tcp.get_status() != StreamPeerTCP.STATUS_CONNECTED:
		error("El servicio de Internet no responde. Puedes seguir jugando por LAN.")
		return
	if state == "tcp":
		state = "keys"
		send("register-host")
	if not tcp: return
	var available = tcp.get_available_bytes()
	if available > 0:
		if available > 8192 or buffer.length() > 2048:
			error("Respuesta no válida del servicio de Internet.")
			return
		buffer += tcp.get_utf8_string(available)
		while "\n" in buffer:
			var idx = buffer.find("\n")
			var msg = buffer.substr(0, idx).strip_edges()
			buffer = buffer.substr(idx + 1)
			line(msg)
			if not tcp: return
	if state == "register":
		if interval <= 0.0:
			interval = 0.5
			udp.set_dest_address(ip, registrar)
			udp.put_packet(pid.to_utf8_buffer())
		if udp.get_available_packet_count():
			var data = udp.get_packet()
			if udp.get_packet_ip() == ip and udp.get_packet_port() == registrar and data.get_string_from_utf8().strip_edges() == "OK": registered()
		return
	if state == "listen":
		var channel = s.g.multiplayer.multiplayer_peer.host
		if interval <= 0.0:
			channel.socket_send(ip, registrar, pid.to_utf8_buffer())
			interval = 18.0
		for i in range(punches.size() - 1, -1, -1):
			var p = punches[i]
			p[2] -= dt
			if p[2] <= 0.0:
				channel.socket_send(p[0], p[1], PackedByteArray(HELLO))
				p[2] = 0.18; p[3] += 1
				if p[3] >= 11: punches.remove_at(i)
		return
	if state in ["await", "punch"] and time > 4.8:
		if not relay: request(true)
		else: error("La red bloqueó la conexión o el relay no tiene plazas. Prueba con otro anfitrión.")
		return
	if state == "punch":
		if interval <= 0.0:
			interval = 0.18
			udp.set_dest_address(target, port)
			udp.put_packet(PackedByteArray(HELLO))
		for j in mini(10, udp.get_available_packet_count()):
			var buf = udp.get_packet()
			if udp.get_packet_ip() == target and udp.get_packet_port() == port and buf == PackedByteArray(HELLO):
				state = "game"
				udp.close(); udp = null
				s.dial(target, port, local)
				return
