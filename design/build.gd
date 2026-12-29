extends SceneTree
const SCHEMA={
  "monsoon":"id,origin,entry,entry_x,entry_y,task,coins,item,amount,xp",
  "migration":"id,zone,species,condition,x,y,route,step_ms,motion,text",
  "slopes":"id,zone,name,needs,duel,material,family,landmark,intro,ending,after,day_letter,night_letter,condition,level,backdrop",
  "rain_crew":"id,zone,role,npc,look,hair,shirt",
  "rain_jobs":"id,zone,npc,landmark,condition,goal,product,text,hint,coins,item,amount,xp",
  "weaves":"id,zone,width,pattern,lengths,solution,name,text,samples,xp",
  "bindings":"id,item,trigger,threshold,power,text",
  "threads":"id,link_return,unravel,drizzle",
  "clockchapters":"id,name,badges,star,limit_lv,track,scene,intro,ending",
  "clockmaps":"id,grid",
  "clockrules":"id,hard_bonus,supplies,elite_supplies,charges,low_note,mid_note,high_note,restore,side_coins,side_item,side_amount,notes",
  "clockwild":"id,floor_id,species,low,high,weight,lore",
  "clockfloors":"id,chapter,name,npc,level,roster,weather,wild,wild_lv,coins,item,amount,script,clue,reply,xp,pattern",
  "tour":"id,origin,entry,entry_x,entry_y,task,bars,undo_limit,beat_ms,octave,coins,item,amount,xp,home_track,rank_track,fast_track",
  "venues":"id,zone,name,needs,duel,material,family,landmark,intro,ending,backdrop,letter,reunion",
  "credits":"id,zone,npc,landmark,condition,goal,subject,text,coins,item,amount,xp",
  "tour_crew":"id,zone,role,npc,look,hair,shirt",
  "notes":"id,name,pitch,shade",
  "charts":"id,zone,name,lead_line,middle_line,low_line,initial,text,samples,xp",
  "cadence":"id,uses,energy,cost_advantage,guard_at",
  "relay":"id,port,hello,ping,lost,retry,grace,room_life,build_time,select_time,turn_time,final_time,max_clients,rate,burst,code_length,public_stage,quick_stage,protocol",
  "ladder_rules":"id,season,rating,floor_rating,k,scale,placements,band,expand,expand_every,open_after,rematch_wait,board,queue_limit,fast_limit",
  "divisions":"id,name,threshold,icon",
  "styles":"id,name,plus,minus,points,text",
  "caravan":"id,origin,entry,entry_x,entry_y,task,undo_limit,coins,item,amount,xp",
  "ruins":"id,zone,name,needs,duel,material,family,landmark,intro,ending,backdrop",
  "echoes":"id,zone,name,sheet,icon,intro,reunion,bell,letter",
  "sand_crew":"id,zone,role,npc,look,hair,shirt",
  "relics":"id,npc,species,level,condition,subject,landmark,text,coins,item,amount,xp",
  "strata":"id,zone,name,width,pattern,text,xp,samples",
  "league":"id,level,iv,budget,slots,port,timeout,turn_base,turn_member,energy,menu_track,duel_track,final_track,protocol,log_limit,shift_gain,shift_gap,stages,frame_ms,draft_size,history,pick_size,best_of",
  "lineups":"id,name,npc,roster,landmark,element,text",
  "cups":"id,name,first,second,third,final,text,venues,sheet,icon",
  "grounds":"id,name,backdrop,element,text",
  "waterway":"id,origin,entry,entry_x,entry_y,task,height,flow_ms,undo_limit,coins,item,amount,xp,tune",
  "fishways":"id,zone,name,needs,duel,material,family,initial,ladder,intro,ending,backdrop",
  "fisheries":"id,zone,sun,moon,low,high,wait_ms,bite_ms",
  "river_jobs":"id,npc,condition,ref,goal,coins,item,amount,xp,landmark,text",
  "exhibits":"id,zone,name,npc,look,hair,shirt,landmark,species,roster,text,hint,ending,item,amount,coins,xp,west,east,left_vase,right_vase,pattern",
  "river_crew":"id,zone,role,npc,look,hair,shirt",
  "railstops":"id,zone,name,npc,landmark,art,duel,subject,coins,item,amount,xp,text,report,flavor,backdrop",
  "railway":"id,origin,entry,task,coins,item,amount,xp",
  "mixer":"id,theme,wild,trainer,guardian,trial,fade_ms,weather_ms,fade_to_menu,default_music,default_fx,default_air,levels,voices,action_ms,pitch_rate,tone_ms,tone_peak,attack_cue,preview_ms,probe_ms,cache_size",
  "soundscape":"id,land_day,land_night,land_air,room_day,room_night,room_air",
  "sounds":"id,source,name,kind,duration_ms,trim",
  "scores":"id,source,name,bpm,root,scale,voice,meter,pattern,trim,text,cover",
  "signals":"id,tune,history,pulse_ms,bead_ms",
  "crew":"id,zone,role,npc,look,hair,shirt",
  "stations":"id,name,npc,look,hair,shirt,first,second,coins,item,amount,intro,source,text",
  "salvage":"id,period_ms,band,center,hits,delay_ms",
  "lenses":"id,width,height,entry,route,roster",
  "isles":"id,zone,material,name,npc,condition,goal,ref,duel,home,coins,item,amount,xp,intro,text,ending",
  "mailrun":"id,origin,task,renew_steps,harvest,lure_bonus,grass_cap,coins,item,amount,xp",
  "recipes":"id,item,amount,first,cost_a,second,cost_b,fee,stamps,exclusive",
  "technique":"id,brave_hp,brave_power,clear_power,mark_power,empty_energy,empty_power,opening_power,recoil,late_round,low_hp,work_level,master_level,upstream_power,cut_power,clean_hp,echo_energy,intercept,tempered,link_heal,exact_power,boosted_power,sustain_hp",
  "naturalist":"id,species,text",
  "survey":"id,flag,share",
  "harbor":"id,name,climate,ground,trail,water,grass,shade,tip,bark,leaf,bloom,stone,cliff",
  "remedies":"id,item,per_battle,per_effect,bonus_energy",
  "trials":"id,species,name,effect,period,value,hp,percent,energy,text,element,roster,hint,charge_hp,answer,final_period,supplies,dot_scale",
  "witnesses":"id,condition,npc,look,hair,shirt",
  "discoveries":"id,name,coins,item,amount,xp",
  "itinerary":"id,kind,name,ref,intro,text,ending",
  "nursery":"id,coins,steps,level,badges",
  "economy":"id,purchase_limit,bulk_step,inventory_limit",
  "residents":"id,npc,shirt,hair,look,offset_ms,period_ms,move_ms,route",
  "biomes":"id,ground,trail,water,grass,shade,tip,bark,leaf,bloom,stone,cliff",
  "starters":"id,species,role,intro,text",
  "potential":"id,role,name,level,hp,atk,defense,magic,resist,speed,phys_gear,magic_gear,equal_gear",
  "guardians":"id,species,name,roster,energy",
  "climates":"id,condition,element,percent",
  "tactics":"id,jitter,charge,shield_value,control,finish_value,recover,combo,faster,slower,full_power,condition_bonus,late_level,late_alt,sleep_turns,affordable,style_floor,speed_mark,conditional,diversity,priority_bonus,utility,extra_cost,first_bonus,initiative,planning,lethal_bonus,cover_rate,coverage_floor",
  "errands":"id,name,coins,item,amount,xp",
  "balls":"id,item,condition,text,shade",
  "starting":"id,item,amount",
  "combat":"id,attack_flat,attack_growth,ratio_offset,power_basis,boost,penalty,shield,slow,haste,paralysis,poison,burn,leech,restore,cleanse,buff_turns,ailment_turns,sleep_guard,safe_hp,execute_hp,hit_energy,min_catch",
  "stats":"id,hp_base,hp_pct,stat_base,stat_pct,iv_cap,evo_hp,evo_stat,boss_hp,affinity_min,affinity_max",
  "field":"id,minutes_per_second,dawn,dusk,rest_am,rest_pm,forecast_minutes,weather_shift,cave_grace,cave_limit,upper_rate,lower_rate,chest_coins,chest_item,chest_count,tone_low,tone_mid,tone_high,resonance,start_time,day_shift",
  "regions":"id,rank,climate,npc,tune,xp,coins,item,amount",
  "trainers":"id,zone,npc,level,roster,coins,item,amount,intro",
  "command":"id,badges,star,bells,marks,reach,limit_lv,duels",
  "discipline":"id,capture_rate,reserve_rate,catch_up,bonus_cap,boss_rate,legend_rate,above,first_rate,repeat_rate,rank_gap,rank_offset,sync_slot,regional_gap",
  "mentorship":"id,species,move,level,basic",
  "outfit":"id,item,percent,cap",
  "training":"id,wild_base,per_level,curve,grace,field_heal,coin_scale,repeat_coin,rematch_min,rematch_max,rematch_step,starter",
  "presentation":"id,attack_ms,capture_ms,sparks,normal_speed,brisk_speed,fast_speed",
  "atlas":"id,zoom_step,zoom_max,pan_step,receipt_ms,coins,item,amount,xp",
  "trails":"id,name,first,second,third,coins,item,amount,intro,text,ending,xp",
  "guidance":"id,grass_cost,road_cost,party,hub_x,hub_y,field_x,field_y",
  "exploration":"id,rain,fog,step_ms,coins,fade_ms",
  "rarity":"id,name,weight",
  "spirits": "id,name,evolved,primary,secondary,shape,role,hp,atk,defense,magic,resist,speed,growth,evolve,faces_right",
  "omens":"id,species,zone,level,condition,intro,goal,x,y,name,ending",
  "campaign":"id,base,weak,status,rare,ceiling,first,second,final,guard,drain,breakpower,finish,rage,bonus",
  "skills": "id,name,element,kind,power,accuracy,priority,cost,effect,chance",
  "learn": "id,species,move,level",
  "matrix": "id,source,target,percent",
  "zones": "id,name,element,rate,badges",
  "encounters": "id,zone,species,weight,low,high",
  "ocean":"id,room,species,low,high,wait_ms,bite_ms",
  "navigation":"id,slots,bait,stew,presets",
  "voyage":"id,coin,item,amount,goal,xp",
  "caves": "id,room,species,weight,low,high",
  "growth": "id,xp,hp,stat",
  "items": "id,name,price,sell,effect,value,category,badges,attributes,sheet,icon",
  "quests": "id,npc,condition,goal,coins,item,amount,text,intro,ending,xp",
  "rules": "id,energy_max,start,critical,crit_power,stab,max_party,wild_coins,boss_coins"
}
const TEXT=["motion","after","day_letter","night_letter","lengths","solution","trigger","lore","grid","weather","script","clue","reply","answer","lead_line","middle_line","low_line","venues","reunion","bell","letter","initial","ladder","landmark","subject","report","flavor","hint","land_air","room_air","scale","voice","pattern","category","attributes","shirt","hair","look","route","ground","trail","water","grass","shade","tip","bark","leaf","bloom","stone","cliff","climate","tune","roster","name","evolved","primary","secondary","shape","role","element","kind","effect","source","target","npc","condition","text","intro","ending"]
var db={}
func build():
	for key in SCHEMA:
		var f=FileAccess.open("res://design/"+key+".csv",FileAccess.READ)
		if not f:return key+" missing"
		var head=f.get_csv_line()
		head[0]=head[0].trim_prefix("\ufeff")
		if ",".join(head)!=SCHEMA[key]:return key+" 表头错误"
		var rows=[]
		var names=[]
		while not f.eof_reached():
			var line=f.get_csv_line()
			if line.size()==1 and line[0]=="":continue
			var loc=key+" line "+str(rows.size()+2)
			if line.size()!=head.size():return loc+" 列数不符"
			var row={}
			for i in head.size():
				var v=line[i].strip_edges()
				if v.is_empty():return loc+" 空字段"
				if head[i] in TEXT:row[head[i]]=v
				elif v.is_valid_int() and int(v)>=0 and int(v)<=(999999 if head[i]=="id" else 96000 if head[i] in ["pitch_rate","duration_ms"] else 9999):row[head[i]]=int(v)
				else:return loc+" "+head[i]+" 数值不合法"
			if row.has("name"):
				if row.name in names:return loc+" 重名"
				names.append(row.name)
			rows.append(row)
		rows.sort_custom(func(a,b):return a.id<b.id)
		for i in rows.size():
			if rows[i].id!=i+int(key=="growth"):return key+" ID 不连续或重复"
		db[key]=rows
	# Fixed dimensions of the original format. Expansion counts follow their links.
	for k in {"growth":50,"rules":1,"matrix":144}:
		if db[k].size()!={"growth":50,"rules":1,"matrix":144}[k]:return k+" 记录数不符"
	var legacy={"spirits":145,"skills":168,"zones":14,"items":34,"quests":20}
	for k in legacy:
		if db[k].size()<legacy[k]:return k+" 旧版记录缺失"
	for table in ["monsoon","threads","tour","cadence","relay","ladder_rules","caravan","league","waterway","mixer","signals","mailrun","salvage","technique","survey","nursery","economy","tactics","stats","training","field","combat","presentation","campaign","atlas","guidance","navigation","exploration"]:
		if db[table].size()!=1:return "应有一条参数记录 "+table
	var extension=validate_isles()
	if extension==null:return "无法校验邮路"
	if extension!="":return extension
	var river_error=validate_waterway()
	if river_error==null or river_error!="":return "洄声水道 "+str(river_error)
	var addition=validate_sand()
	if addition==null or addition!="":return "逐星沙海 "+str(addition)
	var tour_error=validate_tour()
	if tour_error==null or tour_error!="":return "极光巡演 "+str(tour_error)
	var south=validate_monsoon()
	if south==null or south!="":return "南麓 "+str(south)
	var arena=validate_league()
	if arena==null or arena!="":return "竞技场 "+str(arena)
	var check=validate_campaign()
	if check==null:return "无法校验战役配置"
	if check!="":return check
	var audio_error=audio_tables()
	if audio_error!="":return audio_error
	var types="草火水雷岩风冰毒钢光影星"
	var r=db.rules[0]
	if r.energy_max<1 or r.start>r.energy_max or r.max_party<1 or r.max_party>6 or r.critical>100:return "rules"
	var pairs={}
	for a in db.matrix:
		if a.source not in types or a.target not in types or pairs.has(a.source+a.target) or a.percent<40 or a.percent>200:return "matrix "+str(a.id)
		pairs[a.source+a.target]=1
	for m in db.skills:
		if (m.element not in types and m.element!="无") or m.kind not in ["物","特"] or m.accuracy not in range(1,101) or m.cost>r.energy_max or m.chance>100 or m.effect.length()!=1 or m.effect not in "无眠灼缓麻毒吸盾破弱强速愈净充裂汲追涤乘逆离借奏留垒昂顺援印隙迎倾溯截沐洄拦砺映引拍振合休织绊润篷":return "skills "+str(m.id)
	var pools={}
	var count={}
	for a in db.learn:
		if a.species>=db.spirits.size() or a.move>=db.skills.size() or a.level<1 or a.level>50:return "learn "+str(a.id)
		if not pools.has(a.species):pools[a.species]={}
		var s=db.spirits[a.species]
		if pools[a.species].has(a.move) or db.skills[a.move].element not in ["无",s.primary,s.secondary]:return "重复或不匹配 "+str(a.id)
		pools[a.species][a.move]=a.level
		count[a.move]=count.get(a.move,0)+1
	for m in db.skills:
		if count.get(m.id,0)<2 or count[m.id]>=db.spirits.size():return "技能分配 "+m.name
	for s in db.spirits:
		if s.primary not in types or (s.secondary!="-" and s.secondary not in types) or (s.evolve<2 and s.id not in range(113,145)) or (s.evolve and s.id in range(113,145)) or s.secondary==s.primary or s.evolve>50 or s.growth<1 or not pools.has(s.id):return s.name
		var free=false
		var initial=0
		for id in pools[s.id]:
			if pools[s.id][id]==1:
				initial+=1
				if not db.skills[id].cost and db.skills[id].power:free=true
		if not free or initial!=4 or pools[s.id].size()<5:return "初始技能 "+s.name
		for level in [db.technique[0].work_level,db.tactics[0].late_level,db.technique[0].master_level,db.tactics[0].late_alt]:
			if level not in pools[s.id].values():return "高阶招式 "+s.name
	var seen={}
	var zones={}
	for a in db.encounters:
		if a.species>=db.spirits.size() or a.zone>=db.zones.size() or not a.weight or a.low<1 or a.high>50 or a.low>a.high:return "encounters "+str(a.id)
		seen[a.species]=1
		zones[a.zone]=1
	var totals={4:0,5:0}
	for a in db.caves:
		if a.room not in totals or a.species>=db.spirits.size() or a.species not in [108,109,110] or not a.weight or a.low<1 or a.high>50 or a.low>a.high:return "caves "+str(a.id)
		totals[a.room]+=a.weight
		seen[a.species]=1
	for a in db.encounters:
		if a.species in range(108,145):return "专属精灵不能出现在地表"
	if totals[4]!=100 or totals[5]!=100:return "洞穴权重"
	if db.ocean.size()!=3 or db.voyage.size()!=3:return "航海表缺失"
	for a in db.ocean:
		if a.room!=11+a.id or a.species not in [111,112] or a.low<1 or a.high>50 or a.low>a.high or not a.wait_ms or not a.bite_ms:return "钓点"
		seen[a.species]=1
	if db.navigation.size()!=1:return "导航表"
	var nav=db.navigation[0]
	if nav.presets not in range(1,7) or nav.slots not in range(1,4) or nav.bait>=db.items.size() or nav.stew>=db.items.size():return "存档或道具配置"
	for a in db.voyage:
		if a.item>=db.items.size() or not a.amount or a.goal not in [1,2]:return "航海参数"
	if db.omens.size()!=32 or db.campaign.size()!=1:return "异闻表"
	var cfg=db.campaign[0]
	if cfg.ceiling not in range(2,101) or cfg.rage not in range(1,100) or cfg.final>db.growth.size():return "挑战参数"
	for o in db.omens:
		if o.species!=113+o.id or o.zone<2 or o.zone>13 or o.level>50:return "异闻"
		seen[o.species]=1
	for relic in db.relics:seen[relic.species]=1
	var tower_error=validate_clock(seen)
	if tower_error==null or tower_error!="":return "回声钟塔 "+str(tower_error)
	for v in db.slopes:
		if seen.has(v.family+7):return v.name+" 望镜家族与其他来源重复"
		seen[v.family+7]=1
	if seen.size()!=db.spirits.size() or zones.size()!=db.zones.size():return "分布缺失"
	if db.exploration.size()!=1 or not db.exploration[0].fade_ms or not db.exploration[0].step_ms or db.rarity.size()!=4:return "探索配置"
	var last=0
	for tier in db.rarity:
		if tier.weight<=last:return "稀有度必须递增"
		last=tier.weight
	if last!=100:return "稀有度上限"
	for z in db.zones:
		var total=0
		for row in db.encounters:
			if row.zone==z.id:total+=row.weight
		if total!=100:return z.name+"权重和必须为100"
		if not z.rate or z.rate>100 or z.badges>2:return z.name
	var survey=db.survey[0]
	if survey.flag!=16 or survey.share<1 or survey.share>80:return "寻踪笛配置"
	var economy=db.economy[0]
	if not economy.bulk_step or not economy.purchase_limit or economy.purchase_limit>economy.inventory_limit:return "批量交易限制"
	var manuals=[]
	var icons={}
	for a in db.items:
		if a.sheet not in [11,13,14,15,16,49,70,88,129] or a.icon>=16:return a.name+" 图标位置无效"
		var address=Vector2i(a.sheet,a.icon)
		if a.category!="技能书" and address in icons:return a.name+" 与 "+icons[address]+" 图标重复"
		icons[address]=a.name
		if not FileAccess.file_exists("res://assets/scenery/tile-%02d-%02d.png"%[a.sheet,a.icon]):return a.name+" 图标不存在"
		if a.sell>=a.price or a.value<=0 or a.badges>2:return a.name
		if a.category not in ["技能书","收服","补给","装备","素材"]:return a.name+" 类别错误"
		if a.category=="装备":
			for name in a.attributes.split("|"):
				if name not in ["atk","defense","magic","resist","speed"]:return a.name+" 装备属性"
		elif a.attributes!="-":return a.name+" 装备栏配置"
		if a.category=="技能书":
			if a.effect!="技能书" or a.value in manuals:return a.name+" 技能书引用"
			manuals.append(a.value)
		if a.category=="收服" and not db.balls.any(func(b):return b.item==a.id):return a.name+" 缺少收服条件"
		if a.effect=="复苏" and a.value>100:return a.name+" 复苏比例"
	if db.guidance.size()!=1 or db.trails.is_empty() or db.atlas.size()!=1:return "导航表"
	if db.presentation.size()!=1:return "演出参数"
	var timing=db.presentation[0]
	if not timing.attack_ms or not timing.capture_ms or timing.sparks not in range(1,65):return "战斗演出"
	var chart=db.atlas[0]
	if not chart.zoom_step or chart.zoom_max<=100 or not chart.pan_step or not chart.receipt_ms or chart.item>=db.items.size() or not chart.amount:return "世界地图"
	var guide=db.guidance[0]
	if guide.road_cost<1 or guide.grass_cost<guide.road_cost or guide.party<1 or guide.party>r.max_party or maxi(guide.hub_x,guide.field_x)>=30 or maxi(guide.hub_y,guide.field_y)>=17:return "导航参数"
	for job in db.trails:
		if job.item>=db.items.size() or not job.amount:return job.name
		for z in [job.first,job.second,job.third]:
			if z<2 or z>=db.zones.size():return job.name+" 地区"
	var total_forms=db.spirits.size()+db.spirits.filter(func(s):return s.evolve>0).size()
	var limits={"徽章":2,"进化":db.spirits.filter(func(s):return s.evolve>0).size(),"物种":db.spirits.size(),"胜印":db.trainers.filter(func(t):return t.zone<db.mailrun[0].origin).size(),"查线":db.railstops.size(),"岭印":db.railstops.size(),"山居":db.encounters.filter(func(e):return e.zone>=db.railway[0].origin and e.zone<db.waterway[0].origin).size(),"遗迹":db.mailrun[0].origin-2,"钓获":10000,"珍稀":db.spirits.filter(func(s):return s.role=="珍稀").size(),"神兽":db.spirits.filter(func(s):return s.role=="神兽").size(),"图鉴":total_forms,"旅途":db.trails.size(),
		"邮印":db.isles.size(),"采集":9999,"沿途":db.isles.size(),"工艺":db.recipes.size(),"信灯":db.isles.size(),"新种":db.encounters.filter(func(e):return e.zone>=db.mailrun[0].origin and e.zone<db.railway[0].origin).size(),"驿单":9999,"来信":db.stations.size()}
	for k in ["开闸","溪印","鱼碑","河岸","巧闸","河钓"]:limits[k]=db.fishways.size()
	limits["集印"]=db.exhibits.size()
	limits["岭馆"]=db.railstops.size()
	limits["河馆"]=db.fishways.size()
	limits["轮钓"]=db.fisheries.size()*2
	limits["水乡"]=db.encounters.filter(func(e):return e.zone>=db.waterway[0].origin and e.zone<db.caravan[0].origin).size()
	limits["沙丘"]=db.encounters.filter(func(e):return e.zone>=db.caravan[0].origin and e.zone<db.tour[0].origin).size()
	limits["北岸"]=db.encounters.filter(func(e):return e.zone>=db.tour[0].origin and e.zone<db.monsoon[0].origin).size()
	for k in ["登塔","调律"]:limits[k]=db.clockfloors.size()
	limits["南麓"]=db.slopes.size()*8
	for k in ["织路","精绣","山友","南印","山馆","候友"]:limits[k]=db.slopes.size()
	for k in ["首演","乐友","返场","乐印","雪馆","采音"]:limits[k]=db.venues.size()
	for k in ["探方","复原","沙馆","砂藏","沙印"]:limits[k]=db.ruins.size()
	for a in db.quests:
		if not a.amount or not a.goal or a.item>=db.items.size() or a.goal>limits.get(a.condition,0):return a.npc+" 目标或奖励无效"
	for a in db.growth:
		if (a.xp==0)!=(a.id==50):return "growth"
	db.forms=[]
	for s in db.spirits:
		for stage in (2 if s.evolve else 1):
			var form={"id":db.forms.size()+1,"family":s.id,"name":s.evolved if stage else s.name,"advanced":stage==1}
			for stat in ["hp","atk","defense","magic","resist","speed"]:
				form[stat]=s[stat]+stage*(db.stats[0].evo_hp if stat=="hp" else db.stats[0].evo_stat)
			db.forms.append(form)
	var titles={}
	for f in db.forms:
		if f.name in titles or f.name=="-":return "图鉴重名 "+f.name
		titles[f.name]=true
	if db.forms.size()!=total_forms:return "图鉴编号"
	var nursery=db.nursery[0]
	if nursery.badges>2 or nursery.level<1 or not nursery.steps or not nursery.coins:return "育幼参数"
	for s in db.spirits:
		if s.faces_right not in [0,1]:return s.name+" 图像朝向无效"
		if s.evolve and s.evolve<=nursery.level:return s.name+" 育幼等级超过进化等级"
	# Build the portable guide's balanced presets with the game code itself.
	# Never consult an old balance.json during compilation.
	var catalog=preload("res://systems/catalog.gd").new(db)
	var selection=preload("res://systems/league_rules.gd").new(catalog,false)
	db.league_kits=[]
	for family in db.spirits:
		var default_row=selection.recommend(selection.form_for(family.id))
		if not selection.legal(default_row):return family.name+" 推荐阵容不合法"
		db.league_kits.append({"id":family.id,"gear":default_row.gear,"moves":",".join(default_row.moves)})
	return ""
