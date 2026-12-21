extends RefCounted
static func reward(g,caught):
	var rounds=1
	if g.realm.trainer>=0:
		if g.realm.win(g):return
		rounds=g.realm.round_index
	var v=g.enemy
	var gain=((55 if v.boss else 18)+v.lv*4)*rounds
	var money=g.db.rules.boss_coins if v.boss else g.db.rules.wild_coins+v.lv*2
	g.coins+=money
	var events=[]
	for u in g.party():
		if u.lv==15:continue
		u.xp+=gain
		while u.lv<15 and u.xp>=g.db.needed(u):
			u.xp-=g.db.needed(u)
			u.lv+=1
			if u.lv==15:u.xp=0
			u.hp=g.db.stat(u,0)
			var evo=g.db.d.spirits[u.id].evolve==u.lv
			var learned=[]
			for link in g.db.pools[u.id]:
				if link.level==u.lv:learned.append(g.db.d.skills[link.move].name)
			events.append([u,("进化为 " if evo else "")+g.db.title(u)+" Lv."+str(u.lv)+("  学会 "+"、".join(learned) if learned else "")])
	if caught:
		v.uid=g.next_uid
		g.next_uid+=1
		v.hp=g.db.stat(v,0)
		g.db.reset(v)
		g.units.append(v)
	elif v.boss:g.story.victory(g)
	for u in g.party():g.db.reset(u)
	var result=("收服 "+g.db.title(v) if caught else "守护者挑战成功" if v.boss else "战斗胜利")+"    全队经验 +"+str(gain)+"    金币 +"+str(money)
	g.leave(result)
	g.events=events
	if events.size():
		g.mode="result"
		g.delay=0.2
	else:g.story.follow(g)
static func trade(g,sell):
	var a=g.db.d.items[g.choice]
	if sell:
		if not g.bag[a.id]:return "没有库存"
		g.coins+=a.sell
		g.bag[a.id]-=1
	else:
		if g.coins<a.price:return "余额不足"
		g.coins-=a.price
		g.bag[a.id]+=1
	g.save_game()
	return ("已出售 " if sell else "已购买 ")+a.name
static func goal(g,q):
	if q.condition=="徽章":return g.badges
	var unique={}
	for u in g.units:
		if q.condition=="物种" or g.db.evolved(u):unique[u.id]=1
	return unique.size()
static func claim(g):
	var q=g.db.d.quests[g.choice]
	if q.id in g.claimed:return "已领取奖励"
	if goal(g,q)<q.goal:return q.text
	g.coins+=q.coins
	g.bag[q.item]+=q.amount
	g.claimed.append(q.id)
	g.save_game()
	return "已获得 %d 金币和 %s ×%d"%[q.coins,g.db.d.items[q.item].name,q.amount]
