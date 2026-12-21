"""Usage: python tests/genetics/check-release104.py active-catalog.json report-permissions.json
Replays catalog rows and the scoped marker grants, without credentials, network or real birds.
The second input is [{s,m,sci,a,e,grant_data}] from ob_app_genetic_catalog_v1 and
ob_mutations.metadata.report_arithmetic_v1 for release 34.18.104.
"""
from pathlib import Path
import json
import os
import runpy
import sys
from playwright.sync_api import sync_playwright

base = runpy.run_path(str(Path(__file__).with_name('check-browser102.py')))
reports = json.loads(Path(sys.argv[2]).read_text())
assert len(reports) == len({(r["s"],r["m"]) for r in reports}) == 35
assert sum(r["e"] for r in reports) == 14
assert {(r["s"],r["m"]) for r in reports if r["a"]} == {("Rosella comune","Aqua"),("Pyrrhura molinae","Fattore Scuro")}
assert all(r["sci"] == r["grant_data"]["taxon"] for r in reports)

exercise = r"""async reports=>{
  const el=id=>document.getElementById(id);
  const check=(ok,name)=>{if(!ok)throw Error(name)};
  const change=(id,value)=>{const x=el(id);x.value=value;x.dispatchEvent(new Event("change",{bubbles:true}));};
  const settle=async button=>{for(let n=0;n<100&&button.disabled;n++)await new Promise(r=>setTimeout(r,5));check(!button.disabled,"timed out");};
  const click=async id=>{const b=el(id);b.click();await settle(b)};
  const choose=(field,term,label=term)=>{
    const search=el(field+'Search');search.value=term;search.dispatchEvent(new Event('input',{bubbles:true}));
    const b=[...el(field+'Suggestions').querySelectorAll('button')].find(q=>q.textContent===label);
    check(b,'missing choice '+label);b.click();
  };
  let mode='yes',resume=null,calls=0;
  const old=sb;
  sb={from(name){
    const query={};let contains={};
    return {select(){return this},eq(k,v){query[k]=v;return this},neq(k,v){check(k==='stato_catalogo'&&v==='SUPERSEDED','include superseded');return this},
      contains(k,v){check(k==='metadata','unknown permission');contains=v.report_arithmetic_v1;return this},
      async maybeSingle(){
        calls++;
        if(mode==='error')return {error:Error('offline')};
        if(name==='ob_app_genetic_catalog_v1'){
          const i=reports.findIndex(r=>r.s===query.specie&&r.m===query.mutazione);
          if(i<0)return {data:null};
          return {data:{...query,mutation_id:'qa'+i,previsione_autorizzata:mode==='changed'?!reports[i].a:reports[i].a}};
        }
        check(name==='ob_mutations','unexpected data access');
        if(mode==='delay')await new Promise(resolve=>{resume=resolve});
        const row=reports[Number(query.id.slice(2))],grant=row.grant_data;
        check(contains?.requires_both_reports&&contains.enabled&&contains.phenotype_prediction===false&&contains.carrier_inference===false&&contains.uses_catalog_inheritance===false,'missing permission condition');
        const ok=Object.keys(contains).every(key=>grant[key]===contains[key]);
        return {data:ok&&mode!=='revoked'?{id:query.id}:null};
      }};
  }};
  const data=(sex,code,chr,n)=>{
    change('v104'+sex+'Marker',code);
    change('v104'+sex+'Chrom',chr);
    change('v104'+sex+'Copies',n);
  };
  const confirm=()=>{if(!el("v104Confirm").checked)el("v104Confirm").click()};
  const rows=()=>[...el("v104Output").querySelectorAll("li")].map(x=>x.textContent);
  const no=async fragment=>{
    await click('v104Compute');
    check(!rows().length&&el('v104Output').textContent.includes(fragment),"expected "+fragment+" got "+el("v104Output").textContent);
  };
  const visible=()=>document.documentElement.scrollWidth<=innerWidth+1;
  let valid=0,blocked=0,advanced=0;
  for(const {s,m,sci,a} of reports){
    const tag=s+' '+m;
    choose("v21GenSpecie",s);
    choose("v34PairM",m,obReadableMutationName(m,s));
    choose("v34PairF","Ancestrale");
    await click("v34PairCalculate");
    check(!!v21FindRule(s,m)===a&&el("v104Reports").querySelector("details"),tag+" no fallback "+el("v34PairStatus").textContent);
    const details=el("v104Reports").querySelector("details");
    details.open=true;
    check(details.textContent.includes(sci)&&!el("v104Confirm").checked&&visible(),tag+" taxon and display");
    const before=calls;
    data("M","X.23","A","1");data("F","X.23","A","1");
    await no('Conferma');
    data("F","X.24","A","1");confirm();await no("stesso codice");
    data("F","X.23","Z","1");confirm();await no("stesso tipo");
    data("F","X.23","A","");confirm();await no("numero di copie");
    check(calls===before,tag+" invalid data should be blocked locally");
    data("F","X.23","A","1");confirm();await click("v104Compute");
    check(rows().length===3&&rows().filter(s=>s.includes('25%')).length===2&&rows().some(s=>s.startsWith('50%')&&s.includes("una copia")),tag+" autosomal "+rows());
    data("M","X.23","Z","2");check(rows().length===0&&!el('v104Confirm').checked,tag+' stale result');
    data("F","X.23","Z","0");check(el("v104FCopies").options[3].disabled,tag+' female dose');
    confirm();await click("v104Compute");
    check(rows().length===2&&rows().every(t=>t.includes("50%")&&t.includes("una copia"))&&rows().some(t=>t.includes('Maschio'))&&rows().some(t=>t.includes("Femmina")),tag+" Z "+rows());
    check(visible()&&!/portatore|mutato|mutata/i.test(el("v104Output").textContent),tag+' scope');
    mode="revoked";await no("non abilitato");mode="changed";await no("non abilitato");mode="error";await no("connessione");mode="yes";
    valid+=2;blocked+=7;
    if(a){el("v34PairAdvanced").open=false;continue;}
    el("v34PairAdvanced").open=true;
    choose('v21GenMutazione',m,obReadableMutationName(m,s));await click("v21GenCalcola");
    check(el("v104Reports").querySelector("details")?.open&&el("v104MMarker").value==="",tag+" advanced");
    advanced++;
    el("v34PairAdvanced").open=false;
  }
  data('M','X.23','A','1');data('F','X.23','A','1');confirm();
  mode='delay';const btn=el("v104Compute");btn.click();
  for(let n=0;n<100&&!resume;n++)await new Promise(r=>setTimeout(r,5));
  check(resume,'request not started');change('v104MCopies','2');resume();await settle(btn);
  check(rows().length===0&&!el('v104Confirm').checked,'delayed result');
  mode='yes';sb=old;
  const marker=(chr,n)=>({id:"X.23",chr,n:String(n)});
  let matrix=0;
  for(const chr of ['A','Z'])for(const m of [0,1,2])for(const f of [0,1,2]){
    const result=v104MarkerRows(marker(chr,m),marker(chr,f),true,'Dummy');
    if(chr==="Z"&&f===2){check(result.error&&!result.rows,"female cannot have two Z");continue;}
    const actual=result.rows;
    check(Math.abs(actual.reduce((t,r)=>t+r.p,0)-1)<1e-10,'total probability');
    const weights=(p,q)=>[(1-p)*(1-q),p*(1-q)+(1-p)*q,p*q];
    const expected=chr==='A'?[weights(m/2,f/2)]:[weights(m/2,f).map(y=>y/2),[(1-m/2)/2,m/4,0]];
    expected.forEach((byCopy,sex)=>byCopy.forEach((p,i)=>{
      const sexName=chr==='A'?'Maschi e femmine':sex?'Femmina':'Maschio';
      const prefix=['Nessuna','Una','Due'][i];
      const prob=actual.filter(r=>r.sex===sexName&&r.phenotype.startsWith(prefix)).reduce((v,r)=>v+r.p,0);
      check(Math.abs(prob-p)<1e-10,'incorrect distribution');
    }));
    matrix++;
  }
  check(!v104ReportContext('Canarino domestico','Bianco recessivo')&&!v104ReportContext('Diamante Mandarino','Grizzle'),'unrelated rule leaked');
  choose('v21GenSpecie','Cardellino');
  check(!el('v104Reports').childElementCount,'report remained after species change');
  const holding='holding1',s='Cardellino';
  const bird=(id,sesso,mutazione,more={})=>({id,sesso,specie:s,mutazione,allevamento_id:holding,numero:id,...more});
  const child=(id,sex,name,extra={})=>bird(id,sex,name,{padre_id:'dad',madre_id:'mom',...extra});
  const birds=[bird('dad','Maschio','Bruno'),bird('mom','Femmina','Ancestrale'),bird('mom2','Femmina','Bruno'),
    child('a','Maschio','Bruno'),child('b','Femmina','Bruno'),child('c','Indefinito',''),
    child('d','Femmina','Agata',{madre_id:'mom2'}),child('e','Maschio','Falso',{nel_cestino:true}),
    child('f','Femmina','Falso',{specie:'Canarino'}),child('g','Femmina','Falso',{allevamento_id:'holding2'}),
    child('h','Maschio','Falso',{padre_id:null,padre:'dad'}),child('i','Maschio','Falso',{padre_id:'mom',madre_id:'dad'}),
    child('j','Maschio','Falso',{madre_id:'missing'}),child('dup','Maschio','Falso'),child('dup','Maschio','Falso')];
  const all=v104ObservedPairs(birds,s,null,null,holding);
  check(all.length===2&&all[0].total===3&&all[1].total===1,'family grouping');
  check(!v104ObservedPairs(birds,s,null,null,'holding2').length,'holding isolation');
  const target=v104ObservedPairs(birds,s,'dad','mom',holding);
  check(target.length===1&&target[0].labels.get("Bruno").male===1&&target[0].labels.get("Bruno").female===1&&target[0].labels.get("Varietà non indicata").unknown===1,'filtered counts');
  allevamentoAttivo={id:holding};V22_GEN_SUBJECTS=birds;v22RefreshSubjectSelectors();
  change("v22GenMaschioSoggetto","dad");change("v22GenFemminaSoggetto","mom");
  const panel=el("v104Observed");panel.open=true;
  check(panel.textContent.includes("registrati · 3")&&!panel.textContent.includes("Falso")&&panel.textContent.includes("sesso da definire 1"),"pair display "+panel.textContent);
  check(!v104OfferReport("Cardellino","Alabastro"),"report must be manual");
  change("v22GenFemminaSoggetto","mom2");
  check(panel.textContent.includes("registrati · 1")&&panel.textContent.includes("Agata"),"selection refresh");
  return {contexts:reports.length,valid,blocked,advanced,matrix,delayedDiscarded:true,recordedFamilies:all.length};
}"""

