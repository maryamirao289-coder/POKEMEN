extends RefCounted
static func speed(db,u):
	return db.stat(u,5)*(0.6 if u.state in ["缓","麻"] else 1.5 if u.state=="速" else 1.0)
static func damage(db,a,b,m):
	if not m.power:return 0
	var i=1 if m.kind=="物" else 3
	var ratio=(db.stat(a,i)+20.0)/(db.stat(b,i+1)+20)
	var affinity=db.d.spirits[a.id]
	var same=db.rules.stab/100.0 if m.element in [affinity.primary,affinity.secondary] else 1.0
	var mod=1.25 if a.state=="强" else 0.75 if a.state=="弱" or (a.state=="灼" and i==1) else 1.0
	if b.state=="破":mod*=1.25
	if b.barrier:mod*=0.4
	return maxi(1,roundi((8.2+a.lv*0.77)*ratio*m.power/42.0*same*mod*db.factor(m.element,b)))
static func strike(db,a,b,m,safe=false):
	if a.state=="眠":return "熟睡中"
	if a.state=="麻" and randi()%5==0:return "麻痹"
	a.energy=clampi(a.energy-m.cost+int(m.cost==0),0,db.rules.energy_max)
	if randi()%100>=m.accuracy:return m.name+"未中"
	var n=damage(db,a,b,m)
	var crit=n>0 and randi()%100<db.rules.critical
	if crit:n=roundi(n*db.rules.crit_power/100.0)
	if n:b.barrier=false
	if safe and b.hp*2>db.stat(b,0):n=mini(n,b.hp-1)
	n=mini(n,b.hp)
	b.hp-=n
	var extra=""
	if randi()%100<m.chance:
		extra=m.effect
		match m.effect:
			"吸":a.hp=mini(db.stat(a,0),a.hp+ceili(n*0.45))
			"盾":a.barrier=true
			"愈":a.hp=mini(db.stat(a,0),a.hp+ceili(db.stat(a,0)*0.32))
			"净":
				a.state=""
				a.hp=mini(db.stat(a,0),a.hp+5)
			"强","速":
				a.state=m.effect
				a.left=4
			"眠","灼","毒","缓","麻","破","弱":
				if b.state=="" and not ((b.boss or b.awake>0) and m.effect=="眠"):
					b.state=m.effect
					b.left=1 if m.effect=="眠" else 3
				else:extra=""
	return m.name+(" 暴" if crit else "")+(" -"+str(n) if n else "")+extra
static func action(db,a,b,mid,safe=false):
	if a.state in ["毒","灼"]:a.hp=maxi(1,a.hp-ceili(db.stat(a,0)*(0.09 if a.state=="毒" else 0.05)))
	var before=a.state
	a.awake=maxi(0,a.awake-1)
	if before=="眠":a.awake=2
	var result=strike(db,a,b,db.d.skills[mid],safe) if mid>=0 else "待机"
	if a.left>0 and before==a.state:
		a.left-=1
		if a.left==0:a.state=""
	return result
static func ai(db,u,v):
	var top=-1
	var id=u.moves[0]
	for k in u.moves:
		var m=db.d.skills[k]
		if m.cost>u.energy:continue
		var score=damage(db,u,v,m)*m.accuracy/100.0+randf()*4
		if m.effect=="盾" and not u.barrier:score+=4
		if score>top:
			top=score
			id=k
	return id
static func duel(db,u,v,i,j,safe=false):
	var a=db.d.skills[i]
	var b=db.d.skills[j]
	var first=a.priority>b.priority if a.priority!=b.priority else speed(db,u)>speed(db,v) or (speed(db,u)==speed(db,v) and randi()%2==0)
	var logs=[]
	for player in [first,not first]:
		if u.hp<=0 or v.hp<=0:break
		logs.append(("我方 "+action(db,u,v,i,safe)) if player else ("敌方 "+action(db,v,u,j)))
	return "    /    ".join(logs)
static func begin(g,id,lv,boss=false):
	g.enemy=g.db.create(id,lv,0)
	g.enemy.boss=boss
	if boss and id==102:
		g.enemy.moves=[110,13,116,118]
		g.enemy.energy=2
	g.enemy.hp=g.db.stat(g.enemy,0)
	for u in g.party():
		if g.realm.trainer>=0 and g.realm.round_index>0:break
		g.db.reset(u)
		if g.zone in g.story.bells:u.energy=mini(g.db.rules.energy_max,u.energy+1)
	g.mode="battle"
	g.choice=0
	g.turn=1
	g.moving=false
	g.note=g.db.title(g.enemy)+"出现了！"
	g.beep(680)
static func act(g):
	var u=g.lead()
	var v=g.enemy
	var db=g.db
	var c=g.choice
	if c==7:
		g.leave("已离开战斗")
		return
	if c==6:
		if g.realm.trainer>=0:
			g.note="不能收服训练师的伙伴"
			return
		if v.boss:
			g.note="守护者不能被收服"
			return
		var item=2 if g.bag[2]>0 and v.hp*2<=db.stat(v,0) else 3
		if g.bag[item]<=0 or v.hp*100>db.stat(v,0)*db.d.items[item].value:
			g.note="星纹铃需体力 ≤50%，琥珀铃 ≤75%  ·  检查余量"
			return
		g.bag[item]-=1
		g.reward(true)
		return
	if c<4:
		var mid=u.moves[c]
		if db.d.skills[mid].cost>u.energy:
			g.note="能量不足，使用零消耗招式回能。"
			return
		g.note=duel(db,u,v,mid,ai(db,v,u),not v.boss)
	else:
		if c==4:
			if not g.cycle():
				g.note="暂无可替换伙伴"
				return
			u=g.lead()
			g.note=db.title(u)+"出战"
		if c==5:
			if not g.use_item(0):
				g.note="无回春果或体力已满"
				return
			g.note="使用回春果"
		g.note+="   /   敌方 "+action(db,v,u,ai(db,v,u))
	g.turn+=1
	g.delay=0.32
	g.beep(320)
	if v.hp<=0:g.reward(false)
	elif u.hp<=0:
		if g.cycle():g.note+="   "+db.title(g.lead())+"接替"
		else:
			g.zone=0
			g.realm.room=0
			g.steps=0
			g.pos=Vector2i(10,9)
			g.heal()
			g.guide.stop()
			g.leave("全队倒下，已由铃医师救回村庄。")
