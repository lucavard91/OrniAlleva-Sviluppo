"""Local Chromium. Pass catalog.json, scenarios.json (see check-release106.py) and review.json.
review rows: {s,m,sci,a,grant_data,review} from the active species and mutation,
metadata.factor_scenario_v1 and metadata.review_20261222_v108. Only synthetic birds.
"""
from pathlib import Path
import os, runpy, sys, json
from playwright.sync_api import sync_playwright

base=runpy.run_path(str(Path(__file__).with_name("check-browser102.py")))
grants,review=[json.loads(Path(path).read_text()) for path in sys.argv[2:4]]
assert len(review)==11 and sum(bool(r["grant_data"]) for r in review)==3
assert {(r["s"],r["m"]) for r in review}=={(r["s"],r["m"]) for r in base["catalog"] if not r["a"] and not r["e"]}

exercise=r"""async ([grants,review])=>{
  const check=(ok,name)=>{if(!ok)throw Error(name)};
  const el=id=>document.getElementById(id);
  const change=(id,t)=>{const x=el(id);x.value=t;x.dispatchEvent(new Event('change',{bubbles:true}));check(x.value===t,"select "+id+" "+t)};
  const choose=(key,name)=>{
    const x=el(key+"Search");x.value=name;x.dispatchEvent(new Event("input",{bubbles:true}));
    const b=[...el(key+"Suggestions").querySelectorAll('button')].find(t=>t.textContent===name);
    check(b,'no choice '+name);b.click();
  };
  const settle=async test=>{for(let i=0;i<100&&!test();i++)await new Promise(r=>setTimeout(r,10));check(test(),'Timed out')};
  const click=async id=>{const b=el(id);b.click();await settle(()=>!b.disabled)};
  const fit=()=>document.documentElement.scrollWidth<=innerWidth+1;
  check(OB_APP_VERSION==="34.18.109"&&OB_CURRENT_RELEASE.version===OB_APP_VERSION,"version");
  // Enumerate all possible transmissions independently across four matings.
  // C and D are siblings, now parents. A and E each appear in two separate pairs.
  const fam=[["A","B","CD"],["C","E","FG"],["H","D","I"],["A","E","J"]];
  const birds="ABEHCD FGIJ".replace(" ","");
  const female=x=>"BEDGI".includes(x);
  const codes=["AR","AD","SLR","SLD"],valid={};
  for(const key of codes){
    const linked=key.includes('SL'),dom=key.endsWith("D"),combos=valid[key]=new Set(),gen={};
    function enumerate(index,bits){
      if(index===birds.length){combos.add(bits);return;}
      const id=birds[index],single=female(id)&&linked,parents=fam.find(f=>f[2].includes(id));
      let possible=single?[[0],[1]]:[[0,0],[0,1],[1,1]];
      if(parents){
        const [m,f]=parents;
        possible=[...new Set(gen[m])].flatMap(a=>single?[[a]]:[...new Set(gen[f])].map(b=>[a,b]));
      }
      for(const alleles of possible){
        gen[id]=alleles;
        const show=dom?alleles.some(Boolean):alleles.every(Boolean);
        enumerate(index+1,bits|(Number(show)<<index));
      }
    }
    enumerate(0,0);
  }
  let pedigree=0;
  const reg=(dad,mom,kids,state)=>{
    const counts=Array(6).fill(0);
    const children=[...kids].map(id=>{
      const sex=Number(female(id)),visible=state(id);
      counts[2*sex+Number(visible==="0")]++;
      return {id,sex,visible};
    });
    return {dad,mom,kind:"registered",father:state(dad),mother:state(mom),counts,children};
  };
  for(let mask=0;mask<1<<birds.length;mask++){
    const state=id=>String((mask>>birds.indexOf(id))&1);
    const rows=fam.map(x=>reg(...x,state)).reverse(),res=v108CompareLine(rows);
    check(res.total===6&&!res.error,"invalid family "+mask);
    for(const m of res.models){
      check(m.compatible===valid[m.code].has(mask),"wrong joint outcome "+m.code+" "+mask);
      pedigree++;
    }
  }
  const r=(...args)=>reg(...args,()=>"0");
  const a=r("A","B","CD");
  check(v108CompareLine([a,a]).error.includes("già"),"duplicate pair");
  check(v108CompareLine([a,r("C","E","A")]).error.includes("ciclo"),"cycle");
  check(v108CompareLine([a,r("H","E","C")]).error.includes("più volte"),"duplicate child");
  check(v108CompareLine([a,r("B","E","H")]).error.includes("sesso"),"parent sex");
  check(v108CompareLine([a,{...r("C","E","H"),father:"1"}]).error.includes("diverso"),"child state");
  check(v108CompareLine([{...a,counts:Array(6).fill(1)}]).error.includes("coincidono"),"bad counts");
  check(v108CompareLine([{...a,kind:"manual"},r("C","E","F")]).error.includes("doppioni"),"mixed data");
  check(v108CompareLine([{...a,kind:"manual",counts:[Number.MAX_SAFE_INTEGER,0,0,0,0,0]},
    {...a,kind:"manual",mom:"E"}]).error.includes("totale"),"overflow");
  const saved=sb;let mode="ok",resume,calls=0;
  sb={from(name){
    const q={};let wanted;
    return {
      select(){return this},eq(k,v){q[k]=v;return this},
      neq(k,v){check(k==="stato_catalogo"&&v==="SUPERSEDED","inactive row");return this},
      contains(k,v){check(k==="metadata","missing metadata");wanted=v;return this},
      async maybeSingle(){
        calls++;
        if(mode==="offline")throw Error("offline");
        if(name==="ob_app_genetic_catalog_v1"){
          const i=review.findIndex(r=>r.s===q.specie&&r.m===q.mutazione);
          return {data:i<0?null:{...q,mutation_id:"row"+i,previsione_autorizzata:mode==="promoted"}};
        }
        check(name==="ob_mutations"&&wanted?.factor_scenario_v1&&wanted?.scenario_comparison_v1,"gates");
        if(mode==="delay")await new Promise(resolve=>{resume=resolve});
        const row=review[Number(q.id.slice(3))],v=row.grant_data;
        const base=grants.find(g=>g.s===row.s&&g.m===row.m)?.grant_data;
        const matches=(a,b)=>Object.entries(a).every(([k,x])=>JSON.stringify(b[k])===JSON.stringify(x));
        const ok=matches(wanted.factor_scenario_v1,v)&&matches(wanted.scenario_comparison_v1,base);
        return {data:ok&&mode!=="revoked"?{id:q.id}:null};
      }
    };
  }};
  let contexts=0,doses=0,denied=0,switches=0;
  const add=()=>el("v105AddPair").click(),error=()=>el("v105LineError").textContent;
  const result=()=>el("v105LineResult");
  const fill=(d,m,codeD,codeM,i,n)=>{
    change("v105Father",d);change("v105Mother",m);
    change("v105Code0",codeD);change("v105Code1",codeM);change("v105Count"+i,n);
  };
  const doseRun=()=>click("v105FactorRun");
  const doseOut=()=>el("v105FactorOut");
  for(const row of review){
    const {s,m,sci,grant_data:v,review:doc}=row;
    const hint=v103ReviewHint(s,m);
    check(hint.compareLine&&hint.note===doc.reason_it&&hint.source===doc.source&&hint.secondary===doc.secondary&&
      hint.scientific===sci&&row.a===false&&!v21FindRule(s,m)&&!!hint.factorTrial===!!v,"data "+s+m);
    choose("v21GenSpecie",s);choose("v34PairM",m);choose("v34PairF","Ancestrale");
    await click("v34PairCalculate");
    const status=el("v34PairStatus");
    check(!status.textContent.includes("undefined")&&!el("v34PairResult").childElementCount,"no regular forecast");
    const link=status.querySelector("button[data-new-species]");
    if(s.startsWith("Forpus")){
      check(link?.dataset.newSpecies==="Forpus coelestis"&&el("v21GenSpecie").value===s,"species advice "+s+m);
    }else check(!link,"unexpected route");
    status.querySelector("button[data-observed]").click();
    check(el("v105Trait").value===m&&el("v105Line")&&!!el("v105Factor")===!!v,"context "+s+m);
    el("v105Line").open=true;
    const old=calls;
    add();check(error(),"empty form");
    fill("0","0","A","B",0,"1");add();
    check(!error()&&result().textContent.includes("seconda coppia")&&!el("v105Father").value&&el("v105Count0").value==="0","manual 1");
    fill("0","0","a","b",0,"1");add();check(error().includes("già"),"duplicate normalized");
    fill("1","0","A","C",0,"1");add();check(error().includes("diverso"),"parent mismatch");
    change("v105Father","0");change("v105Count4","2");add();
    const possible=()=>[...result().querySelectorAll('[data-compatible="true"]')].map(e=>e.dataset.lineModel).join();
    check(!error()&&possible()==="AR"&&result().textContent.includes("4 nati")&&result().textContent.includes("Sesso da definire 2 su 2")&&
      !result().textContent.includes("%")&&calls===old&&fit(),"manual 2 "+s+" "+m+" "+result().textContent);
    el("v105LineRows").querySelector('button').click();check(!result().querySelector("li"),"remove");
    contexts++;
    if(v){
      el("v105Factor").open=true;
      await doseRun();check(doseOut().textContent.includes("entrambi")&&calls===old,"no default");
      for(const i of [0,1,2])for(const j of [0,1,2]){
        change("v105FactorDad",String(i));change("v105FactorMom",String(j));
        check(!doseOut().textContent,"stale factor");await doseRun();
        const expected=[0,0,0],alleles=[[0,0],[0,1],[1,1]];
        for(const x of alleles[i])for(const y of alleles[j])expected[x+y]+=25;
        const actual=[...doseOut().querySelectorAll('li')].map(t=>Number(t.textContent.match(/(\d+)%/)[1]));
        check(expected.join()===actual.join()&&doseOut().textContent.includes("Ipotesi teorica")&&fit(),"doses "+s+i+j);
        doses++;
      }
      for(const bad of ["?","-1","1.0","",null,1,"3"])check(!v108FactorRates(bad,"1")&&!v108FactorRates("1",bad),"factor input");
      for(const reject of ["revoked","promoted","offline"]){
        mode=reject;await doseRun();
        check(!doseOut().textContent.includes("%")&&doseOut().textContent.includes(reject==="offline"?"connessione":"non abilitata"),"permission "+reject);
        denied++;
      }
      mode="delay";resume=null;const waiting=doseRun();await settle(()=>!!resume);
      change("v105FactorMom","0");resume();await waiting;
      check(!doseOut().textContent,"late response");mode="ok";
    }
    if(link){
      link.click();check(el("v21GenSpecie").value==="Forpus coelestis"&&!el("v105Line")&&
        v21GenRule()?.mutation===m&&el("v21GenMaschio").value==="?"&&el("v21GenFemmina").value==="?","fresh pair "+s+m);
      switches++;
    }
  }
  window.restoreQaDb=()=>{sb=saved};
  choose("v21GenSpecie","Neophema elegans");change("v105Trait","Pallid");
  check(!el("v105Line")&&!el("v105Factor")&&el("v105Scenarios"),"unrelated panel");
  choose("v21GenSpecie","Cardellino");
  const bird=(id,sesso,mutazione,m,f)=>({id,sesso,mutazione,specie:"Cardellino",allevamento_id:"qa",numero:id,padre_id:m,madre_id:f});
  V22_GEN_SUBJECTS=[bird("A","Maschio","Ancestrale"),bird("B","Femmina","Ancestrale"),bird("E","Femmina","Ancestrale"),
    bird("C","Maschio","Alabastro","A","B"),bird("D","Femmina","Ancestrale","A","B"),bird("G","Ignoto","","A","B"),
    bird("F","Femmina","Alabastro","C","E"),{...bird("Q","Maschio","Alabastro","A","B"),allevamento_id:"other"},
    {...bird("X","Femmina","Alabastro","C","E"),nel_cestino:true}];
  const before=JSON.stringify(V22_GEN_SUBJECTS);
  allevamentoAttivo={id:"qa"};v22RefreshSubjectSelectors();
  check(el("v105Pair").options.length===3&&el("v105Pair").options[1].text.includes("3 nati"),"holding");
  el("v105Family").open=true;el("v105Line").open=true;
  change("v105Pair","0");change("v105Father","0");change("v105Mother","0");
  change("v105Label0","1");change("v105Label1","0");add();
  check(el("v105LineRows").textContent.includes("esclusi 1")&&el("v105Code0").closest("div").hidden,"not all chicks used");
  change("v105Pair","1");change("v105Father","0");change("v105Mother","0");change("v105Label0","1");add();
  check(error().includes("diverso"),"parent from earlier family");
  change("v105Father","1");add();
  check(result().textContent.includes("3 nati")&&result().querySelector('[data-line-model="AR"]').dataset.compatible==="true"&&fit(),"registered multi");
  check(JSON.stringify(V22_GEN_SUBJECTS)===before,"immutable");
  change("v105Pair","");fill("0","0","A","B",0,"1");add();check(error().includes("doppioni"),"mixed input");
  V22_GEN_SUBJECTS=[];v22RefreshSubjectSelectors();
  check(!result().textContent,"reset");
  return {contexts,pedigree,doses,denied,switches,registered:true,delayedDiscarded:true};
}"""

