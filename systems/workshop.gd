extends RefCounted
# The three patches in each district recover independently, measured in
# walking steps (resting or changing maps does not replenish them).
const BEDS="abc"
var harvested=0
var ready=[]
var made=[]
var lure_until=0
var plan=-1
var batches=0

func setup(db):
	ready.resize(db.sources.size()*BEDS.length())
	ready.fill(0)
	made=[]
	harvested=0
	lure_until=0
	plan=-1
	batches=0

func open(g):
	g.menu("workshop")
	if plan<0:return
	g.panels.move_to(g,plan)
	g.panels.quantity=batches
	g.note=summary(g)

func toggle(g):
	if plan==g.choice and batches==g.panels.quantity:
		plan=-1
		batches=0
		g.note="已取消材料追踪"
	else:
		plan=g.choice
		batches=g.panels.quantity
		g.note=summary(g)
	g.save_game()

func summary(g):
	if plan<0:return ""
	var r=g.db.d.recipes[plan]
	var name=g.db.d.items[r.item].name.trim_prefix("卷·")
	var status=[]
	for a in [[r.first,r.cost_a],[r.second,r.cost_b]]:
		var left=a[1]*batches-g.bag[a[0]]
		if left>0:status.append("%s ×%d"%[g.db.d.items[a[0]].name,left])
	var detail=""
	if status:detail="缺 "+"、".join(status)
	elif r.stamps>g.post.stamps:detail="需点亮 %d 座信灯"%r.stamps
	elif r.fee*batches>g.coins:detail="还差 %d 金币"%(r.fee*batches-g.coins)
	elif g.bag[r.item]+r.amount*batches>g.db.economy.inventory_limit:detail="成品背包已满"
	else:detail="可制作"
	return "C  %s %d 份   ·   %s"%[name,batches,detail]

func lure(g):
	return maxi(0,lure_until-g.records.steps)

func remaining(g,index,code):
	var id=index*BEDS.length()+BEDS.find(code)
	return maxi(0,ready[id]-g.records.steps)

func harvest(g,index,code):
	var item=g.db.sources[index].material
	var name=g.db.d.items[item].name
	var left=remaining(g,index,code)
	if left:
		g.msg(name+"还在生长，再走 %d 步可以采集。"%left)
		return false
	var count=g.db.mail.harvest
	if g.bag[item]+count>g.db.economy.inventory_limit:
		g.msg("背包装不下这批"+name)
		return false
	ready[index*BEDS.length()+BEDS.find(code)]=g.records.steps+g.db.mail.renew_steps
	harvested+=1
	g.bag[item]+=count
	g.audio.cue(g,"harvest")
	g.leave("采得 %s ×%d    ·    C 工坊制作    %d 步后再生"%[name,count,g.db.mail.renew_steps])
	return true

func reason(g,recipe,qty=1):
	if not qty is int or qty<1 or qty>g.db.economy.purchase_limit:return "请选择有效份数"
	if recipe.stamps>g.post.stamps:return "点亮 %d 座信灯后可制作，目前 %d 座"%[recipe.stamps,g.post.stamps]
	for part in [[recipe.first,recipe.cost_a],[recipe.second,recipe.cost_b]]:
		var diff=part[1]*qty-g.bag[part[0]]
		if diff>0:
			var a=g.db.d.items[part[0]]
			var source=origin(g,a)
			return "还缺 "+a.name+" ×%d，"%diff+source
	if g.coins<recipe.fee*qty:return "还差 %d 金币"%(recipe.fee*qty-g.coins)
	if g.bag[recipe.item]+recipe.amount*qty>g.db.economy.inventory_limit:return "成品库存不足以容纳这批道具"
	return ""

func origin(g,a):
	if a.category=="素材":return g.db.d.zones[g.db.sources[a.value-1].zone].name+"采集"
	return "商店购买"

func make(g,id,qty=1):
	if not id is int or id<0 or id>=g.db.d.recipes.size():return "请选择配方"
	var recipe=g.db.d.recipes[id]
	var issue=reason(g,recipe,qty)
	if issue:return issue
	g.coins-=recipe.fee*qty
	g.Inventory.spend(g,recipe.first,recipe.cost_a*qty)
	g.Inventory.spend(g,recipe.second,recipe.cost_b*qty)
	g.bag[recipe.item]+=recipe.amount*qty
	if id not in made:made.append(id)
	if id==plan:
		batches=maxi(0,batches-qty)
		if not batches:plan=-1
	g.audio.cue(g,"craft")
	g.save_game()
	return "制成 %s ×%d   ·   工费 %d 金币"%[g.db.d.items[recipe.item].name,recipe.amount*qty,recipe.fee*qty]

func key_recipe(g,id):
	if id in g.db.by_product:return g.db.by_product[id].id
	for recipe in g.db.d.recipes:
		if recipe.first==id or recipe.second==id:return recipe.id
	return 0

func serialize():
	return {"plan":plan,"batches":batches,"ready":ready,"made":made,"lure":lure_until,"harvested":harvested}

func restore(data):
	plan=data.get("plan",-1)
	batches=data.get("batches",0)
	ready=data.ready.duplicate()
	made=data.made.duplicate()
	harvested=data.harvested
	lure_until=data.lure

# Prefer the first missing ingredient. A clicked ingredient always wins.
func seek(g,recipe,slot=-1):
	var ids=[recipe.first,recipe.second]
	if slot<0:
		slot=int(g.bag[recipe.first]>=recipe.cost_a*g.panels.quantity and g.bag[recipe.second]<recipe.cost_b*g.panels.quantity)
	var item=g.db.d.items[ids[slot]]
	seek_item(g,item)

func seek_item(g,item):
	if item.category!="素材":
		g.panels.subpage(g,"shop",item.id,g.member)
		return
	if g.tower.menu_return:g.note="请先离开钟塔再寻路";return
	var index=item.value-1
	var zone=g.db.sources[index].zone
	var why=g.post.gate(g,zone)
	if why and zone<g.db.river.origin:g.note=why+"  ·  V 追踪邮路";return
	var best=""
	var distance=INF
	var wait=999999
	for code in BEDS:
		var steps=remaining(g,index,code)
		wait=mini(wait,steps)
		if steps>0:continue
		var pos=g.guide.point(g,zone,code)
		var delta=pos.distance_squared_to(g.pos if g.guide.node(g)==zone else g.realm.SIZE/2)
		if delta<distance:
			best=code
			distance=delta
	if best and zone>=g.db.river.origin:g.guide.water_trip(g,[zone,best,item.name])
	elif best:g.guide.start(g,[zone,best,item.name])
	else:g.note="%s 最早再走 %d 步可采集"%[item.name,wait]