def check_interaction(page):
    for key,term in [("v21GenSpecie","Cardellino"),("v34PairM","Alabastro"),("v34PairF","Ancestrale")]:
        base["select"](page,key,term)
    page.locator("#v34PairCalculate").click()
    page.locator("#v104Reports summary").click()
    for sex in ("M","F"):
        page.locator("#v104"+sex+"Marker").fill("TEST.23")
        page.locator("#v104"+sex+"Chrom").select_option("A")
        page.locator("#v104"+sex+"Copies").select_option("1")
    page.locator("#v104Confirm").check()
    clear=page.get_by_role("button",name="Cancella dati dei referti")
    clear.click()
    assert page.locator("#v104MMarker").input_value()==""
    assert not page.locator("#v104Confirm").is_checked()
    page.locator("#v104Compute").click()
    assert "Conferma" in page.locator("#v104Output").inner_text()
    assert page.evaluate("document.documentElement.scrollWidth<=innerWidth+1")


if __name__ == "__main__":
    with sync_playwright() as pw:
        browser = pw.chromium.launch(executable_path=os.environ.get('CHROMIUM_PATH'),headless=True)
        try:
            for width in [390,1280]:
                page=browser.new_page(service_workers="block",locale="it-IT",timezone_id="Europe/Rome")
                errors=[]
                page.on("pageerror",lambda e: errors.append(str(e)))
                base["prepare"](page,width)
                check_interaction(page)
                page.reload()
                base["prepare"](page,width)
                result=page.evaluate(exercise,reports)
                assert not errors,errors
                print(json.dumps(dict(width=width,**result)),flush=True)
                page.close()
        finally:
            browser.close()
