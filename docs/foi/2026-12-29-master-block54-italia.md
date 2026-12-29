# Blocco 54 · Categorie di concorso per 70 specie EFI

Sviluppo, 29 dicembre 2026. Confronto con le [tabelle FOI 2026](https://www.foi.it/mostre-ornitologiche-giudici/categorie-a-concorso-2026-campionati-mostre-ornitologiche-mostre-internazionali.html) dei campionati, pagine 11–13, 16–18 e 25, e delle mostre ornitologiche, pagine 6–7, 9–10 e 12. [Impronte degli originali](2026-12-29-originali-concorsi.csv).

## Risultato sul catalogo di Sviluppo

La [matrice per specie](2026-12-29-block54-gruppi.csv) distingue 31 corrispondenze di specie, 29 raggruppamenti e 10 casi soggetti a condizioni. Dei 70 taxa, 41 dispongono in app della sola griglia di gruppo e 29 hanno anche un fascicolo. La presenza di un codice di gara non certifica uno standard individuale.

I 217 riferimenti distinguono prospetto, pagina, Stamm e singolo. Le due schede di ogni specie condividono la stessa informazione, conteggiata una volta. Per otto specie compare anche la nota di classe A relativa alla muta dopo due anni e all'esposizione fino a tre anni (campionati p. 18, mostre p. 10). La nota non assegna automaticamente l'ammissibilità. La consultazione per specie include anche l’Organetto con le condizioni del tipo di base già confrontate nei blocchi 49 e 51. Il suo record resta separato e invariato.

L’[aggiornamento SQL](block54-gruppi.sql) ha riguardato esclusivamente i metadati di 140 schede correnti. I due modelli per specie e i punteggi sono conservati. Nessuna assegnazione automatica di categoria al soggetto. Le 142 schede EFI comprendono le due dell’Organetto.

## Controlli eseguiti

- [Verifica SQL dopo la scrittura](../../tests/foi/block54-gruppi.sql) su 140 schede di 70 specie, con rilettura dei dati, corrispondenza delle due copie per specie e riscontro degli altri metadati. [Esiti SQL dei blocchi 31–54](2026-12-29-block54-controlli.json).
- [Verifica dei prospetti](../../tests/foi/categorie-2026.py) sull’esportazione di Sviluppo. Sono state ritrovate le 2.221 occorrenze di coppie di codici dei blocchi 50–52 e 54. La sequenza anomala E319/E330 segnalata nel blocco 52 resta evidenziata.
- [Prove Chromium](../../tests/foi/browser-italia.cjs) su catalogo esportato e codice di Sviluppo. Controllati i 217 riferimenti, le otto note e il percorso separato dell’Organetto. La prova seleziona esplicitamente le due schede FOI definitive di settembre per evitare di includere una scheda parziale. La matrice delle ricerche rimane identica al blocco 53. Superate 76 ricerche a 390 pixel e 76 a 1280 pixel, 16 aperture simulate della scheda e 16 prove di protezione del salvataggio. Resta da collaudare l'app installata con una sessione autenticata.
