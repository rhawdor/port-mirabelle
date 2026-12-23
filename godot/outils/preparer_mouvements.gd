extends SceneTree
# Releve l'orientation de chaque os des animations Rocketbox (MIT), 30 fois par seconde
func _initialize() -> void:
	var os_ := {hanche = "Pelvis", dos1 = "Spine", dos2 = "Spine1", dos3 = "Spine2", cou = "Neck", tete = "Head"}
	for c: Array in [["L", "G"], ["R", "D"]]:
		for q: Array in [["clav", "Clavicle"], ["bras", "UpperArm"], ["avant", "Forearm"], ["main", "Hand"], ["cuisse", "Thigh"], ["tibia", "Calf"], ["pied", "Foot"], ["orteil", "Toe0"]]: os_[q[0] + c[1]] = c[0] + " " + q[1]
		for d in 5: for k in 3: os_["doigt%d%d%s" % [d + 1, k + 1, c[1]]] = "%s Finger%d%s" % [c[0], d, "" if k == 0 else str(k)]
	var H := {os = os_.keys(), clips = {}}; var bin := FileAccess.open("res://humains/mouvements.bin", FileAccess.WRITE); var base := ProjectSettings.globalize_path("res://").path_join("../sources/rocketbox/")
	for f in DirAccess.get_files_at(base):
		if not f.ends_with(".fbx"): continue
		var d := FBXDocument.new(); var s := FBXState.new(); d.append_from_file(base + f, s); var n := d.generate_scene(s); var k: Skeleton3D = n.find_children("*", "Skeleton3D", true, false)[0]; var lec: AnimationPlayer = n.find_children("*", "AnimationPlayer", true, false)[0]; var a := lec.get_animation(lec.get_animation_list()[0])
		var pp := {}; var pr := {}
		for t in a.get_track_count(): var b := String(a.track_get_path(t).get_concatenated_subnames()); if a.track_get_type(t) == Animation.TYPE_POSITION_3D: pp[b] = t
		for t in a.get_track_count(): var b := String(a.track_get_path(t).get_concatenated_subnames()); if a.track_get_type(t) == Animation.TYPE_ROTATION_3D: pr[b] = t
		var nb := maxi(2, int(round(a.length * 30))); var o := PackedFloat32Array(); var mi := Vector3.ONE * 9; var ma := -mi
		for i in nb:
			var T := a.length * i / (nb - 1.0); var g: Array[Transform3D] = []
			for b in k.get_bone_count():
				var nom := k.get_bone_name(b); var r := k.get_bone_rest(b); var q := a.rotation_track_interpolate(pr[nom], T) if pr.has(nom) else r.basis.get_rotation_quaternion(); var p := a.position_track_interpolate(pp[nom], T) if pp.has(nom) else r.origin
				var l := Transform3D(Basis(q), p); g.append(l if k.get_bone_parent(b) < 0 else g[k.get_bone_parent(b)] * l)
			for nom: String in os_: var q := g[k.find_bone("Bip01 " + os_[nom])].basis.orthonormalized().get_rotation_quaternion(); o.append_array([q.x, q.y, q.z, q.w])
			var h := g[k.find_bone("Bip01 Pelvis")].origin; o.append_array([h.x, h.y, h.z])
			for c in ["L", "R"]: var pf := g[k.find_bone("Bip01 %s Foot" % c)].origin; o.append_array([pf.x, pf.y, pf.z])
			mi = mi.min(h); ma = ma.max(h)
			if i == 0 or i == nb - 1: print(f, " ", i, " bassin ", h.snapped(Vector3.ONE * .01), " pied ", g[k.find_bone("Bip01 L Foot")].origin.snapped(Vector3.ONE * .01), " avant ", g[k.find_bone("Bip01 Pelvis")].basis.y.snapped(Vector3.ONE * .1))
		H.clips[f.get_basename()] = [bin.get_position(), nb, a.length]; bin.store_buffer(o.to_byte_array()); print("   ", nb, " images, etendue ", (ma - mi).snapped(Vector3.ONE * .01)); n.free()
	FileAccess.open("res://humains/mouvements.json", FileAccess.WRITE).store_string(JSON.stringify(H)); quit()
