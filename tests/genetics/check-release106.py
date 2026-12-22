"""Replay the sanitized catalog and scenario grants in a local Chromium browser.
Usage: python tests/genetics/check-release106.py active-catalog.json scenario-grants.json
Each grant contains s, m, sci, a, grant_data (ob_mutations.metadata.scenario_comparison_v1).
No personal data, credentials or external requests.
"""
import json
import os
from pathlib import Path
import runpy
import sys
from playwright.sync_api import sync_playwright

base=runpy.run_path(str(Path(__file__).with_name("check-browser102.py")))
grants=json.loads(Path(sys.argv[2]).read_text())
targets={(row["s"],row["m"]) for row in grants}
assert len(targets)==len(grants)==19
assert targets=={(r["s"],r["m"]) for r in base["catalog"] if not r["a"] and not r["e"]}|{
    ("Agapornis fischeri","Antracite"),
    ("Neophema elegans","Opalino"),
    ("Neophema elegans","Pallid"),
    ("Neophema elegans","Turchese"),
    ("Rosella comune","Fallow Bronzo"),
    ("Rosella comune","Turchese"),
    ("Neophema pulchella","Petto Arancio"),("Neopsephotus bourkii","Dun Fallow")}
assert all(r["a"] is False and r["grant_data"]["taxon"]==r["sci"] for r in grants)
assert any(x["s"]=="Forpus passerinus" and x["m"]=="Misty" and x["a"] for x in base["catalog"])

