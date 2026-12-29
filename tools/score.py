"""Render the Windbell island score and its environmental sounds.

Run python tools/score.py [--only name ...] from a Windows checkout.
Only numpy and scipy are needed. All notes, waves and noises originate here.
The four original tunes are still reproduced by tools/compose.py.
"""
import argparse
import csv
import math
import wave
from pathlib import Path
import numpy as np
from scipy.signal import butter, sosfilt

BASE = Path(__file__).resolve().parents[1]
OUT = BASE / 'music'
RATE = 22050
TAU = 2 * np.pi

SCALES = dict(ion=(0, 2, 4, 5, 7, 9, 11), lyd=(0, 2, 4, 6, 7, 9, 11),
              dor=(0, 2, 3, 5, 7, 9, 10), min=(0, 2, 3, 5, 7, 8, 10),
              har=(0, 2, 3, 5, 7, 8, 11), mix=(0, 2, 4, 5, 7, 9, 10))


def table(name):
    with (BASE / 'design' / (name + '.csv')).open(encoding='utf-8-sig') as f:
        return list(csv.DictReader(f))


def seconds(dur):
    return np.arange(max(2, round(RATE * dur))) / RATE


def adsr(t, attack=.006, release=.04, decay=1.0):
    return (np.minimum(1, t / attack) * np.minimum(1, (t[-1] - t) / release)
            * np.exp(-t * decay))


def band(samples, low, high):
    sos = butter(2, [low, high], fs=RATE, btype='bandpass', output='sos')
    return sosfilt(sos, samples)


def place(target, index, data, loop=True):
    if loop:
        index %= len(target)
    count = min(len(data), len(target) - index)
    if count <= 0:
        return
    target[index:index+count] += data[:count]
    if loop and count < len(data):
        target[:len(data)-count] += data[count:]


def write(key, samples, target=.145, trim=True):
    out = samples - np.mean(samples)
    if trim:
        fade = round(.012 * RATE)
        out[:fade] *= np.linspace(0, 1, fade)
        out[-fade:] *= np.linspace(1, 0, fade)
    raw = np.sqrt(np.mean(out * out))
    assert .00001 < raw < 5 and np.isfinite(out).all()
    out = np.tanh(out * (target / raw) * 1.21) / 1.13
    with wave.open(str(OUT / (key + '.wav')), 'wb') as f:
        f.setparams((1, 2, RATE, 0, 'NONE', 'NONE'))
        f.writeframes(np.rint(out * 32767).astype('<i2').tobytes())
    print('%-12s %5.1fs  RMS %5.1f dB   peak %5.1f dB' %
          (key, len(out)/RATE, 10*math.log10(np.mean(out*out)), 20*math.log10(max(abs(out)))))


def pitch(midi):
    return 440 * 2.0 ** ((midi - 69) / 12)


def synth(key, midi, dur, rng):
    t = seconds(dur)
    p = TAU * pitch(midi) * t
    a, rel, fade = .009, .045, .65
    if key in ('flute', 'brass', 'whistle', 'reed', 'hollow'):
        p += np.sin(t * TAU * 5.4) * np.minimum(1, t / .3) * .115
        p += np.exp(-100 * t) * .62
    x = np.sin(p)
    if key == 'bass':
        x += .4*np.sin(2*p) + .17*np.sin(3*p) + .08*np.sin(4*p)
        fade = 1.45
    elif key == 'pad':
        x += .53*np.sin(1.004*p) + .12*np.sin(2*p)
        a, rel, fade = .18, .24, .22
    elif key == 'glass':
        x += .28*np.sin(2.003*p)*np.exp(-2*t) + .07*np.sin(5.006*p)*np.exp(-7*t)
        x += .21*np.sin(.5*p)
        a, rel, fade = .012, .26, 1.9
    elif key == 'bell':
        x += .33*np.sin(2.998*p)*np.exp(-3*t) + .14*np.sin(4.007*p)*np.exp(-5*t)
        x += .09*np.sin(2.012*p)*np.exp(-4*t)
        rel, fade = .23, 2.2
    elif key == 'drop':
        x = np.sin(p + .88*np.sin(2.004*p)*np.exp(-19*t)) + .19*np.sin(1.99*p)
        a, rel, fade = .004, .16, 3.8
    elif key == 'mallet':
        x += (.5*np.sin(2*p) + .21*np.sin(3.997*p))*np.exp(-11*t)
        a, rel, fade = .003, .12, 4.6
    elif key == 'flute':
        x += .18*np.sin(2*p) + .055*np.sin(3*p) + .026*rng.normal(size=len(p))*np.exp(-5*t)
        a, rel, fade = .034, .06, .38
    elif key == 'hollow':
        x += .24*np.sin(3*p) + .45*np.sin(.5*p)
        a, rel, fade = .07, .18, .67
    elif key == 'whistle':
        x += .12*np.sin(2*p) + .045*np.sin(4*p)
        a, rel = .018, .069
    elif key == 'reed':
        x += .24*np.sin(2*p) + .29*np.sin(3*p) + .11*np.sin(5*p)
        a, rel = .021, .054
    elif key == 'square':
        x += .32*np.sin(3*p) + .16*np.sin(5*p) + .10*np.sin(7*p) + .26*np.sin(.5*p)
    elif key == 'brass':
        x += (.43*np.sin(2*p) + .26*np.sin(3*p) + .16*np.sin(4*p)) * (.6+.4*np.exp(-6*t))
        x += .36*np.sin(.501*p)
        a = .024
    elif key == 'pluck':
        x = np.sin(p+.55*np.sin(2*p)*np.exp(-14*t)) + .17*np.sin(3*p)
        a, rel, fade = .004, .09, 4.2
    return x * adsr(t, a, rel, fade)


