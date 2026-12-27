extends RefCounted
# A cell is unknown (.), ink (#) or crossed out (x). Only ink affects the answer.
static func line(board,n,i):
	var row=""
	for j in n:row+=board[i*n+j if i<n else j*n+i-n]
	return row

static func runs(line_text):
	var lengths=[]
	var n=0
	for ch in line_text+".":
		if ch=="#":n+=1
		elif n>0:
			lengths.append(n)
			n=0
	if not lengths:lengths.append(0)
	return lengths

static func candidates(pattern):
	var goal=runs(pattern)
	var options=[]
	for bits in (1<<pattern.length()):
		var item=""
		for x in pattern.length():item+="#" if bits&(1<<x) else "x"
		if runs(item)==goal:options.append(item)
	return options

static func fit(options,marks):
	return options.filter(func(choice):
		for i in marks.length():
			if marks[i]!="." and choice[i]!=marks[i]:return false
		return true)

static func possible(puzzle):
	var options=[]
	for i in puzzle.width*2:options.append(candidates(line(puzzle.pattern,puzzle.width,i)))
	return options

static func solved(puzzle,board):
	return board.replace("x",".")==puzzle.pattern

# A field report must be unambiguous using row/column deductions alone.
# The same deduction is used to highlight one justified hint during play.
static func deduction(n,options,board):
	for line_index in 2*n:
		var marks=line(board,n,line_index)
		var pool=fit(options[line_index],marks)
		if not pool:continue
		for i in n:
			if marks[i]!=".":continue
			var value=pool[0][i]
			if pool.all(func(candidate):return candidate[i]==value):
				var pos=line_index*n+i if line_index<n else i*n+line_index-n
				return [pos,value,line_index]
	return []

static func valid(puzzle):
	var n=puzzle.width
	if n<4 or n>8 or puzzle.pattern.length()!=n*n or "#" not in puzzle.pattern or "." not in puzzle.pattern:return false
	for c in puzzle.pattern:
		if c not in "#.":return false
	var options=possible(puzzle)
	var board=".".repeat(n*n)
	for step in n*n:
		var next=deduction(n,options,board)
		if not next:return false
		board[next[0]]=next[1]
	return solved(puzzle,board)
