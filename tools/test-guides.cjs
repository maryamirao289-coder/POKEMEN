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
  assert.ok(grid.innerHTML.includes('alt="'+f.name+'"'))
  assert.ok(grid.innerHTML.includes('#p'+f.family+'"'))
}
dex.el('query').value = ''
dex.el('group').value = '神兽'
dex.exec('draw()')
assert.equal(grid.innerHTML.match(/<img /g).length, data.trials.length)
dex.el('group').value=''
for(const [region,count] of [['new',data.isles.length],['rail',data.railstops.length]]){
  dex.el('region').value=region
  dex.exec('draw()')
  assert.equal(grid.innerHTML.match(/<img /g).length,count*16)
}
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
for (const tag of ['squad','capture','weather','keys']){
  start.exec("location.hash='#"+tag+"';openTab()")
  assert.ok(!/undefined|NaN|null/.test(start.el('view').innerHTML.replace(/data:image\/png;base64,[A-Za-z0-9+/=]+/g,'')),tag)
}
if (process.argv[2]) {
  const expected=JSON.parse(fs.readFileSync(path.resolve(process.argv[2]),'utf8'))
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
