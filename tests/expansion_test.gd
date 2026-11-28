extends SceneTree
var failures:=0
func check(value:bool,title:String)->void:
	if value:print("PASS ",title)
	else:failures+=1;push_error(title)
func _init()->void:
	var s:=SealSimulation.new();s.add_player("a","Warrior")
	var p:Dictionary=s.state.players.a
	check(p.combo_unlocked.size()==1,"One starting combo")
	for token in ["L","L","L"]:ComboSystem.attack(s,p,token)
	check(p.combo_last=="Oathbreaker","Triple tap finisher")
	p.level=16;ComboSystem.unlock(s,p)
	check(p.combo_unlocked.size()==12,"Twelve gradual class recipes")
	p.combo_window=0;p.stamina=100
	for token in ["L","L","H"]:ComboSystem.attack(s,p,token)
	check(p.combo_last=="Bell Ringer","Heavy branch finisher")
	p.combo_window=0.01;s.tick(0.02)
	check(p.combo_chain=="","Combo timeout resets chain")
	s.enter_room(1);p.dodge=100;s.state.enemies.clear();s.tick(0.03)
	check(s.state.wave_pending and not 1 in s.state.cleared,"Wave gate waits for reinforcements")
	s.update_reinforcements(6.1)
	check(s.state.wave==2 and s.state.enemies.size()>0,"Multiple enemy respawns")
	s.state.wave=3;s.state.enemies.clear();s.tick(0.03)
	check(1 in s.state.cleared,"Final wave secures map")
	s.enter_room(0);p.inventory.gold=1000
	check(InventorySystem.transact(s,p,"buy","mantle",1),"Shop purchase")
	var gear:Dictionary=p.bag[0]
	check(not InventorySystem.transact(s,p,"buy","mantle",1) and p.inventory.gold==960,"Stock limit and atomic price")
	check(InventorySystem.transact(s,p,"equip",gear.id,1) and p.equipment.guard==0.06,"Armor stat applies")
	check(not InventorySystem.transact(s,p,"sell",gear.id,1),"Equipped items cannot sell")
	InventorySystem.transact(s,p,"unequip","armor",1)
	check(InventorySystem.transact(s,p,"deposit",gear.id,1),"Vault deposit")
	check(not InventorySystem.transact(s,p,"deposit",gear.id,1),"Duplicate deposit rejected")
	check(InventorySystem.transact(s,p,"withdraw",gear.id,1) and not InventorySystem.transact(s,p,"withdraw",gear.id,1),"Withdraw exactly once")
	s.enter_room(1)
	check(not InventorySystem.transact(s,p,"buy","potion",1),"Shop unavailable during combat")
	print("EXPANSION_TEST_FAILURES=",failures)
	quit(1 if failures else 0)
