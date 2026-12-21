// Run with Node.js after rebuilding balance.json or changing sprites.
const fs = require('node:fs')
const path = require('node:path')
const root = path.resolve(__dirname, '..')
const read = name => fs.readFileSync(path.join(root, name), 'utf8')
const data = JSON.parse(read('data/balance.json'))
const rows = data.spirits.map(s => {
  const n = String(s.id + 1).padStart(3, '0')
  const images = [s.name, s.evolved].map((name, i) =>
    fs.readFileSync(path.join(root, 'assets/spirits', n + '_' + 'AB'[i] + '_' + name + '.png')).toString('base64'))
  return {n, a:s.name, b:s.evolved, lv:String(s.evolve),
    type:[s.primary, s.secondary].filter(t => t !== '-').join(' / '), images}
})
for (const [file, begin, end, values] of [
  ['docs/星灵形态图鉴.html', 'const rows=', ',el=x=>', rows],
  ['docs/野外手册.html', 'const D=', ',el=id=>', data]
]) {
  const html = read(file)
  const from = html.indexOf(begin)
  const to = html.indexOf(end, from)
  if (from < 0 || to < 0) throw Error('Unexpected format in ' + file)
  const payload = JSON.stringify(values).replaceAll('<', '\\u003c')
  const updated = html.slice(0, from + begin.length) + payload + html.slice(to)
  fs.writeFileSync(path.join(root, file), updated)
}
