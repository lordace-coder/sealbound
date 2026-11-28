class_name SealSimulation
extends RefCounted
## The only owner of gameplay outcomes. No rendering, input devices or RPCs here.
const ARENA = Rect2(40, 130, 2400, 1470)
var data: Dictionary
var state: Dictionary
var rng = RandomNumberGenerator.new()
var commands: Dictionary = {}
var events: Array = []
var next_id := 1

func _init() -> void:
	data = JSON.parse_string(FileAccess.get_file_as_string("res://data/balance.json"))
	new_adventure(77123)

func new_adventure(seed_value: int) -> void:
	rng.seed = seed_value
	state = {"wave":0,"wave_timer":0.0,"wave_pending":false,"salvos":[],"schema":1,"seed":seed_value,"rng":rng.state,"floor":1,"room":0,"seals":int(data.rules.seals),"players":{},"enemies":[],"shots":[],"zones":[],"effects":[],"loot":[],"summons":[],"visited":[0],"cleared":[0],"ended":false,"won":false,"time":0.0,"revision":0,"bosses":[],"log":["The last ember welcomes you."]}
	commands.clear()
	next_id = 1

func add_player(id: String, job: String) -> bool:
	if state.players.has(id) or state.players.size() >= int(data.rules.max_players):
		return false
	if not data.jobs.has(job) or not data.jobs[job].playable or state.room != 0:
		return false
	var j: Dictionary = data.jobs[job]
	state.players[id] = {"id":id,"job":job,"pos":Vector2(240 + state.players.size() * 50,850),"aim":Vector2.RIGHT,"hp":float(j.hp),"mana":float(j.mana),"stamina":float(j.stamina),"fatigue":0.0,"hunger":100.0,"level":1,"xp":0,"points":3,"skills":{j.ability:1},"slots":[j.ability,"","",""],"cd":{},"attack_cd":0.0,"dodge_cd":0.0,"dodge":0.0,"rest":false,"dead":false,"online":true,"shield":0.0,"shield_time":0.0,"inventory":{"food":3,"potion":3,"resurrection":1,"gold":int(data.rules.starting_gold)},"equipment":{"weapon":j.weapon,"power":0,"charm":"None"},"seq":-1,"contribution":0.0,"revive":0.0,"hit_flash":0.0,"heavy":0.0}
	state.players[id].merge({"combo_step":0,"combo_window":0.0,"combo_buffer":0.0},true)
	InventorySystem.initialize(state.players[id])
	ComboSystem.unlock(self,state.players[id])
	return true

func submit(id: String, packet: Dictionary) -> bool:
	if not state.players.has(id) or state.ended:
		return false
	var p: Dictionary = state.players[id]
	var seq_value = packet.get("seq", -1)
	if typeof(seq_value) != TYPE_INT or seq_value <= p.seq or seq_value > p.seq + 10000:
		return false
	var move = packet.get("move", Vector2.ZERO)
	var aim = packet.get("aim", Vector2.RIGHT)
	if typeof(move) != TYPE_VECTOR2 or typeof(aim) != TYPE_VECTOR2 or not move.is_finite() or not aim.is_finite():
		return false
	var action = packet.get("action", "")
	if typeof(action) != TYPE_STRING or action.length() > 64:
		return false
	p.seq = seq_value
	if action=="" and commands.has(id):
		action=commands[id].action
	commands[id] = {"move":move.limit_length(1.0),"aim":aim.normalized(),"attack":packet.get("attack", false) == true,"action":action,"heavy":packet.get("heavy", false) == true,"age":0.0}
	return true

func max_hp(p: Dictionary) -> float:
	return float(data.jobs[p.job].hp) + (p.level - 1) * 9

func rank_of(p: Dictionary, skill: String) -> int:
	return int(p.skills.get(skill, 0))

func skill_price(p: Dictionary, skill: String) -> int:
	var way: String = data.skills[skill].way
	var job: Dictionary = data.jobs[p.job]
	var base := 4
	if way == p.job:
		base = 2
	elif way in job.related:
		base = 3
	return base + rank_of(p, skill)

