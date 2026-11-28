class_name ComboSystem
extends RefCounted
## Discrete player input, not held attack, advances a branching combo grammar.
static func initialize(p:Dictionary)->void:
	for field in {"combo_chain":"","combo_unlocked":[],"combo_last":"","combo_token":"L","combo_step":0,"combo_window":0.0,"combo_buffer":0.0}:
		if not p.has(field):
			p[field]={"combo_chain":"","combo_unlocked":[],"combo_last":"","combo_token":"L","combo_step":0,"combo_window":0.0,"combo_buffer":0.0}[field]

static func unlock(sim:SealSimulation,p:Dictionary)->void:
	initialize(p)
	for recipe in sim.data.combo_recipes:
		if recipe.job==p.job and p.level>=recipe.unlock_level and not recipe.id in p.combo_unlocked:
			p.combo_unlocked.append(recipe.id)
			if recipe.unlock_level>1:
				sim.message("COMBO DISCOVERED · "+recipe.name+" · "+MobileLanguage.pattern(recipe.pattern))
				sim.fx(p.pos,"heal",1,75,"NEW COMBO")

static func attack(sim:SealSimulation,p:Dictionary,token:String)->bool:
	initialize(p)
	var resource:String=sim.data.combos[p.job].resource
	var base_cost:float=4.0 if token=="L" else 8.0
	if p[resource]<base_cost or p.dead:
		p.combo_buffer=0.0
		return false
	var chain:String=(p.combo_chain if p.combo_window>0 else "")+token
	var prefix:=false
	for recipe in sim.data.combo_recipes:
		if recipe.id in p.combo_unlocked and recipe.pattern.begins_with(chain):
			prefix=true
	if not prefix:
		chain=token
	p.combo_chain=chain
	p.combo_step=chain.length()
	p.combo_window=float(sim.data.combos[p.job].window)
	p.combo_buffer=0.0
	p[resource]-=base_cost
	p.resource_delay=float(sim.data.rules.resource_recovery_delay)
	p.attack_cd=0.22 if token=="L" else 0.34
	p.rest=false
	p.fatigue=minf(100,p.fatigue+0.9*(1-0.18*sim.rank_of(p,"endurance")))
	var damage:float=sim.attack_power(p)*(0.7 if token=="L" else 1.1)
	if p.job=="Warrior":
		sim.zone(p.pos+p.aim*43,68 if token=="L" else 83,0.07,damage,p.id,"slash")
		sim.fx(p.pos+p.aim*40,"slash",0.25,72)
	else:
		sim.shot(p.pos,p.aim*(500 if p.job=="Mage" else 650),damage,p.id,0,0)
	for recipe in sim.data.combo_recipes:
		if recipe.id in p.combo_unlocked and recipe.pattern==chain and p[resource]>=recipe.cost:
			p[resource]-=recipe.cost
			p.combo_last=recipe.name
			p.attack_cd=0.44
			resolve(sim,p,recipe)
			break
	sim.events.append("cast" if p.job=="Mage" else "attack")
	return true

static func resolve(sim:SealSimulation,p:Dictionary,r:Dictionary)->void:
	var power:float=sim.attack_power(p)*float(r.damage)
	var radius:float=float(r.radius)
	sim.fx(p.pos,"magic",0.5,radius,r.name.to_upper())
	match r.shape:
		"ward":
			for ally in sim.state.players.values():
				if ally.online and not ally.dead and ally.pos.distance_to(p.pos)<170:
					if r.effect=="heal":
						ally.hp=minf(sim.max_hp(ally),ally.hp+18)
					else:
						ally.shield=maxf(ally.shield,32)
						ally.shield_time=5.0
		"bolt","fan":
			var count:int=3 if r.shape=="fan" else 1
			for i in count:
				sim.shot(p.pos,p.aim.rotated((i-(count-1)*0.5)*0.19)*460,power/(1.6 if count>1 else 1.0),p.id,radius if p.job=="Mage" else 0,2 if p.job=="Archer" else 0)
				sim.state.shots[-1].status=r.effect
		_:
			if r.shape=="dash":
				p.pos=sim.move_body(p.pos,p.aim*90)
				p.dodge=maxf(p.dodge,0.12)
			sim.zone(p.pos+p.aim*35,radius,0.1,power,p.id,"magic")
			sim.state.zones[-1].status=r.effect

static func apply_status(sim:SealSimulation,e:Dictionary,status:String,owner:String)->void:
	if e.hp<=0:
		return
	var p:Dictionary=sim.state.players.get(owner,{})
	var boss:bool=e.kind=="boss"
	match status:
		"root": e.root=maxf(e.get("root",0),0.4 if boss else 1.6)
		"slow": e.slow=maxf(e.get("slow",0),3.0)
		"stun": e.stun=maxf(e.stun,0.25 if boss else 1.0)
		"exposed": e.exposed=3.0
		"burn":
			e.burn=3.0
			e.burn_tick=0.6
			e.burn_owner=owner
		"knockback","pull":
			if not p.is_empty() and not boss:
				var direction:Vector2=e.pos.direction_to(p.pos) if status=="pull" else p.pos.direction_to(e.pos)
				e.pos=sim.move_body(e.pos,direction*(60 if status=="pull" else 75),22)
