# OrniAlleva · Standard FOI Italia · Blocco 84

1 gennaio 2027 · Sviluppo 34.18.122 · Clienti 34.18.121

[Riepilogo dei blocchi 75–83](2026-12-31-master-block83-italia.md) · [Registro delle 338 specie](2026-12-31-block75-81-specie.csv) · [Confronto dei verbali](2026-12-28-master-block44-italia.md)

## Cosa provare nell’app

In **Standard FOI** scrivi il nome della razza nel primo campo, scegli un suggerimento o premi **Cerca standard**. Con la 34.18.121 solo due dei 40 nomi di razza digitati da soli aprivano il dettaglio. Ora si aprono tutti e 40, più 34 nomi alternativi presenti nel catalogo o nei suggerimenti. Il nome completo di una specie mantiene la precedenza. La ricerca lascia invariati i soggetti registrati.

| Cerca | Cosa trovi |
| --- | --- |
| Bossù Belga | Sei voci con caratteristiche, difetti e pagine di riferimento. La misura minima è di 17 cm, seguendo il profilo in posizione di lavoro. |
| Fife o Gloster | Il documento della razza anche omettendo «Canarino». |
| Malinois Waterslager | Scegli un tour per vedere le fasce sufficiente, buono e ottimo. Il riferimento indica la pagina del manuale. |
| Malinois bianco | Nota sul periodo sperimentale. I codici generali del 2026 restano fuori da questa ricerca. |
| Timbrado Classico | Stato della ratifica e codici del Classico nei prospetti FOI 2026. |
| Timbrado Floreado | Indicazione del modulo da confrontare. I codici della variante Classico restano separati. |

In **Soggetti → Scheda FOI** confronta il giudizio ricevuto con le opzioni prima di creare una scheda. Sul Malinois la guida alle fasce è disponibile anche durante la trascrizione. Un avviso segnala i valori positivi inferiori al minimo stampato nei primi dieci tour e la presenza simultanea di impressione e demeriti. Il giudizio e il totale restano quelli trascritti. Le schede storiche conservano le voci e i punti registrati.

## Riscontro sui quattro modelli

Delle 576 griglie, 572 hanno un riscontro dei massimi. Le altre quattro comprendono 54 voci di base. Il confronto non ha prodotto una nuova convalida integrale. Restano 120 specie con almeno un riferimento descrittivo, anche parziale o storico, e 338 con sole griglie di gruppo, su 458 specie.

- **Bossù Belga.** Il [manuale CFPL](https://www.foi.it/mostre-ornitologiche-giudici/standard/standard-canarini-di-forma-e-posizione-lisci-edizione-2020.html) aggiornato nel 2023 alle pagine 71–73 e il [modulo di agosto](https://www.foi.it/schede-di-giudizio) uniscono coda e piumaggio a 10 punti. Il [verbale del 19 marzo 2024](https://www.foi.it/news-documenti-pubblicazioni/verbali/ordine-dei-giudici/verbale-odg-e-ccttnn-del-19-marzo-2024-1083.html) conferma l’abbinamento della coda alle zampe. Le sei voci totalizzano 100 in entrambi i casi. Resta da identificare il modulo applicabile alla singola gara.
- **Malinois Waterslager.** Il [manuale 2023](https://www.foi.it/mostre-ornitologiche-giudici/standard/criteri-di-giudizio-canarini-da-canto-malinois-2022.html) descrive i dieci tour alle pagine 7–12. La riproduzione grafica a pagina 24 e la scheda separata comprendono entrambe Schokkel (3–9) e Woutes (3–6). A pagina 12 il testo li indica come scomparsi dal repertorio. In trascrizione si possono scegliere le sole voci effettivamente valutate. Le pagine 13–15 trattano impressione, armonia dello stamm, demeriti e condizioni di giudicabilità. A pagina 21 N.C. indica il mancato canto. La [delibera del CDF dell’11 novembre 2025](https://www.foi.it/news-documenti-pubblicazioni/verbali/consiglio-direttivo-federale/verbale-cdf-11-novembre-2025.html) documenta per il bianco una proroga sperimentale di un anno. L’ammissione nel 2027 richiede conferma.
- **Timbrado Classico e Floreado.** Il [verbale del CDF di febbraio 2023](https://www.foi.it/news-documenti-pubblicazioni/verbali/consiglio-direttivo-federale/verbale-cdf-3-e-4-febbraio-2023.html) ratifica lo standard. Nelle schede federali consultate mancano i due originali per il confronto dei 32 massimi. Le copie del club restano identificate come tali in trascrizione e i relativi punteggi non compaiono nella ricerca degli standard italiani.

## Controlli ripetibili

La [prova in Chromium](../../tests/foi/browser-italia.cjs) utilizza un’esportazione del catalogo priva di account e soggetti reali. Confronta 40 razze e 34 sinonimi, le fasce di dieci tour su quattro ricerche, le due varianti del Timbrado, le fonti e gli abbinamenti errati. Verifica 1.624 ricerche per 972 profili e 195 ricerche a ciascuna larghezza di 390 e 1.280 pixel. L’apertura da soggetti simulati copre 576 griglie e 3.406 voci. Gli inserimenti e le modifiche sono simulati. Il riscontro in sola lettura dei [quattro modelli](../../tests/foi/block44-verbali.sql) ha confermato 54 voci e nessun nuovo modello convalidato.

La [prova di aggiornamento](../../tests/foi/pwa-italia.cjs) verifica il rinvio, l’annullamento, il passaggio manuale dalla 34.18.121 alla 34.18.122, il rifiuto di una versione assente e la successiva riapertura offline. La prova su iPhone fisico resta da effettuare.

### Impronte dei PDF confrontati

| File FOI | SHA-256 |
| --- | --- |
| Criteri_Giudizio_CFPL_agg_8_2023.pdf | `f49ec68dbdece8a84c225e730431264214d0e15b6b5f5d2f63f531632353433a` |
| Bossu_belga_08_2023.pdf | `3c59ff3d0781e328116ab0148863493951c847353055ff62d00a45de5584cd47` |
| CriteriGiudizio_Malinois_2023.pdf | `e5a7702a0c4753bd08b7fa514d76ac0d87b6e8a6739b9409415634fddab250c2` |
| Scheda_Malinois.pdf | `67f38e56bb280ae922891c0cb7091950190444bf4ff518f8a985701fc3d7ba14` |
