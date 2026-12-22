"""Run with the same anonymous catalog snapshot and Playwright as check-browser102.py.
No external calls. Synthetic families. No write to the user's data.
    python tests/genetics/check-release105.py /path/to/active-catalog.json
"""
import json
import os
from pathlib import Path
import runpy
from playwright.sync_api import sync_playwright

base=runpy.run_path(str(Path(__file__).with_name("check-browser102.py")))
catalog=base["catalog"]
promoted=[("Rosella comune","Aqua"),("Pyrrhura molinae","Fattore Scuro")]
# Observation stays available after the name-only exclusions in v106 and v107.
reviewed=[
    ("Agapornis fischeri","Antracite"),
    ("Neophema elegans","Opalino"),
    ("Neophema elegans","Pallid"),
    ("Neophema elegans","Turchese"),
    ("Rosella comune","Fallow Bronzo"),
    ("Rosella comune","Turchese"),
    ("Neophema pulchella","Petto Arancio"),("Neopsephotus bourkii","Dun Fallow")]
targets=[(r["s"],r["m"]) for r in catalog if not r["a"] and not r["e"]]+promoted+reviewed
assert len(set(targets))==len(targets)==21
assert all(any(r["s"]==s and r["m"]==m and r["a"] for r in catalog) for s,m in promoted)

