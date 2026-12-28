extends RefCounted
# The notes form cyclic rows. Each beat must add up to the conductor's
# number. Identical unison notes still count separately.
static func voices(row):
	return [row.lead_line,row.middle_line]+([row.low_line] if row.low_line.count(".")!=row.low_line.length() else [])

static func initial(row):
	return [int(row.initial[0]),int(row.initial[1]),int(row.initial[2])]

static func value(line,index,shift):
	var ch=line[posmod(index+shift,line.length())]
	return 0 if ch=="." else int(ch)

static func total(lines,phase,index):
	var n=0
	for i in lines.size():n+=value(lines[i],index,phase[i])
	return n

static func matches(lines,phase):
	var target=[0,0,0]
	for k in lines[0].length():
		if total(lines,phase,k)!=total(lines,target,k):return false
	return true

static func step(phase,index,amount,width):
	var result=phase.duplicate()
	result[index]=posmod(result[index]+amount,width)
	return result

static func valid_phase(row,phase):
	if not phase is Array or phase.size()!=3:return false
	for i in 3:
		if not phase[i] is int or phase[i] not in range(row.lead_line.length()):return false
	return voices(row).size()==3 or phase[2]==0

static func valid(row):
	var n=row.lead_line.length()
	var lines=voices(row)
	if n not in range(6,13) or row.initial.length()!=3 or not row.initial.is_valid_int():return false
	if row.low_line.length()!=n:return false
	for line in lines:
		if line.length()!=n or line==line[0].repeat(n):return false
		for ch in line:
			if ch not in ".123":return false
	var start=initial(row)
	if not valid_phase(row,start) or matches(lines,start):return false
	# Validate uniqueness once, at build time. The in-game hint can then
	# move toward the written score without ever undoing a correct voice.
	for a in n:
		for b in n:
			for c in (n if lines.size()==3 else 1):
				if (a or b or c) and matches(lines,[a,b,c]):return false
	return true