# Static topology test. Validate the released map, not the editor used to draw it.
func validate_clock(seen):
	if db.clockchapters.size()!=4 or db.clockfloors.size()!=20 or db.clockmaps.size()!=db.clockfloors.size() or db.clockrules.size()!=1:return "章节与楼层"
	var rules=db.clockrules[0]
	if not (rules.low_note>0 and rules.low_note<rules.mid_note and rules.mid_note<rules.high_note):return "钟音"
	if not rules.hard_bonus or not rules.supplies or not rules.elite_supplies or rules.elite_supplies>rules.supplies or rules.notes!=3 or rules.restore not in range(1,101) or rules.side_item>=db.items.size() or not rules.side_amount or not rules.charges:return "规则"
	for a in db.clockchapters:
		if a.badges>2 or a.star>1 or a.limit_lv>db.growth.size() or a.scene>=db.zones.size() or a.track>=db.scores.size():return a.name
	var assigned=[]
	var sightings={}
	for e in db.clockwild:
		if e.lore in sightings or e.lore.length()>36:return "见闻 "+str(e.id)
		sightings[e.lore]=true
		if e.floor_id>=db.clockfloors.size() or e.species>=db.spirits.size() or e.species in assigned or e.low<1 or e.high>db.growth.size() or e.high<e.low or not e.weight:return "生态 "+str(e.id)
		assigned.append(e.species)
		seen[e.species]=1
	for a in db.clockfloors:
		if a.chapter!=a.id/5 or not a.level or a.level>db.growth.size() or not a.amount or a.item>=db.items.size() or not a.xp or not db.climates.any(func(w):return w.condition==a.weather):return a.name+" 参数"
		if a.pattern.length()!=rules.notes or not a.pattern.is_valid_int() or a.pattern.count("1")+a.pattern.count("2")+a.pattern.count("3")!=rules.notes:return a.name+" 钟谱"
		var ids=a.roster.split("|")
		if not ids.size() or ids.size()>db.rules[0].max_party:return a.name+" 阵容"
		for id in ids:
			if not id.is_valid_int() or int(id) not in assigned or ids.count(id)!=1:return a.name+" 守卫"
		var pool=db.clockwild.filter(func(e):return e.floor_id==a.id)
		if pool.size()!=5 or not pool.any(func(e):return e.species==a.wild and a.wild_lv>=e.low and a.wild_lv<=e.high) or pool.reduce(func(acc,e):return acc+e.weight,0)!=100:return a.name+" 野遇"
		var grid=db.clockmaps[a.id].grid
		var rows=grid.split("|")
		if rows.size()!=9:return a.name+" 地图尺寸"
		var free={}
		var start=Vector2i.ZERO
		for sign in "SBXNWTA":
			if grid.count(sign)!=1:return a.name+" 标志 "+sign
		for y in rows.size():
			if rows[y].length()!=19:return a.name+" 地图尺寸"
			for x in rows[y].length():
				var mark=rows[y][x]
				if mark not in "SBXNWTA.#":return a.name+" 地形"
				if mark!="#":free[Vector2i(x,y)]=true
				if mark=="S":start=Vector2i(x,y)
		var todo=[start]
		while todo:
			var point=todo.pop_back()
			if not free.erase(point):continue
			for direction in [Vector2i.UP,Vector2i.DOWN,Vector2i.LEFT,Vector2i.RIGHT]:
				if free.has(point+direction):todo.append(point+direction)
		if free:return a.name+" 孤立区域"
	return ""

