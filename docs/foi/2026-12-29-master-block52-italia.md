# Blocco 52 · Codici 2026 per le razze e i profili dei canarini

OrniAlleva-Test-Ospiti, 29 dicembre 2026. [Prospetti FOI italiani](https://www.foi.it/mostre-ornitologiche-giudici/categorie-a-concorso-2026-campionati-mostre-ornitologiche-mostre-internazionali.html) e [impronte dei file consultati](2026-12-29-originali-concorsi.csv). Il prospetto di una mostra va scelto in base al programma. Nessuna estensione automatica alle mostre internazionali.

## Risultato in Sviluppo

[843 riferimenti per 40 razze e 78 profili](2026-12-29-block52-canarini.csv). C indica i campionati italiani e regionali, O le mostre ornitologiche. Per il colore il selettore offre anche le alternative 1, 2 e 3. Le sezioni A, B, C ed E hanno 391 riferimenti, la sezione D ne ha 452. Più profili possono rinviare alla stessa riga. I codici di canto riportano la coppia separatamente. Le descrizioni delle righe sono abbreviate. Prima dell’iscrizione controllare i particolari sul prospetto federale.

- Giallo intenso, campionati, pag. 1. Il singolo ha D2 nella voce base o D4 nella voce ad ali bianche. Con l’alternativa 3 sono D6 e D8. La selezione del prospetto sostituisce le righe precedenti.
- Nel Rasmi Persian brinato pezzato la pagina 9 del campionato stampa E319 per lo Stamm ed E330 per il singolo. Verificata anche la pagina renderizzata. La sequenza è anomala e il singolo resta da confermare. Non è stato dedotto E320.
- Il Timbrado è esplicitato come Classico nei due prospetti. Nessun codice dedotto per Floreado. Per Albino dominante la mostra ordinaria e l’alternativa 2 non riportano una riga distinta. Il selettore mostra l’avvertenza senza assegnare un numero.
- Il confronto riguarda i profili presenti nell’app. Non esaurisce tutte le combinazioni del colore né accerta la vigenza delle descrizioni. La scelta del prospetto resta locale alla consultazione. Nessuna scrittura su soggetti, schede di gara, massimi, genetica o AI.

## Verifiche

[Aggiunta circoscritta a 41 versioni](block52-canarini.sql) e [controllo SQL](../../tests/foi/block52-canarini.sql) con esito positivo. Tutti i contenuti riletti sono uguali a quelli preparati. [Prova su PDF originali](../../tests/foi/categorie-2026.py) con pdftotext e confronto delle impronte. Nei blocchi 50–52 trovate sulla riga e sulla pagina dichiarate tutte le 2.004 occorrenze delle coppie Stamm e singolo, 948 distinte per prospetto e pagina. Il controllo meccanico dei codici non dimostra l’ammissione del singolo fenotipo.

Chromium con il catalogo esportato ha verificato 470 selezioni, 843 corrispondenze a schermo, sei casi di coppia e due avvisi senza codice. Esito positivo anche per le 501 ricerche OP, le 121 varietà EFI con 389 riferimenti, le 165 varietà totali, le 1.624 ricerche con nome completo, 134 percorsi su schermo a 390 e 1280 pixel e 16 aperture simulate della scheda. Superati i 16 test di protezione dei salvataggi. La [matrice delle 972 ricerche](2026-12-29-block50-ricerche.csv) è invariata. Restano i test con sessione autenticata e PWA installata.
