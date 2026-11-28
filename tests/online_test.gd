extends SceneTree
var failures:=0
var states:Dictionary={}
func _initialize()->void:run.call_deferred()
func check(value:bool,title:String)->void:
	if value:print("PASS ",title)
	else:failures+=1;push_error(title)
func guest(net:OnlineSession)->bool:
	net.base_url="http://127.0.0.1:9993"
	var secret:String=Crypto.new().generate_random_bytes(32).hex_encode()
	if net.http.request(net.base_url+"/v1/auth/guest",["Content-Type: application/json"],HTTPClient.METHOD_POST,JSON.stringify({"device_secret":secret}))!=OK:return false
	var response:Array=await net.http.request_completed
	var body=JSON.parse_string(response[3].get_string_from_utf8())
	if response[1]!=200 or typeof(body)!=TYPE_DICTIONARY:return false
	net.token=body.token;net.my_id=body.player.id
	return true
func run()->void:
	create_timer(20).timeout.connect(func():push_error("Online test timeout");quit(1))
	var a:=OnlineSession.new();var b:=OnlineSession.new()
	root.add_child(a);root.add_child(b)
	a.notice.connect(func(line:String):print("CLIENT A: ",line))
	b.notice.connect(func(line:String):print("CLIENT B: ",line))
	a.received.connect(func(state:Dictionary):states.a=state)
	b.received.connect(func(state:Dictionary):states.b=state)
	check(await guest(a) and await guest(b),"Two separate Zodiac identities")
	a.connect_online("Warrior","");await a.admitted
	b.connect_online("Mage",a.adventure);await b.admitted
	await create_timer(0.2).timeout
	check(states.get("a",{}).get("players",{}).size()==2 and states.get("b",{}).get("players",{}).size()==2,"Two Godot clients share an online adventure")
	a.send_input({"seq":1,"move":Vector2.RIGHT,"aim":Vector2.RIGHT,"attack":false,"action":""})
	await create_timer(0.3).timeout
	check(states.a.players[a.my_id].pos.x>240 and states.b.players[a.my_id].pos.x>240,"Authoritative movement seen on both devices")
	a.send({"type":"inventory","action":"deposit_supply","item":"potion","quantity":1})
	check(await a.inventory_done,"Online vault deposit acknowledged after persistence")
	check(states.a.players[a.my_id].inventory.potion==2 and states.a.players[a.my_id].vault_supplies.potion==1,"Godot decodes inventory snapshot")
	a.send({"type":"inventory","action":"buy","item":"resurrection","quantity":2})
	check(not await a.inventory_done,"Server rejects unaffordable purchase")
	check((await a.social("request",b.my_id)).get("ok",false),"Friend request from Godot")
	check((await b.social("accept",a.my_id)).get("ok",false),"Friend accepts from second Godot client")
	check((await a.social("invite",b.my_id,a.adventure)).get("ok",false),"Shared-account dungeon invite")
	check((await b.social()).get("invites",[]).size()==1,"Friend invite visible on second device")
	a.close();b.close()
	print("ONLINE_TEST_FAILURES=",failures)
	quit(1 if failures else 0)