func learn(id: String, skill: String) -> bool:
	if not state.players.has(id) or not data.skills.has(skill) or state.room != 0 or state.ended:
		return false
	var p: Dictionary = state.players[id]
	var price := skill_price(p,skill)
	if p.dead or p.points < price or rank_of(p,skill) >= 3:
		return false
	p.points -= price
	p.skills[skill] = rank_of(p,skill) + 1
	if data.skills[skill].type == "active" and not skill in p.slots:
		var free: int = p.slots.find("")
		if free >= 0:
			p.slots[free] = skill
	message("Learned " + data.skills[skill].name + ".")
	return true

func equip(id: String, skill: String, slot: int) -> bool:
	if not state.players.has(id) or slot < 0 or slot > 3 or state.room != 0:
		return false
	var p: Dictionary = state.players[id]
	if not p.skills.has(skill) or data.skills[skill].type != "active":
		return false
	var old: int = p.slots.find(skill)
	if old >= 0:
		p.slots[old] = ""
	p.slots[slot] = skill
	return true

func message(line: String) -> void:
	state.log.append(line)
	if state.log.size() > 6:
		state.log.pop_front()

func move_body(pos: Vector2, motion: Vector2, radius: float = 16) -> Vector2:
	var result := pos
	for axis in [Vector2(motion.x,0),Vector2(0,motion.y)]:
		var candidate: Vector2 = result + axis
		candidate = candidate.clamp(ARENA.position + Vector2.ONE * radius,ARENA.end - Vector2.ONE * radius)
		var blocked := false
		for rect in data.rooms[state.room].obstacles:
			if Rect2(rect[0],rect[1],rect[2],rect[3]).grow(radius).has_point(candidate):
				blocked = true
		if not blocked:
			result = candidate
	return result

func visible(a: Vector2, b: Vector2) -> bool:
	for rect in data.rooms[state.room].obstacles:
		var box := Rect2(rect[0],rect[1],rect[2],rect[3])
		for i in range(1,16):
			if box.has_point(a.lerp(b,i / 16.0)):
				return false
	return true

