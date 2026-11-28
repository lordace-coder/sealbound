extends SceneTree
## Recipient stays in the signed-in lobby until a friend invitation is accepted.
var failures:=0
var states:Dictionary={}

func _initialize()->void:run.call_deferred()

func check(value:bool,title:String)->void:
	if value:print("PASS ",title)
	else:failures+=1;push_error(title)

func guest(net:OnlineSession)->bool:
	net.base_url="http://127.0.0.1:9993"
	var request:=HTTPRequest.new();request.timeout=5;root.add_child(request)
	var body:Dictionary={"device_secret":Crypto.new().generate_random_bytes(32).hex_encode()}
	var error:=request.request(net.base_url+"/v1/auth/guest",["Content-Type: application/json"],HTTPClient.METHOD_POST,JSON.stringify(body))
	if error!=OK:request.queue_free();return false
	var response:Array=await request.request_completed
	request.queue_free()
	var decoded=JSON.parse_string(response[3].get_string_from_utf8())
	if response[1]!=200 or typeof(decoded)!=TYPE_DICTIONARY:return false
	net.token=decoded.token;net.my_id=decoded.player.id
	return true

func run()->void:
	create_timer(18).timeout.connect(func():push_error("Social flow test timed out");quit(1))
	var host:=OnlineSession.new();var friend:=OnlineSession.new()
	root.add_child(host);root.add_child(friend)
	host.received.connect(func(state:Dictionary):states.host=state)
	friend.received.connect(func(state:Dictionary):states.friend=state)
	if not await guest(host) or not await guest(friend):
		check(false,"Two separate shared Zodiac accounts sign in");quit(1);return
	check(true,"Two separate shared Zodiac accounts sign in")
	check(friend.socket==null,"Recipient can use friends before joining an expedition")
	check((await host.social("request",friend.my_id)).get("ok",false),"Host sends a friend request")
	check((await friend.social("accept",host.my_id)).get("ok",false),"Recipient accepts the request from the lobby")
	var social:Dictionary=await host.social()
	var accepted:bool=false
	for entry in social.get("friends",[]):
		if entry.id==friend.my_id and entry.status=="friend":accepted=true
	check(accepted,"Accepted friend appears in the shared friend list")
	host.connect_online("Warrior","");await host.admitted
	check(host.adventure!="","Host prepares a sanctuary expedition before inviting")
	check((await host.social("invite",friend.my_id,host.adventure)).get("ok",false),"Direct friend invite succeeds")
	var inbox:Dictionary=await friend.social()
	var invitation:Dictionary={}
	for item in inbox.get("invites",[]):
		if item.sender==host.my_id and item.adventure==host.adventure:invitation=item
	check(not invitation.is_empty() and friend.socket==null,"Signed-in recipient sees invite without a game socket")
	if invitation.is_empty():host.close();friend.close();quit(1);return
	friend.connect_online("Mage",invitation.adventure);await friend.admitted
	await create_timer(0.25).timeout
	check(friend.adventure==host.adventure,"Join button can use the invitation internally without entering a code")
	check(states.get("host",{}).get("players",{}).size()==2 and states.get("friend",{}).get("players",{}).size()==2,"Invited players share the same two-player expedition")
	host.close();friend.close()
	print("SOCIAL_FLOW_TEST_FAILURES=",failures)
	quit(1 if failures else 0)