exercise=r"""async targets=>{
  const el=id=>document.getElementById(id);
  const check=(v,t)=>{if(!v)throw Error(t)};
  const change=(id,value)=>{const f=el(id);f.value=value;f.dispatchEvent(new Event('change',{bubbles:true}))};
  const choose=(key,name)=>{
    const x=el(key+"Search");x.value=name;x.dispatchEvent(new Event("input",{bubbles:true}));
    const b=[...el(key+"Suggestions").querySelectorAll('button')].find(t=>t.textContent===name);
    check(b,'no choice '+name);b.click();
  };
  const okWidth=()=>document.documentElement.scrollWidth<=innerWidth+1;
  let comparisons=0,allelic=0,autosomal=0,contexts=0;
  // Independent truth table for binary traits. 0/1 is mandatory, * permits either.
  for(const dad of ["0","1"])for(const mom of ["0","1"]){
    const ar=dad+mom==="11"?"1":"*",ad=dad+mom==="00"?"0":"*";
    const expect={
      AR:[ar,ar],AD:[ad,ad],
      SLR:[mom==="0"?"0":dad==="1"?"1":"*",dad==="1"?"1":"*"],
      SLD:[mom==="1"?"1":dad==="0"?"0":"*",dad==="0"?"0":"*"]
    };
    for(let mask=1;mask<64;mask++){
      const n=Array.from({length:6},(_,i)=>mask&(1<<i)?3:0);
      const res=v105FamilyCheck(dad,mom,n);
      check(res.models.length===4&&res.total===n.reduce((a,b)=>a+b),"matrix "+mask);
      for(const row of res.models){
        const valid=n.every((count,i)=>!count||expect[row.code].some((v,sex)=>
          (i>=4||Math.floor(i/2)===sex)&&(v==="*"||v===(i%2?"0":"1"))));
        check(valid===row.compatible&&!!row.reason===!valid,"pattern "+dad+mom+" "+mask+" "+row.code);
        comparisons++;
      }
    }
  }
  for(const bad of [[],[0,0,0,0,0,0],[1,1,1,1,1,-1],[1,.5,1,1,1,1],[1,NaN,1,1,1,1],[1,1,1,1,1,Infinity],[1,1,1,1,1,Number.MAX_SAFE_INTEGER]]){
    check(v105FamilyCheck("1","1",bad).error,"bad counts");
  }
  const aqua=v21FindRule("Rosella comune","Aqua"),dark=v21FindRule("Pyrrhura molinae","Fattore Scuro");
  const permissions=await v21AuthorizedRules();
  for(const r of [aqua,dark]){
    check(r.transmissionOnly&&r.requiresExplicitGenotypes&&r.lineageCheck&&v21RuleAuthorized(r,permissions)&&!v21RuleAuthorized(r,[]),"gate");
    for(const sex of ["M","F"])check(v22KnownGenotype({specie:r.species,mutazione:r.mutation},r,sex)==="?","guess");
    for(const g of ["?","","WT/Turchese","Aqua/WT","Aa/aa","ZmW"])check(!v22RowsFor(r,g,g),"bad parent "+g);
  }
  const genes=["WT/WT","WT/Aqua","WT/Blu","Aqua/Aqua","Aqua/Blu","Blu/Blu"];
  const toKey=g=>g.split("/").sort().join("/");
  for(const m of genes)for(const f of genes){
    const probs={};
    for(const a of m.split("/"))for(const b of f.split("/")){
      const k=toKey(a+"/"+b);probs[k]=(probs[k]||0)+.25;
    }
    const rows=v22RowsFor(aqua,m,f);
    check(rows?.length===Object.keys(probs).length&&new Set(rows.map(r=>r.genotype)).size===rows.length&&
      rows.every(r=>genes.includes(r.genotype)&&probs[toKey(r.genotype)]===r.p&&r.carrier==="—"&&r.phenotype&&!/portator|mutat[ao]|turchese/i.test(r.phenotype)),m+" "+f);
    allelic++;
  }
  for(const key of ["lineageCheck","transmissionOnly","requiresExplicitGenotypes","alleles","phenotypes"]){
    check(!v22RowsFor({...aqua,[key]:null},"WT/Aqua","Aqua/Blu"),"unsafe incomplete "+key);
  }
  check(!v22RowsFor({...aqua,phenotypes:{...aqua.phenotypes,"WT/WT":""}},"WT/Aqua","WT/Blu"),"incomplete outcome");
  const dose=["AA","Aa","aa"];
  for(const [i,m] of dose.entries())for(const [j,f] of dose.entries()){
    const expected=[(2-i)*(2-j)/4,(i*(2-j)+j*(2-i))/4,i*j/4];
    const rows=v22RowsFor(dark,m,f);
    check(rows.length===expected.filter(x=>x).length&&rows.every(r=>r.p===expected[dose.indexOf(r.genotype)]&&r.carrier==="—"),"D "+m+" "+f);
    autosomal++;
  }
  for(const [s,m] of targets){
    choose('v21GenSpecie',s);
    const panel=el("v105Family");check(!panel.hidden&&panel.querySelector("summary").textContent.includes(s),"panel "+s);
    panel.open=true;change("v105Trait",m);
    check(el("v105Trait").value===m&&panel.querySelector('a[href^="https://"]'),s+" "+m+" missing source");
    check(el("v105Pair").value===""&&!el("v105Father").value&&!el("v105Mother").value,"stale family");
    const result=el("v105Outcome"),click=()=>el("v105Compare").click();
    click();check(result.textContent.includes("entrambi"),"parents required");
    change("v105Father","1");change("v105Mother","0");click();
    check(result.textContent.includes("almeno un nato"),"no children");
    change("v105Count0","1.5");click();check(result.textContent.includes("interi"),"fraction");
    change("v105Count0","0");change("v105Count1","3");change("v105Count2","2");click();
    check(result.querySelectorAll("li").length===4&&result.querySelector('[data-model=SLR]').dataset.compatible==="true"&&
      !result.textContent.includes("%")&&result.textContent.includes("5 nati")&&okWidth(),"compatibility display "+s+" "+m);
    change("v105Count3","1");check(!result.textContent,"stale result");click();
    check(result.querySelector('[data-model=SLR]').dataset.compatible==="false"&&result.textContent.includes("femmina senza"),"sex conflict");
    contexts++;
  }
  choose("v21GenSpecie","Canarino");check(el("v105Family").hidden&&!el("v105Outcome"),"unrelated panel");
  choose("v21GenSpecie","Cardellino");
  const rec=(id,sesso,mutazione,extra)=>({id,sesso,mutazione,specie:"Cardellino",allevamento_id:"qa",numero:id,...extra});
  const parents={padre_id:"m",madre_id:"f"};
  V22_GEN_SUBJECTS=[rec("m","Maschio","Alabastro"),rec("f","Femmina","Ancestrale"),
    rec("1","Maschio","Ancestrale",parents),rec("2","Femmina","Alabastro",parents),rec("3","Ignoto","",parents),
    rec("4","Femmina","Altro",{...parents,allevamento_id:"elsewhere"}),rec("5","Maschio","Altro",{...parents,nel_cestino:true})];
  allevamentoAttivo={id:"qa"};v22RefreshSubjectSelectors();
  change("v22GenMaschioSoggetto","m");change("v22GenFemminaSoggetto","f");
  const before=JSON.stringify(V22_GEN_SUBJECTS);
  el("v105Family").open=true;
  check(el("v105Pair").options.length===2&&el("v105Pair").options[1].text.includes("3 nati"),"isolated parents");
  change("v105Pair","0");change("v105Father","1");change("v105Mother","0");
  el("v105Compare").click();check(el("v105Outcome").textContent.includes("almeno un nato"),"no implicit assignments");
  change("v105Label0","0");change("v105Label1","1");el("v105Compare").click();
  check(el("v105Outcome").textContent.includes("2 nati considerati · 1 esclusi")&&okWidth(),"selection count");
  change("v105Label2","0");el("v105Compare").click();
  check(el("v105Outcome").textContent.includes("Sesso da definire 1")&&JSON.stringify(V22_GEN_SUBJECTS)===before,"immutable records");
  change("v105Pair","");check(!el("v105Outcome").textContent&&!el("v105Father").value,"reset counts");
  change("v22GenMaschioSoggetto","");change("v22GenFemminaSoggetto","");V22_GEN_SUBJECTS=[];v22RefreshSubjectSelectors();
  return {contexts,comparisons,allelic,autosomal,registeredPairs:1};
}"""

