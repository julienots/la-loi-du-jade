extends SceneTree
func _init():
	for f in ["jeu","vallee","heros","ennemi","corps_e","anneaux","hud","effets","commandes"]:
		var s=load("res://scripts/%s.gd"%f);print(f," ",s!=null and s.can_instantiate())
	quit()