func tick(dt: float) -> void:
	if state.ended or state.players.is_empty():
		return
	state.time += dt
	state.revision += 1
	for id in state.players:
		var p: Dictionary = state.players[id]
		if not p.online:
			continue
		var c: Dictionary = commands.get(id,{"move":Vector2.ZERO,"aim":p.aim,"attack":false,"action":"","heavy":false,"age":1.0})
		c.age += dt
		if c.age > 0.3:
			c.move = Vector2.ZERO
			c.attack = false
		var action: String = c.action
		c.action = ""
		if p.dead:
			continue
		for key in ["attack_cd","dodge_cd","dodge","shield_time","hit_flash","heavy"]:
			p[key] = maxf(0,float(p[key]) - dt)
		p.resource_delay=maxf(0,float(p.get("resource_delay",0))-dt)
		p.combo_window=maxf(0,float(p.get("combo_window",0))-dt)
		p.combo_buffer=maxf(0,float(p.get("combo_buffer",0))-dt)
		if p.combo_window<=0:
			p.combo_step=0
			p.combo_chain=""
		for key in p.cd:
			p.cd[key] = maxf(0,p.cd[key] - dt)
		if p.shield_time <= 0:
			p.shield = 0.0
		if c.aim.length() > 0.1:
			p.aim = c.aim
		if c.move.length() > 0.1 or c.attack or action in ["dodge","skill0","skill1","skill2","skill3"]:
			p.rest = false
		if action == "rest":
			p.rest = not p.rest
		if action in ["combo","combo_h"]:
			p.combo_token="H" if action=="combo_h" else "L"
			p.combo_buffer=float(data.combos[p.job].buffer)
		if p.combo_buffer>0 and p.attack_cd<=0 and p.dodge<=0:
			combo_attack(p)
		if action == "dodge" and p.stamina >= data.rules.dodge_cost and p.dodge_cd <= 0:
			p.stamina -= data.rules.dodge_cost
			p.resource_delay=float(data.rules.resource_recovery_delay)
			p.dodge = data.rules.dodge_duration
			p.dodge_cd = data.rules.dodge_cooldown
			p.fatigue = minf(100,p.fatigue + 3 * (1 - 0.18 * rank_of(p,"endurance")))
			p.rest = false
			fx(p.pos,"dash",0.25,32)
		if action.begins_with("skill"):
			var slot := int(action.substr(5))
			if slot >= 0 and slot < 4 and p.slots[slot] != "":
				cast(p,p.slots[slot])
		if action == "food" and p.inventory.food > 0 and p.hunger < 95:
			p.inventory.food -= 1
			p.hunger = minf(100,p.hunger + 35)
		if action == "potion" and p.inventory.potion > 0 and p.hp < max_hp(p):
			p.inventory.potion -= 1
			p.hp = minf(max_hp(p),p.hp + 55)
			fx(p.pos,"heal",0.4,45)
		if action == "interact":
			interact(p)
		if c.attack and p.attack_cd <= 0 and not p.rest and p.dodge <= 0:
			basic_attack(p,c.heavy)
		var speed: float = data.rules.speed + rank_of(p,"celerity") * 8 + (12 if p.job == "Archer" else 0)
		if p.rest:
			speed = 0
			p.fatigue = maxf(0,p.fatigue - 100.0 / float(data.rules.rest_seconds) * dt)
		var direction: Vector2 = p.aim if p.dodge > 0 else c.move
		p.pos = move_body(p.pos,direction * speed * (3.2 if p.dodge > 0 else 1.0) * dt)
		var recovery: float = maxf(0.35,1 - p.fatigue * 0.006) * (0.65 if p.hunger <= 0 else 1)
		p.stamina = minf(data.jobs[p.job].stamina,p.stamina + float(data.rules.stamina_recovery) * recovery * dt*(1.0 if p.resource_delay<=0 else 0.0))
		p.mana = minf(data.jobs[p.job].mana,p.mana + (4 + rank_of(p,"meditation") + (2 if p.job == "Mage" else 0)) * recovery * dt*(1.0 if p.resource_delay<=0 else 0.0))
		p.hunger = maxf(0,p.hunger - float(data.rules.hunger_per_second) * dt)
		if state.room == 0:
			p.hp = minf(max_hp(p),p.hp + 12 * dt)
		# Hold interaction at a body: progress only while a valid nearby ally is present.
		var reviving := false
		for other in state.players.values():
			if other.dead and other.pos.distance_to(p.pos) < 65 and p.inventory.resurrection > 0 and p.get("revive_target","") == other.id:
				if p.hit_flash > 0 or c.move.length() > 0.1 or c.attack:
					p.revive_target = ""
					p.revive = 0.0
				else:
					reviving = true
					p.revive += dt
					if p.revive >= 3:
						p.inventory.resurrection -= 1
						other.dead = false
						other.hp = max_hp(other) * 0.35
						other.fatigue = minf(100,other.fatigue + 25)
						other.dodge = 1.5
						p.revive_target = ""
						p.contribution += 20
						message("A fallen voice returns.")
		if not reviving:
			p.revive = 0.0
	update_reinforcements(dt)
	update_salvos(dt)
	update_enemies(dt)
	update_shots(dt)
	update_zones(dt)
	for s in state.summons.duplicate():
		s.life -= dt
		if s.life <= 0:
			state.summons.erase(s)
			continue
		if not state.enemies.is_empty():
			var target: Dictionary = state.enemies[0]
			s.pos = s.pos.move_toward(target.pos,190 * dt)
			s.cd -= dt
			if s.cd <= 0 and s.pos.distance_to(target.pos) < 80:
				hurt_enemy(target,s.power,s.owner)
				s.cd = 0.8
	for effect in state.effects.duplicate():
		effect.life -= dt
		if effect.life <= 0:
			state.effects.erase(effect)
	check_room_clear()
	var alive := false
	for p in state.players.values():
		if p.online and not p.dead:
			alive = true
	if not alive:
		wipe()
	state.rng = rng.state

