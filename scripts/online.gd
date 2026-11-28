class_name OnlineSession
extends Node
signal notice(text: String)
signal admitted(player_id: String)
signal received(state: Dictionary)
signal chat_line(text: String)
signal inventory_done(ok: bool)
var socket: WebSocketPeer
var http: HTTPRequest
var base_url := "https://game.chainflow.dev"
var token := ""
var my_id := ""
var friend_code:=""
var player:Dictionary={}
var display_name:="Adventurer"
var auth_generation:=0
var adventure := ""
var pending: Dictionary = {}
var welcomed := false
var last_status := WebSocketPeer.STATE_CLOSED

func _ready() -> void:
	http = HTTPRequest.new()
	http.timeout = 12
	add_child(http)

func is_signed_in()->bool:
	return token!=""

func request_api(path:String,method:int=HTTPClient.METHOD_GET,body:Dictionary={},authorized:bool=true)->Dictionary:
	if authorized and token=="":return {"_ok":false,"_status":401,"error":"Sign in to continue."}
	var generation:int=auth_generation
	var request_token:String=token
	var request_base:String=base_url
	var request:=HTTPRequest.new();request.timeout=12;add_child(request)
	var headers:PackedStringArray=["Content-Type: application/json"]
	if authorized:headers.append("Authorization: Bearer "+token)
	var error:=request.request(base_url+path,headers,method,"" if method==HTTPClient.METHOD_GET else JSON.stringify(body))
	if error!=OK:request.queue_free();return {"_ok":false,"_status":0,"error":"Could not connect. Please try again."}
	var response:Array=await request.request_completed;request.queue_free()
	if authorized and (generation!=auth_generation or request_token!=token or request_base!=base_url):
		return {"_ok":false,"_status":0,"error":"Your account changed. Refresh and try again."}
	var parsed:Variant=null
	var payload:String=response[3].get_string_from_utf8()
	if payload!="":
		var decoder:=JSON.new()
		if decoder.parse(payload)==OK:parsed=decoder.data
	var result:Dictionary=parsed if typeof(parsed)==TYPE_DICTIONARY else {}
	result._status=int(response[1]);result._ok=response[0]==HTTPRequest.RESULT_SUCCESS and response[1]>=200 and response[1]<300 and (typeof(parsed)==TYPE_DICTIONARY or response[1]==204)
	if not result._ok and not result.has("error"):result.error="Can't connect right now. Check your connection and try again."
	return result

func _accept_identity(reply:Dictionary)->void:
	if reply.has("token"):token=str(reply.token)
	player=reply.get("player",{}).duplicate(true)
	my_id=str(player.get("id",""));friend_code=str(player.get("friend_code",""));display_name=str(player.get("display_name","Adventurer"))

func authenticate(url:String,email:String,password:String)->bool:
	# The address is configuration, never a player-facing sign-in field.
	var configured:String=url.trim_suffix("/")
	if not configured.begins_with("https://") and not configured.begins_with("http://127.0.0.1:"):return false
	base_url=configured
	auth_generation+=1;var generation:int=auth_generation
	var path:String="/v1/auth/login"
	var body:Dictionary={"email":email.strip_edges(),"password":password}
	if email.strip_edges()=="":
		path="/v1/auth/guest"
		var config:=ConfigFile.new();config.load("user://identity.cfg")
		var secret:String=config.get_value("identity","device_secret","")
		if secret=="":secret=Crypto.new().generate_random_bytes(32).hex_encode();config.set_value("identity","device_secret",secret);config.save("user://identity.cfg")
		body={"device_secret":secret}
	var result:Dictionary=await request_api(path,HTTPClient.METHOD_POST,body,false)
	if generation!=auth_generation:return false
	if not result._ok or not result.has("token"):notice.emit(str(result.get("error","Could not sign in.")));return false
	close();_accept_identity(result);notice.emit("Welcome, "+display_name+".");return true

func sign_in(email:String,password:String)->bool:
	return await authenticate(base_url,email,password)

func play_guest()->bool:
	return await authenticate(base_url,"","")

func register_account(name:String,email:String,password:String)->bool:
	auth_generation+=1;var generation:int=auth_generation
	var upgrading:bool=is_signed_in() and player.get("is_guest",false)
	var reply:Dictionary=await request_api("/v1/auth/upgrade" if upgrading else "/v1/auth/register",HTTPClient.METHOD_POST,{"display_name":name.strip_edges(),"email":email.strip_edges(),"password":password},upgrading)
	if generation!=auth_generation:return false
	if not reply._ok:notice.emit(str(reply.get("error","Could not create your account.")));return false
	if not upgrading:close()
	_accept_identity(reply);notice.emit("Account ready. Welcome, "+display_name+".");return true

