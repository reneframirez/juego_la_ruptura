extends SceneTree
# Recupera los .gd a partir de los .gdc (tokens binarios de Godot 4.5+ / v101)
const N := ["Empty","Annotation","Identifier","Literal","<","<=",">",">=","==","!=","and","or","not","&&","||","!","&","|","~","^","<<",">>","+","-","*","**","/","%","=","+=","-=","*=","**=","/=","%=","<<=",">>=","&=","|=","^=","if","elif","else","for","while","break","continue","pass","return","match","when","as","assert","await","breakpoint","class","class_name","const","enum","extends","func","in","is","namespace","preload","self","signal","static","super","trait","var","void","yield","[","]","{","}","(",")",",",";",".","..","...",":","$","->","_","Newline","Indent","Dedent","PI","TAU","INF","NaN","VCS conflict marker","`","?","Error","End of file"]
var S := {}
func _initialize():
	var a := OS.get_cmdline_user_args()
	var pck := a[0]; var out := a[1]
	if not ProjectSettings.load_resource_pack(pck, true): push_error("no pck"); quit(1); return
	var f := FileAccess.open(a[2], FileAccess.READ)
	var ok := 0; var bad := 0
	for l in f.get_as_text().split("\n", false):
		var p := l.split("\t")[0]
		if not p.begins_with("res://"): p = "res://" + p
		if not p.ends_with(".gdc"): continue
		var src = dec(FileAccess.get_file_as_bytes(p))
		var d := out.path_join(p.trim_prefix("res://").trim_suffix("c"))
		DirAccess.make_dir_recursive_absolute(d.get_base_dir())
		var w := FileAccess.open(d, FileAccess.WRITE)
		if src == null: bad += 1; print("FALLO ", p); continue
		w.store_string(src); ok += 1
	print("ok=", ok, " fallos=", bad)
	quit()

func q(s: String) -> String:
	return '"' + s.c_escape().replace("\\'", "'").replace("\\?", "?") + '"'
func lit(v, triple: bool) -> String:
	match typeof(v):
		TYPE_NIL: return "null"
		TYPE_BOOL: return "true" if v else "false"
		TYPE_INT: return str(v)
		TYPE_FLOAT:
			var t := var_to_str(v)
			return t
		TYPE_STRING:
			if triple: return '"""' + v.replace("\\", "\\\\").replace('"', '\\"') + '"""'
			return q(v)
		TYPE_STRING_NAME: return "&" + q(String(v))
		TYPE_NODE_PATH: return "^" + q(String(v))
	push_error("literal raro %s" % typeof(v))
	return var_to_str(v)

func dec(b: PackedByteArray):
	if b.slice(0, 4).get_string_from_ascii() != "GDSC": return null
	var ver := b.decode_u32(4)
	if ver != 101: print("version ", ver)
	var dl := b.decode_u32(8)
	var c := b.slice(12)
	if dl: c = c.decompress(dl, FileAccess.COMPRESSION_ZSTD)
	var ni := c.decode_u32(0); var nc := c.decode_u32(4); var nl := c.decode_u32(8); var nt := c.decode_u32(12)
	var o := 16
	var ids := []; var cs := []
	for i in ni:
		var ln := c.decode_u32(o); o += 4
		var s := ""
		for j in ln: s += String.chr(c.decode_u32(o + j * 4) ^ 0xb6b6b6b6)
		o += ln * 4; ids.append(s)
	for i in nc:
		var sz := c.decode_var_size(o)
		cs.append(c.decode_var(o)); o += sz
	var cols := {}
	o += nl * 8
	for i in nl:
		cols[c.decode_u32(o)] = c.decode_u32(o + 4); o += 8
	var T := []
	for i in nt:
		var t := c[o]; var v := 0
		if t & 0x80:
			v = c.decode_u32(o) >> 8; t &= 0x7f; o += 4
		else: o += 1
		T.append([t, v, c.decode_u32(o)]); o += 4
	if o != c.size(): return null
	var r := ""; var line := 1; var prev := ""; var pun := false; var unary := false
	for i in T.size():
		var t = T[i]; var n: String = N[t[0]]; var s := n; var word := false
		if n == "Newline" or n == "Indent" or n == "Dedent": continue
		var st := line
		if t[2] > line:
			if cols.has(i) or i == 0:
				r += "\n".repeat(t[2] - line)
				r += "\t".repeat(cols.get(i, 1) - 1)
			else:
				r += " \\" + "\n".repeat(t[2] - line) + "\t\t"
			line = t[2]; prev = "\n"
		if n == "Annotation" or n == "Identifier": s = ids[t[1]]; word = true
		elif n == "Literal":
			var v = cs[t[1]]; word = true; var tr := false
			if v is String and v.contains("\n") and i + 1 < T.size() and T[i+1][2] == t[2] + v.count("\n") and not cols.has(i + 1): tr = true
			s = lit(v, tr)
			if prev == "-" and v is float and s.begins_with("0."): s = s.substr(1)
			if tr: line += v.count("\n")
		elif n == "NaN": s = "NAN"; word = true
		elif n == "Error" or n == "Empty": print("token raro ", n)
		elif n.is_valid_identifier(): word = true
		var space := true
		var nospace_before := [",", ")", "]", ".", ":", ";", "(", "["]
		if prev in ["\n", "", "(", "[", ".", "$", "~"] or unary: space = false
		elif s in nospace_before and not word:
			space = false
			if (s == "(" or s == "[") and not pun: space = true
		var is_un: bool = s in ["-", "+", "~", "!"] and not word and not pun or s in ["~", "!", "$"] and not word
		if s == "%" and not word and not pun: is_un = true
		if prev == "$" or (prev == "%" and unary): space = false
		r += (" " if space else "") + s
		unary = is_un
		prev = s if not word else "w"
		# puede ir seguido de ( o [ pegado / es operando
		pun = n in ["Annotation", "Identifier", "Literal", "self", "super", "preload", "assert", "func", ")", "]", "}", "PI", "TAU", "INF", "NaN", "_"]
	return r + "\n"