exercise=r"""async grants=>{
  const el=id=>document.getElementById(id);
  const check=(v,t)=>{if(!v)throw Error(t)};
  const change=(id,value)=>{const f=el(id);f.value=value;f.dispatchEvent(new Event('change',{bubbles:true}))};
  const choose=(key,name)=>{
    const x=el(key+"Search");x.value=name;x.dispatchEvent(new Event("input",{bubbles:true}));
    const b=[...el(key+"Suggestions").querySelectorAll('button')].find(t=>t.textContent===name);
    check(b,'no choice '+name);b.click();
  };
  const settle=async test=>{for(let i=0;i<100&&!test();i++)await new Promise(r=>setTimeout(r,10));check(test(),'Timed out')};
  const click=async id=>{const b=el(id);b.click();await settle(()=>!b.disabled)};
  const fit=()=>document.documentElement.scrollWidth<=innerWidth+1;
  let matrix=0,genotypes=0,paths=0,denied=0,valid=0;
  // Closed-form allele frequency equations, independent of the app's gamete enumeration.
  for(const dad of [0,1])for(const mom of [0,1])for(let mask=0;mask<64;mask++){
    const counts=Array.from({length:6},(_,i)=>mask&(1<<i)?1:0);
    const res=v105FamilyCheck(String(dad),String(mom),counts,true);
    check(res.models.length===4&&res.total===counts.filter(Boolean).length,"bad input");
    for(const model of res.models){
      const linked=model.code.startsWith("SL"),dom=model.code.endsWith("D");
      const expected=[],actual=[];
      for(let d=0;d<=2;d++)for(let m=0;m<=(linked?1:2);m++){
        if(Number(dom?d>0:d===2)!==dad||Number(dom?m>0:m===(linked?1:2))!==mom)continue;
        const p=d/2,q=linked?m:m/2;
        const male=dom?p+q-p*q:p*q,female=linked?p:male,pooled=(male+female)/2;
        const rates=[male,1-male,female,1-female,pooled,1-pooled];
        if(counts.some((n,i)=>n&&rates[i]===0))continue;
        expected.push([d,m,male,female,pooled].join(","));
      }
      for(const row of model.scenarios)for(const [d,m] of row.parents){
        actual.push([d,m,row.sons,row.daughters,row.pooled].join(","));
        genotypes++;
      }
      check(JSON.stringify(expected.sort())===JSON.stringify(actual.sort())&&!!expected.length===model.compatible,
        "projection "+dad+mom+" "+mask+" "+model.code);
      check(new Set(model.scenarios.map(r=>r.sons+"/"+r.daughters)).size===model.scenarios.length,"duplicate scenarios");
      matrix++;
    }
  }
  check(v106AtLeastOne(.25,4)==="68,36%"&&v106AtLeastOne(.5,4)==="93,75%"&&v106AtLeastOne(.5,300)===">99,99%"&&
    v106AtLeastOne(0,20)==="0%"&&v106AtLeastOne(1,20)==="100%","clutch");
  for(const [p,n] of [[-.1,2],[1.1,2],[NaN,1],[.5,0],[.5,-1],[.5,.1],[.5,Number.MAX_SAFE_INTEGER+1]])check(v106AtLeastOne(p,n)===null,"bad clutch");
  const rule=v21FindRule('Forpus passerinus','Misty');
  check(rule?.inheritance==="ID"&&rule.lineageCheck&&rule.requiresExplicitGenotypes&&!rule.transmissionOnly&&
    !v21FindRule("Forpus passerinus","Fallow")&&!v21FindRule("Forpus conspicillatus","Misty"),"mistaken identity");
  const doses=["aa","Aa","AA"];
  for(const [i,d] of doses.entries())for(const [j,m] of doses.entries()){
    const exp=[(2-i)*(2-j)/4,(2*i+2*j-2*i*j)/4,i*j/4];
    const rows=v22RowsFor(rule,d,m);
    check(rows?.length===exp.filter(Boolean).length&&rows.every(r=>exp[doses.indexOf(r.genotype)]===r.p&&
      r.phenotype===["Non mutato","Singolo fattore","Doppio fattore"][doses.indexOf(r.genotype)]&&r.carrier==="—"),"Misty distribution");
  }
  for(const bad of ["?","","ZmW","ZZ","AA/aa"])check(!v22RowsFor(rule,bad,"Aa")&&!v22RowsFor(rule,"Aa",bad),"bad Misty parent");
  const real=sb;let mode="ok",resume,calls=0;
  sb={from(name){
    const query={};let wanted;
    return {
      select(){return this},eq(k,v){query[k]=v;return this},
      neq(k,v){check(k==="stato_catalogo"&&v==="SUPERSEDED","inactive row");return this},
      contains(k,v){check(k==="metadata","not metadata");wanted=v.scenario_comparison_v1;return this},
      async maybeSingle(){
        calls++;
        if(mode==="offline")throw Error("offline");
        if(name==="ob_app_genetic_catalog_v1"){
          const i=grants.findIndex(r=>r.s===query.specie&&r.m===query.mutazione);
          return {data:i<0?null:{...query,mutation_id:"row"+i,previsione_autorizzata:mode==="promoted"}};
        }
        check(name==="ob_mutations"&&wanted?.catalog_prediction===false&&wanted?.uses_catalog_inheritance===false&&
          wanted?.enabled&&wanted?.assigns_genotype===false&&wanted?.stores_parent_data===false,"grant scope");
        if(mode==="delay")await new Promise(resolve=>{resume=resolve});
        const data=grants[Number(query.id.slice(3))].grant_data;
        const ok=Object.entries(wanted).every(([k,v])=>JSON.stringify(data[k])===JSON.stringify(v));
        return {data:ok&&mode!=="revoked"?{id:query.id}:null};
      }
    };
  }};
  const results=()=>el("v105Results");
  const firstScenario=code=>results().querySelector('[data-hypothesis="'+code+'"]');
  const run=()=>click('v105Run');
  for(const {s,m} of grants){
    const name=s+" "+m;
    choose("v21GenSpecie",s);choose("v34PairM",m);choose("v34PairF","Ancestrale");
    await click("v34PairCalculate");
    const button=el("v34PairStatus").querySelector('button[data-observed="'+m+'"]');
    check(button,name+" missing shortcut");button.click();
    check(el("v105Family").open&&el("v105Trait").value===m&&el("v105Scenarios")&&!v21FindRule(s,m),"context "+name);
    paths++;
    el("v105Scenarios").open=true;
    const before=calls;
    await run();check(results().textContent.includes("entrambi"),"missing parents");
    change("v105Father","0");change("v105Mother","0");change("v105Size","-1");
    await run();check(results().textContent.includes("positivo"),"bad size");
    change("v105Count0","-1");change("v105Size","4");
    await run();check(results().textContent.includes("interi")&&calls===before,"bad counts");
    change("v105Count0","0");await run();
    check(results().querySelectorAll("details").length===4&&firstScenario("AR").textContent.includes("0% oppure 25%")&&
      firstScenario("AR").textContent.includes("68,36%")&&results().textContent.includes("senza dati sui nati"),name+" zero counts "+results().textContent);
    firstScenario("AR").open=true;check(fit(),name+" overflow");
    change("v105Count0","1");check(!results().textContent,"stale forecast");await run();
    check(results().querySelectorAll("details").length===1&&firstScenario("AR").querySelectorAll(".card").length===1&&
      firstScenario("AR").textContent.includes("1 × 1")&&results().querySelectorAll("[data-excluded]").length===3,"shared family "+name);
    change("v105Father","1");change("v105Count0","0");change("v105Count4","1");await run();
    check(firstScenario("SLR").textContent.includes("Tra i maschi 0% · tra le femmine 100%")&&
      firstScenario("SLR").textContent.includes("93,75%")&&!el("v34PairResult").childElementCount,"Z inherited "+name);
    valid+=3;
    for(const reject of ["revoked","promoted","offline"]){
      mode=reject;await run();check(!results().querySelector("details")&&!results().textContent.includes("%")&&
        results().textContent.includes(mode==="offline"?"connessione":"non abilitata"),"gate "+name+" "+reject);
      denied++;
    }
    mode="ok";
  }
  mode="delay";const wait=run();await settle(()=>!!resume);
  change("v105Father","0");resume();await wait;check(!results().textContent,"discard delayed response");mode="ok";
  choose("v21GenSpecie","Cardellino");
  const bird=(id,sesso,mutazione,extra)=>({id,sesso,mutazione,specie:"Cardellino",allevamento_id:"qa",numero:id,...extra});
  const parents={padre_id:"father",madre_id:"mother"};
  V22_GEN_SUBJECTS=[bird("father","Maschio","Ancestrale"),bird("mother","Femmina","Ancestrale"),
    bird("1","Maschio","Alabastro",parents),bird("2","Femmina","Ancestrale",parents),bird("3","Ignoto","",parents)];
  const saved=JSON.stringify(V22_GEN_SUBJECTS);
  allevamentoAttivo={id:"qa"};v22RefreshSubjectSelectors();
  change("v22GenMaschioSoggetto","father");change("v22GenFemminaSoggetto","mother");
  change("v105Pair","0");change("v105Father","0");change("v105Mother","0");
  await run();check(results().textContent.includes("almeno un nato"),"no marked records");
  change("v105Label0","1");change("v105Label1","0");await run();
  check(results().textContent.includes("2 nati considerati · 1 esclusi")&&firstScenario("AR")&&saved===JSON.stringify(V22_GEN_SUBJECTS),"registered family");
  change("v22GenMaschioSoggetto","");change("v22GenFemminaSoggetto","");
  V22_GEN_SUBJECTS=[];v22RefreshSubjectSelectors();window.restoreQaDb=()=>{sb=real};
  choose("v21GenSpecie","Rosella comune");change("v105Trait","Aqua");check(!el("v105Scenarios"),"leaked onto active rule");
  const orig=v21AuthorizedRules,perm=await orig();
  choose("v21GenSpecie","Neophema pulchella");choose("v34PairM","Petto Arancio");choose("v34PairF","Ancestrale");
  v21AuthorizedRules=async()=>perm.filter(p=>p.specie!=="Neophema splendida");
  await click("v34PairCalculate");check(!el("v106Splendid"),"unavailable species offered");v21AuthorizedRules=orig;
  await click("v34PairCalculate");const old=el("v106Splendid");
  check(old&&el("v21GenSpecie").value==="Neophema pulchella","automatic species switch");
  choose("v34PairM","Ancestrale");old.click();check(el("v21GenSpecie").value==="Neophema pulchella","stale switch");
  choose("v34PairM","Petto Arancio");await click("v34PairCalculate");el("v106Splendid").click();
  check(el("v21GenSpecie").value==="Neophema splendida"&&v21GenRule()?.mutation==="Petto Arancio"&&
    !el("v34PairMPhenotype").value&&!el("v34PairFPhenotype").value&&el("v21GenMaschio").value==="?"&&el("v21GenFemmina").value==="?"&&
    !el("v105Results")&&!el("v104Reports").childElementCount,"must reset after species switch");
  return {matrix,genotypes,paths,valid,denied,registered:true,delayedDiscarded:true,splendid:true,misty:9};
}"""

