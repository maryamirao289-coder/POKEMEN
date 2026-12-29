extends "res://tests/harness.gd"
func go():
	boot()
	key(KEY_ENTER)
	clear_text()
	for id in [4,9,18,36,207]:
		var u=g.db.create(id,37,g.next_uid)
		u.moves=g.db.suggested(u)
		g.units.append(u)
		g.next_uid+=1
	var initial=g.units.duplicate(true)
	var panel=g.prep
	key(KEY_Y)
	var shots=0
	for o in g.db.d.omens:
		g.choice=o.id
		seed(841)
		var control=randi()
		seed(841)
		key(KEY_F)
		assert(randi()==control,"Preview advanced RNG")
		assert(panel.visible and panel.level==g.Progress.trial_level(g,o) and panel.target.id==o.species)
		assert(panel.lineup.size()==g.db.rules.max_party and panel.shown.size()==4)
		if g.db.legendary(o.species):
			assert(panel.target.moves==g.db.trials[o.species].roster and panel.challenge!=null)
		else:
			assert("收服球" in panel.key_item and panel.challenge==null)
		for i in panel.lineup.size():
			var row=panel.lineup[i]
			var u=g.units[i]
			assert(row.best.id in u.moves and row.incoming>0)
			assert(is_equal_approx(g.db.factor(row.best.element,panel.target),row.factor))
			var strategy=panel.refit.Matchup
			var plan=strategy.build(g,u,panel)
			var known=g.db.known(u)
			var skills=g.db.d.skills
			assert(plan.sky and plan.moves.size()==4 and plan.moves.all(func(mid):return known.has(mid)))
			if panel.challenge!=null:
				var rule=panel.challenge.answer
				if known.any(func(mid):return strategy.answers(skills[mid].effect,rule)):
					assert(plan.moves.any(func(mid):return strategy.answers(skills[mid].effect,rule)))
				assert(g.Combat.Trial.response(panel.challenge) in plan.goal)
			elif known.any(func(mid):return skills[mid].effect=="留"):
				assert(plan.moves.any(func(mid):return skills[mid].effect=="留"))
		if o.id in [0,8,12,15,16,31]:
			await shot("prep"+str(o.id))
			shots+=1
		key(KEY_ESCAPE)
		assert(not panel.visible and g.choice==o.id and g.mode=="omens")
	assert(g.units==initial)
	click(389,242)
	assert(panel.visible)
	click(283,119)
	assert(panel.selected==2 and g.active==0)
	click(393,240)
	assert(g.active==2)
	g.units[3].hp=0
	key(KEY_DOWN)
	key(KEY_ENTER)
	assert(g.active==2 and panel.note.contains("倒下"))
	click(430,15)
	assert(not panel.visible)
	key(KEY_ESCAPE)
	g.pos=g.realm.trainers[0]+Vector2i.UP
	key(KEY_E)
	assert(g.realm.pending==0 and g.mode=="dialog")
	var default_level=g.realm.match_level
	key(KEY_R)
	assert(not g.realm.can_scale(g) and g.realm.match_level==default_level)
	click(178,234)
	assert(panel.visible and panel.group==g.realm.TRAINERS[0].roster and panel.kind=="对决")
	key(KEY_RIGHT)
	assert(panel.target.id==panel.group[1])
	await shot("prep-trainer")
	click(276,20)
	assert(panel.opponent==0)
	key(KEY_ESCAPE)
	key(KEY_ESCAPE)
	assert(not panel.visible and g.mode=="map")
	var o=g.db.d.omens[0]
	g.story.finished=true
	g.story.bells=[2,7,11,13]
	key(KEY_E)
	assert(g.realm.pending==0 and g.realm.can_scale(g) and g.realm.match_level==35 and "进阶" in g.story.heading)
	var rect=g.Layout.DIALOG_SCALE.get_center()
	click(rect.x,rect.y)
	assert(g.realm.match_level==default_level and "进阶" not in g.story.heading)
	key(KEY_R)
	assert(g.realm.match_level==35 and "进阶" in g.story.heading)
	key(KEY_F)
	assert(panel.visible and panel.level==35 and panel.target.lv==35)
	key(KEY_ESCAPE)
	key(KEY_R)
	assert(g.realm.match_level==default_level and "进阶" not in g.story.heading)
	key(KEY_ESCAPE)
	assert(g.realm.pending==-1 and g.mode=="map")
	g.realm.minutes=1300
	g.myths.visit(g,o)
	assert(g.summon==o.id)
	key(KEY_F)
	assert(panel.visible and panel.kind=="试炼")
	key(KEY_ESCAPE)
	assert(g.summon==o.id)
	clear_text()
	assert(g.mode=="battle" and g.enemy.id==o.species and g.active==2)
	g.free()
	await create_timer(.28).timeout
	print("PASS PREP 32 previews, 192 affinity pairs and counterplans, RNG, exact trial moves, hand-picked lead, trainer switch and dialog resume")
	quit()
