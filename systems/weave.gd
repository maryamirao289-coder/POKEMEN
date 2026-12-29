extends RefCounted
# A loom stores one cardinal move string per shuttle. Endpoints are fixed
# even for an unfinished thread, so it cannot strand another shuttle.
const FROM="ABCD"
const TO="abcd"
const DIRS="URDL"
const DELTA=[Vector2i.UP,Vector2i.RIGHT,Vector2i.DOWN,Vector2i.LEFT]

static func point(id,n):
	return Vector2i(id%n,id/n)

static func initial(row):
	var moves=[]
	for k in row.lengths.split("|").size():moves.append("")
	return moves

static func limit(row,k):return int(row.lengths.split("|")[k])

static func path(row,k,moves):
	var cells=[point(row.pattern.find(FROM[k]),row.width)]
	for ch in moves:cells.append(cells.back()+DELTA[DIRS.find(ch)])
	return cells

static func issue(row,moves):
	var occupied={}
	var n=row.width
	var lengths=row.lengths.split("|")
	if not moves is Array or moves.size()!=lengths.size():return "线轴数量不符"
	for k in moves.size():
		if not moves[k] is String:return "织线记录损坏"
		var left=int(lengths[k])
		if moves[k].length()>left:return "步数已用完"
		var p=point(row.pattern.find(FROM[k]),n)
		var end=point(row.pattern.find(TO[k]),n)
		for ch in moves[k]:
			var direction=DIRS.find(ch)
			if direction<0:return "方向无效"
			p+=DELTA[direction]
			left-=1
			if not Rect2i(0,0,n,n).has_point(p):return "已经到边缘了"
			if p in occupied:return "线不能交叉"
			var tile=row.pattern[p.y*n+p.x]
			if tile=="#":return "石头挡住了路"
			if tile not in [".",TO[k]]:return "这里是别的线头"
			if p==end and left:return "还要再绕 %d 步"%left
			var gap=(p-end).abs()
			if gap.x+gap.y>left:return "剩余步数不够了"
			occupied[p]=true
	return ""

static func solved(row,moves):
	if issue(row,moves):return false
	for k in moves.size():
		if moves[k].length()!=limit(row,k):return false
	return true

# Build-time check. Enumerate the options per pair, then prune overlaps
# with 49-bit masks. Count only until ambiguity is established.
static func options(row,p,end,left,mask,paths):
	var gap=(p-end).abs()
	var distance=gap.x+gap.y
	if distance>left or (left-distance)%2:return
	if p==end:
		if not left:paths.append(mask)
		return
	var n=row.width
	for d in DELTA:
		var q=p+d
		if not Rect2i(0,0,n,n).has_point(q):continue
		var index=q.y*n+q.x
		if mask&(1<<index) or (q!=end and row.pattern[index]!="."):continue
		options(row,q,end,left-1,mask|(1<<index),paths)

static func combinations(pairs,index,used):
	if index>=pairs.size():return 1
	var count=0
	for mask in pairs[index]:
		if used&mask:continue
		count+=combinations(pairs,index+1,used|mask)
		if count>1:break
	return count

static func valid(row):
	var n=row.width
	if n not in range(4,8) or row.pattern.length()!=n*n:return false
	var lengths=row.lengths.split("|")
	if lengths.size() not in [2,3,4]:return false
	var allowed=".#"+FROM.left(lengths.size())+TO.left(lengths.size())
	for ch in row.pattern:
		if ch not in allowed:return false
	for k in lengths.size():
		if not lengths[k].is_valid_int() or int(lengths[k]) not in range(1,12):return false
		if row.pattern.count(FROM[k])!=1 or row.pattern.count(TO[k])!=1:return false
	if not solved(row,Array(row.solution.split("|"))):return false
	var pairs=[]
	for k in lengths.size():
		var paths=[]
		options(row,point(row.pattern.find(FROM[k]),n),point(row.pattern.find(TO[k]),n),int(lengths[k]),0,paths)
		pairs.append(paths)
	pairs.sort_custom(func(a,b):return a.size()<b.size())
	return combinations(pairs,0,0)==1
