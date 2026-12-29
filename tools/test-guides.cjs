// Smoke-test every page and cross-link using only built-in Node modules.
const assert = require('node:assert/strict')
const fs = require('node:fs')
const path = require('node:path')
const vm = require('node:vm')
const data = require('../data/balance.json')
function readGuide(file) {
  const html = fs.readFileSync(path.resolve(__dirname, '..', 'docs', file + '.html'), 'utf8')
  const source = html.match(/<script>([\s\S]+?)<\/script>/)[1]
  const nodes = {}
  const el = name => nodes[name] ??= {
    style: {}, add(){}, addEventListener(){}, querySelector(){}, value:name === 'scale' ? '2' : ''
  }
  const context = vm.createContext({
    document: {getElementById: el, querySelector: el, querySelectorAll: () => [], addEventListener(){}},
    window: {addEventListener(){}}, location: {hash:''}, Option:function(){}
  })
  vm.runInContext(source, context, {filename:file + '.html'})
  return {el, exec:code => vm.runInContext(code, context)}
}
const dex = readGuide('星灵形态图鉴')
const grid = dex.el('main')
assert.equal(grid.innerHTML.match(/<img /g).length, data.forms.length)
for (const f of data.forms) {
  dex.el('query').value = String(f.id).padStart(3, '0')
  dex.exec('draw()')
  assert.equal(grid.innerHTML.match(/<article>/g)?.length,1,'exact dex number '+f.id)
  assert.ok(grid.innerHTML.includes('alt="'+f.name+'"'))
  assert.ok(grid.innerHTML.includes('#p'+f.family+'"'))
}
dex.el('query').value = ''
dex.el('group').value = '神兽'
dex.exec('draw()')
assert.equal(grid.innerHTML.match(/<img /g).length, data.trials.length)
dex.el('group').value=''
for(const [region,count] of [['new',data.isles.length],['rail',data.railstops.length],['river',data.fishways.length],['tour',data.venues.length],['south',data.slopes.length]]){
  dex.el('region').value=region
  dex.exec('draw()')
  assert.equal(grid.innerHTML.match(/<img /g).length,count*16)
}
const towerFamilies=new Set(data.clockwild.map(w=>w.species))
dex.el('group').value='望镜'
dex.exec('draw()')
assert.equal(grid.innerHTML.match(/<img /g).length,data.slopes.length*2)
dex.el('group').value=''
dex.el('region').value='clock'
dex.exec('draw()')
assert.equal(grid.innerHTML.match(/<img /g).length,data.forms.filter(f=>towerFamilies.has(f.family)).length)
dex.el('region').value='sand'
dex.exec('draw()')
assert.equal(grid.innerHTML.match(/<img /g).length,data.ruins.length*16+data.relics.length*2)
dex.el('group').value='复原'
dex.exec('draw()')
assert.equal(grid.innerHTML.match(/<img /g).length,data.relics.length*2)
const field = readGuide('野外手册')
const detail = field.el('detail')
const lengths = field.exec('Object.fromEntries(Object.entries(items).map(([key,rows]) => [key,rows.length]))')
let pages=0, links=0
for(const [type,total] of Object.entries(lengths)){
  for(let i=0;i<total;i++){
    field.exec("go('"+type+i+"')")
    const h=detail.innerHTML.replace(/data:image\/png;base64,([^"]+)/g,(_,src)=>{
      assert.match(src,/^iVBORw0KGgo[A-Za-z0-9+/=]+$/,type+i+' missing PNG')
      const bytes=Buffer.from(src,'base64')
      assert.ok(bytes.length>60&&bytes.readUInt32BE(16)>=8&&bytes.readUInt32BE(20)>=8,type+i+' invalid sprite')
      return 'checked-image'
    })
    assert.ok(h.includes('<h2>')&&!/undefined|NaN|null|\{轮\}|\{数\}/.test(h),type+i+' '+h.slice(0,270))
    if(type==='p') assert.ok(h.includes('星灵形态图鉴.html#'))
    for(const [,k,id] of h.matchAll(/data-entry="([a-z])(\d+)"/g)){
      assert.ok(+id<lengths[k], k+id)
      links++
    }
    pages++
  }
}
assert.equal(lengths.x,data.clockfloors.length)
const markup={lore:`<&>'"`}
assert.equal(field.exec('towerLore('+JSON.stringify(markup)+')'),'<small class="towerLore">&lt;&amp;&gt;&#39;&quot;</small>')
for(const f of data.clockfloors){
  field.exec("go('x"+f.id+"')")
  const floor=detail.innerHTML
  assert.ok(floor.includes(f.name)&&floor.includes(data.clockchapters[f.chapter].name))
  for (const hidden of ['script','clue','reply','pattern'])
    assert.ok(!field.exec('Object.hasOwn(D.clockfloors['+f.id+'],"'+hidden+'")'))
  for (const hidden of ['intro','ending'])
    assert.ok(!field.exec('Object.hasOwn(D.clockchapters['+f.chapter+'],"'+hidden+'")'))
  const grid=data.clockmaps[f.id].grid.split('|'),width=grid[0].length,cells=grid.join('')
  for(const point of 'NWTBXA'){
    const walk=Array.from(field.exec("towerRoute("+JSON.stringify(grid)+",'"+point+"')"))
    assert.equal(walk[0],cells.indexOf('S'))
    assert.equal(walk.at(-1),cells.indexOf(point))
    assert.ok(walk.every((k,i)=>cells[k]!=='#'&&(!i||Math.abs(k%width-walk[i-1]%width)+Math.abs(Math.floor(k/width)-Math.floor(walk[i-1]/width))===1)))
  }
  for(const w of data.clockwild.filter(w=>w.floor_id===f.id)){
    assert.ok(w.lore?.trim(),'Missing tower field note '+w.species)
    const note=field.exec('towerLore(D.clockwild['+w.id+'])')
    assert.ok(note&&floor.includes(note),'Missing field note on floor '+f.id)
    assert.ok(floor.includes('data-entry="p'+w.species+'"')&&floor.includes('>'+w.weight+'%</td>'))
    field.exec("go('p"+w.species+"')")
    assert.ok(detail.innerHTML.includes('data-entry="x'+f.id+'"')&&detail.innerHTML.includes(note))
  }
}
console.log('PASS TOWER',lengths.x,'floors and route maps,',towerFamilies.size,'families and habitat links')
assert.equal(lengths.h,data.exhibits.length)
for(const hall of data.exhibits){
  field.exec("go('h"+hall.id+"')")
  assert.equal((detail.innerHTML.match(/data-guess=/g)||[]).length,3)
  assert.ok(detail.innerHTML.includes(hall.text)&&detail.innerHTML.includes(hall.hint))
  assert.ok(detail.innerHTML.includes('<details id="answer">'))
  for(const id of hall.roster.split('|').map(Number)){
    const result=field.exec('verdict(D.exhibits['+hall.id+'],'+id+')')
    assert.equal(result.startsWith('认对了'),id===hall.species)
  }
  field.exec("go('z"+hall.zone+"')")
  assert.ok(detail.innerHTML.includes('data-entry="h'+hall.id+'"'))
}
console.log('PASS MUSEUM',data.exhibits.length,'halls, clues, guesses, hidden answers, habitat links')
field.exec("go('p0')")
for(const f of data.forms){
  field.el('search').value='#'+String(f.id).padStart(3,'0')
  field.exec('draw()')
  assert.equal(field.exec('id'), f.family)
}
console.log('PASS INDEX', pages, 'pages,', links, 'cross-links,', data.forms.length, 'form lookups')

for (const row of data.recipes) {
  field.exec("go('r"+row.id+"')")
  const x=field.exec('components(D.recipes['+row.id+'],3)')
  assert.ok(x.includes('工费 '+3*row.fee+' 金币') && x.includes('产出 ×'+3*row.amount))
}
for(const s of data.stations){
  field.exec("go('w"+s.id+"')")
  const odd=s.id%2?s.second:s.first
  assert.ok(detail.innerHTML.includes('单数日</td><td><button data-entry="r'+odd+'"'))
}
for(const row of data.recipes.filter(x=>x.exclusive)){
  field.exec("go('i"+row.item+"')")
  assert.ok(!detail.innerHTML.includes('买入 ')&&detail.innerHTML.includes('工坊限定'))
}
console.log('PASS CRAFT COSTS',data.recipes.length,'recipes,',data.stations.length,'daily schedules')

const start=readGuide('出发之前')
assert.ok(start.el('view').innerHTML.includes('野外第一战'))
for(const chapter of data.clockchapters){
  const f=data.clockfloors.find(row=>row.chapter===chapter.id)
  assert.ok(start.el('view').innerHTML.includes('野外手册.html#x'+f.id+'"'))
}
for (const tag of ['squad','capture','weather','keys','fishway','arena','dig','music','weave']){
  start.exec("location.hash='#"+tag+"';openTab()")
  assert.ok(!/undefined|NaN|null/.test(start.el('view').innerHTML.replace(/data:image\/png;base64,[A-Za-z0-9+/=]+/g,'')),tag)
}
let stitches=0
for(const row of data.weaves){
  field.exec("go('z"+row.zone+"')")
  assert.ok(detail.innerHTML.includes('#weave-'+row.id))
  start.exec("location.hash='#weave-"+row.id+"';openTab()")
  assert.equal(start.exec("silk.row.id"),row.id)
  assert.equal(start.exec('Object.hasOwn(silk.row,"solution")'),false)
  const answer=start.exec("silk.answers.map(p=>p.slice(1).map((k,i)=>'URDL'[[ -silk.w,1,silk.w,-1 ].indexOf(k-p[i])]).join('')).join('|')")
  assert.equal(answer,row.solution)
  for(const part of row.solution.split('|')){
    for(const ch of part){
      assert.ok(start.exec("threadHint();lit")>=0)
      start.exec("weavePoint(lit)")
      stitches++
    }
  }
  assert.ok(start.exec('silk.finished()'))
  start.exec("weaveAction({dataset:{},id:'undoWeave'})")
  assert.ok(!start.exec('silk.finished()'))
  start.exec("threadHint();weavePoint(lit)")
  assert.ok(start.exec('silk.finished()'))
}
for(const v of data.slopes){
  field.exec("go('p"+(v.family+7)+"')")
  assert.ok(detail.innerHTML.includes('望镜来客')&&detail.innerHTML.includes(v.condition))
  assert.ok(!detail.innerHTML.includes('野外只有进化形态'))
  field.exec("go('q"+(data.monsoon[0].task+v.id+1)+"')")
  assert.ok(detail.innerHTML.includes(data.rain_jobs[v.id].npc))
  assert.ok(detail.innerHTML.includes('data-entry="p'+(v.family+7)+'"'))
}
console.log('PASS LOOMS',data.weaves.length,'unique routes independently solved,',stitches,'steps, undo, 8 rare visitors')

for (const row of data.fishways) {
  field.exec("go('z"+row.zone+"')")
  assert.ok(detail.innerHTML.includes('#fishway-'+row.id))
  for (const [species,slot] of [[data.fisheries[row.id].sun,'昼钓'],[data.fisheries[row.id].moon,'夜钓']]){
    field.exec("go('p"+species+"')")
    assert.ok(detail.innerHTML.includes('开闸后 · '+slot))
  }
  start.exec("location.hash='#fishway-"+row.id+"';openTab()")
  assert.equal(start.exec("exercise"),row.id)
  const minimum=start.exec("remaining(heights,D.fishways[exercise].ladder)")
  start.exec("flow(...advise());practiceAction({id:'undo'})")
  assert.equal(start.exec("heights.join('')"),row.initial)
  for(let i=0;i<minimum;i++)start.exec("flow(...advise())")
  assert.equal(start.exec("heights.join('')"),row.ladder)
  assert.ok(start.el('output').innerHTML.includes('最少步数'))
  start.exec("restart()")
  assert.equal(start.exec("heights.join('')"),row.initial)
}
console.log('PASS PRACTICE',data.fishways.length,'fishways, day/night habitats, optimal hints, undo and reset')
for(const p of data.strata) {
  start.exec("location.hash='#dig-"+p.id+"';openTab()")
  assert.equal(start.exec("fieldNo"),p.id)
  const marks=start.exec('marks')
  start.exec("putMark(0,'x');pitAction({dataset:{},id:'rollback'})")
  assert.equal(start.exec('marks'),marks)
  for (let n=0;n<p.pattern.length;n++){
    const hint=start.exec('solvedDig()?null:digHint(D.strata[fieldNo],marks)')
    if(!hint)break
    start.exec('putMark('+hint[0]+',"'+hint[1]+'")')
  }
  assert.ok(start.exec('solvedDig()'),'Pit '+p.id)
  start.exec('paintDig()')
  assert.ok(start.el('output').innerHTML.includes('拓本完成'))
}
for(const relic of data.relics){
  field.exec("go('p"+relic.species+"')")
  assert.ok(detail.innerHTML.includes('仅限复原')&&!detail.innerHTML.includes('野外只有进化形态'))
  field.exec("go('z"+data.ruins[relic.id].zone+"')")
  assert.ok(detail.innerHTML.includes('data-entry="p'+relic.species+'"')&&detail.innerHTML.includes('#dig-'+relic.id))
}
for(const row of data.charts){
  start.exec("location.hash='#music-"+row.id+"';openTab()")
  assert.equal(start.exec('chart.id'),row.id)
  assert.notDeepEqual(Array.from(start.exec('beats()')),Array.from(start.exec('beats(true)')))
  start.exec("musicAction({id:'cue'})")
  assert.ok(start.exec('hintScore.length')>0)
  for(let i=0;i<3;i++){
    const n=start.exec('phases['+i+']')
    for(let j=0;j<n;j++)start.exec("musicAction({dataset:{part:"+i+",step:'1'}})")
  }
  assert.ok(start.el('output').innerHTML.includes('合奏完成'))
  start.exec("musicAction({id:'undoScore'})")
  assert.ok(!start.el('output').innerHTML.includes('合奏完成'))
  field.exec("go('z"+row.zone+"')")
  assert.ok(detail.innerHTML.includes('#music-'+row.id))
}
console.log('PASS CONCERT',data.charts.length,'scores with hints and undo')
for(const f of data.forms){
  const code=start.exec('encodeSquad([entryFor('+f.id+')])')
  assert.ok(code.startsWith('SL'+data.league[0].protocol+':'+f.id+','))
  const old=code.replace(/^SL\d+:/,'SL19:').slice(0,-2)
  assert.equal(start.exec('encodeSquad(decodeSquad('+JSON.stringify(old)+'))'),code)
  const invalid=code.slice(0,-1)+data.styles.length
  assert.equal(start.exec('decodeSquad('+JSON.stringify(invalid)+').length'),0)
  assert.equal(start.exec('encodeSquad(decodeSquad('+JSON.stringify(code)+'))'),code)
}
const lessons=require('../data/league_lessons.json')
assert.equal(lessons.length,3)
lessons.forEach((lesson,i)=>{
  const code=JSON.stringify(lesson.code)
  assert.equal(start.exec('D.lessons['+i+'].code'),lesson.code)
  assert.equal(start.exec('decodeSquad('+code+').length'),data.rules[0].max_party)
  assert.equal(start.exec('encodeSquad(decodeSquad('+code+'))'),lesson.code)
})
console.log('PASS LESSONS',lessons.length,'coached lineups with styles, equipment and moves')
for(const n of [1,3,6])for(const s of data.lineups)assert.ok(start.exec('encodeSquad(exampleTeam('+s.id+','+n+'))'))
for(const raw of ['SL19:1,2,3,4,5','SL19:1,-1,1,1,1,1','SL19:1,-1,0,1,2,888','SL19:'+(data.forms.length+1)+',-1,1,2,3,4','SL19:1,0,1,2,3,4','SL18:1,-1,1,2,3,4'])assert.equal(start.exec('decodeSquad('+JSON.stringify(raw)+').length'),0)
console.log('PASS EXCAVATION',data.strata.length,'deductions,',data.relics.length,'ancient families,',data.forms.length,'legal roster templates')
if (process.argv[2]) {
  const expected=JSON.parse(fs.readFileSync(path.resolve(process.argv[2]),'utf8'))
  for(const [form,gear,style,stats] of expected.training){
    const values=start.exec('leagueStats(['+[form,gear,0,0,0,0,style].join(',')+'])')
    assert.deepEqual(Array.from(values),stats,'Training #'+form)
  }
  console.log('PASS TRAINING',expected.training.length,'ranked sheets with gear and styles')
  for(const [index,code] of expected.codes.entries()){
    const size=[1,3,6][Math.floor(index/data.lineups.length)]
    assert.equal(start.exec('encodeSquad(exampleTeam('+(index%data.lineups.length)+','+size+'))'),code)
    assert.equal(start.exec('encodeSquad(decodeSquad('+JSON.stringify(code)+'))'),code)
  }
  for(const [i,pool] of expected.pools.entries()){
    assert.deepEqual(Array.from(start.exec('validMoves['+i+']')).sort((a,b)=>a-b),pool.sort((a,b)=>a-b),'Move pool '+i)
  }
  console.log('PASS ARENA',expected.codes.length,'in-game team codes,',expected.pools.length,'matching skill pools')
  for(const input of expected.capture){
    const values=input.pop()
    const actual=start.exec("chanceList("+input.map(x=>JSON.stringify(x)).join(',')+").sort((a,b)=>a.b.id-b.b.id).map(row=>row.rate)")
    assert.deepEqual(Array.from(actual),values,'Chance mismatch '+input)
  }
  for(const [id,day,minute,sky,lure,rate] of expected.weather){
    assert.equal(start.exec("skyAt("+[id,day,minute]+")"),sky)
    assert.equal(start.exec("grassRate("+id+",'"+sky+"',"+lure+")"),rate)
  }
  for(const [id,element,value] of expected.affinity){
    const v=start.exec("factor('"+element+"',D.spirits["+id+"])")
    assert.ok(Math.abs(v-value)<0.00002,'Affinity mismatch '+[id,element,v,value])
  }
  console.log('PASS GAME MATCH',expected.capture.length*data.balls.length,'catch rates,',expected.weather.length,'weather slots,',expected.affinity.length,'affinities')
}
