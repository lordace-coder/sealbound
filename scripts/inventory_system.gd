class_name InventorySystem
extends RefCounted

static func initialize(p:Dictionary)->void:
	for field in ["bag","vault"]:
		if not p.has(field):p[field]=[]
	for field in ["gear","vault_supplies","shop_bought"]:
		if not p.has(field):p[field]={}
	if not p.equipment.has("guard"):p.equipment.guard=0.0
	if not p.equipment.has("armor"):p.equipment.armor="Pilgrim cloth"

static func new_item(sim:SealSimulation,slot:String,power:float,guard:float,title:String,rarity:String,value:int)->Dictionary:
	sim.state.item_serial=int(sim.state.get("item_serial",0))+1
	return {"id":"g"+str(sim.state.item_serial),"name":title,"slot":slot,"power":power,"guard":guard,"rarity":rarity,"value":value}

static func chest_item(sim:SealSimulation,p:Dictionary)->bool:
	initialize(p)
	if p.bag.size()>=27:return false
	var choice:int=sim.rng.randi_range(0,2)
	var slot:String=["weapon","armor","charm"][choice]
	p.bag.append(new_item(sim,slot,0 if choice==1 else (4+sim.state.floor*2 if choice==0 else 3+sim.state.floor),0.04+sim.state.floor*0.01 if choice==1 else 0.0,["Choir-forged Edge","Pilgrim's Mantle","Echo Shard"][choice],"rare",12))
	return true

static func recalc(sim:SealSimulation,p:Dictionary)->void:
	p.equipment.power=0.0
	p.equipment.guard=0.0
	p.equipment.weapon=sim.data.jobs[p.job].weapon
	p.equipment.armor="Pilgrim cloth"
	p.equipment.charm="None"
	for slot in p.gear:
		var item:Dictionary=p.gear[slot]
		p.equipment.power+=item.power
		p.equipment.guard+=item.guard
		p.equipment[slot]=item.name
	p.equipment.guard=minf(0.3,p.equipment.guard)

static func transact(sim:SealSimulation,p:Dictionary,action:String,item:String,quantity:int=1)->bool:
	initialize(p)
	if sim.state.room!=0 or sim.state.ended or p.dead or quantity<1 or quantity>5:return false
	match action:
		"buy":
			for offer in sim.data.shop:
				if offer.id!=item:continue
				var key:String=str(sim.state.floor)+":"+item
				if p.shop_bought.get(key,0)+quantity>offer.stock or p.inventory.gold<offer.price*quantity:return false
				if offer.slot=="":
					if p.inventory[item]+quantity>99:return false
					p.inventory[item]+=quantity
				else:
					if p.bag.size()+quantity>27:return false
					for i in quantity:p.bag.append(new_item(sim,offer.slot,offer.power,offer.guard,offer.name,"uncommon",int(offer.price/3)))
				p.inventory.gold-=offer.price*quantity
				p.shop_bought[key]=p.shop_bought.get(key,0)+quantity
				sim.events.append("save")
				return true
			return false
		"deposit_supply","withdraw_supply":
			if not item in ["food","potion","resurrection"]:return false
			var source:Dictionary=p.inventory if action=="deposit_supply" else p.vault_supplies
			var target:Dictionary=p.vault_supplies if action=="deposit_supply" else p.inventory
			if source.get(item,0)<quantity or target.get(item,0)+quantity>99:return false
			source[item]-=quantity
			target[item]=target.get(item,0)+quantity
		"unequip":
			if not p.gear.has(item) or p.bag.size()>=27:return false
			p.bag.append(p.gear[item]);p.gear.erase(item);recalc(sim,p)
		"withdraw":
			if p.bag.size()>=27:return false
			var found:bool=false
			for gear in p.vault.duplicate():
				if gear.id==item:p.bag.append(gear);p.vault.erase(gear);found=true;break
			if not found:return false
		"equip","deposit","sell":
			var found:bool=false
			for gear in p.bag.duplicate():
				if gear.id!=item:continue
				if action=="deposit":
					if p.vault.size()>=45:return false
					p.vault.append(gear)
				p.bag.erase(gear)
				if action=="sell":p.inventory.gold+=gear.value
				if action=="equip":
					if p.gear.has(gear.slot):p.bag.append(p.gear[gear.slot])
					p.gear[gear.slot]=gear;recalc(sim,p)
				found=true;break
			if not found:return false
		_:return false
	sim.events.append("save")
	return true
