extends SceneTree
var failures:=0
func _initialize()->void:run.call_deferred()
func check(value:bool,title:String)->void:
	if value:print("PASS ",title)
	else:failures+=1;push_error(title)
func run()->void:
	create_timer(18).timeout.connect(func():push_error("Auth transport test timeout");quit(1))
	var net:=OnlineSession.new();root.add_child(net);net.base_url="http://127.0.0.1:9993"
	var suffix:String=Crypto.new().generate_random_bytes(6).hex_encode()
	var email:String="sealbound-"+suffix+"@example.invalid"
	var password:String=Crypto.new().generate_random_bytes(16).hex_encode()
	check(await net.register_account("Test "+suffix.substr(0,8),email,password),"Create account accepts the existing API's HTTP 201 response")
	var account_id:String=net.my_id
	check(net.is_signed_in() and account_id!="" and not net.player.get("is_guest",true),"Registration captures shared account identity")
	await net.sign_out()
	check(not net.is_signed_in() and net.player.is_empty() and net.adventure=="","Sign out clears identity and adventure state")
	check(await net.sign_in(email,password) and net.my_id==account_id,"Normal email/password sign-in restores the same account")
	check(not await net.sign_in(email,password+"x"),"Incorrect password shows failure instead of entering the lobby")
	check(net.my_id==account_id,"Failed sign-in does not replace the current identity")
	await net.sign_out()
	check(await net.play_guest(),"Guest play signs in without asking for a domain")
	var guest_id:String=net.my_id
	var upgraded:bool=await net.register_account("Guest "+suffix.substr(0,8),"guest-"+suffix+"@example.invalid",password)
	check(upgraded and net.my_id==guest_id and not net.player.get("is_guest",true),"Guest upgrade preserves identity and captures the player-only response")
	await net.sign_out()
	print("AUTH_TRANSPORT_TEST_FAILURES=",failures)
	quit(1 if failures else 0)