func attack_power(p: Dictionary) -> float:
	var multiplier: float = 1 + 0.06 * rank_of(p,"enchantment")
	if p.hp < max_hp(p) * 0.5:
		multiplier += 0.15 * rank_of(p,"fury")
	return (float(data.jobs[p.job].attack) + (p.level - 1) * 3 + p.equipment.power) * multiplier

func basic_attack(p: Dictionary, heavy: bool) -> void:
	var melee: bool = p.job == "Warrior"
	var resource:String="mana" if p.job=="Mage" else "stamina"
	var cost:float=(13.0 if p.job=="Mage" else 18.0) if heavy else float(data.rules.basic_mana_cost if p.job=="Mage" else data.rules.basic_stamina_cost)
	if p[resource]<cost:return
	p[resource]-=cost
	p.resource_delay=float(data.rules.resource_recovery_delay)
	p.attack_cd = 0.48 if heavy else (0.26 if melee else 0.32)
	p.fatigue = minf(100,p.fatigue + (1.2 if heavy else 0.45) * (1 - 0.18 * rank_of(p,"endurance")))
	var damage := attack_power(p) * (1 + 0.08 * rank_of(p,"precision")) * (1.85 if heavy else 1.0)
	if heavy:
		p.heavy = 0.18
	if melee:
		# Telegraph is resolved after a short windup, sharing the zone collision path.
		zone(p.pos + p.aim * 43,88 if heavy else 65,0.23 if heavy else 0.09,damage,p.id,"slash")
		fx(p.pos + p.aim * 44,"slash",0.23,75)
	else:
		shot(p.pos + p.aim * 23,p.aim * (590 if p.job == "Archer" else 410),damage,p.id,0,1 if heavy else 0)
	events.append("attack")

func combo_attack(p:Dictionary)->bool:
	return ComboSystem.attack(self,p,p.get("combo_token","L"))

func cast(p: Dictionary, skill: String) -> bool:
	if rank_of(p,skill) <= 0:
		return false
	var s: Dictionary = data.skills[skill]
	if s.type != "active" or p.cd.get(skill,0.0) > 0 or p[s.resource] < s.cost or p.dead:
		return false
	p[s.resource] -= s.cost
	p.attack_cd=maxf(p.attack_cd,0.24)
	p.resource_delay=float(data.rules.resource_recovery_delay)
	p.cd[skill] = s.cooldown
	p.fatigue = minf(100,p.fatigue + 1.8 * (1 - 0.18 * rank_of(p,"endurance")))
	p.rest = false
	var rank_value := rank_of(p,skill)
	var power := attack_power(p) * float(s.power) * (1 + 0.15 * (rank_value - 1))
	match skill:
		"cleave":
			zone(p.pos + p.aim * 55,100 + rank_value * 15,0.14,power,p.id,"slash")
			fx(p.pos,"slash",0.4,120)
		"volley":
			for i in range(3 + 2 * (rank_value - 1)):
				var angle: float = (i - (2 + 2 * (rank_value - 1)) * 0.5) * 0.13
				shot(p.pos,p.aim.rotated(angle) * 560,power,p.id,0,1)
		"fireball":
			shot(p.pos,p.aim * 360,power,p.id,70 + 20 * rank_value,0)
		"rupture", "nova":
			zone(p.pos,120 + rank_value * 15,0.2,power,p.id,"magic")
			fx(p.pos,"magic",0.5,145)
		"aegis", "mend":
			for ally in state.players.values():
				if ally.online and not ally.dead and ally.pos.distance_to(p.pos) < 210:
					if skill == "mend":
						var heal := minf(max_hp(ally) - ally.hp,float(s.power) * rank_value * (1 + 0.1 * rank_of(ally,"grace")))
						ally.hp += heal
						p.contribution += heal * 0.2
					else:
						ally.shield = float(s.power) * rank_value
						ally.shield_time = 6.0
			fx(p.pos,"heal",0.6,210)
		"blink":
			p.pos = move_body(p.pos,p.aim * (150 + 30 * rank_value))
			p.dodge = 0.3
			fx(p.pos,"dash",0.5,50)
		"summon":
			state.summons.append({"pos":p.pos,"owner":p.id,"life":12.0,"power":float(s.power) * rank_value * (1 + 0.25 * rank_of(p,"bond")),"cd":0.0})
	events.append("cast")
	return true

