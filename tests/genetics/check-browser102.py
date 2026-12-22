"""Run with Playwright, Chromium and the anonymous catalog snapshot used by check-release100.
Set CHROMIUM_PATH if using a Chromium executable outside the Playwright install.
    python tests/genetics/check-browser102.py /path/to/active-catalog.json
Only local files are served. Permissions are replayed. No credentials or external requests.
"""
import json
from pathlib import Path
import os
import sys
from urllib.parse import urlparse
from playwright.sync_api import sync_playwright

root = Path(__file__).resolve().parents[2]
catalog = json.loads(Path(sys.argv[1]).read_text())
assert len(catalog) == 686 and sum(x["a"] for x in catalog) == 634
origin = "https://qa.invalid"
def serve(route):
    parsed = urlparse(route.request.url)
    path = (root / parsed.path.lstrip("/")).resolve()
    if parsed.hostname == "qa.invalid" and root in path.parents and path.is_file():
        route.fulfill(path=path)
    else:
        route.abort()

def prepare(page, width):
    page.set_viewport_size({"width":width, "height":844})
    page.set_default_timeout(6000)
    page.set_default_navigation_timeout(30000)
    page.route("**/*", serve)
    page.goto(origin+"/index.html")
    page.wait_for_load_state("load")
    page.evaluate("""async snapshot=>{
      accessoValido=()=>true;
      leggi=async()=>[];
      v21LoadCatalogChoices=async()=>false;
      v22LoadGenSubjects=async()=>true;
      V22_GEN_SUBJECTS=[];
      const app=document.getElementById('app');
      app.classList.remove('hidden');
      app.style.display='block';
      for(const id of ['loginScreen','registerScreen','recoverAccountScreen','resetScreen','phoneAuthScreen'])toggle(id,false);
      v21AuthorizedRules=async()=>snapshot.filter(x=>x.a).map(x=>({specie:x.s,mutazione:x.m,previsione_autorizzata:true}));
      await apriPagina('genetica');
      v21OpenGeneticPanel('calcolo',true);
      v21CatalogTaxa=[...new Set(snapshot.map(x=>x.s))].map(s=>({id:s,common_name:s}));
      v21CatalogMutations=snapshot.map(x=>({taxon_id:x.s,name:x.m}));
      v21RefreshSpeciesChoices();
    }""", catalog)

def select(page, key, label):
    page.locator("#"+key+"Search").fill(label)
    page.locator("#"+key+"Suggestions").get_by_role("button",name=label,exact=True).click()

def exercise(page, width):
    prepare(page, width)
    targets = page.evaluate("""()=>V21_GENETIC_RULES.filter(r=>r.lineageCheck).map(r=>[r.species,r.mutation,r.inheritance])""")
    assert len(targets)==37
    done = 0
    for species, mutation, mode in targets:
        select(page, "v21GenSpecie", species)
        label = page.evaluate("([s,m])=>obReadableMutationName(m,s)",[species,mutation])
        select(page, "v34PairM", label)
        select(page, "v34PairF", "Ancestrale")
        page.locator("#v34PairCalculate").click()
        if (species,mutation) in [("Agapornis roseicollis","Blu"),("Bolborhynchus lineola","Cannella"),("Neophema splendida","Fattore Scuro"),("Parrocchetto monaco","Blu 2"),("Pyrrhura molinae","Fattore Scuro")]:
            page.locator('#v34PairStatus button[data-variant="'+mutation+'"]').click()
        confirm = page.locator("#v21GenConfirmLineage")
        confirm.wait_for(state="visible")
        assert not confirm.is_checked()
        page.locator("#v21GenMaschio").select_option("ZmZ" if mode == "ZTX" else "WT/Aqua" if mode == "ALTX" else "Aa")
        page.locator("#v21GenFemmina").select_option("ZW" if mode == "ZTX" else "WT/Aqua" if mode == "ALTX" else "Aa")
        button = page.locator("#v21GenCalcola")
        button.click()
        assert "Conferma la linea" in page.locator("#v21GenRisultato").inner_text()
        assert page.evaluate("document.documentElement.scrollWidth<=innerWidth+1"), (species,mutation,"input overflow")
        confirm.check()
        button.click()
        result = page.locator("#v34PairResult")
        result.locator(".v248-result-row").first.wait_for(state="visible")
        values = result.locator(".v248-result-row b").all_text_contents()
        pct = sorted(v.split("%")[0] for v in values)
        assert pct == (["25"]*4 if mode=="ZTX" else ["25","25","50"]), (species,mutation,values)
        assert page.evaluate("document.documentElement.scrollWidth<=innerWidth+1"), (species,mutation,"result overflow")
        if mutation == "Satinet":
            assert "LUTINO" not in result.inner_text().upper()
        page.locator("#v34PairBack").click()
        page.locator("#v34PairCalculate").wait_for(state="visible")
        done += 1
    return done

if __name__=="__main__":
    with sync_playwright() as pw:
        browser = pw.chromium.launch(executable_path=os.environ.get("CHROMIUM_PATH"),headless=True)
        try:
            for width in [390,1280]:
                page=browser.new_page(service_workers="block", locale="it-IT", timezone_id="Europe/Rome")
                errors=[]
                page.on("pageerror",lambda e: errors.append(str(e)))
                count=exercise(page,width)
                assert not errors,errors
                print(json.dumps({"width":width,"calculations":count,"missing_confirmation":count,"page_errors":len(errors)}),flush=True)
                page.close()
            page=browser.new_page(viewport={"width":390,"height":844},service_workers="block",locale="it-IT",timezone_id="Europe/Rome")
            page.route("**/*", serve)
            page.goto(origin+"/index.html")
            page.evaluate("rows=>{window.__qaPermissions=rows}",[
                {"specie":x["s"],"mutazione":x["m"],"previsione_autorizzata":True}
                for x in catalog if x["a"]
            ])
            test=Path(__file__).with_name("calculator-results.cjs").read_text().split("module.exports = ",1)[1]
            report=page.evaluate("("+test.strip().rstrip(";")+")")
            assert all(x["ok"] for x in report["checks"])
            print(json.dumps({**report, "checks":len(report["checks"])}))
            page.close()
        finally:
            browser.close()