func check_grid(grid,stops,inside):
	if not grid is Array or grid.size()!=17:return "地图高度"
	var floor_tiles={}
	var targets={}
	var grass=0
	var allowed="#.f" if inside else "#.~lhg=p"
	for y in grid.size():
		if not grid[y] is String or grid[y].length()!=30:return "地图宽度"
		for x in grid[y].length():
			var p=Vector2i(x,y)
			var code=grid[y][x]
			if code in stops:
				if code in targets:return "重复地标 "+code
				targets[code]=p
			elif code not in allowed:return "未知地块 "+code
			if code in ".pg=":floor_tiles[p]=true
			if code=="g":grass+=1
	if not inside and not grass:return "缺少草丛"
	if targets.size()!=stops.length():return "缺少地标"
	var steps=[Vector2i.UP,Vector2i.LEFT,Vector2i.RIGHT,Vector2i.DOWN]
	var seen={}
	var queue=[]
	for delta in steps:
		if targets.X+delta in floor_tiles:
			queue.append(targets.X+delta)
			break
	while queue.size():
		var pos=queue.pop_back()
		if pos in seen:continue
		seen[pos]=true
		for delta in steps:
			var dest=pos+delta
			if dest in floor_tiles and dest not in seen:queue.append(dest)
	if seen.size()!=floor_tiles.size():return "存在孤立地块"
	for code in targets:
		if not steps.any(func(delta):return targets[code]+delta in seen):return "地标不可达 "+code
		if code=="X" or not inside and code in ["I","Y","V","U","D"] and "K" in stops:
			var safe=false
			for delta in steps:
				var landing=targets[code]+delta
				if landing in seen and grid[landing.y][landing.x]!="g":safe=true
			if not safe:return "出入口旁缺少可落脚的无草地块 "+code
	return ""

func integer_pair(pair):
	if not pair is Array or pair.size()!=2:return false
	for v in pair:
		if typeof(v) not in [TYPE_FLOAT,TYPE_INT] or int(v)!=v:return false
	return true

