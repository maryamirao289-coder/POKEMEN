extends RefCounted
static func add(out,key,label,x,y,w,h=23):
	out.append([Rect2(x,y,w,h),key,label])

static func buttons(s):
	var out=[]
	var n=s.net
	match s.page:
		"web_gate":
			add(out,"hostfield","",35,80,310,26)
			add(out,"paste_net","粘贴",349,80,46,26)
			add(out,"empty","清空",399,80,46,26)
			add(out,"saved","已存地址",363,48,82,24)
			add(out,"avatar","选择头像",88,120,81)
			add(out,"local_test","本机一号",304,120,69)
			add(out,"local_guest","本机二号",377,120,68)
			add(out,"back","Esc  返回",35,214,101,26)
			add(out,"practice","离线排位演练",144,214,114,26)
			add(out,"signin","连接并加入" if n.invited else "连接服务器",267,212,178,30)
		"web_hosts":
			var first=s.tab*n.PAGE_ROWS
			for i in mini(n.PAGE_ROWS,n.sites.size()-first):
				add(out,"address"+str(first+i),"",16,55+i*30,448,28)
			add(out,"back","返回连接页",16,233,109,25)
			if n.sites.size()>n.PAGE_ROWS:
				add(out,"sites_prev","上页",326,233,65,25)
				add(out,"sites_next","下页",399,233,65,25)
		"web_sign":add(out,"back","取消连接",180,169,120)
		"web_hall":
			add(out,"career","我的赛季",14,44,159,176)
			for i in 6:
				add(out,["ranked","casual","friend","join_code","board","web_help"][i],["排位赛","快速对战","创建好友房","输入房间码","赛季排行","比赛规则"][i],184+i%2*143,46+i/2*55,138,50)
			add(out,"back","切换服务器",15,231,107)
			add(out,"refresh","刷新",396,231,69)
		"web_join":
			add(out,"codefield","",110,101,152,34)
			add(out,"paste_net","粘贴",266,101,50,34)
			add(out,"empty","清空",320,101,50,34)
			add(out,"back","返回",110,175,91,27)
			add(out,"enter_code","加入好友房",205,175,165,27)
		"web_code":
			add(out,"copy_invite","复制完整邀请",109,151,140,26)
			add(out,"copy_code","只复制房间码",253,151,118,26)
			add(out,"back","关闭房间",178,217,124)
		"web_queue":add(out,"back","取消匹配",178,212,124)
		"web_ban":
			for i in s.rules.registered():add(out,"ban"+str(i),"",12+i%3*153,59+i/3*65,149,61)
			add(out,"leave","认输" if s.web() else "离开",14,233,70)
			add(out,"voted","R   确认禁选",330,231,134,27)
		"web_wait":
			add(out,"leave","离开" if n.model.phase=="build" else "认输",178,196,124)
		"web_end":
			add(out,"back","返回大厅",36,223,107,26)
			if s.fight:add(out,"log","末局战报",148,223,98,26)
			if n.model.rematch and not s.locked:
				add(out,"rematch","同意再战" if s.remote_ready else "再约一场",299,221,145,30)
		"web_board":
			add(out,"back","返回大厅",12,236,90)
			add(out,"refresh","刷新",106,236,62)
			add(out,"career","我的赛季",172,236,91)
			if n.board.size()>6:
				add(out,"board_prev","上页",330,236,65)
				add(out,"board_next","下页",399,236,65)
		"web_history":
			add(out,"back","赛季排行",12,236,90)
			add(out,"refresh","刷新",106,236,62)
			var start=s.tab*n.PAGE_ROWS
			for i in mini(n.PAGE_ROWS,n.recent.size()-start):
				add(out,"season"+str(start+i),"",13,108+i*24,454,22)
			if n.recent.size()>n.PAGE_ROWS:
				add(out,"recent_prev","上页",330,236,65)
				add(out,"recent_next","下页",399,236,65)
		"web_info":add(out,"back","返回大厅",171,232,138,24)
	return out
