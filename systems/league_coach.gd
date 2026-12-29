extends RefCounted
# Evaluate legal options from visible units. Never read a pending command.
const C=preload("res://systems/combat.gd")
var db
var cfg
var policy

func _init(rules):
	db=rules.db
	cfg=rules.cfg
	policy=db.tactics

# The top expected hit and fastest possible knockout need not be the same
# move. Priority is more important than nominal power on a lethal exchange.
func forecast(u,v):
	var peak=0.0
	var worst=-1
	var priority=-1
	var fast=0
	if u.state!="眠":
		for id in u.moves:
			var move=db.d.skills[id]
			if move.cost>u.energy:continue
			var hit=C.damage(db,u,v,move)
			var value=hit*move.accuracy/100.0
			if value>peak:
				peak=value
				worst=id
				fast=move.priority
			if hit>=v.hp:priority=maxi(priority,move.priority)
	return {"damage":peak,"move":worst,"lethal":priority,"priority":fast}

func beats(u,v,a,b):
	return a>b or a==b and C.speed(db,u)>C.speed(db,v)

func best_bench(game,side):
	var rival=game.front(1-side)
	var best=-1
	var high=-INF
	for i in game.rules.size:
		if not game.legal(side,game.SWITCH+i):continue
		var unit=game.teams[side][i].duplicate()
		unit.fresh=true
		var own=forecast(unit,rival)
		var other=forecast(rival,unit)
		var value=minf(own.damage,rival.hp)-minf(other.damage,unit.hp)
		if own.lethal>=0 and beats(unit,rival,own.lethal,other.lethal):
			value+=minf(unit.hp,other.damage)+policy.finish_value
		elif other.lethal>=0 and beats(rival,unit,other.lethal,own.lethal):
			value-=policy.finish_value
		if value>high:
			best=i
			high=value
	return game.SWITCH+best

# Compare current pressure with the cost of giving the opponent a free
# attack. A healthy neutral matchup is normally better left alone.
func pivot(game,side,threat,own):
	var u=game.front(side)
	var v=game.front(1-side)
	if own.lethal>=0 or game.turn-game.last_switch[side]<cfg.shift_gap:return -1
	if threat.move<0 or (threat.damage*100<own.damage*cfg.shift_gain and not u.pass_guard and u.state!="眠"):return -1
	var best=-1
	var high=maxf(own.damage,threat.damage)*cfg.shift_gain/100.0
	for i in game.rules.size:
		if not game.legal(side,game.SWITCH+i):continue
		var reserve=game.teams[side][i].duplicate()
		reserve.fresh=true
		if u.pass_guard:reserve.barrier=true
		var price=C.damage(db,v,reserve,db.d.skills[threat.move])
		if price>=reserve.hp or price>=threat.damage:continue
		reserve.hp-=price
		reserve.barrier=false
		var next=forecast(reserve,v)
		var risk=forecast(v,reserve)
		if risk.lethal>=0 and not (next.lethal>=0 and beats(reserve,v,next.lethal,risk.lethal)):continue
		var gained=threat.damage-price+minf(v.hp,next.damage)-risk.damage
		if gained>high:
			high=gained
			best=game.SWITCH+i
	return best

func bell_choice(game,side,best,high,threat):
	if not game.charges[side]:return best
	var u=game.front(side)
	var v=game.front(1-side)
	var clear=u.state in ["眠","麻","弱","灼","缓","破"] or u.state=="毒" and u.hp*100<db.stat(u,0)*db.tech.low_hp
	var lifted=u.duplicate()
	if clear:
		lifted.state=""
		high=-INF
	else:
		lifted.energy=mini(db.rules.energy_max,u.energy+db.d.cadence[0].energy)
		high+=db.d.cadence[0].cost_advantage
	for i in u.moves.size():
		var special=i+game.RING*(2 if clear else 1)
		if not game.legal(side,special):continue
		var value=move_value(lifted,v,db.d.skills[u.moves[i]],threat)
		if value>high:
			best=special
			high=value
	return best