func validate_isles():
	var postal=db.mailrun[0]
	var optics=db.signals[0]
	if optics.history not in range(1,513) or optics.pulse_ms<40 or optics.bead_ms<40:return "信灯演出参数"
	if optics.tune.length()!=3 or not ["u","v","w"].all(func(k):return k in optics.tune):return "峡谷铃序"
	for side in db.isles:
		if side.condition=="校铃" and side.goal!=optics.tune.length():return "校铃任务目标与乐谱不一致"
	var tech=db.technique[0]
	var dive=db.salvage[0]
	var isle_count=db.isles.size()
	if db.railway.size()!=1 or not db.railstops:return "云岭线参数"
	var rail=db.railway[0]
	var tracks=JSON.parse_string(FileAccess.get_file_as_string("res://data/rail.json"))
	if rail.entry>=postal.origin or rail.origin!=postal.origin+isle_count or rail.task!=postal.task+1+isle_count:return "云岭线起点"
	if not tracks is Array or tracks.size()!=db.railstops.size() or rail.item>=db.items.size():return "云岭线地图与报酬"
	if db.itinerary.size()<=postal.task:return "邮路手记缺失"
	if not isle_count or db.waterway[0].origin!=rail.origin+db.railstops.size() or postal.origin!=14:return "邮路地区数量"
	if db.waterway[0].task!=rail.task+1+db.railstops.size() or postal.task!=18 or db.itinerary[postal.task].kind!="邮路":return "邮路手记索引"
	if db.caravan[0].task!=db.waterway[0].task+1+db.fishways.size() or db.caravan[0].origin!=db.waterway[0].origin+db.fishways.size() or db.regions.size()!=db.zones.size():return "区域、任务与连接数量不一致"
	if db.encounters.any(func(e):return e.species>=db.spirits.size() or e.zone>=db.zones.size()):return "遭遇表引用不存在的地区或物种"
	if postal.item>=db.items.size() or not postal.amount or not postal.renew_steps or not postal.harvest or not postal.lure_bonus or postal.grass_cap>100:return "邮路参数"
	if dive.period_ms<1000 or dive.band not in range(10,51) or dive.center<dive.band or dive.center>100-dive.band or not dive.hits or not dive.delay_ms:return "打捞设置"
	if db.lenses.size()!=isle_count or db.stations.size()!=isle_count:return "信灯或驿站配置缺失"
	for s in db.stations:
		if s.item>=db.items.size() or not s.amount or s.first==s.second or s.first>=db.recipes.size() or s.second>=db.recipes.size():return s.name+" 订单配置"
		for recipe in [db.recipes[s.first],db.recipes[s.second]]:
			if recipe.stamps>s.id:return s.name+" 订单未解锁"
		for color in [s.hair,s.shirt]:
			if color.length()!=6 or not color.is_valid_hex_number():return s.name+" 联络人调色"
	var chart_data=JSON.parse_string(FileAccess.get_file_as_string("res://data/waypoints.json"))
	if not chart_data is Dictionary:return "无法读取世界地图"
	for key in ["links","isles","colors","rail","river"]:
		if not chart_data.get(key) is Array:return "世界地图缺少 "+key
	if chart_data.isles.size()!=isle_count or chart_data.colors.size()!=db.zones.size():return "世界地图坐标或配色"
	for color in chart_data.colors:
		if not color is String or not Color.html_is_valid(color):return "航图色值错误"
	for line in chart_data.links:
		if not line is Array or line.size()!=4 or not integer_pair(line.slice(0,2)):return "地图连接格式"
		for code in line.slice(2):
			if code is String:
				if code.length()!=1:return "渡口编号"
			elif not integer_pair(code) or not Rect2i(0,0,30,17).has_point(Vector2i(code[0],code[1])):return "出入口坐标"
	var last_pos=Vector2i(-1,-1)
	var positions={}
	for point in chart_data.isles:
		if not integer_pair(point):return "邮路航图坐标"
		var pos=Vector2i(int(point[0]),int(point[1]))
		if not Rect2i(0,0,4,2).has_point(pos) or pos in positions:return "邮路航图重叠"
		if positions.size() and last_pos.distance_squared_to(pos)!=1:return "邮路航图断线"
		positions[pos]=true
		last_pos=pos
	if chart_data.get("rail",[]).size()!=tracks.size() or db.itinerary[rail.task].kind!="云岭":return "铁路坐标或手记"
	for r in db.railstops:
		if r.zone!=rail.origin+r.id or r.name!=db.zones[r.zone].name or r.art>=8 or not FileAccess.file_exists("res://assets/panoramas/scene-%02d.png"%r.backdrop) or r.duel>1 or r.item>=db.items.size() or not r.amount:return "站点参数 "+r.name
		var step=db.itinerary[rail.task+1+r.id]
		if step.kind!="查线" or step.ref!=r.id or not db.trainers.any(func(t):return t.zone==r.zone):return "查线目标 "+r.name
		var area=db.encounters.filter(func(e):return e.zone==r.zone)
		if not area.any(func(e):return db.spirits[e.species].name==r.subject or db.spirits[e.species].evolved==r.subject):return "当地记录 "+r.name
		if not tracks[r.id] is Dictionary or not integer_pair(chart_data.rail[r.id]):return "车站地图或航图坐标"
		var problem=check_grid(tracks[r.id].get("grid"),"XNOTQBHI"+("Y" if r.id<tracks.size()-1 else ""),false)
		if problem:return r.name+problem
		var found=false
		for link in chart_data.links:
			if int(link[1])==r.zone and int(link[0])==(rail.entry if not r.id else r.zone-1) and link[2]==("R" if not r.id else "Y") and link[3]=="X":found=true
		if not found:return "缺少上下车点 "+r.name
	var maps=JSON.parse_string(FileAccess.get_file_as_string("res://data/isles.json"))
	var cabins=JSON.parse_string(FileAccess.get_file_as_string("res://data/harbor.json"))
	if not maps is Array or maps.size()!=isle_count or not cabins is Dictionary:return "邮路地图缺失"
	if db.exhibits.size()!=db.zones.size()-rail.origin or db.harbor.size()!=db.zones.size():return "风物馆数量"
	var links={}
	for link in chart_data.links:
		var z=int(link[0])
		var dest=int(link[1])
		if z<=-rail.origin:return "风物馆回程由正向连接生成"
		if dest>-rail.origin:continue
		if z in links or dest!=-z or z>=db.zones.size() or link[2]!="I" or link[3]!="X":return "风物馆出入口冲突"
		links[z]=1
	var hosts={}
	for entry in db.exhibits:
		var z=rail.origin+entry.id
		if entry.zone!=z or z not in links:return entry.name+" 地区或房门"
		if entry.npc in hosts or not Color.html_is_valid(entry.hair) or not Color.html_is_valid(entry.shirt):return entry.name+" 馆员"
		hosts[entry.npc]=1
		var problem=check_grid(cabins.get(str(z),[]),"XWJGU"+("D" if z>=db.caravan[0].origin else ""),true)
		if problem:return entry.name+" 室内"+problem
		if entry.item>=db.items.size() or not entry.amount:return entry.name+" 纪念品"
		for panel in [entry.west,entry.east,entry.left_vase,entry.right_vase]:
			if panel not in [8,9,10,13,14,15]:return entry.name+" 家具"
		if entry.pattern.length()!=81 or entry.pattern.strip_edges().is_empty():return entry.name+" 地毯图案"
		for cell in entry.pattern:
			if cell not in ".xo":return entry.name+" 刺绣配色"
		var options=entry.roster.split("|")
		if options.size()!=3 or str(entry.species) not in options:return entry.name+" 物证"
		for id in options:
			if not id.is_valid_int() or options.count(id)!=1 or not db.encounters.any(func(e):return e.zone==z and e.species==int(id)):return entry.name+" 非当地物种"
		for sheet in ([52,53] if z<db.waterway[0].origin else ([53] if z<db.caravan[0].origin else [])):
			if not FileAccess.file_exists("res://assets/scenery/tile-%02d-%02d.png"%[sheet,entry.id]):return entry.name+" 缺少图像"
	for a in db.isles:
		if not maps[a.id] is Dictionary:return "海岛地图"
		var outside=maps[a.id].get("grid")
		var stops="NQLHXDTBOabc"+("Y" if a.id<isle_count-1 else "")
		if a.condition in ["校铃","寻鸭"]:stops+="uvw"
		elif a.condition in ["潜捞","雨","夜晚"]:stops+="u"
		var problem=check_grid(outside,stops,false)
		if problem:return a.name+problem
		problem=check_grid(cabins.get(str(a.zone),[]),"JWUZXG",true)
		if problem:return a.name+"室内"+problem
		if a.condition=="雨" and not db.regions[a.zone].climate.contains("雨"):return a.name+" 没有雨天"
	for lenses in db.lenses:
		if lenses.width not in range(3,8) or lenses.height not in range(2,6) or lenses.entry>=lenses.height or lenses.route.length()+1!=lenses.roster.length():return "信灯布局 "+str(lenses.id)
		var grid=Rect2i(0,0,lenses.width,lenses.height)
		var cell=Vector2i(0,lenses.entry)
		var path=[cell]
		for direction in lenses.route:
			var turn="RDLU".find(direction)
			if turn<0:return "信灯方向 "+direction
			cell+=[Vector2i.RIGHT,Vector2i.DOWN,Vector2i.LEFT,Vector2i.UP][turn]
			if not grid.has_point(cell) or cell in path:return "信灯光路越界或重叠 "+str(lenses.id)
			path.append(cell)
		if cell.x!=lenses.width-1 or int(lenses.roster[0])%2==0:return "信灯首尾 "+str(lenses.id)
		for rot in lenses.roster:
			if rot not in "0123":return "透镜角度 "+rot
	for stat in ["brave_power","clear_power","mark_power","empty_power","opening_power","upstream_power","cut_power","intercept","tempered"]:
		if tech[stat]<=100 or tech[stat]>200:return "招式增幅 "+stat
	if tech.empty_energy>=db.rules[0].energy_max or not tech.late_round or tech.work_level>=tech.master_level or tech.master_level>db.growth.size():return "进阶技能设置"
	if mini(tech.exact_power,tech.boosted_power)<100 or maxi(tech.exact_power,tech.boosted_power)>160 or tech.sustain_hp not in range(1,21):return "乐章招式配置"
	if not tech.echo_energy or tech.echo_energy>db.rules[0].energy_max:return "接力回能"
	for stat in ["brave_hp","recoil","low_hp","clean_hp","link_heal"]:
		if tech[stat] not in range(1,100):return "招式阈值 "+stat
	var materials=[]
	var profiles={}
	for bio in db.naturalist:
		if bio.species<0 or bio.species in profiles or bio.species>=db.spirits.size() or bio.text.length()<12 or bio.text.length()>54 or bio.text in profiles.values():return "观察记录 "+str(bio.species)
		profiles[bio.species]=bio.text
	var locals={}
	if db.crew.size()!=isle_count*3:return "驻岛人物缺失"
	for person in db.crew:
		var zone=postal.origin+int(person.id/3)
		if person.zone!=zone or person.role!="NQT"[person.id%3]:return person.npc+" 角色索引错误"
		var trainer=db.trainers.filter(func(row):return row.zone==zone)
		if not trainer or person.npc!=[db.regions[zone].npc,db.isles[zone-postal.origin].npc,trainer[0].npc][person.id%3]:return person.npc+" 人物称呼不一致"
		if not Color.html_is_valid(person.hair) or not Color.html_is_valid(person.shirt):return person.npc+" 色号无效"
	for isle in db.isles:
		if isle.zone!=postal.origin+isle.id or isle.material>=db.items.size() or isle.material in materials or db.items[isle.material].category!="素材" or db.items[isle.material].value!=isle.id+1:return isle.name+" 素材与地点"
		materials.append(isle.material)
		if isle.duel>1 or isle.home>1 or not isle.amount or isle.item>=db.items.size() or not isle.goal:return isle.name+" 活动参数"
		var job=db.itinerary[postal.task+1+isle.id]
		if job.kind!="沿途" or job.ref!=isle.id or isle.condition not in ["寻鸭","送物","雨","校铃","结缘","回信","潜捞","夜晚"]:return isle.name+" 沿途委托"
		if isle.condition=="送物" and isle.ref>=db.items.size():return "交付物品越界"
		if isle.condition=="回信" and (isle.ref<postal.origin or isle.ref>=isle.zone):return "投递地错误"
		if isle.condition=="结缘" and not db.encounters.any(func(e):return e.zone==isle.zone and e.species==isle.ref):return isle.name+" 无法结缘"
		if not db.trainers.any(func(t):return t.zone==isle.zone):return isle.name+" 缺少训练师"
		for e in db.encounters:
			if e.zone!=isle.zone:continue
			if e.species not in profiles or e.species in locals:return "邮路物种分布 "+str(e.species)
			locals[e.species]=isle.zone
	if db.spirits.size()!=profiles.size():return "每个家族都需要一则独立的观察记录"
	for section in db.fishways+db.ruins+db.venues+db.slopes:
		if section.material>=db.items.size() or section.material in materials:return section.name+" 素材重复或越界"
		var item=db.items[section.material]
		if item.category!="素材" or item.value!=materials.size()+1:return item.name+" 采集地"
		materials.append(section.material)
	var products=[]
	var used=[]
	for r in db.recipes:
		if maxi(r.item,maxi(r.first,r.second))>=db.items.size() or r.stamps>isle_count or r.exclusive>1:return "配方越界 "+str(r.id)
		var result=db.items[r.item]
		if not r.amount or not r.cost_a or not r.cost_b or r.first==r.second or r.item in [r.first,r.second] or r.item in products:return result.name+" 配方重复"
		if r.first not in materials or result.category=="素材":return result.name+" 材料错位"
		if r.fee+r.cost_a*db.items[r.first].sell+r.cost_b*db.items[r.second].sell<result.sell*r.amount:return result.name+" 合成倒卖"
		products.append(r.item)
		used.append_array([r.first,r.second])
	for material in db.items:
		if material.category=="素材" and (material.id not in materials or material.id not in used):return material.name+" 缺少来源或用途"
	return ""

const Fishway=preload("res://systems/fishway.gd")

