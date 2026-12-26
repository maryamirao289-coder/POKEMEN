extends RefCounted
# Rectangles are expressed in logical 480 × 270 coordinates, never pixels
# of the operating-system window. Both pointer input and drawing use them.
const ATLAS_BASE=Rect2(7,6,72,29)
const ATLAS_RAIL=Rect2(165,6,77,29)
const ATLAS_MAIL=Rect2(80,6,83,29)
const ATLAS_GO=Rect2(11,226,458,22)
const PICK_SUGGEST=Rect2(274,20,126,25)
const RESTRAINT=Rect2(9,56,79,20)
const INFO=Rect2(165,150,93,22)
const PURIFY=Rect2(165,126,93,22)
const TURN_KEYS=[KEY_1,KEY_2,KEY_3,KEY_4,KEY_Q,KEY_H,KEY_B,KEY_X]
const TURN_LABELS=["1","2","3","4","Q","H","B","X"]
static func battle(index):return Rect2(7+index%4*117,211+index/4*27,114,25)
const PICK_COUNT=6
const PICK_PREV=Rect2(180,21,24,23)
const PICK_NEXT=Rect2(245,21,24,23)
static func selector(index):return Rect2(82,48+index*29,316,27)
static func title(index):return Rect2(256,76+index*35,192,30)
static func option(index):return Rect2(250,51+index*26,204,24)
static func starter(index):return Rect2(42+index*136,67,124,155)

const FIRST_MATERIAL=Rect2(190,119,125,45)
const SECOND_MATERIAL=Rect2(320,119,130,45)
const FILTER=Rect2(105,15,87,23)
const SECONDARY=Rect2(195,15,85,23)
const CLOSE=Rect2(409,15,53,23)
const PREV_UNIT=Rect2(190,126,22,38)
const NEXT_UNIT=Rect2(427,126,22,38)
const DECREMENT=Rect2(344,88,22,26)
const INCREMENT=Rect2(426,88,22,26)
const DISCOVER=Rect2(189,52,100,94)
const RANGE_BUTTON=Rect2(289,113,161,23)
const PIN=Rect2(290,48,158,23)
const TEAM_BOX=Rect2(279,14,68,24)
const INDEX=Rect2(280,14,49,24)
const INDEX_CLEAR=Rect2(273,58,44,24)
const INDEX_CLOSE=Rect2(280,30,39,23)
const FOLIO_OPEN=Rect2(382,192,72,26)
static func numpad(i):return Rect2(161+i%3*54,115+i/3*28,50,25)
static func folio_key(i):return Rect2(21+i*74,228,70,22)
static func folio_book(i):return Rect2(242,84+i*13,212,13)
const MODAL_OK=Rect2(111,211,125,26)
const MODAL_NO=Rect2(244,211,125,26)
static func row(i):return Rect2(19,51+i*24,157,24)
static func action(i,count):
	var w=floori(264.0/count)
	return Rect2(189+i*w,194,w-3,26)
static func slot(i):return Rect2(190+132*(i%2),74+i/2*32,129,30)
static func habitat(i):return Rect2(189+i%2*132,86+i/2*21,130,20)
static func swap(i):return Rect2(96,50+i*26,288,25)
static func learn(i):return Rect2(84,51+i*19,312,19)

const TASK_PAGE=Rect2(192,6,117,24)
const TASK_CLOSE=Rect2(405,6,63,24)
const TASK_GO=Rect2(212,187,240,27)
const TASK_CLAIM=Rect2(315,6,84,24)
const DIALOG_BACK=Rect2(36,225,80,23)
const DIALOG_CLOSE=Rect2(365,225,82,23)
const DIALOG_NEXT=Rect2(240,225,117,23)
const TUNE_CLOSE=Rect2(352,53,59,23)
const TUNE_UNDO=Rect2(75,184,57,22)
static func task(i):return Rect2(17,36+i*20,182,20)
static func log_tab(i):return Rect2(17+i*64,40,62,22)
static func letter(i):return Rect2(19,67+i*18,130,17)
const LETTER_READ=Rect2(319,183,130,24)
const LETTER_JOB=Rect2(163,183,145,24)
static func log_button(i):return Rect2(20+i*110,225,106,25)
static func tone(i):return Rect2(99+i*96,95,89,49)

const MYTH_FILTER=Rect2(105,5,103,24)
const MYTH_PREV=Rect2(216,6,45,24)
const MYTH_NEXT=Rect2(352,6,47,24)
const MYTH_WAIT=Rect2(212,190,91,30)
const MYTH_GO=Rect2(309,190,145,30)
const MYTH_PIN=Rect2(382,42,69,21)
static func myth(i):return Rect2(19,42+i*20,180,20)

const HUD_PLACE=Rect2(4,4,81,22)
const HUD_LEAD=Rect2(85,4,166,22)
const HUD_PARTY=Rect2(254,4,68,22)
const HUD_COINS=Rect2(322,4,59,22)
const HUD_TIME=Rect2(381,4,95,22)
const HUD_TRACK=Rect2(4,28,164,20)
const HUD_TASK=Rect2(169,28,43,20)
const HUD_MYTH=Rect2(213,28,46,20)
const HUD_QUIET=Rect2(264,28,49,20)
const HUD_REST=Rect2(314,28,43,20)
const HUD_ATLAS=Rect2(359,28,54,20)
const HUD_MINI=Rect2(414,28,62,20)
const RADAR=Rect2(380,48,90,51)
static func radar(g):
	if g.zone>=g.db.mail.origin and not g.realm.room:
		# Keep a fixed berth over open water. Move aside near the player.
		var left=g.zone>=g.db.rail.origin or g.zone in [14,15,16,17,19,21]
		if g.pos.y<=5:
			if g.pos.x<=7:left=false
			elif g.pos.x>=22:left=true
		return Rect2(9,72 if g.records.pin>=0 else 51,90,51) if left else Rect2(380,51,90,51)
	if g.realm.room>=3 and g.pos.x>=21 and g.pos.y<=6:
		return Rect2(10,72 if g.records.pin>=0 else 48,90,51)
	return RADAR
const HUD_FOCUS=Rect2(157,218,166,23)
const HUD_PIN=Rect2(4,50,123,20)
static func dock(i):
	var x=i*53
	return Rect2(x,244,56 if i==8 else 53,26)

const AUDIO_BUTTON=Rect2(13,235,112,24)
const STYLE_BUTTON=Rect2(129,235,97,24)
const LISTEN_CLOSE=Rect2(390,13,67,22)
const LISTEN_PAGE=7
const LISTEN_PREV=Rect2(251,216,47,20)
const LISTEN_NEXT=Rect2(404,216,47,20)
const LISTEN_AUTO=Rect2(28,216,82,20)
const LISTEN_RESET=Rect2(118,216,100,20)
static func disc(i):return Rect2(250,47+i*23,202,21)
static func slider(i):return Rect2(28,144+i*22,191,20)

const MYTH_PREPARE=Rect2(364,228,90,26)
const DIALOG_PREPARE=Rect2(120,226,112,23)
const PREP_CLOSE=Rect2(397,6,71,24)
const PREP_PREV=Rect2(262,6,38,24)
const PREP_NEXT=Rect2(350,6,38,24)
const PREP_ACCEPT=Rect2(339,230,121,25)
static func prep_slot(i):return Rect2(207,64+i*25,252,24)