func shot(pos: Vector2, velocity: Vector2, power: float, owner: String, blast: float, pierce: int) -> void:
	state.shots.append({"pos":pos,"velocity":velocity,"power":power,"owner":owner,"blast":blast,"pierce":pierce,"life":3.0,"hit":[]})

func zone(pos: Vector2, radius: float, delay: float, power: float, owner: String, kind: String = "danger", inner: float = 0) -> void:
	state.zones.append({"pos":pos,"radius":radius,"delay":delay,"total":delay,"power":power,"owner":owner,"kind":kind,"inner":inner})

func fx(pos: Vector2, kind: String, life: float, radius: float, label: String = "") -> void:
	if state.effects.size() < 100:
		state.effects.append({"pos":pos,"kind":kind,"life":life,"total":life,"radius":radius,"label":label})

func hurt_player(p: Dictionary, damage: float) -> void:
	if p.dead or p.dodge > 0 or not p.online:
		return
	var amount := damage * (1 - 0.07 * rank_of(p,"bastion"))*(1-float(p.equipment.get("guard",0)))
	var absorbed := minf(amount,p.shield)
	p.shield -= absorbed
	amount -= absorbed
	p.hp = maxf(0,p.hp - amount)
	p.hit_flash = 0.2
	p.rest = false
	p.revive_target = ""
	fx(p.pos,"hit",0.55,22,str(int(amount)))
	events.append("hurt")
	if p.hp <= 0:
		p.dead = true
		message("A voice falls. Reach the body and press E to recover it.")

func hurt_enemy(e: Dictionary, damage: float, owner: String) -> void:
	if e.hp <= 0:
		return
	if e.get("exposed",0)>0:
		damage*=1.15
	e.hp -= damage
	e.flash = 0.12
	fx(e.pos,"damage",0.6,16,str(int(damage)))
	if state.players.has(owner):
		state.players[owner].contribution += minf(damage,maxf(0,e.hp + damage)) * 0.05
	# Player crowd control interrupts ordinary telegraphs, bosses keep their commitments.
	if e.kind != "boss" and damage >= 35:
		e.cooldown = maxf(e.cooldown,0.45)
		e.stun = 0.3
	if e.hp <= 0:
		state.enemies.erase(e)
		events.append("kill")
		award_xp(int(data.monsters[e.kind].xp))
		state.loot.append({"pos":e.pos,"kind":"gold","amount":rng.randi_range(3,8)})
		if rng.randf() < 0.22:
			state.loot.append({"pos":e.pos + Vector2(14,0),"kind":"food" if e.kind == "husk" else "potion","amount":1})
		if e.kind == "boss":
			state.bosses.append("The Hollow Choir")
			state.won = true
			message("THE HOLLOW CHOIR IS SILENT. Return to the ember, or ascend.")

func award_xp(amount: int) -> void:
	for p in state.players.values():
		if not p.online:
			continue
		# Equal participation award; bounded modest contribution bonus, never last-hit rewards.
		p.xp += amount + mini(int(p.contribution * 0.02),int(amount * 0.1))
		p.contribution = 0.0
		while p.xp >= xp_needed(p.level):
			p.xp -= xp_needed(p.level)
			p.level += 1
			p.points += int(data.rules.skill_points_per_level)
			p.hp = minf(max_hp(p),p.hp + 25)
			fx(p.pos,"heal",1,100,"LEVEL " + str(p.level))
			message("Level " + str(p.level) + " · new Way points await at the sanctuary.")
		ComboSystem.unlock(self,p)

func xp_needed(level: int) -> int:
	return int(data.rules.xp_base) + (level - 1) * 30

func spawn_enemy(kind: String, pos: Vector2) -> void:
	var m: Dictionary = data.monsters[kind]
	var scale_value: float = 1 + 0.55 * (online_count() - 1) + 0.22 * (state.floor - 1)
	state.enemies.append({"id":next_id,"kind":kind,"pos":pos,"hp":float(m.hp) * scale_value,"max_hp":float(m.hp) * scale_value,"cooldown":1.2 + rng.randf(),"flash":0.0,"stun":0.0,"phase":1,"memory":Vector2.ZERO,"memory_time":0.0,"cycle":0})
	next_id += 1

