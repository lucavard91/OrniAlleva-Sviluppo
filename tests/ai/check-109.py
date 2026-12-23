"""OrniAlleva Sviluppo. Playwright + Chromium. No network, photos, quota or accounts.
Optional first argument: anonymous template array with each sheet's fields in 'fields'.
"""
from pathlib import Path
import json, os, sys
from urllib.parse import urlparse
from playwright.sync_api import sync_playwright

root = Path(__file__).resolve().parents[2]
def serve(route):
    parsed=urlparse(route.request.url)
    path=(root/parsed.path.lstrip('/')).resolve()
    if parsed.hostname=='qa.invalid' and root in path.parents and path.is_file():
        route.fulfill(path=path)
    else:
        route.abort()

def exercise(browser, width, reference):
    page=browser.new_page(viewport={'width':width,'height':844}, service_workers='block',locale='it-IT')
    page.set_default_timeout(5000)
    errors=[]
    page.on('pageerror',lambda e: errors.append(str(e)))
    page.route('**/*',serve)
    page.goto('https://qa.invalid/index.html')
    counts=page.evaluate("""async ref=>{
      const checks=[];
      function test(value,label){if(!value)throw Error(label);checks.push(label);}
      test(OB_AI_ENABLED && OB_RELEASE_CHANNEL==="development","development only");
      const samples=[{id:"s1",specie:"Canarino",razza:"Canarino di colore",mutazione:"Giallo intenso",numero:"01"},
        {id:"s2",specie:"Canarino domestico",razza:"Canarini di colore",mutazione:"Bianco recessivo",numero:"02"}];
      const colours=[["COLORE_LIPOCROMICI",["Categoria","Varietà","Piumaggio","Proporzioni e forma","Portamento","Condizione e benessere"],[30,25,15,15,10,5]],
        ["COLORE_BIANCO_RECESSIVO",["Varietà","Piumaggio","Proporzioni e forma","Portamento","Condizione e benessere"],[30,20,30,15,5]]];
      const templates=ref||colours.map(([grid_code,names,points],i)=>({
        id:"sheet"+i,taxon_id:OB_COLOUR_READINGS[0].taxon_id,organization_id:"FOI",source_id:"src:foi:canarini-colore:scheda-2026",
        title:"FOI Colore 2026",official_sheet:true,status:"VERIFIED",is_current:true,version_label:"2026",
        metadata:{grid_code,numeric_grid_verified:true,grid_total:100,score_kind:"morphology",criteria_count:names.length,
          official_form_fields:names.map((n,j)=>[n,points[j]])},
        fields:names.map((n,j)=>({id:"field"+i+"_"+j,template_id:"sheet"+i,criterion_name:n,
         numeric_field:true,sort_order:j,official_max:points[j]}))
      }));
      let show,dupe=false,fail=false,resolvePending,late=false,entered,legacy=false,missing=false;
      const sent=[],saved=[];
      const valid={criteri:Array.from({length:10},(_,i)=>({criterio:"C"+i,punteggio_max:10,punteggio:9,giudizio:"Regolare"})),
        standard_trovato:true,stato_riconoscimento:"CONFERMATO_AI",stato_giudizio:"COMPLETO_INDICATIVO",punteggio:90};
      const descriptive={...valid,punteggio:null,stato_giudizio:"PARZIALE_NON_CERTIFICABILE",punti_forza:["Buona visibilità"],limitazioni:["Angolazione insufficiente"]};
      test(normalizzaRisultatoAIV17(valid).punteggio===90,"verified complete");
      for(const [key,value] of Object.entries({punteggio:null,standard_trovato:false,conflitto_razza:true,stato_giudizio:"DA_VERIFICARE",
        criteri_da_rivedere:["C1"],stato_riconoscimento:"DA_VERIFICARE",confronto_da_confermare:true})){
        const v=normalizzaRisultatoAIV17({...valid,[key]:value});
        test(v.punteggio===null&&v.massimo_parziale===null&&!htmlSchedaAIV17(v).includes("90 /"),"suspended "+key);
      }
      test(normalizzaRisultatoAIV17({...valid,punteggio:89}).punteggio===null,"discrepant sum");
      for(const patch of [{punteggio:null},{punteggio:-1},{punteggio:11},{punteggio:""},{punteggio_max:0},{criterio:"C0"},
                          {osservabilita:"non_valutabile"},{coerenza_da_verificare:true}]){
        const r=structuredClone(valid);Object.assign(r.criteri[1],patch);
        test(normalizzaRisultatoAIV17(r).punteggio===null,"bad row "+JSON.stringify(patch));
      }
      for(const patch of [{specie:"Cardellino"},{razza:"Gloster Fancy"},{mutazione:"Bianco dominante"},{mutazione:"Bianco"},{mutazione:"Giallo mosaico"}])
        test(obAiColourReference({...samples[0],...patch})===null,"no wrong match "+JSON.stringify(patch));
      window.__obGuestMode=false;
      document.getElementById("app").classList.remove("hidden");document.getElementById("app").style.display="block";
      for(const id of ['loginScreen','registerScreen','recoverAccountScreen','resetScreen','phoneAuthScreen'])toggle(id,false);
      leggi=async()=>samples;
      accessoValido=()=>true;
      utenteCorrente=async()=>({id:"tester"});
      recuperaFotoAssociataSoggetto=async()=>missing?null:"/no-image-sent";
      aggiornaSoggetti=async()=>{};
      salvaStatoNavigazione=()=>{};
      sb={from(table){
        let kv={},selected,rows;
        const q={select(cols){selected=cols;return this;},eq(k,v){kv[k]=v;return this;},contains(k,v){kv[k]=v;return this;},
          order(){return this;},limit(){return this;},insert(data){saved.push(data);return Promise.resolve({error:null});},
          maybeSingle(){return Promise.resolve(this);},
          then(ok,bad){
            if(table==="ob_judging_sheet_templates"){
              const t=templates.find(t=>t.metadata.grid_code===kv.metadata.grid_code);
              rows=t?(dupe?[t,t]:[t]):[];
            }else if(table==="ob_judging_sheet_fields")rows=templates.find(t=>t.id===kv.template_id).fields;
            else if(table==="schede_giudizio"){
              test(kv.user_id==="tester"&&kv.soggetto_id&&kv.template_id,"scoped history");
              rows=show;
            }else if(table==="ob_ai_evaluations_v2")rows=legacy?null:{risultato:descriptive};
            else if(table==="valutazioni_ai")rows={analisi:JSON.stringify({criteri:[],analisi:"Storico precedente"})};
            else throw Error("Unexpected table "+table);
            return ok({data:rows,error:fail?{message:"offline"}:null});
          }};return q;
      },functions:{async invoke(name,{body}){
        sent.push(body);
        if(late){entered();await new Promise(r=>resolvePending=r);}
        return {data:{ok:true,risultato:descriptive,remaining:4,daily_limit:5},error:null};
      }}};
      for(const [i,s] of samples.entries()){
        const profile=obAiColourReference(s),sheet=await obAiReadColourSheet(profile);
        test(sheet?.criteria.length===(i?5:6),"correct number of criteria "+i);
        test(JSON.stringify(sheet.criteria.map(c=>c.massimo))===JSON.stringify(colours[i][2]),"correct maxima "+i);
        show={soggetto_id:s.id,template_id:sheet.t.id,official_sheet:true,tipo:"ufficiale_trascritto",fonte:profile.source,
          mostra:"Prova <b id=bad>esposizione</b>",data_giudizio:"2026-10-12",totale:100-sheet.criteria.length,
          punteggi:sheet.criteria.map(c=>({field_id:c.id,criterio:c.criterio,punteggio_max:c.massimo,punteggio:c.massimo-1})).reverse()};
        test(obAiShowEntry(s,sheet,show).scores[0]===colours[i][2][0]-1,"score by field, not by position");
        for(const patch of [{soggetto_id:"z"},{official_sheet:false},{template_id:"wrong"},{totale:100},{punteggi:show.punteggi.slice(1)}])
          test(!obAiShowEntry(s,sheet,{...show,...patch}),"invalid show entry");
        await apriValutazioneAI(s.id);
        const panel=document.querySelector("#obAiCompare details");
        test(!!panel,"comparison exists");
        panel.open=true;
        for(let n=0;n<40&&!panel.querySelector("li");n++)await new Promise(r=>setTimeout(r,15));
        test(panel.querySelectorAll("li").length===sheet.criteria.length,"comparison items "+panel.innerText.slice(0,120));
        test(panel.innerText.includes("Totale in mostra "+show.totale+" / 100")&&!$("bad"),"escaped show score");
        test(document.documentElement.scrollWidth<=innerWidth+1,"comparison fits");
      }
      dupe=true;
      test(!await obAiReadColourSheet(obAiColourReference(samples[0])),"ambiguous template");
      dupe=false;
      const bad=templates[0].fields[0];bad.official_max+=1;
      test(!await obAiReadColourSheet(obAiColourReference(samples[0])),"reject altered grid");
      bad.official_max-=1;
      const changeMode=v=>{$("obAiMode").value=v;$("obAiMode").dispatchEvent(new Event('change'));};
      changeMode("foto");
      await eseguiValutazioneAI("s2");
      test(sent.length===0&&!$("btnEseguiValutazioneAI").disabled,"privacy required");
      $("obAiPrivacy").checked=true;
      missing=true;await eseguiValutazioneAI("s2");missing=false;
      test(sent.length===0,"missing photo");
      changeMode("video");await eseguiValutazioneAI("s2");test(sent.length===0,"video required");
      changeMode("foto");
      await Promise.all([eseguiValutazioneAI("s2"),eseguiValutazioneAI("s2")]);
      test(sent.length===1&&saved.length===1,"one call despite double tap");
      test(Object.keys(sent[0]).sort().join(",")==="consenso_privacy,durata_secondi,modalita,soggetto_id,video_path","no show data sent");
      test($("aiResult").innerText.includes("Solo osservazioni")&&!$("aiResult").innerText.includes("90 / 100"),"no partial score "+$("aiResult").innerText.slice(0,350));
      test($("obAiCompare").isConnected,"comparison retained");
      await mostraValutazioneSalvata("s2");
      test($("aiV17SavedContent").innerText.includes("Solo osservazioni"),"saved evaluation");
      $("aiV17SavedContent").querySelector("button").click();
      await new Promise(r=>setTimeout(r,20));
      test(sent.length===1&&!$("obAiPrivacy").checked,"fresh consent");
      legacy=true;await mostraValutazioneSalvata("s2");
      test($("aiV17SavedContent").textContent.includes("Storico precedente"),"legacy fallback");
      chiudiValutazioneSalvata();
      late=true;changeMode("foto");$("obAiPrivacy").checked=true;
      const waitCall=new Promise(r=>entered=r);
      const old=eseguiValutazioneAI("s2");
      await waitCall;
      await apriValutazioneAI("s1");
      resolvePending();await old;
      test(!$("aiResult").innerText&&$("obAiCompare").innerText.includes("Giallo intenso"),"discard late response");
      return {checks:checks.length,simulated:sent.length};
    }""",reference)
    assert not errors,errors[:2]
    print(dict(width=width,errors=len(errors),**counts),flush=True)
    page.close()

if __name__=="__main__":
    reference=json.loads(Path(sys.argv[1]).read_text()) if len(sys.argv)>1 else None
    with sync_playwright() as pw:
        browser=pw.chromium.launch(headless=True,executable_path=os.environ.get("CHROMIUM_PATH"))
        for width in (390,1280):
            exercise(browser,width,reference)
        browser.close()