func sign_out()->void:
	auth_generation+=1
	close()
	var old_token:String=token
	if old_token!="":await request_api("/v1/auth/logout",HTTPClient.METHOD_POST,{},true)
	if token==old_token:token="";my_id="";friend_code="";display_name="Adventurer";player.clear();adventure="";pending.clear()

func fetch_adventures()->Array:
	var response:Dictionary=await request_api("/v1/sealbound/adventures")
	if not response._ok:notice.emit(str(response.get("error","Could not load your expeditions.")));return []
	return response.get("adventures",[])

func social(action:String="",friend:String="",run:String="")->Dictionary:
	var response:Dictionary=await request_api("/v1/sealbound/friends",HTTPClient.METHOD_GET if action=="" else HTTPClient.METHOD_POST,{} if action=="" else {"action":action,"player":friend,"adventure":run})
	if not response._ok:notice.emit(str(response.get("error","Could not update friends.")));return {}
	return response

func search_players(query:String)->Array:
	var response:Dictionary=await request_api("/v1/players/search?q="+query.strip_edges().uri_encode())
	if not response._ok:notice.emit(str(response.get("error","Could not find players.")));return []
	return response.get("players",[])

func connect_online(job: String, adventure_id: String) -> Error:
	if token == "":
		return ERR_UNAUTHORIZED
	adventure = adventure_id.strip_edges()
	pending = {"type":"hello","protocol":2,"token":token,"job":job,"adventure":adventure}
	socket = WebSocketPeer.new()
	socket.inbound_buffer_size = 524288
	socket.outbound_buffer_size = 32768
	welcomed = false
	last_status = WebSocketPeer.STATE_CLOSED
	return socket.connect_to_url(base_url.replace("https://","wss://").replace("http://","ws://") + "/v1/sealbound/play")

func send(packet: Dictionary) -> void:
	if socket != null and socket.get_ready_state() == WebSocketPeer.STATE_OPEN:
		socket.send_text(JSON.stringify(packet))

func send_input(packet: Dictionary) -> void:
	var wire := packet.duplicate()
	wire.move = [packet.move.x,packet.move.y]
	wire.aim = [packet.aim.x,packet.aim.y]
	send({"type":"input","input":wire})

func build_request(skill: String, slot: int = -1) -> void:
	send({"type":"learn" if slot == -1 else "equip","skill":skill,"slot":slot})

func _process(_dt: float) -> void:
	if socket == null:
		return
	socket.poll()
	var status := socket.get_ready_state()
	if status == WebSocketPeer.STATE_OPEN:
		if last_status != status:
			send(pending)
		while socket.get_available_packet_count() > 0:
			var decoded = JSON.parse_string(socket.get_packet().get_string_from_utf8())
			if typeof(decoded) != TYPE_DICTIONARY:
				continue
			match decoded.get("type",""):
				"welcome":
					my_id = decoded.player_id
					adventure = decoded.adventure
					welcomed = true
					admitted.emit(my_id)
					notice.emit("Party ready. Invite a friend at the sanctuary.")
				"state": received.emit(decode_vectors(decoded.state))
				"inventory_result":
					if decoded.get("ok",false):received.emit(decode_vectors(decoded.state))
					else:notice.emit("Action unavailable. Check sanctuary, ownership, stock and gold.")
					inventory_done.emit(decoded.get("ok",false))
				"error": notice.emit(decoded.get("message","Request rejected."))
				"chat": chat_line.emit(decoded.text)
	elif status == WebSocketPeer.STATE_CLOSED and last_status != status:
		notice.emit("Connection lost. Open your party to reconnect. " + socket.get_close_reason())
	last_status = status

func decode_vectors(value: Variant) -> Variant:
	if typeof(value) == TYPE_DICTIONARY:
		for key in value:
			if key in ["room","floor","seals","level","xp","points","seq","phase","cycle","revision","schema"] and typeof(value[key])==TYPE_FLOAT:
				value[key]=int(value[key])
			elif key=="id" and typeof(value[key])==TYPE_FLOAT:
				value[key]=int(value[key])
			elif key in ["pos","aim","velocity","memory"] and typeof(value[key]) == TYPE_ARRAY and value[key].size() == 2:
				value[key] = Vector2(value[key][0],value[key][1])
			else:
				value[key] = decode_vectors(value[key])
	elif typeof(value) == TYPE_ARRAY:
		for i in value.size():
			value[i] = decode_vectors(value[i])
	return value

func close() -> void:
	if socket != null:
		socket.close()
	socket = null
	welcomed = false
