class_name Qualite
# Qualite graphique : 0 automatique, 1 legere, 2 normale, 3 haute. Le choix est garde dans les reglages (cle « qualite »).
const NOMS := ["Automatique", "Légère", "Normale", "Haute"]; const TEMOIN := "user://en_jeu.txt"; static var baissee := false
static func windows() -> bool: return OS.has_feature("windows") or "--windows" in OS.get_cmdline_user_args() # --windows : pour l'essayer depuis un Mac
static func auto() -> int: # sous Windows, une carte integree partage la memoire du PC
	if Mobile.actif(): return 1
	if not windows(): return 2 # « Haute » reste au choix du joueur
	return 2 if RenderingServer.get_video_adapter_type() == RenderingDevice.DEVICE_TYPE_DISCRETE_GPU else 1
static func niveau(sens: Dictionary) -> int: var q := int(sens.get("qualite", 0.)); return q if q > 0 else auto()
static func vue(v: Viewport, n: int) -> void: # le decor est dessine moins fin sur les tres grands ecrans ; l'interface reste nette
	v.msaa_3d = [Viewport.MSAA_4X, Viewport.MSAA_DISABLED, Viewport.MSAA_2X, Viewport.MSAA_4X][n]; v.scaling_3d_scale = clampf([99999., 900., 1200., 99999.][n] / maxf(1., (v as Window).size.y), .5, 1.)
static func appliquer(salon: Node3D) -> void: # avant la cuisson de la lumiere
	var n := niveau(salon.sens); var v := salon.get_viewport(); var e: Environment = salon.env; vue(v, n)
	if Mobile.leger(): v.msaa_3d = Viewport.MSAA_4X # peu couteux sur un telephone ; le 2x n'est pas garanti par Vulkan
	salon.gi.subdiv = [0, VoxelGI.SUBDIV_64, VoxelGI.SUBDIV_128, VoxelGI.SUBDIV_256][n]
	if not Mobile.leger(): v.screen_space_aa = Viewport.SCREEN_SPACE_AA_DISABLED if n == 2 else Viewport.SCREEN_SPACE_AA_FXAA # le MSAA suffit en « Normale »
	e.ssil_enabled = n > 2; e.ssr_enabled = n > 1; e.ssr_max_steps = 48 if n > 2 else 20 # VoxelGI eclaire deja les ombres
	var douceur := [0, RenderingServer.SHADOW_QUALITY_SOFT_LOW, RenderingServer.SHADOW_QUALITY_SOFT_MEDIUM, RenderingServer.SHADOW_QUALITY_SOFT_HIGH][n] as RenderingServer.ShadowQuality; if not Mobile.leger(): RenderingServer.directional_soft_shadow_filter_set_quality(douceur); RenderingServer.positional_soft_shadow_filter_set_quality(douceur)
	ombres(salon)
	v.positional_shadow_atlas_size = [0, 1024, 2048, 4096][n]; RenderingServer.directional_shadow_atlas_set_size([0, 2048, 2048, 4096][n], true)
	RenderingServer.voxel_gi_set_quality(RenderingServer.VOXEL_GI_QUALITY_LOW if n == 1 else RenderingServer.VOXEL_GI_QUALITY_HIGH); RenderingServer.gi_set_use_half_resolution(n < 3)
static func ombres(salon: Node3D) -> void: # chaque lampe qui porte une ombre redessine toute la piece
	var reste: int = [0, 2, 4, 8][niveau(salon.sens)]; for l: OmniLight3D in salon.partie.amenager.lumieres.values(): l.shadow_enabled = l.get_meta("e") > 1. and reste > 0; reste -= 1 if l.shadow_enabled else 0
static var essai := Array(OS.get_cmdline_user_args()).any(func(a: String) -> bool: return a.begins_with("--p"))
static func cadence(salon: Node3D) -> void: # inutile de dessiner 144 fois par seconde un jeu calme, ni 60 quand on ne le regarde pas
	if essai: return
	var f := 60 if niveau(salon.sens) < 3 else 0
	if not DisplayServer.window_is_focused(): f = 15
	elif salon.partie.vitesse == 0 or salon.partie.bloque(): f = 30 if niveau(salon.sens) < 3 else 60
	if Engine.max_fps != f: Engine.max_fps = f
static func entrer(sens: Dictionary, reglages: String) -> void: # la derniere partie ne s'est pas fermee normalement : un cran de moins
	if windows() and FileAccess.file_exists(TEMOIN):
		var n := niveau(sens); if n > 1: sens.qualite = float(n - 1); baissee = true; var f := FileAccess.open(reglages, FileAccess.WRITE); if f: f.store_string(JSON.stringify(sens))
		sortir()
static func jouer() -> void: if windows(): var f := FileAccess.open(TEMOIN, FileAccess.WRITE); if f: f.store_string("partie ouverte")
static func sortir() -> void: if FileAccess.file_exists(TEMOIN): DirAccess.remove_absolute(ProjectSettings.globalize_path(TEMOIN))
