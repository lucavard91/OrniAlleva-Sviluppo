"""python tests/genetics/check-release107.py active-catalog.json
Exercise the new rule boundaries, counter, and manual species changes in Chromium.
Snapshot rows: {s:species,m:mutation,a:authorized,e:excluded}. No accounts or external calls.
"""
from pathlib import Path
import json
import os
import runpy
from playwright.sync_api import sync_playwright

base = runpy.run_path(str(Path(__file__).with_name("check-browser102.py")))
catalog = base["catalog"]
assert sum(x["e"] for x in catalog) == 41
assert len([x for x in catalog if not x["a"] and not x["e"]]) == 11

verify = r"""async catalog=>{
  const check=(v,t)=>{if(!v)throw Error(t)};
  const el=id=>document.getElementById(id);
  const permissions=await v21AuthorizedRules();
  check(OB_APP_VERSION==="34.18.109"&&OB_CURRENT_RELEASE.version===OB_APP_VERSION&&
    document.querySelector('meta[name=ornibreed-version]').content==="V"+OB_APP_VERSION,"release");
  const uncovered=permissions.filter(p=>!v21FindRule(p.specie,p.mutazione));
  check(!uncovered.length,"no matching rule "+JSON.stringify(uncovered));
  const pending=catalog.filter(t=>!t.a&&!t.e);
  for(const row of pending){
    const review=v103ReviewHint(row.s,row.m);
    check(review?.scenarios&&review.note&&review.source&&review.secondary&&!v21FindRule(row.s,row.m),"review "+row.s+row.m);
  }
  const ruledOut=[["Agapornis fischeri","Antracite"],["Neophema elegans","Turchese"],
    ["Neophema elegans","Pallid"],["Neophema elegans","Opalino"],
    ["Rosella comune","Turchese"],["Rosella comune","Fallow Bronzo"]];
  for(const [s,m] of ruledOut){
    check(catalog.some(row=>row.s===s&&row.m===m&&!row.a&&row.e)&&!v21FindRule(s,m),"unsafe alias "+s+m);
    const review=v103ReviewHint(s,m);
    check(review?.scenarios&&review.reportOnly&&review.familyCheck,"lost scenario "+s+m);
  }
  let crosses=0,invalid=0;
  for(const [species,mutation,inheritance] of [["Rosella cremisi","Turchese","AR"],
    ["Rosella occidentale","Fallow Bronzo","AR"],["Forpus conspicillatus","Pezzato Dominante","AD"]]){
    const rule=v21FindRule(species,mutation);
    check(rule?.inheritance===inheritance&&rule.lineageCheck&&rule.requiresExplicitGenotypes&&
      !rule.transmissionOnly&&v21RuleAuthorized(rule,permissions),"bad rule "+species);
    const codes=["AA","Aa","aa"];
    for(const [i,d] of codes.entries())for(const [j,m] of codes.entries()){
      const expected=[(2-i)*(2-j)/4,(2*i+2*j-2*i*j)/4,i*j/4];
      const rows=v22RowsFor(rule,d,m);
      check(rows?.length===expected.filter(Boolean).length&&new Set(rows.map(r=>r.genotype)).size===rows.length,
        "genotype count");
      for(const row of rows){
        const idx=codes.indexOf(row.genotype), ar=inheritance==="AR";
        check(row.p===expected[idx]&&row.sex==="Maschi e femmine"&&
          row.carrier===(ar?(idx===1?"Sì":"No"):"—")&&
          row.phenotype===((ar?idx===2:idx!==2)?"Mutato":"Non mutato"),species+" "+d+" x "+m);
      }
      crosses++;
    }
    for(const g of ["?","","ZmW","WT/Blu","pale|Aa","AA/aa","aa "]) {
      check(!v22RowsFor(rule,g,"Aa")&&!v22RowsFor(rule,"Aa",g),"unsupported genotype");
      invalid+=2;
    }
  }
  const choose=(key,name)=>{
    const x=el(key+"Search");x.value=name;x.dispatchEvent(new Event("input",{bubbles:true}));
    const b=[...el(key+"Suggestions").querySelectorAll('button')].find(t=>t.textContent===name);
    check(b,'no choice '+name);b.click();
  };
  const button=el("v34PairCalculate"),status=el("v34PairStatus");
  const calculate=async()=>{
    button.click();
    for(let i=0;i<100&&button.disabled;i++)await new Promise(r=>setTimeout(r,10));
    check(!button.disabled,"timed out");
  };
  const routes=[
    ["Neophema elegans","Opalino",["Neopsephotus bourkii","Neophema splendida"]],
    ["Neophema elegans","Pallid",["Neophema splendida"]],
    ["Neophema elegans","Turchese",["Neophema splendida"]],
    ["Rosella comune","Fallow Bronzo",["Rosella occidentale","Rosella cremisi"]],
    ["Rosella comune","Turchese",["Rosella cremisi","Rosella occidentale"]]
  ];
  let switches=0;
  const get=target=>[...status.querySelectorAll("button[data-new-species]")].find(b=>b.dataset.newSpecies===target);
  for(const [s,m,targets] of routes)for(const next of targets){
    choose("v21GenSpecie",s);choose("v34PairM",m);choose("v34PairF","Ancestrale");
    const orig=v21AuthorizedRules;
    v21AuthorizedRules=async()=>permissions.filter(row=>row.specie!==next||row.mutazione!==m);
    await calculate();check(!get(next),"revoked "+next);v21AuthorizedRules=orig;
    await calculate();const stale=get(next);
    check(stale&&el("v21GenSpecie").value===s&&!el("v34PairResult").childElementCount,"wrong species "+next);
    choose("v34PairM","Ancestrale");stale.click();check(el("v21GenSpecie").value===s,"stale button");
    choose("v34PairM",m);await calculate();
    const link=get(next);link.closest("details").open=true;
    check(document.documentElement.scrollWidth<=innerWidth+1,"overflow "+s+m);
    link.click();
    check(el("v21GenSpecie").value===next&&el("v21GenSpecieSearch").value===next&&
      v21GenRule()?.mutation===m&&v21GenRule().species===next&&
      !el("v34PairMPhenotype").value&&!el("v34PairFPhenotype").value&&
      !el("v34PairMSearch").value&&!el("v34PairFSearch").value&&
      !el("v105Results")&&!el("v104Reports").childElementCount&&!el("v21GenConfirmLineage")?.checked&&
      el("v21GenMaschio").value==="?"&&el("v21GenFemmina").value==="?"&&
      !v34PairData.M.traits.length&&!v34PairData.F.traits.length,"wrong switch "+next+m);
    switches++;
  }
  return {permissions:permissions.length,uncovered,excluded:ruledOut.length,pending:pending.length,crosses,invalid,switches};
}"""

with sync_playwright() as pw:
    browser=pw.chromium.launch(executable_path=os.environ.get("CHROMIUM_PATH"),headless=True)
    try:
        for width in [390,1280]:
            page=browser.new_page(service_workers="block",locale="it-IT",timezone_id="Europe/Rome")
            errors=[]
            page.on("pageerror",lambda e: errors.append(str(e)))
            base["prepare"](page,width)
            report=page.evaluate(verify,catalog)
            assert not errors,errors
            print(json.dumps({"width":width,**report,"pageErrors":len(errors)}),flush=True)
            page.close()
    finally:
        browser.close()
