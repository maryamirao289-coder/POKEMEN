extends RefCounted
# Presets are references to particular partners. Loading one only permutes
# the roster, never reverting HP, items, training or learned moves.
static func valid(g,entries,owned):
	if not entries is Array or entries.size()>g.db.d.navigation[0].presets:return false
	for entry in entries:
		if not entry is Dictionary:return false
		if entry.is_empty():continue
		if not entry.get("lead") is int or not entry.get("team") is Array:return false
		if entry.team.size()>g.db.rules.max_party or entry.lead not in entry.team:return false
		for uid in entry.team:
			if not uid is int or uid not in owned or entry.team.count(uid)>1:return false
	return true

static func preset(g,index):
	if index<0 or index>=g.records.formations.size():return {}
	return g.records.formations[index]

static func capture(g):
	return {"lead":g.lead().uid,"team":g.party().map(func(u):return u.uid)}

static func store(g,index,erase=false):
	if index<0 or index>=g.db.d.navigation[0].presets or not g.units:return false
	var entries=g.records.formations
	var before=entries.duplicate(true)
	while entries.size()<=index:entries.append({})
	entries[index]={} if erase else capture(g)
	if g.save_game():return true
	g.records.formations=before
	return false

static func arrange(g,index):
	var preset_data=preset(g,index)
	if not preset_data:return []
	var by_id={}
	for u in g.units:by_id[u.uid]=u
	var out=[]
	for uid in preset_data.team:
		if uid not in by_id:return []
		out.append(by_id[uid])
	for u in g.units:
		if u.uid not in preset_data.team:out.append(u)
	return out

static func commit(g,next,lead):
	if lead<0 or lead>=mini(g.db.rules.max_party,next.size()):return false
	if not next[lead].hp or next.size()!=g.units.size():return false
	var before=g.units
	var active=g.active
	g.units=next
	g.active=lead
	if g.save_game():return true
	g.units=before
	g.active=active
	return false

static func recall(g,index):
	var lineup=arrange(g,index)
	if lineup.is_empty():return false
	return commit(g,lineup,preset(g,index).team.find(preset(g,index).lead))

static func exchanged(g,i,j):
	if i==j or i<0 or j<0 or i>=g.units.size() or j>=g.party().size():return []
	var order=g.units.duplicate()
	order[i]=g.units[j]
	order[j]=g.units[i]
	return order

static func swap_lead(g,i,j):
	# When both partners are travelling, keep the chosen individual in
	# front. When exchanging the leader for a stored partner, promote the
	# incoming one, as previewed in the confirmation panel.
	if i==g.active:return j
	if j==g.active and i<g.db.rules.max_party:return i
	return g.active

static func exchange(g,i,j):
	var order=exchanged(g,i,j)
	if not order:return false
	return commit(g,order,swap_lead(g,i,j))
