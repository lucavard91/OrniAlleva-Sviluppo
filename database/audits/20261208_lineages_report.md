# Sviluppo 34.18.41 — linee genetiche esplicite

Su Supabase Sviluppo, progetto `pystaqeovjgbfmraaxnl`, le associazioni attive restano 685: 523 abilitate nei rispettivi ambiti, 162 ancora non abilitate. Incremento effettivo: quattro associazioni; nessuna eliminazione o fusione per ridurre il denominatore. Clienti non modificato.

## Ambiti nuovi

- Psittacula krameri, Edged Dominante: dominante incompleta legata al sesso. Fonte diretta: https://www.psittacula-world.com/EN/Mutations/P-krameri-Dom.Edged.htm . Maschi SF/DF, femmine emizigoti; non Edged recessivo/Fallow.
- Padda, Ino: selezione obbligatoria della sola linea Feomelanico Agata identificata, combinazione recessiva autosomica + recessiva su Z. Fonte dell'allevatore: https://allevamentoeneaciccarelli.com/padda/ino/ . Il nome storico non identifica tutti gli Ino; Mascherato e altre combinazioni restano esclusi.
- Becco d'argento, Pastello: soltanto linea autosomica recessiva identificata. La matrice NBvV mette tra parentesi la linea SL: non abilitata.
- Becco di piombo, Pastello: scelta esplicita AR o SLR; genitori di linee diverse bloccati.

Per i due becchi, fonte NBvV 2024, pp.3–4,8,19: https://www.nbvv.nl/wp-content/uploads/Gedomesticeerde-Afr-en-Azi-prachtvinken-mutatiebestand-2007-2024-1.pdf . Riscontro nomenclatura nel relativo standard 2024 p.9. Le linee non vengono dedotte dal nome del soggetto o da fotografie. La stessa linea va dichiarata anche per il genitore ancestrale.

## Implementazione e verifiche

Modifiche alle funzioni originali in index.html, nessun nuovo blocco script, nessuna modifica CSS. Il motore autosomico + Z mantiene il comportamento Rosella preesistente e accetta nomi dei caratteri espliciti. La scelta della linea utilizza i selettori dei genotipi già presenti. Un modello senza linea certa non produce percentuali.

- Nuovi casi: 84 incroci positivi, 116 blocchi (identità, sesso, genotipo, permessi, rete e linee incompatibili), verificati tramite il vero handler Calcola e il calcolatore secondario.
- Regressione semplice: 495 associazioni, 3941 incroci e 3535 blocchi.
- Regressione complessa: batch350 408/142; batch400 254/212.
- Catalogo: tutte le 523 autorizzazioni risolvono una regola; verificati stati permessi pieni, parziali, vuoti e indisponibili.
- Reset: conservazione stagioni/soggetti/pulli, annullamento, errore RPC, cambio allevamento e recupero ospite verificati.
- Parsing dei 37 script inline; CSS confrontato con HEAD precedente e identico.

## Limite al completamento

`20261208_remaining162.json` conserva le motivazioni degli audit precedenti, escluse le quattro voci appena risolte. Non è una nuova validazione scientifica di tutte le 162 voci. Gran parte richiede identità di specie/allele o prove di ereditarietà, non soltanto codice.

Ricontrollato il Mogano: il lavoro primario Bovo et al. 2023 (https://doi.org/10.1111/age.13331) trova nei Mogno la stessa delezione MLPH degli Opale e considera possibile una combinazione multilocus per la differenza fenotipica. La descrizione FOI 2018 lo tratta invece come allelico. Non è sufficiente aggiungere un generico quadrato recessivo per promettere la percentuale del fenotipo Mogano. Il caso resta aperto con questo conflitto documentato.

Non viene dichiarato il 100%: 523/685 indica autorizzazione entro ambiti precisi, non tutte le combinazioni possibili di ciascuna specie. Test UI visuali non eseguiti in questo rilascio; handler, risultati HTML e autorizzazioni verificati automaticamente.
