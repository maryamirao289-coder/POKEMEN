extends RefCounted
# Treat self-hosted servers as untrusted, too. Validate every reference before
# the pixel renderer indexes a table. Rebuild a round from public inputs
# instead of applying server-supplied HP, stat blocks or arbitrary dictionaries.
const Wire=preload("res://systems/online/wire.gd")
const Match=preload("res://systems/league_match.gd")
const Rules=preload("res://systems/league_rules.gd")
const Selection=preload("res://systems/league_selection.gd")
const PHASES=["invite","build","select","ban","turn","lead","end"]
var rules
var mine=[]
var others=[]
var duel
var teams=[]
var match_round=0
var events=0
var data={}
var side=0

static func flag_pair(value):
	return value is Array and value.size()==2 and value[0] is bool and value[1] is bool

func load_room(catalog,version,msg):
	if not Wire.hex(msg.get("id"),24) or msg.get("phase") not in PHASES:return false
	if not Wire.ints([msg.get("side")],1,0,1) or not Wire.ints([msg.get("kind")],1,Wire.FRIEND,Wire.RANKED):return false
	if not msg.get("profiles") is Array or msg.profiles.size() not in [1,2] or msg.side>=msg.profiles.size():return false
	if msg.profiles.size()==1 and msg.phase not in ["invite","end"]:return false
	if msg.phase in ["invite","build"] and msg.kind!=Wire.FRIEND:return false
	if msg.phase=="invite" and msg.profiles.size()!=1:return false
	for p in msg.profiles:
		if not Wire.valid_profile(catalog,p):return false
	if not flag_pair(msg.get("ready")) or not flag_pair(msg.get("away")) or not msg.get("veto") is bool:return false
	if not Wire.ints(msg.get("score"),2,0,3) or not Wire.ints(msg.get("credit"),2):return false
	if not Wire.ints(msg.get("blocked"),2,-1,catalog.rules.max_party-1):return false
	if not Wire.ints([msg.get("rounds"),msg.get("turns"),msg.get("left"),msg.get("rev")],4):return false
	side=msg.side
	rules=Rules.new(catalog,false)
	rules.config_id=version
	if not rules.configure(msg.get("cfg")) or msg.veto and not rules.preview:return false
	if msg.kind!=Wire.FRIEND and (msg.cfg!=Wire.standard(catalog,msg.kind) or msg.veto!=(msg.kind==Wire.RANKED)):return false
	if msg.rev==0 or msg.rounds>rules.series or msg.score[0]+msg.score[1]>msg.rounds:return false
	if msg.phase!="end" and (msg.rounds>=rules.series or msg.score.max()>rules.series/2):return false
	if msg.phase=="select" and msg.veto:
		if not Wire.ints(msg.blocked,2,0,rules.registered()-1):return false
	if msg.has("battle"):
		if msg.phase in ["invite","build"] or not read_battle(msg):return false
		if msg.rounds!=match_round-int(duel.winner<0):return false
		if msg.phase in ["lead","ban","select"] and duel.winner<0:return false
	elif msg.phase in ["lead","turn"] or msg.rounds or msg.turns:return false
	match msg.phase:
		"invite":
			if side or not Wire.valid_code(msg.get("code"),catalog.d.relay[0].code_length):return false
		"build":
			if msg.ready[side]:
				mine=rules.unpack_team(msg.get("mine"))
				if not mine:return false
		"ban","select","lead":
			if rules.preview==(msg.phase=="lead") or msg.phase=="ban" and not msg.veto:return false
			mine=rules.unpack_team(msg.get("mine"))
			if not mine or not Wire.ints(msg.get("forms"),rules.registered(),1,catalog.dex.size()):return false
			var families={}
			for f in msg.forms:
				var family=catalog.dex[f-1].family
				if not rules.allowed(f) or family in families:return false
				families[family]=true
				others.append({"form":f})
			if msg.ready[side]:
				if msg.phase=="select":
					if not Selection.new(rules,[]).valid(msg.get("choice")) or msg.blocked[side] in msg.choice:return false
				elif not Wire.ints([msg.get("choice")],1,0,rules.registered()-1):return false
		"turn":
			if not duel or duel.winner>=0:return false
		"end":
			if msg.get("winner") not in [0,1,2] or not Wire.ints([msg.get("reason")],1,0,Wire.REASONS.size()-1):return false
			if not msg.get("rated") is bool or not msg.get("rematch") is bool or not Wire.ints([msg.get("delta")],1,-9999,9999):return false
			if msg.rated and (msg.kind!=Wire.RANKED or msg.reason>3) or not msg.rated and msg.delta!=0:return false
			if msg.rematch and (msg.kind!=Wire.FRIEND or msg.reason!=0):return false
			if not msg.reason:
				if not duel or duel.winner<0 or not msg.get("tape") is Array:return false
				if msg.winner!=(0 if msg.score[0]>msg.score[1] else 1 if msg.score[1]>msg.score[0] else 2):return false
	data=msg
	return true

func read_battle(msg):
	if not Wire.ints([msg.get("game")],1,1,rules.series):return false
	var fields=msg.battle
	if not fields is Array or fields.size()!=4 or not fields[3] is Array:return false
	for i in 2:
		var team=rules.unpack_team(fields[i],false)
		if not team:return false
		teams.append(team)
	duel=Match.new(rules)
	if not duel.start(teams,fields[2]) or fields[3].size()>duel.limit+2*rules.size:return false
	for frame in fields[3]:
		if not Wire.ints(frame,3,-1) or not duel.resolve(frame.slice(0,2),frame[2]):return false
	match_round=msg.game
	events=fields[3].size()
	return true
