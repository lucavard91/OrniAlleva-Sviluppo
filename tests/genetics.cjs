const fs=require('node:fs'),vm=require('node:vm'),assert=require('node:assert/strict');
const html=fs.readFileSync(require('node:path').join(__dirname,'../index.html'),'utf8');
const ctx={};vm.createContext(ctx);
vm.runInContext(html.slice(html.indexOf('function v21GametesAutosomal'),html.indexOf('function v21RenderCalc')),ctx);
let positive=0,negative=0;
const close=(a,b)=>assert(Math.abs(a-b)<1e-10);
// Independent binomial oracle: probability of a gamete carrying A.
const prob={AA:1,Aa:.5,aa:0};
for(const mode of ['AR','AD','ADL','ID'])for(const m of Object.keys(prob))for(const f of Object.keys(prob)){
 const rows=ctx.v21Autosomal(m,f,mode);
 if(mode==='ADL'&&(m==='AA'||f==='AA')){assert.equal(rows,null);negative++;continue;}
 const a=prob[m],b=prob[f],want={AA:a*b,Aa:a*(1-b)+(1-a)*b,aa:(1-a)*(1-b)};
 for(const [g,p] of Object.entries(want))close(rows.find(r=>r.genotype===g)?.p||0,p);
 close(rows.reduce((n,r)=>n+r.p,0),1);positive++;
 if(mode==='AR')assert(rows.every(r=>(r.carrier==='Sì')===(r.genotype==='Aa')));
}
for(const m of ['ZZ','ZmZ','ZmZm'])for(const f of ['ZW','ZmW']){
 const rows=ctx.v21SexLinked(m,f),maleMut={ZZ:0,ZmZ:.5,ZmZm:1}[m];
 close(rows.filter(r=>r.sex==='Femmina').reduce((n,r)=>n+r.p,0),.5);
 close(rows.filter(r=>r.sex==='Femmina'&&r.phenotype==='Mutata').reduce((n,r)=>n+r.p,0),maleMut*.5);
 assert(rows.filter(r=>r.sex==='Femmina').every(r=>r.carrier==='No'));positive++;
}
for(const bad of ['?',null,'','invalid','aA']){
 for(const mode of ['AR','AD','ADL','ID']){assert.equal(ctx.v21Autosomal(bad,'Aa',mode),null);assert.equal(ctx.v21Autosomal('Aa',bad,mode),null);negative+=2;}
 assert.equal(ctx.v21SexLinked(bad,'ZW'),null);assert.equal(ctx.v21SexLinked('ZZ',bad),null);negative+=2;
}
assert.equal(ctx.v21Autosomal('Aa','Aa','unknown'),null);negative++;
for(const m of ['BA/ba','bA/Ba']){assert.equal(ctx.v21LinkedBrunoAgata(m,'ba/W'),null);negative++;}
const rows=ctx.v21LinkedBrunoAgata('ba/ba','ba/W');assert(rows.every(r=>r.phenotype==='Isabella'));close(rows.reduce((n,r)=>n+r.p,0),1);positive++;
console.log(JSON.stringify({positive,negative,status:'PASS',scope:'Calculation engines; does not validate biological sources or live permissions'}));