def beat_sample(name, rng):
    if name == 'kick':
        t = seconds(.28)
        return np.sin(TAU*(53*t + 1.65*(1-np.exp(-31*t)))) * adsr(t,.002,.035,17)
    if name == 'snare':
        t = seconds(.225)
        return (band(rng.normal(size=len(t)),560,4800) + .24*np.sin(TAU*212*t)) * adsr(t,.002,.02,24)
    if name == 'wood':
        t = seconds(.115)
        return (.56*np.sin(TAU*588*t) + .42*np.sin(TAU*834*t) + .16*rng.normal(size=len(t)))*adsr(t,.001,.022,57)
    t = seconds(.11)
    return band(rng.normal(size=len(t)),4400,7800) * adsr(t,.001,.016,42)


def render(row):
    key, pat = row['source'], row['pattern']
    mode = SCALES[row['scale']]
    m, bpm, root = int(row['meter']), int(row['bpm']), int(row['root'])
    rng = np.random.default_rng(int(row['id'])+1427)
    chords, motif = BOOK[key]
    chords, motif = chords.replace(' ', ''), motif.split()
    assert len(chords)==len(motif)==16 and all(len(x)==2*m for x in motif), key
    bars = list(range(16)) + list(range(8)) + list(range(8, 16))
    pulse = 60 / bpm
    line = np.zeros(round(pulse * m * len(bars) * RATE))
    backing = np.zeros_like(line)
    drums = np.zeros_like(line)
    inst = row['voice']
    fast = pat in ('march', 'gallop', 'chase', 'climb', 'sail', 'dance', 'storm')
    fight = pat in ('chase', 'storm')
    gentle = pat in ('cave', 'mist', 'soft')
    groove = pat in ('skip', 'swing', 'dance')
    swing = .093 if groove else 0
    bank = {}

    def note(track, beat, degree, length, gain, voice, octaves=0):
        mid = root + 12*(degree//7+octaves) + mode[degree%7]
        data = (voice,mid,round(length,3))
        if data not in bank:
            bank[data] = synth(voice,mid,length*pulse,rng)
        place(track, round(beat*pulse*RATE), bank[data]*gain)

    kit = {k:beat_sample(k,rng) for k in ('kick','snare','wood','hat')}

    def drum(beat, what, gain):
        place(drums, round(beat*pulse*RATE), kit[what]*gain)

    # Variations on the answering phrase change orchestration, harmony and
    # register. A lighter second statement leaves air before the final eight.
    for bar, phrase in enumerate(bars):
        head = bar*m
        part = bar//8
        c = int(chords[phrase])-1
        tune = motif[phrase]
        voice = inst
        if part==2:
            voice = {'glass':'flute','hollow':'glass','bell':'drop',
                     'mallet':'whistle','brass':'square','square':'brass',
                     'reed':'mallet','whistle':'reed'}.get(inst,'bell')
        for i, ch in enumerate(tune):
            if ch in '._':
                continue
            k = int(ch, 16)-1
            beat = head + i*.5 + (swing if i%2 else 0)
            ties = len(tune[i+1:])-len(tune[i+1:].lstrip('_'))
            length = (.45 if not i%2 else .415-swing)+ties*.5
            gain = .19 if i%2==0 else .153
            if voice in ('bell','drop','mallet','glass'):
                length += .32
                gain *= 1.13
            note(line, beat, k, length, gain, voice)
            if fight and i in (0,4):
                note(line, beat, k, length, gain*.33, 'square', -1)
            if part==3 and i%2==0 and c in (0,1,3,4,5):
                note(line, beat, k-2, length*.95, gain*.28, 'flute')

        if gentle or part in (1,3):
            for d in (0,2,4):
                note(backing,head,c+d,m+.22,.030 if gentle else .024,'pad',-1)
        cycle = ([0,4,7,9,7,4,2,4] if gentle else
                 [0,4,2,7,4,2,7,9] if fast else [0,2,4,7,2,4,7,4])
        if bar%2:
            cycle = [0,4,2,4,7,9,4,2] if m==4 else [0,4,2,7,4,2]
        for i in range(2*m):
            if gentle and i%3==2 or part==2 and i%2==1 and not fight:
                continue
            off = i*.5 + (swing if i%2 else 0)
            harp = 'glass' if gentle else 'mallet' if inst in ('reed','brass') else 'pluck'
            note(backing, head+off, c+cycle[i], .72 if gentle else .54,
                 (.045 if gentle else .082)*(.78 if i%2 else 1), harp, -1)
        # Bass voices use the closest useful inversion.
        bass = c if c>=2 or root>=60 else c+7
        if fast:
            for i in range(m):
                note(backing,head+i,bass+(4 if i==m-2 else 0),.78,.158,'bass',-2)
                if fight and (i==0 or i==m-1):
                    note(backing,head+i+.5,bass,.29,.096,'bass',-1)
        else:
            note(backing,head,bass,m*.62,.13 if gentle else .15,'bass',-2)
            if not gentle or part%2:
                note(backing,head+m-1,bass+4,.91,.115,'bass',-2)
        if not gentle and (part!=2 or fight):
            drum(head,'kick',.21 if fast else .14)
            if fast:
                drum(head+(1.5 if m==3 else 2.5),'kick',.16)
            for i in range(2*m):
                beat = head+i*.5+(swing if i%2 else 0)
                if i%2 or fast:
                    drum(beat,'hat',.035 if i%2 else .021)
                if (i==2 or i==6) and m==4 or m==3 and i==4:
                    drum(beat,'snare' if fast else 'wood',.088 if fast else .06)
                elif i==3 and groove:
                    drum(beat,'wood',.042)
                if bar%8==7 and i>=2*m-3 and fast:
                    drum(beat,'snare',.06+.012*(i%3))
        if part==2:
            note(line,head+.02,c+4,1.46,.046,'glass',1 if c<3 else 0)
            note(line,head+m-1,c+2,1.22,.039,'drop',1)

    # Delayed notes wrap across the very same downbeat as the score.
    echo = np.zeros_like(line)
    for delay,level in ((.75,.15),(1.5,.06),(2.25,.032)):
        echo += np.roll(line,round(delay*pulse*RATE))*level*(1.55 if gentle else 1.0)
    mix = line + backing + drums + echo
    for delay, level in ((.061,.055),(.093,.042),(.159,.026)):
        mix += np.roll(line+backing,round(delay*RATE))*level
    write(key,mix,.13 if gentle else .15,False)


# Original phrases. 1 is the tonic, 8 its octave. Every cell is an
# eighth note. Dot separates breaths and _ ties into the previous note.
#    melody       chords
BOOK = {
'mooring': ('14253561 46251351', """
3.3.58 6_48.6 4_29.4 5__27. 7.5.35 9_72.5 a_86.3 5___..
6.48.6 a_68.a 9_642_ 7___52 8.53.8 7_35.b 9_752_ 1___.3
"""),
'resin': ('16431521 43627541', """
1_358. 6_38__ 4.68.4 3___5. 8_531_ 7_92__ 6.42.4 3___..
4_6a8. b_75__ a.86.3 9___6. 7_247_ 9_75__ 6.84.6 1___..
"""),
'stalactite': ('12643571 64273521', """
1___5..3 2_4.9___ 6_.83_6. 4___8___ 7_3.5___ 9__5.2__ 7_4.2_.7 8_____..
a___6..3 8_4.6___ 9_.46_2. 7___2___ 5_3.b___ 9__7.5__ 4_2.6_.4 1_____..
"""),
'foundry': ('15142651 43652751', """
1.351.58 7.52.7__ 8.53.531 4.86.4__ 2.469.42 6.38.a__ 7.252.57 8_535.3.
4.68a.86 5.37.b__ 6.38.a86 9.75.2__ 4.246.49 7.42.7__ 9.752.57 1_351.5.
"""),
'sonar': ('16254351 41623541', """
1__5.8 a___6. 4.6_2_ 5____. 4__6.8 7___5. 9.2_7_ 8____.
6__8.a 8___5. a.3_6_ 9____. 7__5.3 2___5. 4.8_6_ 1____.
"""),
'aurora': ('14256351 46125341', """
3_5_8__5 6_8.a_64 2_469_6. 7___5_2_ 6_8_a__8 b_7.5_37 9_752_7. 8___..35
4_6_8__6 a_8.6_38 b_853_5. 9___4_6_ 7_5_2__5 3_7.b_75 6_48a_6. 8___..1.
"""),
'polaris': ('14256135 46153451', """
3_5_8535 6.48a864 2_469.64 7_527.95 6_8_a863 8.535831 7_35b.75 9_752.57
4_6_8a86 a.386a86 8_358.53 7_952.57 b_7_5375 a.684864 9_257.95 8.531.35
"""),
'clockwork': ('15364175 24651351', """
1.35.853 2.57.975 3_575.3b 6_838.6a 4.68.a86 5.31.835 7_242.47 5_279.72
2.46.964 4.68.a84 6_838.6a 7_952.57 8.53.138 7.35.b75 9_757.25 1_358.31
"""),
# Southern trails. Motif 3–5–6–8 travels from the ferry to the last ridge.
'ferry': ('16452151 43624551', """
..356_8_ a_86.358 6_48.642 5___2.35 6_42.465 8_53.165 2_75.357 8___..35
6_8_a.86 5_375_3. 6.386.8a 9_642_4. 6_86.428 7_975_7. 9_57.257 8____.13
"""),
'thread': ('16432551 46152451', """
3_5.68 a_8_6_ 4.68a_ 7__35. 2_4.69 7_5_2_ 5.79b_ 8____.
6_8.a6 a_3_6_ 8.531_ 5__2.7 6_4.29 8_6_4_ 5.279_ 8___..
"""),
'steep': ('14625151 36142551', """
3.58.3_1 4_68a.86 3.68.3_6 9_46.429 7.52.7_9 8_53.135 7.957_52 3___..35
7.5b.7_5 8_36.a86 5_358_53 4.68a_86 9.642.49 b_97.525 9_752_57 8___..1.
"""),
'returning': ('16425351 43621451', """
3_568_ a___6. 4_6.8_ 9__4.6 7_5.2_ 3_5_7_ 9_752_ 8____.
a_8.64 7___3. 6_8.a_ 9__6.4 3_5.8_ a_6_4_ 2_579_ 8____.
"""),
'caravan': ('15164151 43625151', """
3_57.813 7.25.7__ 8_31.357 6.83.6__ 4_6.8_64 3.57.853 2_75.237 1___..53
4_68.9a6 5.37.5__ a_63.86a 9.64.2__ 7_5.3_27 8.57.853 2_57.237 1____.13
"""),
'springwell': ('15614321 46213541', """
1_3.58 7__52. 6_8_a_ 8___.. 4.6_8_ 7_53.. 2_64.2 3___..
6_8.46 a__86. 9_4_6_ 8___.. 7.5_3_ 9_75.. 4_68.4 1___3.
"""),
'bazaar': ('16141525 34261541', """
5.38.135 6.38.638 5_83.53. 46.8.64. 5.35.138 7.57.259 64.9.64. 7__52.3.
7.35.37b 8.46.8a8 9_64.29. a8.6.38. 8.58.513 7.57.975 64.8.64. 1__35.1.
"""),
'longnight': ('16543251 46731541', """
5___1.3_ 6___8.63 7_.25_72 4_____.. 3.57.3__ 4_26.4__ 5___2_7_ 8_____..
6___4.8_ a___8.63 b_.74_27 5_____.. 8.53.1__ 7_59.7__ 6___8_4_ 3____.1.
"""),
'amber': ('14251341 65321451', """
3.15.8 6_48.6 4.26.9 7__5.. 3.18.5 7_53.7 6.48.4 5___..
8.63.a 9_75.9 7.35.b 9__6.. 8.53.8 6_48.6 7.52.7 1___..
"""),
'flags': ('13456151 26451351', """
1.358_5. 7_35.73. 4.68a_8. 9_75.2.. 6_83.686 5_31.538 7.29.75. 8___..35
4.69a_9. 8_63.86. 6.48a_6. 7_95.72. 8_35.358 7_35.73b 9.75.27. 1___5.31
"""),
'cup': ('15461325 41653451', """
5.138531 2.579752 4_684.42 6.38a8.6 5.138535 7.357537 6_492.46 5.2797.2
8.468a86 5.138538 a_683.68 9.5797.5 b.357b75 8.468a86 9_752.57 1.3515.3
"""),
'champions': ('16154751 46215351', """
1_358.53 686.3_68 1_358.53 797.5_72 4_68a.86 747.2_47 5_279.75 8_53.135
4.68a86a 6.38a8c8 9_649.46 8_53.138 7.59b975 7.35b753 9_752.57 1_138531
"""),
'weir': ('14516351 24651351', """
1_35.3 4_6.84 5_7.2_ 3___51 6_358_ 7.5_37 2_5.72 1___..
2.469_ 8_46.8 a_86.3 5__7.2 3.581_ 7_5.32 5_23.2 1___5.
"""),
'paperlight': ('16254135 62451351', """
8___53.. a..86___ 6_42..46 5_7..2__ 4.6_8_.. 3_5_3___ 7.53..75 2_____..
6___8a.. 9_4_2_46 8.68..a_ 7_9_5___ 3..51__3 7_53.7__ 9_7_2_.. 1_____..
"""),
'skeins': ('15641325 46251451', """
1.3_5583 2.5_7795 6_38.865 4_26.42_ 1.35.385 7.53_735 4_6_9.42 5___..23
4.6_8a68 6.38.a86 9_46.942 7_52.57_ 1.35.385 4.68.a64 5_27.235 1___..35
"""),
'windline': ('14653521 51624351', """
3.5853 4__684 6.8.a6 5__7.. 3.5775 2.57.2 4_6_42 3___..
7_9.57 8_53.5 a_86.3 9_42.6 8_64.2 7_5.32 5.27.2 1___35
"""),
'moons': ('16342551 46135241', """
1___358_ a___86.. 7_5.375_ 6_____.. 4_2.4_9_ 7_5.29__ 7..5.23_ 1_____..
4___68a_ 8__6.83_ 5___8_b_ 7_53.7__ 9__75.2_ 6_4.2_46 8_6.4_2_ 1_____..
"""),
'dawn': ('15643145 63412651', """
3__5.689 7__5__23 6_8_._65 4___2_3_ 5_.86_4_ 3_2_1_.3 4_6_8_a_ 9__75_..
a__985_6 8__4__56 7__.5357 8__3__12 4__3.246 5_.38_6_ 79542_.3 1_____..
"""),
'brook': ('14253651 41562541', """
5_3589 a___65 4_2.46 7__5.. 3_5_78 6_.354 2352.3 1___..
4_68a9 835_.. 5_79b_ a98_6_ 4_6_46 7_5..3 4_6782 3__1..
"""),
'kiln': ('14351465 61741451', """
1.13_54_ 2.24_6.. 3_555_34 2_._57.. 1.13_81_ 6_46_54_ 3.54_321 5___..54
6_168_65 3..35_87 7_47_65_ 4__2..32 1_355__8 6_4_2.16 5_72_32. 1___1_..
"""),
'snow': ('13425141 65123451', """
8...53 7___23 4__86_ 9_6_4_ 7_.95_ 3..... 6__4.2 1___..
6_.8.a b__975 8_3... 9_4_2_ 3_5_7_ 6..24_ 5__2.. 3__1..
"""),
'bog': ('12641565 47321541', """
5..3.21. 2__46_4. 6..5.3.. 4_____.. 3.5.8..7 5__2.35. 6.86.4.3 2___....
4..6_98. 7..4.67. 5.3._5.. 2___4.2. 1_..13.5 7..5.3.. 4_6.54.2 1____...
"""),
'echo': ('15634325 61742151', """
3....5 2___.. 6.38.. 5__.7. 4...86 7..35_ 4__2.. 5_....
8.6.3. 5....3 7__4.2 6___.. 4.9.64 3..5.8 7___2_ 1.....
"""),
'port': ('14251541 62531451', """
3.5589 a_84.6 4_26.4 5257.. 3.5589 7_52.7 6842.3 1___..
6.889a 9_64.2 7.5.92 753_.. 1.358_ a.8.64 5_72.3 1___5.
"""),
'sail': ('14561521 46135451', """
3_585_38 a_8_6_45 7.52.357 8___3_12 3_585_a8 9_7_5_23 4_26.542 1___5_..
4.68a_86 3.686_53 1_3.5_8. b___9875 2_575_23 4_8_a_86 7.92.732 1___1_..
"""),
'mill': ('15624351 46325141', """
1.38.353 2.57.975 6..63.12 4__2..35 4.68.642 3.57.8b5 7..52.35 1___5...
6.48.a86 3.61.356 7..33.57 9__4..24 5.72.357 8.53.12. 4.68.432 1_1_..5.
"""),
'rush': ('14561251 35624151', """
1_358_ 6_46.5 2_5.23 6_3.2_ 1_3_58 9_46.8 7_5.32 3___..
3_578_ 9_75.7 a_86.3 4_2.1_ 6.8_46 7_5.32 5.7_92 1___..
"""),
'potter': ('11456751 46512751', """
1.531_.. 3.585_35 4.684_.. 7_5.23.5 6.638_.. 7.474_26 5.572.32 1_1_..35
4_6.86.4 3.16.813 5_7.97.5 8_3.51.3 4.642_.. 7.474_26 5.572.35 1___1...
"""),
'berry': ('14361541 26435151', """
5_3.1_58 6.4_2.46 7_5.3_75 6..8a_36 5_3.1_58 7.9_5.32 4_8.6_42 3...1_..
4_2.9_64 3.1_6.38 a_8.6_42 3..578.3 2_7.9_52 1.3_5.8. 7_5.2_32 1___..35
"""),
'canyon': ('16751635 46721561', """
1.35.1 6.13.6 7.24.7 5_2_.. 1.35.8 6.38.6 7.53.7 5___..
4_68a_ 3_68.a 7.924_ 6_4_2_ 3_81.5 7_952_ 6.3.21 1__..5
"""),
'frost': ('16345121 34261541', """
8___..53 6..8a__6 7_5_3___ 4_____.. 9__75.23 1___..35 6__49.64 3_____..
7_3.5_7b a__86.4_ 9_4.6_42 8_____.. 5___..13 7_5_29.7 8__64_2_ 1_____..
"""),
'maple': ('15364125 64132541', """
3_5.38 2_5.27 3_7.35 6__.86 4_2.46 3_5.18 9_6.42 5___..
6_8.a6 4_6.84 3_5.81 7__..5 4_2.46 7_9.52 4_6.32 1___..
"""),
'depth': ('12651476 43567151', """
1...83 2..64. 6__3.8 5___.. 3..5.1 4...68 7__4.2 6___..
4..68. 7...53 2__9.5 8_6_3_ 7..2.4 5__81. 2..57. 1___..
"""),
'stars': ('14635125 43625141', """
3___5_8_ a_.86.42 3___6_8_ b___75.. 9_2_7.5. 8_3_5_1_ 4_6.9__2 5_____..
6___a_c_ b_.975.3 8_a_6.3. 9___42.. 7_5_2.79 8_5_3_1_ 4_6.8__2 3____.1.
"""),
'match': ('16174531 62514351', """
1315.838 6.168365 1315.838 72479742 4.4686a6 5.579752 3.35.787 8_5.3..5
6.13.686 2.46.949 5.27.975 8_53.135 4.68.648 3.57.537 5.29.752 1_1.5.31
"""),
'guard': ('17451765 46537151', """
1.3315 7.4472 4.6864 5.7257 1.3358 7.4749 6.8386 5__..2
4.2468 6.1368 5.2795 3.577b 7.9472 8.3515 2.57.2 1___..
"""),
'oath': ('16714165 46321571', """
1_315138 61638_36 7_247942 8_35.531 4_264868 5_31.135 6863.168 7_57.925
4_8a8642 6_8a.836 7_5b9753 9_64.642 1_353138 7_525279 7_427942 1_5_1.31
"""),
'letters': ('12654151 34261541', """
1_3.5_ 4_6_.. 3.6.8_ 7__5.. 6_4.2_ 3_8_.. 9.7.5_ 8__3..
7_5.b_ a_8_.. 6.4.9_ 8__6.. 3_5.1_ 2_7_.. 6.4.2_ 1___..
"""),
'lamps': ('14364521 63475121', """
5..38. 6___4. 3..57. 8___6. 4.6_2_ 5.7_2_ 4__62. 3___..
6..83. 7___5. 4..26. 7___4. 5.2_7_ 8.5_3_ 4__26. 1___..
"""),
'shoal': ('15415251 61352451', """
8.5358 7_52.3 6.4642 3_1_.. 5.7975 6_42.4 7.5297 8___..
a.6863 8_53.5 7.3537 9_5_.. 6.4924 8_64.2 5.7253 1___5.
"""),
'temple': ('15463125 43625141', """
3_8__751 2_7__532 4_8__642 3_6__8.. 7_5.3_75 8_5.3_18 9_6.4_64 5_____..
4_a__864 7_b__753 6_8__653 4_6__9.. 7_2.5_79 8_3.5_18 6_4.2_64 3___1_..
"""),
}



# Short jingles and notifications. Each pitch is MIDI, with 0 for a breath.
CUES = {
    'click':('pluck',[86]), 'back':('mallet',[74,67]),
    'chime':('bell',[76,79,86]), 'coin':('bell',[83,88]),
    'craft':('mallet',[63,0,70,75,82]), 'harvest':('pluck',[76,79,81]),
    'heal':('glass',[64,67,71,74,76]), 'bite':('reed',[76,0,88,88]),
    'hop':('whistle',[55,62,67,69,0,74]), 'advance':('bell',[67,71,74,76,79,86]),
    'morph':('glass',[60,64,67,72,76,79,83,88,86,83,79,84]),
    'victory':('brass',[62,66,69,74,0,71,73,74]),
    'defeat':('flute',[72,67,65,60]),
    'success':('bell',[72,76,79,0,86,84]),
    'letter':('drop',[71,74,0,78,81,83]), 'save':('drop',[72,79,84])
}


def sweep(start, end, dur, release=.035, sharp=.9):
    t = seconds(dur)
    phase = TAU*(start*t + (end-start)*t*t/(2*dur))
    return (np.sin(phase)+.2*np.sin(phase*2)) * adsr(t,.004,release,sharp)


def noise_bed(src, duration, rng):
    # Two copies of a slowly changing field, cross-spliced in the middle.
    # The resulting first and last samples are adjacent samples in the input.
    t = seconds(duration)
    n = len(t)
    buf = np.zeros(n)

    def layer(low, high, gain, cycle):
        raw = band(rng.normal(size=2*n),low,high)
        raw /= np.std(raw)
        blend = np.linspace(0,math.pi/2,n)
        field = raw[n:]*np.cos(blend)+raw[:n]*np.sin(blend)
        return field * gain * (.68+.22*np.sin(TAU*cycle*t/duration)+.1*np.cos(TAU*(cycle+2)*t/duration))

    if src=='surf':
        buf += layer(60,352,.77,3) + layer(320,1820,.45,3) + layer(900,5000,.31,3)
        buf *= 1-.65*np.cos(3*TAU*t/duration+.41)
    elif src=='rain':
        buf += layer(2000,7100,.53,2) + layer(410,2300,.55,2)
        for i in range(240):
            ts = seconds(.05)
            p = rng.uniform(950,4200)
            drop = np.sin(TAU*p*ts)*adsr(ts,.0008,.007,142)
            place(buf,rng.integers(0,n),drop*rng.uniform(.11,1.35))
    elif src=='wind':
        buf += layer(70,620,.93,3) + layer(480,1390,.36,2)
        buf *= .7+.34*np.sin(TAU*2*t/duration)
    elif src=='fog':
        buf += layer(60,310,.63,2) + layer(300,1200,.19,1)
        for i in (0,1):
            place(buf,int((2+i*2.25)*RATE),synth('hollow',45-i*5,2.4,rng)*.49)
    elif src=='snowfall':
        buf += layer(165,480,.63,1) + layer(420,3670,.46,3)
        for i in range(9):
            place(buf,rng.integers(0,n),synth('glass',rng.choice([86,90,93]),.6,rng)*.21)
    elif src in ('grotto','brooklet'):
        cave = src=='grotto'
        buf += layer(68,330,.34,2) if cave else layer(350,2500,.47,3)
        for i in range(9 if cave else 165):
            at = rng.integers(0,n)
            freq = rng.uniform(420,970) if cave else rng.uniform(700,1950)
            drop = sweep(freq,freq*1.85,.062 if cave else .035,.02,38)
            place(buf,at,drop*(2.2 if cave else .94))
            if cave:
                for j in range(1,4):
                    place(buf,at+round(.137*RATE*j),drop*(.59**j))
    else:
        raise ValueError(src)
    return buf


def render_sound(row):
    key = row['source']
    duration = int(row['duration_ms'])/1000
    rng = np.random.default_rng(7405+int(row['id']))
    if row['kind']=='环境':
        write(key,noise_bed(key,duration,rng),.122,False)
        return
    t = seconds(duration)
    out = np.zeros_like(t)

    def add(tone, gain, offset=0):
        place(out,round(offset*len(t)),tone*gain,False)

    if key in CUES:
        voice, notes = CUES[key]
        length = duration/(len(notes)+.7)
        for i, note in enumerate(notes):
            if note:
                add(synth(voice,note,length*1.65,rng),1.0,i*length/duration)
                if key in ('success','morph','victory','advance'):
                    add(synth('bell',note-12,length*1.6,rng),.32,i*length/duration)
    else:
        hiss = rng.normal(size=len(t))
        spritz = band(hiss,1200,6400)
        gust = band(hiss,280,1900)
        growl = band(hiss,60,530)
        k = duration
        env = adsr(t,k*.25,k*.53,1)
        if key=='catch':
            add(sweep(410,1510,k*.53),.5)
            add(gust*env,1)
            add(sweep(1490,460,k*.44),.38,.56)
        elif key=='swirl':
            add(sweep(165,920,k),.61)
            add(sweep(310,110,k*.78),.59,.22)
            add(gust*env,.65)
        elif key=='breakout':
            add(sweep(790,145,k),.59)
            add(spritz*adsr(t,.003,.044,11),.72)
        elif key in ('gust','miss','leaf'):
            add(gust*env,1.24)
            add(spritz*env,.34)
            if key=='leaf':
                for i in range(3):
                    add(sweep(720+i*70,1400+i*65,.056),.28,.23*i)
            elif key=='gust':
                add(sweep(470,800,k),.18)
        elif key in ('splash','ping','venom'):
            for start in (0,.18,.43):
                f = (220 if key=='venom' else 490)*rng.uniform(.85,1.52)
                add(sweep(f,2.05*f,k*.51,.053),.55,start)
            add(gust*env,.87 if key!='venom' else .51)
        elif key in ('iron','guarded','flake','shine','astral'):
            notes = {'iron':[65,73,80], 'guarded':[60,67,72],
                     'flake':[88,93,100],'shine':[81,85,88],'astral':[74,81,90]}[key]
            metal = key in ('iron','guarded')
            for i, midi in enumerate(notes):
                add(synth('bell' if metal else 'glass',midi,k*.77,rng),.6,.03*i if metal else .16*i)
            add(spritz*adsr(t,.003,.021,22),.68 if metal else .4)
            if key=='astral':
                add(sweep(305,710,k),.49)
        elif key in ('hit','normal','stone'):
            add(sweep(202,58,k),.65)
            add((growl+gust)*adsr(t,.001,.021,26),.86)
            if key=='stone':
                add(sweep(104,71,k*.66),.74,.33)
                add(gust*env,1.1)
        elif key=='burn':
            add((growl+gust*.61)*env,1.2)
            add(sweep(138,68,k),.28)
        elif key=='spark':
            add(np.sign(np.sin(TAU*(530*t+36*np.sin(18*t))))*env,.38)
            add(spritz*env,.51)
        elif key=='shade':
            add(sweep(340,96,k),.62)
            add(sweep(164,310,k*.86),.5,.13)
            add(growl*env,.57)
        else:
            raise ValueError(key)
    write(key,out,.165)


if __name__ == '__main__':
    parser = argparse.ArgumentParser()
    parser.add_argument('--only', nargs='+')
    args = parser.parse_args()
    OUT.mkdir(exist_ok=True)
    for row in table('scores'):
        if row['pattern'] != 'intro' and (not args.only or row['source'] in args.only):
            render(row)
    for row in table('sounds'):
        if not args.only or row['source'] in args.only or 'sounds' in args.only:
            render_sound(row)