func validate_waterway():
	var cfg=db.waterway[0]
	var count=db.fishways.size()
	if count not in range(1,9) or db.caravan[0].origin!=cfg.origin+count or db.caravan[0].task!=cfg.task+1+count:return "地区或任务数量"
	if db.river_jobs.size()!=count or db.fisheries.size()!=count or db.river_crew.size()!=3*count or db.itinerary[cfg.task].kind!="洄游":return "沿河委托配置"
	if cfg.entry!=1 or not Rect2i(12,8,11,1).has_point(Vector2i(cfg.entry_x,cfg.entry_y)) or cfg.item>=db.items.size() or not cfg.amount:return "月影湖船位或报酬"
	if cfg.height not in range(3,6) or cfg.undo_limit not in range(1,513) or cfg.flow_ms<100:return "鱼梯设置"
	if cfg.tune.length()!=3 or not ["u","v","w"].all(func(c):return c in cfg.tune):return "石琴音序"
	var chart=JSON.parse_string(FileAccess.get_file_as_string("res://data/waypoints.json"))
	var maps=JSON.parse_string(FileAccess.get_file_as_string("res://data/river.json"))
	if not maps is Array or maps.size()!=count or not chart is Dictionary or chart.get("river",[]).size()!=count:return "区域表或地形缺失"
	var positions=[]
	var local_families={}
	var docks={}
	var inbound={}
	var start_links=0
	for z in range(cfg.origin,cfg.origin+count):
		inbound[z]=0
		docks[z]=""
	for line in chart.links:
		var a=int(line[0])
		var b=int(line[1])
		if b==-a and b<0 and line[2]=="I":continue
		if a<cfg.origin and b<cfg.origin or b>=db.caravan[0].origin:continue
		if not line[2] is String or not line[3] is String:return "河道需要具名渡口"
		if b not in docks or a>=b or line[3] not in ["X","V"] or line[3] in docks[b]:return "回程码头冲突"
		if a==cfg.entry and b==cfg.origin and line[2]=="F":
			start_links+=1
		elif a in docks and line[2] in ["U","Y","D"] and line[2] not in docks[a]:
			docks[a]+=line[2]
			inbound[b]|=1<<(a-cfg.origin)
		else:return "上行航路错误"
		docks[b]+=line[3]
	if start_links!=1:return "入口数量"
	for r in db.fishways:
		var i=r.id
		var z=cfg.origin+i
		var side=db.river_jobs[i]
		var job=db.itinerary[cfg.task+1+i]
		var fish=db.fisheries[i]
		if z!=r.zone or z!=fish.zone or r.needs!=inbound[z] or (i and not r.needs) or r.duel>1 or r.family>=db.spirits.size():return r.name+" 上游条件"
		if not FileAccess.file_exists("res://assets/panoramas/scene-%02d.png"%r.backdrop):return r.name+" 战斗场景"
		var point=chart.river[i]
		if not integer_pair(point):return "缺少航图坐标"
		var pos=Vector2i(int(point[0]),int(point[1]))
		if pos in positions or not Rect2i(0,0,4,2).has_point(pos):return r.name+" 航图重叠"
		positions.append(pos)
		var trainers=db.trainers.filter(func(t):return t.zone==z)
		if trainers.size()!=1 or db.regions[z].item!=r.material:return r.name+" 物产或训练师"
		for k in 3:
			var npc=db.river_crew[i*3+k]
			if npc.zone!=z or npc.role!="NQT"[k] or npc.npc!=[db.regions[z].npc,side.npc,trainers[0].npc][k]:return r.name+" 人物"
			if not Color.html_is_valid(npc.hair) or not Color.html_is_valid(npc.shirt):return r.name+" 人物色板"
		if fish.low<1 or fish.high>db.growth.size() or fish.low>fish.high or not fish.wait_ms or not fish.bite_ms or fish.sun==fish.moon:return r.name+" 钓点"
		var native=db.encounters.filter(func(e):return e.zone==z)
		if native.size()!=8 or not native.any(func(e):return e.species==r.family):return r.name+" 代表物种"
		for e in native:
			if e.species in local_families or e.species>=db.spirits.size():return r.name+" 物种分布"
			local_families[e.species]=z
		if side.item>=db.items.size() or not side.amount or not side.goal or job.kind!="河岸" or job.ref!=i:return r.name+" 河岸委托"
		match side.condition:
			"送物":
				if side.ref>=db.items.size() or (side.ref!=r.material and not db.recipes.any(func(c):return c.item==side.ref)):return r.name+" 交付物"
			"捎信":
				if side.ref<cfg.origin or side.ref>=z or side.goal!=1:return "捎信目的地错误"
			"轮值":
				if side.goal!=2:return "昼夜钓鱼计数"
			"石琴":
				if side.goal!=cfg.tune.length():return "石琴次序"
			"风","夜晚","拓碑":
				if side.goal!=1 or (side.condition=="风" and "风" not in db.regions[z].climate):return "鱼碑调查条件"
			_:return r.name+" 未知任务"
		var h=r.initial
		if not Fishway.valid_level(h,cfg.height) or not Fishway.valid_level(r.ladder,cfg.height) or h.length()!=r.ladder.length() or Fishway.volume(h)!=Fishway.volume(r.ladder):return r.name+" 水量不守恒"
		var prev=0
		for digit in r.ladder:
			if not int(digit) or int(digit)-prev not in [0,1]:return r.name+" 鱼无法跳跃"
			prev=int(digit)
		if h==r.ladder:return r.name+" 初始状态已解开"
		for step in Fishway.distance(h,r.ladder):
			var hint=Fishway.suggest(h,r.ladder,cfg.height)
			h=Fishway.shifted(h,hint.x,hint.y,cfg.height)
		if h!=r.ladder:return r.name+" 目标不可达"
		var labels="NQHTWabcI"+docks[z]+("uvw" if side.condition=="石琴" else "")
		if not maps[i] is Dictionary:return r.name+" 缺少地图"
		var grid=maps[i].get("grid")
		if not grid is Array or not grid.all(func(line):return line is String):return r.name+" 地图行格式"
		if maps[i].get("land")!=db.zones[z].name or "X" not in labels:return r.name+" 地名或回程码头"
		var props=maps[i].get("decor",[])
		if not props is Array or not props:return r.name+" 为空的环境摆件"
		var spots={}
		for decor in props:
			if not decor is Array or decor.size()!=3:return r.name+" 摆件格式"
			for value in decor:
				if typeof(value) not in [TYPE_INT,TYPE_FLOAT] or value!=int(value):return r.name+" 摆件参数"
			var pt=Vector2i(decor[0],decor[1])
			if not Rect2i(0,0,30,17).has_point(pt) or spots.has(pt):return r.name+" 摆件越界或重叠"
			if int(decor[2]) not in [11,12,13,15] and int(decor[2]) not in range(24,32):return r.name+" 摆件编号"
			spots[pt]=true
		var dry=grid.map(func(row):return row.replace(":","="))
		var problem=check_grid(dry,labels+"BFO",false)
		if problem:return r.name+" 退水后"+problem
		for y in grid.size():
			for x in grid[y].length():
				var code=grid[y][x]
				if code=="l" and Vector2i(x,y) not in spots:return r.name+" 缺少摆件"
				if code not in "#~l" and Vector2i(x,y) in spots:return r.name+" 摆件遮挡通道"
				if code not in "BFOI"+docks[z]:continue
				var safe=false
				for d in [Vector2i.LEFT,Vector2i.RIGHT,Vector2i.UP,Vector2i.DOWN]:
					var p=Vector2i(x,y)+d
					if not Rect2i(0,0,30,17).has_point(p):continue
					var tile=grid[p.y][p.x]
					if code in "BFO" and tile in ".=pg":return r.name+" 河床尚未退水就可进入"
					if tile in ".=p":safe=true
				if code in "I"+docks[z] and not safe:return r.name+" 缺少安全落脚点"
		var wet=grid.map(func(row):return row.replace(":","~").replace("B","~").replace("F","~").replace("O","~"))
		problem=check_grid(wet,labels,false)
		if problem:return r.name+" 退水前"+problem
	for spot in db.fisheries:
		if local_families.get(spot.sun)!=spot.zone or spot.moon not in local_families:return "昼钓须为当地物种，夜钓可出现洄游家族"
	return ""

const Nonogram=preload("res://systems/nonogram.gd")

func validate_sand():
	var cfg=db.caravan[0]
	var count=db.ruins.size()
	if count!=8 or db.tour[0].origin!=cfg.origin+count or db.tour[0].task!=cfg.task+count+1 or db.itinerary[cfg.task].kind!="沙海":return "路线数量"
	if db.echoes.size()!=count or db.relics.size()!=count or db.strata.size()!=2*count or db.sand_crew.size()!=3*count:return "探方、遗存或居民数量"
	var field_data=JSON.parse_string(FileAccess.get_file_as_string("res://data/fields.json"))
	if cfg.entry!=3 or not Rect2i(2,2,26,1).has_point(Vector2i(cfg.entry_x,cfg.entry_y)) or field_data[cfg.entry-2].grid[cfg.entry_y+1][cfg.entry_x]!=".":return "驼队入口"
	if not cfg.amount or cfg.item>=db.items.size() or cfg.undo_limit not in range(1,513):return "报酬或撤销配置"
	var maps=JSON.parse_string(FileAccess.get_file_as_string("res://data/sand.json"))
	var chart=JSON.parse_string(FileAccess.get_file_as_string("res://data/waypoints.json"))
	if not maps is Array or maps.size()!=count or chart.get("sand",[]).size()!=count:return "地图数据"
	var gates={}
	var inbound={}
	var coords=[]
	for r in db.ruins:
		if r.zone!=cfg.origin+r.id:return r.name+" 地区编号"
		gates[r.zone]=""
		inbound[r.zone]=0
		var pair=chart.sand[r.id]
		if not integer_pair(pair):return r.name+" 航图坐标"
		var pt=Vector2i(pair[0],pair[1])
		if not Rect2i(0,0,4,2).has_point(pt) or pt in coords:return r.name+" 航图重叠"
		coords.append(pt)
	var start=0
	for edge in chart.links:
		var a=int(edge[0])
		var b=int(edge[1])
		if b==-a and b<0 and edge[2]=="I":continue
		if a not in gates and b not in gates:continue
		if b not in gates or b<=a or edge[3] not in ["X","V"] or edge[3] in gates[b]:return "驼道冲突"
		gates[b]+=edge[3]
		if a==cfg.entry and b==cfg.origin and edge[2]=="E":start+=1
		elif a in gates and edge[2] in ["U","Y","D"] and edge[2] not in gates[a]:
			gates[a]+=edge[2]
			inbound[b]|=1<<(a-cfg.origin)
			if coords[a-cfg.origin].distance_squared_to(coords[b-cfg.origin])>2:return "航图与驼道不一致"
		else:return "出口未配对"
	if start!=1:return "驼队入口数量"
	for puzzle in db.strata:
		if puzzle.zone!=cfg.origin+puzzle.id%count or not Nonogram.valid(puzzle):return puzzle.name+" 图案无法推断出唯一解"
		if (puzzle.id>=count)!=(puzzle.xp>0) or (puzzle.id>=count)!=(puzzle.samples>0):return puzzle.name+" 深层报酬"
	var seen={}
	for r in db.ruins:
		var i=r.id
		var z=r.zone
		var side=db.relics[i]
		var step=db.itinerary[cfg.task+1+i]
		if r.name!=db.zones[z].name or r.duel>1 or (i and not r.needs) or r.needs!=inbound[z] or "X" not in gates[z]:return r.name+" 前置与驼道不符"
		if not FileAccess.file_exists("res://assets/panoramas/scene-%02d.png"%r.backdrop):return r.name+" 背景缺失"
		if not maps[i] is Dictionary or maps[i].get("land")!=r.name:return r.name+" 缺少地图"
		var problem=check_grid(maps[i].get("grid"),"HBNIQTWOKabc"+gates[z],false)
		if problem:return r.name+problem
		var echo=db.echoes[i]
		if echo.zone!=z or not FileAccess.file_exists("res://assets/scenery/tile-%02d-%02d.png"%[echo.sheet,echo.icon]):return r.name+" 回访场景"
		var props=maps[i].get("props")
		if not props is Array or props.size()!="".join(maps[i].grid).count("l"):return r.name+" 景物数量"
		for prop in props:
			if not integer_pair(prop) or not FileAccess.file_exists("res://assets/scenery/tile-%02d-%02d.png"%prop):return r.name+" 景物资源"
		if step.kind!="复原" or step.ref!=i or side.item>=db.items.size() or not side.amount:return r.name+" 复原奖励"
		if side.condition not in ["夜晚","白天"] and side.condition not in db.regions[z].climate:return r.name+" 观测时机"
		if side.species>=db.spirits.size() or not side.level or side.level>=db.spirits[side.species].evolve or side.species in seen:return r.name+" 复原形态"
		if db.encounters.any(func(e):return e.species==side.species) or db.omens.any(func(e):return e.species==side.species):return r.name+" 复原物种非专属"
		seen[side.species]=true
		var locals=db.encounters.filter(func(e):return e.zone==z)
		if locals.size()!=8:return r.name+" 生境数量"
		for j in locals.size():
			if locals[j].species!=r.family+j or locals[j].species in seen or db.encounters.any(func(e):return e.zone!=z and e.species==locals[j].species):return r.name+" 物种分布"
			seen[r.family+j]=true
		var trainers=db.trainers.filter(func(t):return t.zone==z)
		if trainers.size()!=1:return r.name+" 训练师"
		for j in 3:
			var person=db.sand_crew[i*3+j]
			if person.zone!=z or person.npc!=[db.regions[z].npc,side.npc,trainers[0].npc][j] or person.role!="NQT"[j]:return r.name+" 驻地角色"
			if not Color.html_is_valid(person.shirt) or not Color.html_is_valid(person.hair):return r.name+" 角色配色"
	return ""

