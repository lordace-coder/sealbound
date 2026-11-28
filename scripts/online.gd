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
var adventure := ""
var pending: Dictionary = {}
var welcomed := false
var last_status := WebSocketPeer.STATE_CLOSED

func _ready() -> void:
	http = HTTPRequest.new()
	http.timeout = 12
	add_child(http)

func authenticate(url: String, email: String, password: String) -> bool:
	base_url = url.trim_suffix("/")
	if not base_url.begins_with("https://") and not base_url.begins_with("http://127.0.0.1:"):
		notice.emit("Use HTTPS for the hosted backend.")
		return false
	var config := ConfigFile.new()
	config.load("user://identity.cfg")
	var path := "/v1/auth/login"
	var body := {"email":email,"password":password}
	if email.strip_edges() == "":
		path = "/v1/auth/guest"
		var secret: String = config.get_value("identity","device_secret","")
		if secret == "":
			secret = Crypto.new().generate_random_bytes(32).hex_encode()
			config.set_value("identity","device_secret",secret)
			config.save("user://identity.cfg")
		body = {"device_secret":secret}
	notice.emit("Signing in with Zodiac authentication…")
	var error := http.request(base_url + path,["Content-Type: application/json"],HTTPClient.METHOD_POST,JSON.stringify(body))
	if error != OK:
		notice.emit("Could not start sign-in request: " + error_string(error))
		return false
	var response: Array = await http.request_completed
	var decoded = JSON.parse_string(response[3].get_string_from_utf8())
	if response[1] != 200 or typeof(decoded) != TYPE_DICTIONARY or not decoded.has("token"):
		notice.emit(decoded.get("error","Backend unreachable.") if typeof(decoded) == TYPE_DICTIONARY else "Backend unreachable. Check URL and connection.")
		return false
	token = decoded.token
	my_id = decoded.player.id
	friend_code=decoded.player.get("friend_code",my_id)
	notice.emit("Signed in · " + decoded.player.display_name)
	return true

func fetch_adventures() -> Array:
	if token == "" or http.request(base_url + "/v1/sealbound/adventures",["Authorization: Bearer " + token]) != OK:
		return []
	var response: Array = await http.request_completed
	var body = JSON.parse_string(response[3].get_string_from_utf8())
	if response[1] != 200 or typeof(body) != TYPE_DICTIONARY:
		notice.emit("Sealbound module unavailable on this deployment.")
		return []
	return body.get("adventures",[])

func social(action: String = "", player: String = "", run: String = "") -> Dictionary:
	if token=="":
		notice.emit("Sign in to use friends.")
		return {}
	var request:=HTTPRequest.new()
	request.timeout=10
	add_child(request)
	var headers:PackedStringArray=["Authorization: Bearer "+token,"Content-Type: application/json"]
	var error:=request.request(base_url+"/v1/sealbound/friends",headers,HTTPClient.METHOD_GET if action=="" else HTTPClient.METHOD_POST,"" if action=="" else JSON.stringify({"action":action,"player":player,"adventure":run}))
	if error!=OK:
		request.queue_free()
		return {}
	var response:Array=await request.request_completed
	request.queue_free()
	var body=JSON.parse_string(response[3].get_string_from_utf8())
	if typeof(body)!=TYPE_DICTIONARY:
		return {}
	if response[1]!=200:
		notice.emit(body.get("error","Friends unavailable."))
		return {}
	return body

func connect_online(job: String, adventure_id: String) -> Error:
	if token == "":
		return ERR_UNAUTHORIZED
	adventure = adventure_id.strip_edges()
	pending = {"type":"hello","protocol":1,"token":token,"job":job,"adventure":adventure}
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
					notice.emit("Connected · adventure " + adventure)
				"state": received.emit(decode_vectors(decoded.state))
				"inventory_result":
					if decoded.get("ok",false):received.emit(decode_vectors(decoded.state))
					else:notice.emit("Action unavailable. Check sanctuary, ownership, stock and gold.")
					inventory_done.emit(decoded.get("ok",false))
				"error": notice.emit(decoded.get("message","Request rejected."))
				"chat": chat_line.emit(decoded.text)
	elif status == WebSocketPeer.STATE_CLOSED and last_status != status:
		notice.emit("Disconnected. Sign in again to resume. " + socket.get_close_reason())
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