def mixed(page):
    select=base["select"]
    select(page,"v21GenSpecie","Rosella comune")
    select(page,"v34PairM","Aqua")
    select(page,"v34PairF","Blu")
    page.locator("#v34PairCalculate").click()
    page.locator("#v21GenConfirmLineage").wait_for(state="visible")
    for field in ("Maschio","Femmina"):
        assert page.locator("#v21Gen"+field).input_value()=="?"
    page.locator("#v21GenMaschio").select_option("WT/Aqua")
    page.locator("#v21GenFemmina").select_option("WT/Blu")
    page.locator("#v21GenConfirmLineage").check()
    page.locator("#v21GenCalcola").click()
    result=page.locator("#v34PairResult")
    result.locator(".v248-result-row").first.wait_for(state="visible")
    rows=result.locator(".v248-result-row b").all_text_contents()
    assert len(rows)==4 and all(v.startswith("25%") for v in rows) and any("aqua e uno blu" in v.lower() for v in rows),rows
    assert page.evaluate("document.documentElement.scrollWidth<=innerWidth+1")
    page.locator("#v34PairBack").click()
    select(page,"v34PairF","Turchese")
    page.locator("#v34PairCalculate").click()
    page.wait_for_function('document.getElementById("v34PairStatus").textContent.includes("Turchese e altre varianti sono esclusi")')
    assert "Turchese e altre varianti sono esclusi" in page.locator("#v34PairStatus").inner_text()
    assert not page.locator("#v21GenConfirmLineage").is_checked()
    assert page.locator("#v21GenMaschio").input_value()=="?"
    select(page,"v34PairM","Ancestrale")
    page.locator("#v34PairCalculate").click()
    page.locator('#v34PairStatus button[data-observed="Turchese"]').click()
    assert page.locator("#v105Trait").is_visible() and page.locator("#v105Trait").input_value()=="Turchese"

with sync_playwright() as pw:
    browser=pw.chromium.launch(executable_path=os.environ.get("CHROMIUM_PATH"),headless=True)
    try:
        for width in (390,1280):
            page=browser.new_page(service_workers="block",locale="it-IT",timezone_id="Europe/Rome")
            errors=[]
            page.on("pageerror",lambda e: errors.append(str(e)))
            base["prepare"](page,width)
            report=page.evaluate(exercise,targets)
            mixed(page)
            assert not errors,errors
            print(json.dumps({"width":width,**report,"mixedPair":True,"blockedTurquoise":True,"pageErrors":len(errors)}),flush=True)
            page.close()
    finally:
        browser.close()
