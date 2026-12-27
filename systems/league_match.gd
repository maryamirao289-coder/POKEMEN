extends RefCounted
const Combat=preload("res://systems/combat.gd")
const WAIT=-1
const SWITCH=4
const TIE=2
var coach
var rules
var db
var teams=[]
var active=[]
var last_switch=[]
var frames=[]
var history=[]
var turn=0
var limit=0
var winner=-1
var reason=""
var rng=RandomNumberGenerator.new()

func _init(settings):
	rules=settings
	db=rules.db
	coach=preload("res://systems/league_coach.gd").new(rules)

func start(rosters,leads=[0,0]):
	if not leads is Array or leads.size()!=2 or not leads.all(func(i):return i is int and i>=0 and i<rules.size):return false
	if not rosters is Array or rosters.size()!=2 or not rosters.all(func(t):return rules.valid_team(t,true,true)):return false
	teams=[[],[]]
	for side in 2:
		for slot in rules.size:
			teams[side].append(rules.fighter(rosters[side][slot],1+side*rules.size+slot))
	active=leads.duplicate()
	last_switch=[-rules.cfg.shift_gap,-rules.cfg.shift_gap]
	winner=-1
	reason=""
	turn=0
	limit=rules.cfg.turn_base+rules.size*rules.cfg.turn_member
	frames=[]
	history=[]
	return true

func front(side):
	return teams[side][active[side]]

func living(side):
	return teams[side].filter(func(u):return u.hp>0).size()

func health(side):
	var count=0
	for u in teams[side]:count+=roundi(10000.0*u.hp/db.stat(u,0))
	return count

func replace():
	return front(0).hp==0 or front(1).hp==0

func required(side):
	return winner<0 and (not replace() or not front(side).hp)

func legal(side,order):
	if not order is int or side not in [0,1] or winner>=0:return false
	if not required(side):return order==WAIT
	if order>=SWITCH:
		var index=order-SWITCH
		return index<rules.size and active[side]!=index and teams[side][index].hp>0
	if order<0 or replace():return false
	var u=front(side)
	return db.d.skills[u.moves[order]].cost<=u.energy

func record(side,kind,line):
	Combat.record(frames,side==0,kind,front(1-side).hp,line,front(0),front(1))

func switch_in(side,slot):
	var last=front(side)
	var transfer=last.pass_guard and last.hp>0
	last.pass_guard=false
	active[side]=slot
	last_switch[side]=turn
	var next=front(side)
	next.fresh=true
	if transfer:next.barrier=true
	record(side,"换",db.title(next)+(" 接盾登场" if transfer else " 登场"))

func resolve(orders,roll_seed):
	if not orders is Array or orders.size()!=2 or not legal(0,orders[0]) or not legal(1,orders[1]):return false
	if not roll_seed is int or roll_seed<1 or roll_seed>rules.MAX_SEED:return false
	rng.seed=roll_seed
	frames=[]
	var filling=replace()
	if not filling:turn+=1
	for side in 2:
		if orders[side]>=SWITCH:switch_in(side,orders[side]-SWITCH)
	if not filling:
		if orders[0]<SWITCH and orders[1]<SWITCH:
			Combat.duel(db,front(0),front(1),front(0).moves[orders[0]],front(1).moves[orders[1]],false,frames,rng)
		else:
			for side in 2:
				if orders[side]>=SWITCH:continue
				var u=front(side)
				var v=front(1-side)
				var hp=v.hp
				var mid=u.moves[orders[side]]
				var line=Combat.action(db,u,v,mid,false,rng)
				Combat.record(frames,side==0,db.d.skills[mid].element,hp,line,front(0),front(1))
	for f in frames:
		history.append([turn,0 if f[0] else 1,f[3]])
		if history.size()>rules.cfg.log_limit:history.pop_front()
	var a=living(0)
	var b=living(1)
	if not a or not b:
		winner=0 if a>b else 1 if b>a else TIE
		reason="全队失去战斗能力"
	elif turn>=limit:
		reason="回合上限 · 比较存活人数"
		if a==b:
			a=health(0)
			b=health(1)
			reason="回合上限 · 比较全队剩余体力比例"
		winner=0 if a>b else 1 if b>a else TIE
	return true

# Standard practice chooses the most favorable matchup on a forced switch.
func pressure(attacker,defender):
	var best=0
	for mid in attacker.moves:
		var m=db.d.skills[mid]
		if m.cost<=attacker.energy:best=maxi(best,Combat.damage(db,attacker,defender,m)*m.accuracy/100)
	return float(best)/maxi(1,defender.hp)

func tactical_value(u,v):
	return (1.0+pressure(u,v))/(1.0+pressure(v,u))

func computer(side,level):
	if not required(side):return WAIT
	if level==2:return coach.choose(self,side)
	var u=front(side)
	var v=front(1-side)
	if replace():
		var threshold=0.0
		var pick=WAIT
		for i in rules.size:
			if not legal(side,SWITCH+i):continue
			if level==0:return SWITCH+i
			var reserve=teams[side][i]
			var value=tactical_value(reserve,v)
			if value>threshold:
				pick=SWITCH+i
				threshold=value
		if pick>=SWITCH:return pick
	if level==0:
		var valid=range(SWITCH).filter(func(i):return legal(side,i))
		return valid[rules.seed_rng.randi_range(0,valid.size()-1)]
	return u.moves.find(Combat.ai(db,u,v,rules.seed_rng))
