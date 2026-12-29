# Blocco 53 · Taglie e anni di esposizione degli psittaciformi

Sviluppo, 29 dicembre 2026. La [pagina degli standard OP 2026](https://www.foi.it/standard-ondulati-ed-altri-psittaciformi-2026) distribuisce Elenco-specie-Categorie-Anelli-Gabbia-2027.pdf, 20 pagine. L’edizione interna è del 26 giugno 2026, versione 1.0, valida dal 15 luglio 2026. Impronta SHA-256 33866ad307dbd7e845f34e0d1ca92bef55cfbf97edc813c47aca992dcff04eae. Le intestazioni delle tre colonne di gara richiamano ancora il 2025. Non sono state importate in queste viste, anche perché i numeri non coincidono sempre con i prospetti della stagione. Ad esempio la riga di Amazona agilis a pag. 2 indica J-411 e J-412 nella colonna campionati mentre la pagina 25 delle categorie 2026 le attribuisce a un altro raggruppamento.

## Riscontro sulle 383 voci del catalogo

- [Tabella di riscontro](2026-12-29-block53-psittaciformi.csv). 373 corrispondenze per nome scientifico, due per la nuova nomenclatura, tre abbreviazioni di Barnardius confermate dal fascicolo FOI del genere a pagina 1, una corrispondenza con sottospecie e un Ondulato con due tipi separati. In totale 380 taxa collegati a 762 righe, di cui 560 con colonna sottospecie compilata e 108 con nuova nomenclatura.
- Per Aratinga auricapillus, Platycercus adelaidae e Platycercus flaveolus la vicinanza dei nomi non è stata ritenuta sufficiente. Nessun valore attribuito. Le [14 righe del PDF rimaste separate](2026-12-29-block53-da-verificare.csv) includono anche forme prive di un’identità corrispondente nel catalogo.
- La consultazione riporta il valore della colonna Taglia senza dedurre tolleranze, penalità o esclusioni. Gli anni di esposizione sono riportati come durata, senza calcolare l’ammissibilità di un anello. Nessun dato di anellamento è stato modificato.
- Per Psittacula eques la misura 42 riguarda solo echo e rimane distinta dai 50 cm del fascicolo descrittivo già segnalati nel blocco 43. Per Forpus sclateri restano separate le due righe omonime con nomenclatura aggiornata diversa. Per l’Ondulato la griglia del singolo tipo non determina la misura delle altre forme.

## Verifiche

[Aggiunta di metadati](block53-taglie.sql) su 388 modelli di Sviluppo, inclusi i sei dell’Ondulato. [Controllo SQL](../../tests/foi/block53-taglie.sql) eseguito prima e dopo, con rilettura e confronto dei contenuti. La [prova indipendente sul PDF](../../tests/foi/taglie-2026.py) ritrova con pdftotext tutte le 776 righe esattamente una volta. Controlla nome, eventuale nuova nomenclatura, pagina, taglia e durata per i dati importati.

Chromium ha verificato le 383 consultazioni con le 762 righe, i tre avvisi senza misure e i casi di fonte incongruente. Superati anche i test sui blocchi precedenti, le 142 prove alle larghezze 390 e 1280 pixel, le 16 aperture simulate e i 16 test di protezione dei salvataggi. Esecuzione su esportazione del catalogo e codice di Sviluppo, senza sessione autenticata. Nessun riconoscimento automatico di uno standard individuale a partire da questo elenco.