def tap(page):
    base["select"](page,"v21GenSpecie","Rosella comune")
    if not page.locator("#v105Family").evaluate("panel=>panel.open"):
        page.locator("#v105Family summary").first.click()
    page.locator("#v105Trait").select_option("Viola")
    page.locator("#v105Factor summary").click()
    page.locator("#v105FactorDad").select_option("1")
    page.locator("#v105FactorMom").select_option("1")
    page.locator("#v105FactorRun").click()
    page.locator("#v105FactorOut li").first.wait_for(state="visible")
    assert [t.split(" · ")[1] for t in page.locator("#v105FactorOut li").all_text_contents()]==["25%","50%","25%"]
    page.evaluate("window.restoreQaDb()")
    page.locator("#v105Line summary").click()
    for i in [1,2]:
        page.locator("#v105Father").select_option("0")
        page.locator("#v105Mother").select_option("0")
        if not page.locator("#v105Observations").evaluate("panel=>panel.open"):
            page.locator("#v105Observations summary").click()
        page.locator("#v105Count0").fill(str(i))
        page.locator("#v105Code0").fill("M1")
        page.locator("#v105Code1").fill("F"+str(i))
        page.locator("#v105AddPair").click()
    assert "3 nati" in page.locator("#v105LineResult").inner_text()
    assert page.evaluate("document.documentElement.scrollWidth<=innerWidth+1")

with sync_playwright() as pw:
    browser=pw.chromium.launch(executable_path=os.environ.get("CHROMIUM_PATH"),headless=True)
    try:
        for width in [390,1280]:
            page=browser.new_page(service_workers="block",locale="it-IT",timezone_id="Europe/Rome")
            errors=[]
            page.on("pageerror",lambda e: errors.append(str(e)))
            base["prepare"](page,width)
            report=page.evaluate(exercise,[grants,review])
            tap(page)
            assert not errors,errors
            print(json.dumps({"width":width,**report,"pageErrors":len(errors)}),flush=True)
            page.close()
    finally:
        browser.close()