func follow_up(u,v,m,hit):
	if hit>=v.hp:return 0.0
	var unit=u.duplicate()
	var target=v.duplicate()
	unit.energy=mini(db.rules.energy_max,u.energy-m.cost+(db.math.hit_energy if not m.cost else 0))
	unit.fresh=false
	target.fresh=false
	target.hp-=hit
	if hit:target.barrier=false
	if C.resonates(v,m):target.mark=""
	if m.effect=="印" or (m.effect=="织" and not C.resonates(v,m)):target.mark=m.element
	if m.effect=="织" and C.resonates(v,m):unit.energy+=db.threads.link_return
	if m.effect=="绊":target.buff=""
	if m.effect=="篷" and u.fresh:unit.barrier=true
	if unit.gear in db.bindings or target.gear in db.bindings:C.on_hit(db,unit,target,m,hit)
	if m.effect=="汲":unit.energy+=mini(db.d.campaign[0].drain,v.energy)
	if m.effect=="充":unit.energy+=db.d.campaign[0].drain
	unit.energy=mini(unit.energy,db.rules.energy_max)
	var next=forecast(unit,target)
	var value=minf(target.hp,next.damage)
	if next.lethal>=0:value+=policy.lethal_bonus
	return value*policy.planning/100.0

func move_value(u,v,m,threat):
	var hit=C.damage(db,u,v,m)
	var first=beats(u,v,m.priority,maxi(threat.lethal,threat.priority))
	var result=minf(hit,v.hp)
	if hit>=v.hp:
		result+=policy.finish_value
		if first:result+=minf(u.hp,threat.damage)
	else:
		result+=follow_up(u,v,m,hit)
		var missing=db.stat(u,0)-u.hp
		var effect=0.0
		match m.effect:
			"援":
				if not u.pass_guard:effect=policy.utility
			"盾":
				if not u.barrier:effect=threat.damage*(100-db.math.shield)/100.0
			"吸":effect=minf(missing+ (0.0 if first else threat.damage),hit*db.math.leech/100.0)
			"倾":effect=-hit*db.tech.recoil/100.0
			"汲":
				if v.energy and threat.move>=0 and db.d.skills[threat.move].cost==v.energy and first:effect=threat.damage
			"沐","净","涤":
				if u.state:effect=policy.recover
			"润":
				if db.climate_factor(u,m.element)>1.0:effect=minf(missing+(0.0 if first else threat.damage),db.stat(u,0)*db.threads.drizzle/100.0)
			"篷":
				if u.fresh and not u.barrier:effect=threat.damage*(100-db.math.shield)/100.0
			"合":
				if C.resonates(v,m) and not u.barrier:effect=threat.damage*(100-db.math.shield)/100.0
			"休":
				if C.speed(db,u)<C.speed(db,v):effect=minf(missing+(0.0 if first else threat.damage),db.stat(u,0)*db.tech.sustain_hp/100.0)
			"引":
				if C.resonates(v,m):effect=minf(missing,db.stat(u,0)*db.tech.link_heal/100.0)
			"离","映","绊":
				if v.buff:effect=policy.control
			"眠","灼","缓","麻","毒","破","弱":
				if C.can_inflict(v,m.effect) and not db.blocks_status(v):
					effect=threat.damage if m.effect=="眠" else policy.control
					if m.effect=="缓" and C.speed(db,u)>C.speed(db,v):effect=0.0
		result+=effect*m.chance/100.0
	if threat.lethal>=0 and beats(v,u,threat.lethal,m.priority):
		result*=policy.cover_rate/100.0
	return result*m.accuracy/100.0

func choose(game,side):
	if game.replace():return best_bench(game,side)
	var u=game.front(side)
	var v=game.front(1-side)
	var threat=forecast(v,u)
	var own=forecast(u,v)
	var switch_to=pivot(game,side,threat,own)
	if switch_to>=0:
		var ward=game.RING*3+switch_to
		if game.legal(side,ward) and threat.damage*100>=u.hp*db.d.cadence[0].guard_at:return ward
		return switch_to
	var best=-1
	var high=-INF
	for i in u.moves.size():
		if not game.legal(side,i):continue
		var value=move_value(u,v,db.d.skills[u.moves[i]],threat)
		if value>high:
			best=i
			high=value
	return bell_choice(game,side,best,high,threat)