func online_count() -> int:
	var count := 0
	for p in state.players.values():
		if p.online:
			count += 1
	return maxi(1,count)

func update_enemies(dt: float) -> void:
	for e in state.enemies.duplicate():
		e.flash = maxf(0,e.flash - dt)
		e.stun = maxf(0,e.stun - dt)
		e.cooldown -= dt
		e.attack_time=maxf(0,float(e.get("attack_time",0))-dt)
		for status in ["root","slow","exposed","burn"]:
			e[status]=maxf(0,float(e.get(status,0))-dt)
		if e.burn>0:
			e.burn_tick=float(e.get("burn_tick",0))-dt
			if e.burn_tick<=0:
				e.burn_tick=0.6
				hurt_enemy(e,8.0,str(e.get("burn_owner","")))
				if e.hp<=0:
					continue
		if e.stun > 0:
			continue
		var target: Dictionary = {}
		var closest := 10000.0
		for p in state.players.values():
			if p.dead or not p.online:
				continue
			var dist: float = e.pos.distance_to(p.pos)
			var detection := 700.0 if state.room != 2 else 390.0
			if dist < detection and dist < closest and visible(e.pos,p.pos):
				target = p
				closest = dist
		if target.is_empty():
			e.memory_time -= dt
			if e.memory_time > 0:
				e.pos = move_body(e.pos,e.pos.direction_to(e.memory) * 45 * dt,22)
			continue
		e.memory = target.pos
		e.memory_time = 2.5
		var m: Dictionary = data.monsters[e.kind]
		var dir: Vector2 = e.pos.direction_to(target.pos)
		if e.kind == "boss":
			boss_tick(e,target,dt)
			continue
		var motion := Vector2.ZERO
		if e.kind == "moth":
			if closest < 210:
				motion = -dir
			elif closest > 310:
				motion = dir
		elif closest > float(m.range) - 8:
			motion = dir
			if e.kind == "skulk" and closest > 100:
				motion = dir.rotated(0.55 if e.id % 2 else -0.55)
		# Simple separation prevents a single unreadable stack.
		for other in state.enemies:
			if other.id != e.id and e.pos.distance_to(other.pos) < 40:
				motion += other.pos.direction_to(e.pos) * 0.6
		var speed_modifier:float=0.0 if e.root>0 else (0.55 if e.slow>0 else 1.0)
		e.pos = move_body(e.pos,motion.limit_length(1) * float(m.speed) * speed_modifier * dt,22)
		if closest < float(m.range) and e.cooldown <= 0:
			enemy_combo(e,target)

func enemy_combo(e:Dictionary,target:Dictionary)->void:
	var m:Dictionary=data.monsters[e.kind]
	var dir:Vector2=e.pos.direction_to(target.pos)
	var damage:float=float(m.damage)*(1+0.12*(state.floor-1))
	e.cooldown=1.85 if e.kind=="elite" else 1.45
	e.attack_total=float(m.windup)+0.44
	e.attack_time=e.attack_total
	if e.kind=="moth":
		for i in range(3):
			state.salvos.append({"enemy":e.id,"pos":e.pos,"aim":dir.rotated((i-1)*0.18),"delay":0.36+i*0.14,"power":damage})
		fx(e.pos,"danger",0.65,35,"VOLLEY")
	else:
		for i in range(3 if e.kind!="skulk" else 2):
			var at:Vector2=e.pos+dir*(40+i*45)
			zone(at,78 if e.kind=="elite" else 49,float(m.windup)+i*0.22,damage*(1.25 if i==2 else 0.75),"enemy")
		fx(e.pos,"danger",0.6,35,"BREAK / BREAK / SLAM" if e.kind=="elite" else "ATTACK CHAIN")
	events.append("warning")

