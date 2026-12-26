"""Sound library sanity check. Always reads the generated files on disk."""
import csv
import wave
from pathlib import Path
import numpy as np

ROOT = Path(__file__).resolve().parents[1]
TOTAL = 0.0
max_seam = (0.0, '-')
unique = set()
for group in ('scores','sounds'):
    with (ROOT / 'design' / (group+'.csv')).open(encoding='utf-8-sig') as f:
        rows = list(csv.DictReader(f))
    for row in rows:
        name = row['source']
        loop = group=='scores' or row.get('kind')=='环境'
        with wave.open(str(ROOT / 'music' / (name+'.wav')), 'rb') as f:
            assert f.getsampwidth()==2 and f.getnchannels()==1
            n, rate = f.getnframes(), f.getframerate()
            src = np.frombuffer(f.readframes(n), '<i2').astype(np.float64)/32768
        assert name not in unique, name
        unique.add(name)
        assert rate==22050 and len(src)==n and n>10, name
        duration = n/rate
        if group=='scores':
            bars = 16 if row['pattern']=='intro' else 32
            nominal = 60 * bars * int(row['meter'])/int(row['bpm'])
            TOTAL += duration
        else:
            nominal = int(row['duration_ms'])/1000
        assert abs(duration-nominal)*rate<=1.01, (name, duration, nominal)
        rms = np.sqrt(np.mean(src**2))
        peak = np.max(abs(src))
        assert .035<rms<.25 and .14<peak<.98 and abs(src.mean())<.02, (name,rms,peak,src.mean())
        if loop:
            step = abs(src[0]-src[-1])
            typical_delta = np.percentile(abs(np.diff(src)),99.99)
            relation = step/max(.004,typical_delta)
            max_seam = max(max_seam,(relation,name))
            assert relation<1.4, (name,step,typical_delta)
            assert rms>0 and abs(src[-rate:]).max()>.025, name
    print(group,len(rows))
print("PASS AUDIO",len(unique),"assets, %.2f minutes of music, loudest seam / local 99.99th percentile %.2f (%s)" % (TOTAL/60,*max_seam))
