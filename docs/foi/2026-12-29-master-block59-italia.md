# Blocco 59 · Ricerca degli psittaciformi per denominazione FOI

OrniAlleva Sviluppo, 29 dicembre 2026. Si può cercare anche «Conuro dipinto cappuccio rosso» o «Pyrilia pulchra». Le voci rinviano alla specie registrata, con il nome dell’elenco e la pagina. La denominazione non attribuisce una mutazione, uno standard di sottospecie o un diritto all’iscrizione. In caso di omonimia la pagina chiede di scegliere il nome scientifico e non apre una griglia in automatico.

## Provenienza e limiti

Dall’[elenco OP della FOI](https://www.foi.it/standard-ondulati-ed-altri-psittaciformi-2026), edizione interna del 26 giugno 2026 valida dal 15 luglio, sono state controllate di nuovo le 776 righe. Le [762 righe abbinate](2026-12-29-block59-nomi.csv) riguardano 380 taxa su 385 modelli. Il confronto include nome, eventuale nuova nomenclatura, pagina, taglia, durata e denominazione italiana. Le [altre 14 righe](2026-12-29-block53-da-verificare.csv) restano separate. La colonna italiana ha 755 valori, 749 distinti. Sette righe senza nome sono ricercabili attraverso la nomenclatura documentata. I due nomi condivisi da specie diverse sono «Conuro di Hispaniola» e «Papp. dei fichi petto giallo». L’app accetta anche le espansioni di alcune abbreviazioni italiane. Non completa epiteti isolati per deduzione.

La [scrittura](block59-nomi-op.sql) era già arrivata a OrniAlleva-Test-Ospiti al momento della ripresa. Nessuna seconda scrittura. Il [controllo 59](../../tests/foi/block59-nomi-op.sql) confronta le impronte delle 385 schede e delle aggiunte, oltre alla corrispondenza delle righe con il blocco 53. I controlli 53 e 58 ora separano la sola chiave nuova prima di confrontare le rispettive impronte originali. I risultati precedenti sono identici su [tutte le 27 prove più una nuova](2026-12-29-block59-controlli.json).

## Prove

Il test del browser ora restituisce solo le colonne selezionate dalle richieste dell’app. Così è emersa l’assenza del campo organization_id nel caricamento delle versioni. Il campo serve a mostrare i riferimenti del [blocco 57](2026-12-29-master-block57-italia.md). Dopo la correzione sono visibili tutti i 108 rimandi su 19 versioni. Il test esamina anche le 749 denominazioni, le due scelte ambigue, le sei prove nuove per larghezza, gli abbinamenti incoerenti e i percorsi precedenti.

Dalla radice del progetto, con i file originali e l’[esportazione anonima](../../tests/foi/export-italia.sql), eseguire le prove seguenti. La verifica dei nomi usa PyMuPDF e quella delle taglie usa pdftotext.

```sh
python3 tests/foi/nomi-op.py work50/originals/Elenco-specie-Categorie-Anelli-Gabbia-2027.pdf data
python3 tests/foi/taglie-2026.py work50/originals/Elenco-specie-Categorie-Anelli-Gabbia-2027.pdf data
node tests/foi/save-guard-qa.mjs
node tests/foi/browser-italia.cjs data
```

Superate 96 prove a 390 px e 96 a 1280 px in Chromium. I soggetti sono simulati. Resta distinto il collaudo della PWA installata con accesso autenticato. Copertura descrittiva invariata in questo passaggio. Nessuna modifica a Clienti, genetica o valutazione automatica.
