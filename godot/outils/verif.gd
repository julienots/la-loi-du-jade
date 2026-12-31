extends SceneTree
func _init():
	for f in ["puissance","dragon","lan","vie","son","menus","histoire","lieux","lampes","coffre","gravure","jeu","vallee","heros","ennemi","corps","corps_e","anneaux","hud","effets","commandes","collisions","pouvoirs","violets"]:
		var s=load("res://scripts/%s.gd"%f);print(f," ",s!=null and s.can_instantiate())
	quit()