func spawn_wave()->void:
	state.wave=int(state.get("wave",0))+1
	state.wave_pending=false
	var kinds:Array=data.rooms[state.room].enemies.duplicate()
	if state.room!=4:
		kinds.append("moth" if state.wave%2==0 else "skulk")
		kinds.append("husk")
	var positions:Array=[Vector2(850,850),Vector2(990,450),Vector2(1450,1250),Vector2(1550,850),Vector2(1970,450),Vector2(2040,1250),Vector2(2060,850)]
	for i in kinds.size():
		spawn_enemy(kinds[i],Vector2(1840,850) if state.room==4 else positions[(i+state.wave-1)%positions.size()])
	message("Court wave %d / %d"%[state.wave,int(data.rooms[state.room].waves)])
	events.append("save")

func update_reinforcements(dt:float)->void:
	if state.get("wave_pending",false):
		state.wave_timer-=dt
		if state.wave_timer<=0:
			spawn_wave()

func update_salvos(dt:float)->void:
	for b in state.get("salvos",[]).duplicate():
		b.delay-=dt
		if b.delay<=0:
			for e in state.enemies:
				if e.id==b.enemy and e.hp>0 and e.stun<=0:
					shot(b.pos,b.aim*350,b.power,"enemy",0,0)
			state.salvos.erase(b)

func boss_tick(e: Dictionary, target: Dictionary, dt: float) -> void:
	var phase := 1 + int(e.hp < e.max_hp * 0.66) + int(e.hp < e.max_hp * 0.33)
	if phase != e.phase:
		e.phase = phase
		e.cooldown = 1.5
		message(["","","THE SECOND VOICE · the bell fractures.","THE FINAL VOICE · silence the storm."][phase])
		for side in [-1,1]:
			spawn_enemy("skulk" if phase == 2 else "moth",e.pos + Vector2(side * 130,90))
		fx(e.pos,"magic",1.0,150)
	if e.pos.distance_to(target.pos) > 210:
		e.pos = move_body(e.pos,e.pos.direction_to(target.pos) * 35 * dt,55)
	if e.cooldown > 0:
		return
	e.cycle += 1
	e.attack_total=0.95
	e.attack_time=0.95
	e.cooldown = 2.55 - phase * 0.25
	match e.cycle % 3:
		0:
			# A ring with a safe interior: telegraph includes both radii.
			zone(e.pos,310,1.05,32,"enemy","ring",155)
			message("DEATH KNELL · move inside the ring, or beyond it.")
		1:
			for p in state.players.values():
				if p.online and not p.dead:
					zone(p.pos,85 + phase * 8,0.75,28,"enemy")
			if phase >= 2:
				zone(target.pos + target.aim * 150,80,1.9,25,"enemy")
		2:
			var direction: Vector2 = e.pos.direction_to(target.pos)
			for i in range(7 + phase * 2):
				shot(e.pos,direction.rotated((i - (6 + phase * 2) / 2.0) * 0.25) * 230,19,"enemy",0,0)
			zone(e.pos,105,0.9,24,"enemy")
	events.append("warning")

func update_shots(dt: float) -> void:
	for s in state.shots.duplicate():
		s.life -= dt
		var old: Vector2 = s.pos
		s.pos += s.velocity * dt
		var dead: bool = s.life <= 0 or not ARENA.has_point(s.pos) or not visible(old,s.pos)
		var targets: Array = state.players.values() if s.owner == "enemy" else state.enemies.duplicate()
		for t in targets:
			if dead:
				break
			if s.owner == "enemy" and (t.dead or not t.online):
				continue
			var tid: String = str(t.id)
			var radius := 58 if t.get("kind","") == "boss" else 22
			if not tid in s.hit and Geometry2D.get_closest_point_to_segment(t.pos,old,s.pos).distance_to(t.pos) < radius:
				s.hit.append(tid)
				if s.owner == "enemy":
					hurt_player(t,s.power)
				elif s.blast > 0:
					zone(s.pos,s.blast,0.01,s.power,s.owner,"magic")
					state.zones[-1].status=s.get("status","")
					fx(s.pos,"magic",0.5,s.blast)
				else:
					hurt_enemy(t,s.power,s.owner)
					ComboSystem.apply_status(self,t,s.get("status",""),s.owner)
				s.pierce -= 1
				dead = s.pierce < 0
		if dead:
			state.shots.erase(s)

