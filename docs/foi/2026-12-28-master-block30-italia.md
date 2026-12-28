# FOI Italia – blocco 30 – 28 dicembre 2026

Solo Sviluppo. Aggiornamento frontend index.html commit 925061695019857ff652b7ad52d2a1145978f03b. Nessuna modifica SQL di dati, Clienti, release, service worker, genetica o AI.

## Riscontro
L'indice pubblico https://www.foi.it/standard-ondulati-ed-altri-psittaciformi-2026 elenca edizioni 2025 e varietà 2026, ma l'apertura non ha restituito gli allegati integrali. Nessuna nuova convalida descrittiva. https://www.foi.it/generi-specie-razze-riconosciute/ondulati-ed-altri-psittaciformi.html distingue le specie giudicabili da quelle dotate di standard individuale.
Audit del DB: 151 record FOI ammessi dal filtro, 37 con learning_reference interno e tutti con criteri DB classificati (335 criteri). 34 record con riscontri storici nei blocchi 25–28. 13 criteri con revisione pendente, dei quali 12 ammessi nella consultazione FOI e 1 già escluso dal filtro precedente; 40 integrazioni storiche. Classificazione delle voci effettivamente ammesse: 1135 primarie (non necessariamente verificate), 12 pendenti e 40 storiche. 245 record, 1611 criteri, 576 griglie, 637 previsioni; zero record FOI_VIGENTE_VERIFICATO.

## Correzione
- Solo versioni is_current=true, non superseded, fonte FOI e stato revisione ammesso.
- obOpenStandard legge i criteri dal database e applica sempre obItalianCriterionAllowed, senza bypass learning_reference. Le 37 copie precedenti sono conservate in metadata.
- obItalianCriterionReview separa pending (anche discrepanze) da integrazioni storiche; nessun testo ideale, difetto o esclusione pending nella descrizione primaria; motivi di revisione visibili. Le integrazioni storiche sono esposte con edizione, pagina e ambito separatamente.
- Rende visibili i riscontri storici del record e le fonti delle correzioni. Il display_grid incorporato è consentito solo per FOI_VIGENTE_VERIFICATO; altrimenti risoluzione delle griglie FOI tramite database.
- 8 test logici della funzione di classificazione e 10 controlli statici dopo il commit riusciti. Query di riscontro dei conteggi eseguita, prima query corretta per parentesi superflua. Non eseguito browser autenticato o test end-to-end, non attestato il deployment/caching PWA. Versione non incrementata.

## Prossimo
Recuperare originali ufficiali aggiornati, in particolare PDF 2025/2026 e standard colore 2024, da FOI o copie originali fornite; convalidare per ambito e categoria. Test visivo autenticato e aggiornamento release dopo collaudo. Non dichiarare il completamento degli standard sulla base dei soli metadati o dei riscontri storici.