# Blocco 55 · Descrizioni delle varietà di Agapornis e Forpus

Sviluppo, 29 dicembre 2026. Le [253 voci esaminate](2026-12-29-block55-profili.csv) sono nomi di varietà presenti nell’elenco italiano 2026 già verificato al [blocco 50](2026-12-29-master-block50-italia.md). Sono escluse dal conteggio le 26 varietà del blocco 41. Il riscontro di un nome in gara e la validità della descrizione sono due verifiche distinte.

| Specie | Edizione interna | Profili parziali | Caratteri | Rilievi di difetti | Sospesi |
|---|---|---:|---:|---:|---:|
| Agapornis fischeri | 01/05/2020 | 38 | 214 | 0 | 1 |
| Agapornis lilianae | 01/09/2014 | 9 | 40 | 0 | 0 |
| Agapornis nigrigenis | 01/09/2014 | 21 | 112 | 12 | 2 |
| Agapornis personatus | 01/09/2014 | 15 | 83 | 7 | 1 |
| Agapornis roseicollis | 07/03/2021 | 150 | 847 | 74 | 5 |
| Agapornis taranta | 01/07/2015 | 3 | 18 | 0 | 0 |
| Forpus coelestis | 01/09/2014 | 6 | 36 | 0 | 0 |
| Forpus passerinus | 01/09/2014 | 2 | 14 | 0 | 0 |
| **Totale** | | **244** | **1.364** | **93** | **9** |

## Come leggere la scheda

La ricerca riporta i caratteri selezionati dal fascicolo FOI, l’edizione interna e la pagina prima dei riferimenti di gara. Per esempio, il Personatus Lutino riporta il limite della maschera. Nei 46 pezzati sono indicati colore e distribuzione. Undici profili distinguono maschio e femmina. Sono riportati i difetti riscontrati nei singoli paragrafi, senza estrapolare detrazioni, esclusioni o assenza di difetti. Le voci di sintesi sono metadati della consultazione. Non si sommano ai criteri della tabella di giudizio.

I sette PDF FOI del Collegio Giudici OP identificati nel blocco 34 hanno nomi di file con suffisso 2025 e date interne fra 2014 e 2021. Le impronte e le pagine sono controllate. La [pagina federale OP 2026](https://www.foi.it/standard-ondulati-ed-altri-psittaciformi-2026) e la presenza nella lista di gara non bastano a confermarne la vigenza. Tutte le sintesi riportano questa cautela. Nessuna promozione dello stato di validazione.

I [42 verbali FOI del censimento 44](2026-12-29-block55-verbali.csv) sono stati riesaminati cercando i due generi, gli otto nomi specifici, Euwing, Palldo e Opalino-Ino. Riscontro limitato al testo HTML disponibile, esclusi gli allegati. Il [verbale del 19 marzo 2024](https://www.foi.it/news-documenti-pubblicazioni/verbali/ordine-dei-giudici/verbale-odg-e-ccttnn-del-19-marzo-2024-1083.html) menziona la stesura dei Forpus e i tre anni di esposizione degli Agapornis nelle mostre FOI. Non identifica un aggiornamento completo dei singoli paragrafi.

## Casi separati

Corrispondenza per intestazione della stessa specie, normalizzando segni, sigle e ordine delle parole per Euwing, Misty doppio fattore, Avorio blu faccia bianca e Avorio Opalino-Ino. Le diciture originali restano visibili. In nove casi la ricerca mostra il riscontro di gara e un avviso, senza copiare caratteri da altre varietà.

- Tre casi di diversa denominazione Opalino-Ino e Opalino Lutino fra Fischeri e Roseicollis.
- Cinque combinazioni cobalto-viola prive di un paragrafo specifico individuato in Nigrigenis, Personatus o Roseicollis.
- Un titolo anomalo «PALLDO» a pagina 18 del Roseicollis da chiarire prima di collegare il Pallido verde.

## Controlli

La [scrittura SQL](block55-profili.sql) ha aggiunto una chiave a otto versioni su OrniAlleva-Test-Ospiti. [Test di rilettura](../../tests/foi/block55-profili.sql) sulle impronte dei metadati precedenti e dei contenuti aggiunti. Tutti i profili sono stati riletti dal database e confrontati con il contenuto preparato. Rieseguiti 24 controlli SQL, con gli stessi risultati per i blocchi precedenti. Il test del blocco 50 esclude dal suo confronto la nuova chiave, verificata separatamente.

La [verifica sui PDF](../../tests/foi/profili-op.py) usa le impronte SHA-256, il testo estratto con pdftotext, le intestazioni, i riferimenti e alcuni caratteri di controllo. La prova non sostituisce la verifica tecnica della vigenza. Superate anche le prove sulle 776 righe delle taglie e le 2.221 occorrenze di coppie di codici, con l’anomalia E319/E330 segnalata al blocco 52.

Il [collaudo Chromium](../../tests/foi/browser-italia.cjs) sull’esportazione di Sviluppo ha verificato le 501 ricerche OP, comprese le 244 sintesi con tutti i caratteri, i 93 rilievi, i nove avvisi e i 71 casi non giudicati. Le 972 righe della matrice di ricerca sono invariate. Superate 86 prove a 390 pixel e 86 a 1280 pixel, 16 aperture simulate e 16 protezioni del salvataggio. Nessuna sessione autenticata o scrittura su soggetti di allevatori.