func update_zones(dt: float) -> void:
	for z in state.zones.duplicate():
		z.delay -= dt
		if z.delay > 0:
			continue
		var targets: Array = state.players.values() if z.owner == "enemy" else state.enemies.duplicate()
		for t in targets:
			var dist: float = t.pos.distance_to(z.pos)
			if dist < z.radius and dist >= z.inner:
				if z.owner == "enemy":
					hurt_player(t,z.power)
				else:
					hurt_enemy(t,z.power,z.owner)
					ComboSystem.apply_status(self,t,z.get("status",""),z.owner)
		fx(z.pos,"danger" if z.owner == "enemy" else "magic",0.28,z.radius)
		state.zones.erase(z)

func enter_room(index: int) -> void:
	state.room = clampi(index,0,data.rooms.size() - 1)
	state.wave=0
	state.wave_timer=0.0
	state.wave_pending=false
	state.salvos=[]
	state.shots.clear()
	state.zones.clear()
	state.effects.clear()
	state.loot.clear()
	state.summons.clear()
	state.enemies.clear()
	if not state.room in state.visited:
		state.visited.append(state.room)
	for p in state.players.values():
		p.pos = Vector2(220 + int(p.id.hash() % 4) * 35,850)
		p.rest = false
	if not state.room in state.cleared:
		spawn_wave()
	message(data.rooms[state.room].name)

func check_room_clear() -> void:
	if not state.enemies.is_empty() or state.room in state.cleared:
		return
	if int(state.get("wave",1)) < int(data.rooms[state.room].waves):
		if not state.get("wave_pending",false):
			state.wave_pending=true
			state.wave_timer=6.0
			message("Reinforcements in 6 seconds · recover and reposition.")
		return
	state.cleared.append(state.room)
	state.loot.append({"pos":Vector2(2240,850),"kind":"chest","amount":1})
	award_xp(20)
	message("Room secured · gather spoils, then E at the eastern gate.")
	events.append("save")

func interact(p: Dictionary) -> void:
	for other in state.players.values():
		if other.dead and p.inventory.resurrection > 0 and p.pos.distance_to(other.pos) < 65:
			p.revive_target = other.id
			return
	for loot in state.loot.duplicate():
		if p.pos.distance_to(loot.pos) < 90:
			if loot.kind == "chest":
				if not InventorySystem.chest_item(self,p):
					continue
				p.inventory.gold += 15
				message("New equipment in your bag · compare and equip at the sanctuary.")
			else:
				p.inventory[loot.kind] += loot.amount
			state.loot.erase(loot)
			events.append("save")
	if p.pos.x > 2300 and state.room in state.cleared:
		if state.room == data.rooms.size() - 1:
			state.floor += 1
			state.cleared = [0]
			state.visited = [0]
			message("Ascension · higher floor enemy resilience increases.")
			enter_room(0)
		else:
			enter_room(state.room + 1)
		events.append("save")
	elif p.pos.x < 150 and state.room > 0 and state.enemies.is_empty() and not state.get("wave_pending",false):
		enter_room(state.room - 1)
		events.append("save")
	elif state.room == 0 and p.pos.distance_to(Vector2(1240,850)) < 100:
		if p.inventory.gold >= 10:
			InventorySystem.transact(self,p,"buy","potion",1)
			message("Ember barter · 10 gold exchanged for one tonic.")
		else:
			message("The ember restores you. Tonics cost 10 gold. TAB opens the Ways.")

func wipe() -> void:
	# Three Seals allow three recoveries. A fourth wipe archives the adventure.
	if state.seals <= 0:
		state.ended = true
		message("THE LAST SEAL IS BROKEN · this adventure is archived.")
	else:
		state.seals -= 1
		for p in state.players.values():
			if p.online:
				p.dead = false
				p.hp = max_hp(p) * 0.65
				p.fatigue = 25.0
				p.inventory.gold = int(p.inventory.gold * 0.75)
		enter_room(0)
		message("A Seal breaks. Levels and skills endure. Lost 25% carried gold.")
	events.append("save")