def check_input(page):
    select=base["select"]
    select(page,"v21GenSpecie","Cardellino")
    if not page.locator("#v105Family").evaluate("panel=>panel.open"):
        page.locator("#v105Family summary").first.click()
    page.locator("#v105Father").select_option("0")
    page.locator("#v105Mother").select_option("0")
    page.locator("#v105Observations summary").first.click()
    page.locator("#v105Count0").fill("1")
    page.locator("#v105Observations summary").first.click()
    assert "Nati già osservati · 1" in page.locator("#v105Observations summary").inner_text()
    page.locator("#v105Size").fill("4")
    page.locator("#v105Run").click()
    page.locator("#v105Results [data-hypothesis=AR] summary").click()
    assert "68,36%" in page.locator("#v105Results").inner_text()
    assert page.evaluate("document.documentElement.scrollWidth<=innerWidth+1")

with sync_playwright() as pw:
    browser=pw.chromium.launch(executable_path=os.environ.get("CHROMIUM_PATH"),headless=True)
    try:
        for width in [390,1280]:
            page=browser.new_page(service_workers="block",locale="it-IT",timezone_id="Europe/Rome")
            errors=[]
            page.on("pageerror",lambda e: errors.append(str(e)))
            base["prepare"](page,width)
            report=page.evaluate(exercise,grants)
            check_input(page)
            page.evaluate("window.restoreQaDb()")
            assert not errors,errors
            print(json.dumps({"width":width,**report,"pageErrors":len(errors)}),flush=True)
            page.close()
    finally:
        browser.close()
