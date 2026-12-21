import numpy as np, wave
from pathlib import Path
base=Path(__file__).resolve().parents[1]/'music'
base.mkdir(exist_ok=True)
sr=22050
rng=np.random.default_rng(7)
for name,bpm,root,mel,chords in [
('bay',108,60,'4679 8764 2356 4.2. 3678 9765 4231 2... 4679 b987 8765 6.4. 3579 86.5 4323 1...', [0,4,5,3,1,5,3,4,0,4,5,2,3,0,4,0]),
('night',76,60,'6.93 2.16 5.32 1... 6.79 8.65 3.21 2... 6.98 7.65 3.52 1... 46.8 79.5 32.1 6...', [5,3,0,4,5,3,1,4,5,2,3,0,1,5,4,5]),
('home',94,58,'1358 7.35 6246 5... 3153 42.1 2342 1... 3589 8575 6.46 3... 4321 5.32 132. 1...', [0,2,3,4,0,3,4,0,0,2,3,5,1,0,4,0]),
('duel',148,59,'6367 8697 5365 4235 6367 89b9 8754 3.23 689b 9876 5789 8753 4689 b987 6357 6.3.', [5,3,0,4,5,3,1,2,5,3,0,4,1,3,2,5])]:
 beat=60/bpm
 N=round(64*beat*sr)
 buf=np.zeros(N)
 def add(start,sig):
  idx=round(start*beat*sr)%N
  pad=min(len(sig),N-idx)
  buf[idx:idx+pad]+=sig[:pad]
  if pad<len(sig):buf[:len(sig)-pad]+=sig[pad:]
 def note(start,deg,dur,amp,kind):
  t=np.arange(round(dur*beat*sr))/sr
  pitch=root+[0,2,4,5,7,9,11][deg%7]+12*(deg//7)
  p=2*np.pi*440*2**((pitch-69)/12)*t
  s=np.sin(p)
  if kind==1:s+=.29*np.sin(2*p)+.11*np.sin(3*p)
  if kind==2:s+=.36*np.sin(3*p)+.16*np.sin(5*p)
  if kind==3:s+=.33*np.sin(2.005*p)*np.exp(-5*t)+.13*np.sin(4.01*p)
  env=np.minimum(1,t/.014)*np.minimum(1,(t[-1]-t)/.06)*np.exp(-(2.3 if kind==3 else .85)*t)
  add(start,amp*s*env)
 for bar,(c,phrase) in enumerate(zip(chords,mel.split())):
  b=bar*4
  for i,k in enumerate(phrase):
   if k=='.':continue
   deg=int(k,12)-1+(7 if name in ('night','duel') else 0)
   note(b+i,deg,1.6 if phrase[i+1:i+2]=='.' else .88,.16,3 if name in ('night','home') else 2)
   note(b+i+.75,deg,.75,.025,3)
  for i in range(8):
   if name=='night' and i in (3,7):continue
   note(b+i*.5,c+[0,2,4,7,4,2,4,2][i]-7,.78,.075,3)
   if name in ('bay','duel'):
    t=np.arange(1300)/sr
    add(b+i*.5,np.diff(rng.normal(size=len(t)+1))*np.exp(-75*t)*(.02 if i%2 else .009))
  for i in range(0,4,1 if name=='duel' else 2):
   note(b+i,c-14+(4 if i==2 else 0),.79 if name=='duel' else 1.72,.15,1)
   if name in ('duel','bay'):
    t=np.arange(4300)/sr
    add(b+i,np.sin(2*np.pi*(53*t+1.6*(1-np.exp(-32*t))))*.19*np.exp(-22*t))
 with wave.open(str(base/(name+'.wav')),'wb') as w:
  w.setparams((1,2,sr,0,'NONE','NONE'))
  w.writeframes((buf/np.max(abs(buf))*24500).astype('<i2').tobytes())
 print(name,round(N/sr,1))
