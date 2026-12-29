// Regenerate the portable, offline guides from the same database as the game.
// Use --check to verify the tracked HTML and all referenced PNGs without writing.
const fs = require('node:fs')
const path = require('node:path')
const root = path.resolve(__dirname, '..')
const read = file => fs.readFileSync(path.join(root, file), 'utf8')
const data = JSON.parse(read('data/balance.json'))
const check = process.argv.includes('--check')
const version = read('project.godot').match(/^config\/version="([^"]+)"/m)[1]
// Offline guides provide route and battle information. Keep story beats in game.
data.clockfloors = data.clockfloors.map(({script, clue, reply, pattern, ...floor}) => floor)
data.clockchapters = data.clockchapters.map(({intro, ending, ...chapter}) => chapter)
data.weaves = data.weaves.map(({solution, ...row}) => row)
data.migration = data.migration.map(({zone, condition, species}) => ({zone, condition, species}))
data.slopes = data.slopes.map(({intro, ending, after, day_letter, night_letter, ...row}) => row)
data.bindings = data.bindings.map(b => ({...b, text:b.text.replace(/\{(power|threshold)\}/g, (_, k) => b[k])}))
const towerFamilies = new Set(data.clockwild.map(w => w.species))
const rows = data.spirits.map(s => {
  const n = String(s.id + 1).padStart(3, '0')
  const forms = data.forms.filter(f => f.family === s.id)
  if (forms.length !== (s.evolve ? 2 : 1)) throw Error('Invalid forms for ' + s.name)
  const images = forms.map(({name, advanced, id}) => {
    const file = n + '_' + (advanced ? 'B' : 'A') + '_' + name + '.png'
    const bytes = fs.readFileSync(path.join(root, 'assets/spirits', file))
    if (bytes.toString('ascii', 1, 4) !== 'PNG') throw Error(file)
    return {id, name, w:bytes.readUInt32BE(16), h:bytes.readUInt32BE(20), src:bytes.toString('base64')}
  })
  const fossil = data.relics.find(r=>r.species===s.id)
  const visitor=data.slopes.find(v=>v.family+7===s.id)
  const kind = visitor ? '成长 · 望镜' : fossil ? '成长 · 复原' : data.trials.some(t => t.species === s.id) ? '神兽' : s.evolve ? '成长' : '珍稀'
  const zone = data.encounters.find(r=>r.species===s.id)?.zone
  const region = visitor||zone>=data.monsoon[0].origin?'south':zone==null&&towerFamilies.has(s.id)?'clock':zone>=data.tour[0].origin?'tour':fossil||zone>=data.caravan[0].origin?'sand':zone>=data.waterway[0].origin?'river':zone>=data.railway[0].origin?'rail':zone>=data.mailrun[0].origin?'new':'old'
  return {id:s.id, images, lv:s.evolve, kind,region,tower:towerFamilies.has(s.id),type:[s.primary, s.secondary].filter(t => t !== '-').join(' / ')}
})
function write(file, source, values) {
  const html = read(source).replaceAll('\r\n','\n')
  const payload = JSON.stringify(values).replaceAll('<','\\u003c')
  if (html.split('/*DATA*/').length !== 2) throw Error(source)
  const text = html.replace('/*DATA*/', () => payload).replace('/*VERSION*/', version)
  if (check) {
    if (text !== read(file).replaceAll('\r\n','\n')) throw Error('Rebuild ' + file)
  } else fs.writeFileSync(path.join(root, file), text)
}
write('docs/星灵形态图鉴.html', 'tools/guide-dex.html', rows)
const encode = filename => fs.readFileSync(path.resolve(root,'assets',filename)).toString('base64')
const artwork = {
  stamps: data.exhibits.map(s=>{
    if(s.zone>=data.monsoon[0].origin)return encode('scenery/tile-133-'+String(s.zone-data.monsoon[0].origin).padStart(2,'0')+'.png')
    if(s.zone>=data.tour[0].origin)return encode('scenery/tile-91-'+String(s.zone-data.tour[0].origin).padStart(2,'0')+'.png')
    const desert=s.zone>=data.caravan[0].origin
    const icon=desert?s.zone-data.caravan[0].origin:s.id
    return encode('scenery/tile-'+(desert?73:53)+'-'+String(icon).padStart(2,'0')+'.png')
  }),
  spirits: Object.fromEntries(rows.flatMap(r=>r.images).map(f=>[f.id,f.src])),
  covers: Object.fromEntries([...new Set(data.scores.map(r=>r.cover).concat(Array.from({length:28},(_,i)=>i),data.fishways.map(x=>x.backdrop),data.railstops.map(x=>x.backdrop),data.ruins.map(x=>x.backdrop),data.venues.map(x=>x.backdrop),data.slopes.map(x=>x.backdrop),data.grounds.map(x=>x.backdrop),data.clockchapters.map(c=>c.scene)))].map(k=>[k,encode('panoramas/scene-'+String(k).padStart(2,'0')+'.png')])),
  icons: Object.fromEntries([...new Set(data.items.map(i=>i.sheet+'-'+String(i.icon).padStart(2,'0')))].map(k=>[k,encode('scenery/tile-'+k+'.png')]))
}
write('docs/野外手册.html', 'tools/guide-field.html', {...data,artwork})
const lessons=JSON.parse(read('data/league_lessons.json'))
write('docs/出发之前.html', 'tools/guide-start.html', {...data,artwork,lessons})
console.log('PASS GUIDES', version, rows.length, 'families', data.forms.length, 'sprites', data.skills.length, 'skills')