const Arrangement=preload("res://systems/arrangement.gd")

func validate_tour():
	var cfg=db.tour[0]
	var size=db.venues.size()
	if size!=6 or db.monsoon[0].origin!=cfg.origin+size or db.monsoon[0].task!=cfg.task+size+3 or db.itinerary[cfg.task].kind!="巡演":return "沿线与手记"
	if db.charts.size()!=2*size or db.credits.size()!=size or db.tour_crew.size()!=3*size:return "乐谱与演员"
	if not cfg.amount or cfg.item>=db.items.size() or cfg.bars not in range(6,13) or cfg.beat_ms not in range(100,1001) or cfg.octave!=12 or cfg.undo_limit not in range(1,257):return "节拍器与奖励"
	if db.notes.size()!=4 or db.notes[0].pitch:return "休止符"
	for tone in db.notes:
		if tone.id and tone.pitch not in range(48,85) or not Color.html_is_valid(tone.shade):return "音高与颜色"
	for song in [cfg.home_track,cfg.rank_track,cfg.fast_track]:
		if song>=db.scores.size():return "曲库"
	var fields=JSON.parse_string(FileAccess.get_file_as_string("res://data/fields.json"))
	var maps=JSON.parse_string(FileAccess.get_file_as_string("res://data/tour.json"))
	var chart=JSON.parse_string(FileAccess.get_file_as_string("res://data/waypoints.json"))
	if cfg.entry!=4 or cfg.entry_x not in range(2,28) or cfg.entry_y not in range(2,15):return "港口"
	var shore=fields[cfg.entry-2].grid[cfg.entry_y]
	if shore[cfg.entry_x]!="~" or shore[cfg.entry_x+1]!="p":return "入口必须临路且不占用旧版落脚点"
	if not maps is Array or maps.size()!=size or chart.get("tour",[]).size()!=size:return "地图与航图"
	var gates={}
	var inbound={}
	var coords=[]
	for v in db.venues:
		if v.zone!=cfg.origin+v.id:return v.name+" 地区编号"
		gates[v.zone]=""
		inbound[v.zone]=0
		var pair=chart.tour[v.id]
		if not integer_pair(pair):return v.name+" 坐标"
		var pt=Vector2i(pair[0],pair[1])
		if not Rect2i(0,0,4,2).has_point(pt) or pt in coords:return v.name+" 航图重叠"
		coords.append(pt)
	var entrance=0
	for link in chart.links:
		var a=int(link[0])
		var b=int(link[1])
		if b==-a and b<0 and link[2]=="I":continue
		if a not in gates and b not in gates:continue
		if b not in gates or a>=b or link[3] not in ["X","V"] or link[3] in gates[b]:return "重叠的渡口"
		gates[b]+=link[3]
		if a==cfg.entry and b==cfg.origin and link[2]=="P":entrance+=1
		elif a in gates and link[2] in ["U","Y","D"] and link[2] not in gates[a]:
			if coords[a-cfg.origin].distance_squared_to(coords[b-cfg.origin])>2:return "站点相距过远"
			gates[a]+=link[2]
			inbound[b]|=1<<(a-cfg.origin)
		else:return "无效渡口"
	if entrance!=1:return "起航点"
	for piece in db.charts:
		if piece.zone!=cfg.origin+piece.id%size or not Arrangement.valid(piece):return piece.name+" 谱面无唯一解"
		if (piece.id>=size)!=(piece.xp>0) or (piece.id>=size)!=(piece.samples>0):return piece.name+" 返场礼物"
	for v in db.venues:
		var i=v.id
		var z=v.zone
		var region=db.regions[z]
		var friend=db.credits[i]
		var entry=db.itinerary[cfg.task+1+i]
		if db.zones[z].name!=v.name or maps[i].land!=v.name or v.duel>1 or v.needs!=inbound[z] or i and not v.needs or "X" not in gates[z]:return v.name+" 路线配置"
		if not FileAccess.file_exists("res://assets/panoramas/scene-%02d.png"%v.backdrop):return v.name+" 战斗场地"
		var problem=check_grid(maps[i].get("grid"),"HBNIQTWOKabc"+gates[z],false)
		if problem:return v.name+problem
		if maps[i].props.size()!="".join(maps[i].grid).count("l"):return v.name+" 景物数量"
		for prop in maps[i].props:
			if not integer_pair(prop) or not FileAccess.file_exists("res://assets/scenery/tile-%02d-%02d.png"%prop):return v.name+" 景物资源"
		var locals=db.encounters.filter(func(e):return e.zone==z)
		if locals.size()!=8:return v.name+" 物种数量"
		for n in locals.size():
			if locals[n].species!=v.family+n or db.encounters.any(func(e):return e.zone!=z and e.species==locals[n].species):return v.name+" 物种分布"
		if friend.zone!=z or entry.kind!="乐友" or entry.ref!=i or not friend.amount or not friend.goal or friend.item>=db.items.size():return v.name+" 委托配置"
		if friend.condition not in ["馆印","送物","返场","夜晚","采音"] and friend.condition not in region.climate:return v.name+" 没有该天气"
		if friend.condition=="采音" and friend.goal>size or friend.condition=="送物" and friend.goal>db.economy[0].inventory_limit:return v.name+" 无法交付"
		var trainers=db.trainers.filter(func(t):return t.zone==z)
		if trainers.size()!=1:return v.name+" 训练师"
		for j in 3:
			var actor=db.tour_crew[i*3+j]
			if actor.zone!=z or actor.role!="NQT"[j] or actor.npc!=[region.npc,friend.npc,trainers[0].npc][j] or not Color.html_is_valid(actor.shirt) or not Color.html_is_valid(actor.hair):return v.name+" 剧团成员"
	return ""

const Weave=preload("res://systems/weave.gd")

func validate_monsoon():
	var cfg=db.monsoon[0]
	var n=db.slopes.size()
	if n!=8 or cfg.origin+n!=db.zones.size() or db.itinerary.size()!=cfg.task+1+n or db.itinerary[cfg.task].kind!="织雨":return "路线与手记"
	if not cfg.amount or cfg.item>=db.items.size():return "结局奖励"
	for k in 2:
		var job=db.itinerary[cfg.task-2+k]
		if job.kind!="钟塔" or job.ref>=db.quests.size() or db.quests[job.ref].condition!=["登塔","调律"][k]:return "钟塔手记"
	if db.migration.size()!=2*n or db.weaves.size()!=2*n or db.rain_jobs.size()!=n or db.rain_crew.size()!=3*n:return "织样与委托"
	var fields=JSON.parse_string(FileAccess.get_file_as_string("res://data/fields.json"))
	if cfg.entry!=2 or cfg.entry_x not in range(2,28) or cfg.entry_y not in range(2,15):return "竹筏位置"
	var bank=fields[cfg.entry-2].grid
	if bank[cfg.entry_y][cfg.entry_x]!="~" or bank[cfg.entry_y-1][cfg.entry_x]!="p":return "入口必须临路且不占用旧落脚点"
	var maps=JSON.parse_string(FileAccess.get_file_as_string("res://data/monsoon.json"))
	var chart=JSON.parse_string(FileAccess.get_file_as_string("res://data/waypoints.json"))
	if not maps is Array or maps.size()!=n or chart.get("monsoon",[]).size()!=n:return "地图与航图"
	var gates={}
	var inbound={}
	var coords=[]
	for v in db.slopes:
		if v.zone!=cfg.origin+v.id:return v.name+" 地区编号"
		gates[v.zone]=""
		inbound[v.zone]=0
		var pair=chart.monsoon[v.id]
		if not integer_pair(pair):return v.name+" 坐标"
		var pt=Vector2i(pair[0],pair[1])
		if not Rect2i(0,0,4,2).has_point(pt) or pt in coords:return v.name+" 航图重叠"
		coords.append(pt)
	var entrance=0
	for link in chart.links:
		var a=int(link[0])
		var b=int(link[1])
		if b==-a and b<0 and link[2]=="I":continue
		if a not in gates and b not in gates:continue
		if b not in gates or a>=b or link[3] not in ["X","V"] or link[3] in gates[b]:return "重叠的南麓路口"
		gates[b]+=link[3]
		if a==cfg.entry and b==cfg.origin and link[2]=="J":entrance+=1
		elif a in gates and link[2] in ["U","Y","D"] and link[2] not in gates[a]:
			if coords[a-cfg.origin].distance_squared_to(coords[b-cfg.origin])>2:return "路口过远"
			gates[a]+=link[2]
			inbound[b]|=1<<(a-cfg.origin)
		else:return "无效山路"
	if entrance!=1:return "渡口"
	for row in db.weaves:
		if row.zone!=cfg.origin+row.id%n or not Weave.valid(row):return row.name+" 织样无唯一解"
		if (row.id>=n)!=(row.samples>0) or (row.id>=n)!=(row.xp>0):return row.name+" 奖励"
	for v in db.slopes:
		var i=v.id
		var z=v.zone
		var region=db.regions[z]
		var friend=db.rain_jobs[i]
		var job=db.itinerary[cfg.task+1+i]
		if db.zones[z].name!=v.name or maps[i].land!=v.name or v.duel>1 or v.needs!=inbound[z] or i and not v.needs or "X" not in gates[z]:return v.name+" 路线配置"
		if not FileAccess.file_exists("res://assets/panoramas/scene-%02d.png"%v.backdrop):return v.name+" 战斗场地"
		var problem=check_grid(maps[i].get("grid"),"HBNIQTWOKabc"+gates[z],false)
		if problem:return v.name+problem
		if maps[i].props.size()!="".join(maps[i].grid).count("l"):return v.name+" 景物数量"
		for prop in maps[i].props:
			if not integer_pair(prop) or not FileAccess.file_exists("res://assets/scenery/tile-%02d-%02d.png"%prop):return v.name+" 景物资源"
		var locals=db.encounters.filter(func(e):return e.zone==z)
		if locals.size()!=7 or v.family+7>=db.spirits.size() or v.level not in range(1,db.spirits[v.family+7].evolve) or v.condition not in ["白天","夜晚"] and v.condition not in region.climate:return v.name+" 望镜条件"
		for k in locals.size():
			if locals[k].species!=v.family+k or db.encounters.any(func(e):return e.zone!=z and e.species==locals[k].species):return v.name+" 物种分布"
		for phase in 2:
			var trail=db.migration[2*i+phase]
			if trail.zone!=z or trail.condition!=["白天","夜晚"][phase] or trail.motion not in ["蹦","游","走","飞"]:return v.name+" 过境时段"
			if not locals.any(func(a):return a.species==trail.species) or db.spirits[trail.species].name not in trail.text:return v.name+" 过境家族"
			if trail.step_ms not in range(200,1501) or preload("res://systems/migration.gd").trace(trail,maps[i].grid).size()<5:return v.name+" 过境路线"
		if db.migration[2*i].species==db.migration[2*i+1].species:return v.name+" 重复的昼夜家族"
		if friend.zone!=z or job.kind!="山友" or job.ref!=i or not friend.amount or not friend.goal or maxi(friend.item,friend.product)>=db.items.size():return v.name+" 委托配置"
		if friend.condition not in ["送物","手艺","精绣","馆印","白天","夜晚"] and friend.condition not in region.climate:return v.name+" 没有该天气"
		if friend.condition=="手艺" and not db.recipes.any(func(r):return r.item==friend.product):return v.name+" 配方不存在"
		var trainers=db.trainers.filter(func(t):return t.zone==z)
		if trainers.size()!=1:return v.name+" 训练师"
		for j in 3:
			var actor=db.rain_crew[i*3+j]
			if actor.zone!=z or actor.role!="NQT"[j] or actor.npc!=[region.npc,friend.npc,trainers[0].npc][j] or not Color.html_is_valid(actor.shirt) or not Color.html_is_valid(actor.hair):return v.name+" 人物信息"
	var gear={}
	for row in db.bindings:
		if row.trigger not in ["起梭","护心","含露","净尘"] or row.item in gear or row.item>=db.items.size() or db.items[row.item].category!="装备" or row.threshold>100 or row.power not in range(1,101):return "装备特性"
		if row.trigger=="起梭" and (row.threshold or row.power>db.rules[0].energy_max):return "起梭能量"
		if row.trigger=="含露" and (not row.threshold or row.threshold>db.rules[0].energy_max):return "含露能量"
		if row.trigger in ["净尘","护心"] and row.power!=1:return "单次护佑"
		if not row.text or "{" in row.text.format(row):return "装备说明变量错误"
		gear[row.item]=true
	var rules=db.threads[0]
	if rules.link_return not in range(1,db.rules[0].energy_max+1) or rules.unravel not in range(101,201) or rules.drizzle not in range(1,51):return "招式效果"
	return ""

