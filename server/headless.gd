extends SceneTree
# Minimal Linux container entry. The desktop build starts the same service
# with --headless -- --arena-server, before loading a player profile.
var service

func _initialize():
	var db=preload("res://systems/catalog.gd").new()
	var args=OS.get_cmdline_user_args()
	if args.size()==1 and args[0]=="--season-file":
		print("CURRENT season-%d.jsonl"%db.d.ladder_rules[0].season)
		quit()
		return
	if args.size()==2 and args[0]=="--verify-ledger":
		var ledger=preload("res://systems/online/ladder.gd").new(db)
		if not FileAccess.file_exists(args[1]) or not ledger.start(args[1]):
			printerr("Invalid or incompatible season ledger")
			quit(1)
			return
		print("Verified season %d: %d matches, %d players"%[ledger.cfg.season,ledger.results.size(),ledger.players.size()])
		quit()
		return
	service=preload("res://systems/online/server.gd").new()
	if not service.launch(db):quit(1)

func _process(_dt):
	if service:service.poll()
	return false

func _finalize():
	if service:service.stop()
