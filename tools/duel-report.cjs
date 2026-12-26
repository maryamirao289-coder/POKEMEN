// Read only deterministic runs of tests/scrimmage.gd. Usage
// node tools/duel-report.cjs path-to-test-folder 50 [4]
'use strict';
const fs = require('node:fs');
const path = require('node:path');

function fold(parts) {
    const output = {};
    for (const part of parts) for (const [k, v] of Object.entries(part)) output[k] = (output[k] || 0) + v;
    return output;
}
function league(folder, level, jobs=4) {
    const db = JSON.parse(fs.readFileSync(path.join(__dirname, '../data/balance.json'),'utf8'));
    const parts = Array.from({length:jobs},(_,i)=>JSON.parse(fs.readFileSync(path.join(folder,'lv'+level+'-'+i+'.json'),'utf8')));
    const total = key=>parts.reduce((acc,r)=>acc+r[key],0);
    const n=db.spirits.length;
    if(parts.some(r=>r.lv!==level || r.w.length!==n) || total('games')!==n*(n-1)) throw Error("Incomplete run");
    const species = db.spirits.map((s,i)=>{
        const score = parts.reduce((acc,r)=>acc+r.w[i],0);
        const metric = (label)=>Object.entries(fold(parts.map(r=>r[label][i]))).sort((a,b)=>b[1]-a[1]).map(([id,num])=>[db.skills[+id].name,num]);
        const wins = fold(parts.map(r=>r.m[i]));
        const match = {};
        for(const target of db.spirits) {
            if(s.id===target.id)continue;
            const group=match[target.primary] ||= [0,0];
            group[0]+=wins[target.id];group[1]+=2;
        }
        return {id:i,name:s.name,t:s.primary,sub:s.secondary,role:s.role,rate:+(score*50/(n-1)).toFixed(1),
            open:metric("o"),moves:metric("r"),uses:metric("u"),match};
    });
    return {level, games:total("games"), turns:total("turns"), draws:total("draws"), species};
}
if (require.main===module) {
    const [dir, lv='50', jobs='4']=process.argv.slice(2);
    const result=league(dir,Number(lv),Number(jobs));
    const stats=result.species;
    const avg=set=>(set.reduce((s,a)=>s+a.rate,0)/set.length).toFixed(1);
    for(const size of ["t","role"]) {
        const grouping = [...new Set(stats.map(x=>x[size]))];
        console.log(grouping.map(k=>k+" "+avg(stats.filter(s=>s[size]===k))).join("   "));
    }
    const names=set=>set.map(v=>v.name+" "+v.rate+"%").join(" · ");
    const ordered=stats.slice().sort((a,b)=>a.rate-b.rate);
    console.log(names(ordered.slice(0,8)));
    console.log(names(ordered.slice(-8)));
    fs.writeFileSync(path.join(dir,'league-'+lv+'.json'),JSON.stringify(result));
    console.log("PASS LEAGUE",result.games,"games",(result.turns/result.games).toFixed(2),"rounds",result.draws,"draws");
}
module.exports={league};