func validate_league():
	var cfg=db.league[0]
	var net=db.relay[0]
	var season=db.ladder_rules[0]
	var burst=db.cadence[0]
	if burst.uses not in range(1,4) or burst.energy not in range(1,db.rules[0].energy_max) or burst.guard_at>100 or burst.cost_advantage>100:return "响铃参数"
	if net.port<1024 or net.port==cfg.port or net.protocol!=cfg.protocol or net.code_length!=6:return "公网协议与端口"
	if net.ping<1 or net.lost<3*net.ping or not net.retry or net.hello<net.retry or net.grace<net.lost:return "心跳与重连"
	if net.build_time<net.select_time or net.turn_time<15 or net.select_time<net.turn_time or net.room_life<net.build_time or net.final_time<net.grace:return "计时"
	if net.max_clients<2 or net.burst<net.rate or net.rate<1 or maxi(net.public_stage,net.quick_stage)>=db.grounds.size():return "大厅容量或场馆"
	if not season.season or not season.k or not season.scale or season.floor_rating>=season.rating or not season.board or not season.placements:return "天梯积分"
	if not season.expand_every or not season.band or not season.expand or season.open_after>=season.queue_limit or season.fast_limit<net.grace or season.rematch_wait>=season.queue_limit:return "排队规则"
	if not db.divisions or db.divisions[0].threshold!=0:return "基础段位"
	for tier in db.divisions:
		if tier.icon>=16 or tier.id and db.divisions[tier.id-1].threshold>=tier.threshold:return "段位顺序"
	if not db.styles or db.styles[0].points:return "默认训练"
	for style in db.styles:
		if maxi(style.plus,style.minus)>5 or style.points>12 or style.id and (not style.points or style.plus==style.minus):return "训练增减"
	if cfg.level!=db.growth.size() or cfg.iv>db.stats[0].iv_cap or cfg.energy>db.rules[0].energy_max or cfg.budget<100 or cfg.budget>600:return "赛场属性"
	if not cfg.protocol or cfg.slots not in range(1,13) or cfg.port<1024 or cfg.timeout<3 or not cfg.turn_member or not cfg.turn_base:return "联机或赛制"
	if cfg.pick_size!=3 or db.rules[0].max_party!=2*cfg.pick_size or cfg.best_of!=3:return "登场人数与局数"
	if cfg.draft_size<db.rules[0].max_party or cfg.draft_size>db.spirits.size() or not cfg.history:return "候选池与战绩"
	if cfg.stages!=4 or cfg.log_limit<cfg.turn_base or cfg.frame_ms<100 or cfg.shift_gain<100 or not cfg.shift_gap:return "杯赛场次与演出"
	for id in [cfg.menu_track,cfg.duel_track,cfg.final_track]:
		if id>=db.scores.size():return "配乐"
	if db.grounds.size()<cfg.stages or not db.cups or not db.lineups:return "赛场"
	for arena in db.grounds:
		if not FileAccess.file_exists("res://assets/panoramas/scene-%02d.png"%arena.backdrop):return arena.name+" 背景"
	for team in db.lineups:
		var ids=team.roster.split("|")
		if ids.size()!=db.rules[0].max_party or not db.climates.any(func(c):return c.condition==team.element):return team.name+" 预设队伍"
		for member in ids:
			if not member.is_valid_int() or int(member)<0 or int(member)>=db.spirits.size() or ids.count(member)!=1:return team.name+" 队员"
	for cup in db.cups:
		if cup.venues.split("|").size()!=cfg.stages or not FileAccess.file_exists("res://assets/scenery/tile-%02d-%02d.png"%[cup.sheet,cup.icon]):return cup.name+" 场次或奖杯图标"
		for venue in cup.venues.split("|"):
			if not venue.is_valid_int() or int(venue) not in range(db.grounds.size()):return cup.name+" 场馆配置"
		var rounds=[cup.first,cup.second,cup.third,cup.final]
		for slot in rounds:
			if slot>=db.lineups.size() or rounds.count(slot)!=1:return cup.name+" 对阵表"
	return ""

func validate_campaign():
	var level_cap=db.growth.size()
	var cfg=db.training[0]
	if not cfg.starter or db.starters.any(func(row):return cfg.starter>=db.spirits[row.species].evolve):return "初始等级应在进化前"
	if db.command.size()<3 or db.command[0].badges or db.command[0].limit_lv<cfg.starter or db.command.back().limit_lv!=level_cap:return "徽章上限"
	for row in db.command:
		if row.badges>2 or row.star>1 or row.duels>db.trainers.size() or row.reach>8 or row.limit_lv not in range(1,level_cap+1) or row.bells>db.regions.size() or row.marks>db.zones.size():return "徽章条件 "+str(row.id)
	if db.discipline.size()!=1:return "冒险经验表"
	var pay=db.discipline[0]
	if not pay.sync_slot or pay.sync_slot>db.rules[0].max_party or pay.regional_gap>=cfg.starter or not pay.first_rate or not pay.rank_gap or not pay.capture_rate or pay.capture_rate>100 or pay.repeat_rate>100 or pay.reserve_rate>100 or pay.bonus_cap>100 or pay.above>level_cap:return "冒险计奖参数"
	var gear={}
	for row in db.outfit:
		if row.item in gear or row.item>=db.items.size() or db.items[row.item].category!="装备" or row.cap<db.items[row.item].value or row.percent not in range(1,31):return "装备成长 "+str(row.item)
		gear[row.item]=true
	if gear.size()!=db.items.filter(func(item):return item.category=="装备").size():return "装备缺成长参数"
	var delays={}
	for row in db.mentorship:
		if row.species>=db.spirits.size() or row.basic>=db.skills.size() or row.move>=db.skills.size() or row.level not in range(2,level_cap+1):return "冒险招式范围"
		var s=db.spirits[row.species]
		if s.role not in ["神兽","珍稀"] or db.skills[row.basic].element not in [s.primary,s.secondary] or db.skills[row.basic].power>53:return "冒险招式属性 "+s.name
		if not delays.has(s.id):delays[s.id]=[]
		if row.move in delays[s.id] or row.basic in delays[s.id] or not db.learn.any(func(a):return a.species==s.id and a.move==row.move and a.level==1) or db.learn.any(func(a):return a.species==s.id and a.move==row.basic):return "冒险招式重复 "+s.name
		delays[s.id].append_array([row.move,row.basic])
	for o in db.omens:
		if delays.get(o.species,[]).size()!=4:return "招式成长缺失 "+str(o.species)
	if not cfg.curve or cfg.field_heal>100 or not cfg.rematch_step or cfg.rematch_max>level_cap or cfg.rematch_min>cfg.rematch_max:return "经验与复战参数"
	var field=db.field[0]
	if field.dusk>=1440 or field.dawn>=field.dusk or field.rest_am<field.dawn or field.rest_am>=field.dusk or field.rest_pm<field.dusk or field.rest_pm>=1440:return "昼夜分段"
	if field.cave_grace>=field.cave_limit or field.lower_rate>100 or field.upper_rate>100 or not field.forecast_minutes or not field.minutes_per_second:return "天气与遇敌"
	if field.chest_item>=db.items.size() or field.start_time>=1440 or 1440%field.forecast_minutes:return "宝箱道具或时间"
	if db.errands.size()!=4:return "地区委托"
	for a in db.errands:
		if a.item>=db.items.size() or not a.amount:return a.name+" 委托物品无效"
	if db.stats[0].affinity_min>100 or db.stats[0].affinity_max<100:return "属性边界"
	var combat=db.combat[0]
	if not combat.power_basis or not combat.hit_energy or combat.min_catch>db.campaign[0].ceiling:return "招式与捕捉参数"
	for k in ["paralysis","poison","burn","leech","restore","safe_hp","execute_hp"]:
		if combat[k]>100:return "百分比超界 "+k
	if db.regions.size()!=db.zones.size() or db.biomes.size()!=db.zones.size():return "地区缺失"
	if db.harbor.size()!=db.mailrun[0].origin+db.stations.size()+db.exhibits.size():return "港区数量"
	for room in db.harbor:
		if room.name.is_empty() or room.climate.length()!=int(1440.0/field.forecast_minutes):return "港区名称或天气 "+str(room.id)
		for c in room.climate:
			var allowed="内" if room.id in [1,2,9,10] or room.id>=db.mailrun[0].origin else "洞" if room.id in [4,5,8] else "晴雨风雪雾"
			if c not in allowed:return "港区天气 "+str(room.id)
	for biome in db.biomes+db.harbor:
		for key in biome:
			if key not in ["id","name","climate"] and (biome[key].length()!=6 or not biome[key].is_valid_hex_number()):return "地区调色板 "+key
	for r in db.regions:
		if not r.rank or r.rank>level_cap or r.climate.length()!=int(1440.0/field.forecast_minutes) or r.item>=db.items.size():return "地区参数 "+str(r.id)
		for c in r.climate:
			if c not in "晴雨风雪雾":return "未知天气 "+c
		if r.id>=2 and r.id<db.mailrun[0].origin and (r.tune.length()!=3 or not (r.tune.contains("0") and r.tune.contains("1") and r.tune.contains("2"))):return "遗迹音序 "+r.tune
	if db.starters.size()!=3:return "初始伙伴数量"
	var starters={}
	for a in db.starters:
		if a.species in starters or a.species>=db.spirits.size() or not db.spirits[a.species].evolve:return "初始伙伴 "+a.role
		starters[a.species]=true
	var prefs=db.presentation[0]
	if not prefs.normal_speed or prefs.normal_speed>=prefs.brisk_speed or prefs.brisk_speed>=prefs.fast_speed:return "演出速度"
	if db.residents.size()!=8:return "城镇居民数量"
	for person in db.residents:
		if person.move_ms<=0 or person.period_ms<=person.move_ms:return person.npc+" 步速"
		for color in [person.shirt,person.hair]:
			if color.length()!=6 or not color.is_valid_hex_number():return person.npc+" 调色"
		var walk=[]
		for coord in person.route.split("|"):
			var bits=coord.split(".")
			if bits.size()!=2 or not bits[0].is_valid_int() or not bits[1].is_valid_int():return person.npc+" 路线格式"
			var pos=Vector2i(int(bits[0]),int(bits[1]))
			if not Rect2i(0,0,30,17).has_point(pos):return person.npc+" 路线越界"
			walk.append(pos)
		for i in walk.size():
			if walk[i].distance_squared_to(walk[i-1])!=1:return person.npc+" 路线不连续"
	if db.itinerary.size()!=db.monsoon[0].task+1+db.slopes.size() or db.discoveries.size()!=4:return "旅途手记数量"
	for t in db.itinerary:
		if t.kind=="旅行" and (t.ref>=db.trails.size() or t.name!=db.trails[t.ref].name):return t.name+" 委托索引"
		if t.kind=="航海" and t.ref>=db.voyage.size():return t.name+" 航海奖励"
		if t.kind=="秘境" and t.ref>=db.discoveries.size():return t.name+" 探索奖励"
		if t.kind=="对战" and (t.ref>=db.quests.size() or db.quests[t.ref].condition!="胜印"):return "胜印委托"
	for a in db.discoveries:
		if a.item>=db.items.size() or not a.amount:return a.name+" 秘境物品"
	var roles={}
	for a in db.potential:
		if a.level>level_cap or not a.level or a.role in roles:return a.name+" 潜力分组"
		for equipment in [a.phys_gear,a.magic_gear,a.equal_gear]:
			if equipment>=db.items.size() or db.items[equipment].category!="装备":return a.name+" 推荐装备无效"
		roles[a.role]=1
	for s in db.spirits:
		if not roles.has(s.role):return s.name+" 未知定位"
	var tactics=db.tactics[0]
	for field_name in ["affordable","style_floor","speed_mark","conditional","diversity","priority_bonus","utility","extra_cost","first_bonus","initiative","planning","lethal_bonus","cover_rate","coverage_floor"]:
		if tactics[field_name]>100:return "推荐招式参数错误 "+field_name
	if not tactics.sleep_turns or tactics.late_alt>level_cap or tactics.late_level>=tactics.late_alt:return "战术等级"
	if db.guardians.size()!=3:return "守护者数量"
	for a in db.guardians:
		if a.species>=db.spirits.size() or a.energy>db.rules[0].energy_max:return "守护者 "+a.name
		var options=a.roster.split("|")
		if options.size()!=4:return "守护招式 "+a.name
		var free=false
		for mid in options:
			if not mid.is_valid_int() or int(mid) not in range(db.skills.size()) or options.count(mid)!=1:return a.name+" 招式错误 "+mid
			if not db.skills[int(mid)].cost and db.skills[int(mid)].power:free=true
		if not free:return a.name+" 缺少基础招式"
	var elements={}
	var weather={}
	for climate in db.climates:
		if climate.condition not in ["晴","风","雨","雪","雾","洞"] or climate.condition in weather or climate.percent<100 or climate.percent>150:return "战斗天气 "+climate.condition
		weather[climate.condition]=1
		for element in climate.element:
			if element not in "草火水雷岩风冰毒钢光影星" or element in elements:return "天气属性 "+element
			elements[element]=1
	if elements.size()!=12:return "战斗天气缺少属性"
	var trainer_zones={}
	for t in db.trainers:
		if t.zone>=db.zones.size() or trainer_zones.has(t.zone) or t.item>=db.items.size() or t.level not in range(1,level_cap+1):return t.npc+" 地区或奖励无效"
		trainer_zones[t.zone]=true
		var roster=t.roster.split("|")
		if roster.size()>db.rules[0].max_party:return t.npc+" 队伍过大"
		for id in roster:
			if not id.is_valid_int() or int(id)<0 or int(id)>=db.spirits.size():return t.npc+" 队伍物种 "+id
	for table in ["starting","balls"]:
		var unique={}
		for a in db[table]:
			if a.item>=db.items.size() or unique.has(a.item):return "道具重复或越界 "+table
			unique[a.item]=true
			if table=="balls" and (a.shade.length()!=6 or not a.shade.is_valid_hex_number() or db.items[a.item].category!="收服"):return "收服球外观 "+str(a.item)
			if table=="balls" and a.condition not in ["始终","夜晚","雨","首轮","异常","雾","雪","风","缠斗","低血","新种","白昼","水栖","满能","同属","草木","暗影","火岩","成年","冰星","印记","迅捷","双属"]:return "捕捉条件 "+a.condition
	for item in db.items:
		if item.effect=="技能书" and item.value>=db.skills.size():return item.name+" 引用了未知招式"
	var supplies={}
	var effect_limits={}
	for row in db.remedies:
		if row.item in supplies or row.item>=db.items.size() or db.items[row.item].effect not in ["回复","净化","复苏","全队回复","回能","清愈","护盾"]:return "战斗补给配置"
		var effect=db.items[row.item].effect
		if row.per_effect!=effect_limits.get(effect,row.per_effect) or (row.per_effect and row.per_effect<row.per_battle):return effect+" 的同类补给限额不一致"
		if row.bonus_energy>db.rules[0].energy_max or (row.bonus_energy and effect not in ["复苏","护盾"]):return "附加能量不适用"
		effect_limits[effect]=row.per_effect
		supplies[row.item]=row.per_battle
	for item in db.items:
		if item.effect in ["回复","净化","复苏","全队回复","回能","清愈","护盾"] and item.id not in supplies:return item.name+" 缺少战斗使用配置"
	var trials={}
	var effects=["回春","灼","落潮","速","盾","离","缓","毒","破","净","弱","满能","分流","麻","重生","月茧"]
	for t in db.trials:
		if t.species>=db.spirits.size() or db.spirits[t.species].role!="神兽" or trials.has(t.species):return "神兽试炼索引 "+t.name
		if t.charge_hp<=db.campaign[0].rage or t.charge_hp>=100 or t.answer not in ["异常","破甲","减速","护盾","卸能","抗性","接力"] or t.final_period not in range(2,5) or t.supplies not in range(2,4) or t.dot_scale not in range(1,101):return "试炼阶段 "+t.name
		if t.effect not in effects or (not t.period)!=(t.effect=="重生") or not t.value or t.percent<100 or t.percent>200 or t.energy>db.rules[0].energy_max:return "神兽试炼参数 "+t.name
		if t.element!="-" and t.element not in [db.spirits[t.species].primary,db.spirits[t.species].secondary]:return t.name+" 抗性配置"
		var trial_moves=t.roster.split("|")
		var free_move=false
		var bound=db.omens[t.id]
		if trial_moves.size()!=4 or bound.species!=t.species:return t.name+" 试炼招式数量或顺序"
		for mid in trial_moves:
			if not mid.is_valid_int() or trial_moves.count(mid)>1 or not db.learn.any(func(link):return link.species==t.species and link.move==int(mid) and link.level<=bound.level):return t.name+" 非法招式 "+mid
			var move=db.skills[int(mid)]
			if not move.cost and move.power:free_move=true
		if not free_move:return t.name+" 无免费攻击"
		trials[t.species]=true
	if trials.size()!=db.spirits.filter(func(s):return s.role=="神兽").size():return "神兽试炼数量"
	var know={}
	for w in db.witnesses:
		if w.condition in know:return "异闻见证人重复"
		for color in [w.hair,w.shirt]:
			if color.length()!=6 or not color.is_valid_hex_number():return w.npc+" 调色"
		know[w.condition]=w.npc
	var used_sites={}
	var field_data=JSON.parse_string(FileAccess.get_file_as_string("res://data/fields.json"))
	for o in db.omens:
		if o.zone<2 or o.zone>=db.regions.size() or o.condition not in ["夜晚","白天"] and not db.regions[o.zone].climate.contains(o.condition):return "无法触发的异闻 "+str(o.id)
		if o.condition not in know or not o.ending:return "异闻叙事缺失 "+o.name
		var point=Vector3i(o.zone,o.x,o.y)
		if not Rect2i(1,1,28,15).has_point(Vector2i(o.x,o.y)) or point in used_sites or field_data[o.zone-2].grid[o.y][o.x]!=".":return "异闻地点冲突 "+o.name
		used_sites[point]=true
	return ""

func audio_tables():
	if db.mixer.size()!=1:return "混音表行数"
	var mix=db.mixer[0]
	if mix.probe_ms<250 or mix.cache_size not in range(2,17):return "音频探测与缓存"
	if mix.voices not in range(1,17) or mix.levels not in range(1,21) or mix.attack_cue>100:return "音量档位"
	if not mix.tone_peak or mix.tone_peak>127 or mix.pitch_rate<8000 or not mix.tone_ms or not mix.action_ms:return "提示音参数"
	if not mix.weather_ms or not mix.fade_ms or not mix.fade_to_menu or not mix.preview_ms:return "淡入淡出时间"
	for k in ["default_music","default_fx","default_air"]:
		if mix[k]>mix.levels:return "初始音量 "+k
	for k in ["theme","wild","trainer","guardian","trial"]:
		if mix[k]>=db.scores.size():return "配乐缺失 "+k
	if db.soundscape.size()!=db.zones.size() or db.soundscape.size()!=db.harbor.size():return "场景音乐数量"
	var sources={}
	var ambience=["-"]
	var skills=[]
	for table in [db.scores,db.sounds]:
		for entry in table:
			var key=entry.source
			if not key.is_valid_identifier() or sources.has(key) or not FileAccess.file_exists("res://music/"+key+".wav"):return "音频文件 "+key
			if entry.trim>60:return "混音增益 "+key
			sources[key]=true
			if entry.has("bpm"):
				if not FileAccess.file_exists("res://assets/panoramas/scene-%02d.png"%entry.cover):return "唱片封面 "+key
				if entry.bpm not in range(40,241) or entry.root not in range(24,97) or entry.meter not in [3,4]:return "节拍 "+key
			else:
				if entry.kind not in ["环境","提示","战斗"] or entry.duration_ms<30:return "音效分类 "+key
				if entry.kind=="环境":ambience.append(key)
				if entry.kind=="战斗":skills.append(entry.name)
	for s in "无草火水雷岩风冰毒钢光影星":
		if s not in skills:return "技能音效缺失 "+s
	for row in db.soundscape:
		for k in ["land_day","land_night","room_day","room_night"]:
			if row[k]>=db.scores.size():return "场景缺少乐曲 "+str(row.id)
		if row.land_air not in ambience or row.room_air not in ambience:return "场景环境音错误 "+str(row.id)
	return ""

func _initialize():
	var err=build()
	if err==null or err!="":
		printerr("校验失败 ",err)
		quit(1)
		return
	var out=ProjectSettings.globalize_path("res://data/balance.json")
	var data=JSON.stringify(db)
	var current=FileAccess.file_exists(out) and FileAccess.get_file_as_string(out)==data
	if "--check" in OS.get_cmdline_user_args():
		if not current:
			printerr("数据库与源表不一致，请先运行更新数据.cmd")
			quit(1)
			return
	elif not current:
		var temp=out+".tmp"
		var run=OS.get_environment("WINDBELL_RUN_ID")
		if not run.is_empty():
			var stage="res://tests/.runs/wb-"+run+"/"
			if run.length()!=32 or not run.is_valid_hex_number(false) or not FileAccess.file_exists(stage+".windbell-run"):
				quit(1)
				return
			temp=ProjectSettings.globalize_path(stage+"balance.json.tmp")
		var f=FileAccess.open(temp,FileAccess.WRITE)
		if not f:
			quit(1)
			return
		f.store_string(data)
		f.flush()
		var ok=f.get_error()==OK
		f.close()
		if not ok or DirAccess.rename_absolute(temp,out)!=OK:
			quit(1)
			return
	print("PASS ",db.spirits.size()," species / ",db.skills.size()," skills / ",db.learn.size()," links")
	quit(0)
