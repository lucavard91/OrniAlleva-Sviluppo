# OrniAlleva Sviluppo · Blocchi 63–65

30 dicembre 2026 · Versione 34.18.113 · Solo canale di sviluppo

[Verifica precedente](2026-12-30-master-block62-italia.md) · [Controlli SQL](2026-12-30-block65-controlli.json) · [Collaudo del catalogo](../../tests/foi/browser-italia.cjs)

## 63 · Due sottospecie e otto richiami storici

In **Standard** si possono cercare il **Parrocchetto di Cloncurry** (*Barnardius zonarius macgillivrayi*) e la **Rosella guance blu** (*Platycercus adscitus adscitus*). Nove grafie precise rimandano alle due descrizioni. Le schede d’archivio riportano dieci gruppi di caratteri del tipo selvatico, indicano il fascicolo e distinguono la forma nominale di *adscitus* da *palliceps*. Rimangono fuori dal selettore dei soggetti e dai conteggi delle 458 voci attive.

I nomi provengono dall’elenco CTN OP, pagine 5 e 14. Le descrizioni sono tratte dalla pagina 3 dei [fascicoli FOI su Barnardius e Platycercus](https://www.foi.it/standard-ondulati-ed-altri-psittaciformi-2026). L’edizione interna riporta 1 settembre 2014, versione 1.1. Le [impronte dei file](2026-12-29-block58-fascicoli.csv) permettono di identificare le copie consultate.

Le note sul colore compaiono solo nella ricerca di base. Per il Crociere comune il testo di giugno restringeva il colore del maschio al rosso. La ratifica di novembre prende in considerazione anche il maschio giallo-verde naturale. Per la femmina resta la livrea naturale. Per Organetto, Ciuffolotto delle pinete, quattro carpodachi e Trombettiere del Lichtenstein la nota distingue il riferimento alla specie dal richiamo al gruppo. Questi passaggi descrivono indicazioni storiche. L’app non ne ricava ammissibilità, punteggi o regole per la stagione 2026.

- [CTN EFI, 9 giugno 2018](https://www.foi.it/news-documenti-pubblicazioni/verbali/verbali-commissioni-tecniche-nazionali/verbale-ctn-efi-n-1-2018.html), punti 3 e 13.
- [Consiglio Direttivo Federale, 23 e 24 novembre 2018](https://www.foi.it/news-documenti-pubblicazioni/verbali/consiglio-direttivo-federale/verbale-cdf-23-e-24-novembre-2018.html), colorazione del genere *Loxia* e revisione della penalizzazione per difetti gravi.
- [Ordine dei Giudici, 2 febbraio 2019](https://www.foi.it/verbale-odg-2-febbraio-2019), chiarimento sul colore dei crocieri.

Su Supabase Sviluppo sono state aggiunte due fonti e integrate tre fonti esistenti, per un totale di 401 riferimenti in ob_sources. Lo [script di scrittura](block63-fonti.sql) è già stato applicato una volta e si arresta se lo stato iniziale differisce. La [verifica in sola lettura](../../tests/foi/block63-fonti.sql) confronta cinque metadati con i valori attesi, otto identificativi EFI, sedici griglie e le due descrizioni d’archivio.

## 64 · Categorie di gara nella scheda del soggetto

Da **Soggetti → Scheda FOI** si apre il riepilogo della griglia di gruppo prima e durante la compilazione. Ogni rimando identifica il prospetto, la pagina e le voci per singoli e stamm. Il programma della mostra e la varietà del soggetto restano da controllare. I codici non vengono assegnati automaticamente né aggiunti alle valutazioni già salvate.

| Gruppo | Voci con sola griglia di gruppo | Griglie | Voci con riferimenti 2026 | Rinvii |
|---|---:|---:|---:|---:|
| Psittaciformi | 297 | 297 | 138 | 350 |
| EFI | 41 | 82 | 40 | 101 |
| Totale | **338** | **379** | **178** | **451** |

Le due griglie EFI della stessa voce contano una volta per i rimandi. Per 160 voci manca una corrispondenza certa con i prospetti esaminati. Il pannello ne spiega il limite. Per l’Organetto rimanda anche ai riferimenti storici nella pagina Standard. Il [registro nominativo](2026-12-30-block62-ricerca.csv) rimane valido per il controllo delle griglie e dei prospetti 2026.

## 65 · Trascrizione dei moduli ricevuti

Restano aperte le [quattro verifiche documentali](2026-12-28-master-block44-italia.md). Le opzioni di trascrizione consentono di conservare la struttura della scheda consegnata dal giudice.

| Scheda | Come trascriverla |
|---|---|
| Bossù Belga | Scegli dove è stata valutata la coda. La griglia dei verbali la associa alle zampe da 5 punti. Il modulo di agosto 2023 la associa al piumaggio da 10 punti. Entrambe le disposizioni totalizzano 100. |
| Malinois Waterslager | Scegli le voci compilate fra Schokkel (3–9) e Woutes (3–6). Le voci selezionate precedono Impressione, come nel modulo. La griglia di partenza conserva 16 voci. Il totale va copiato dal giudizio. |
| Timbrado Classico e Floreado | Scegli la variante di canto e confronta la copia del club con il modulo ricevuto. Le nuove trascrizioni riportano l’origine della copia. Le scale del club restano escluse dalla consultazione ufficiale in Standard. |

I riferimenti cartacei sono Bossu_belga_08_2023.pdf e Scheda_Malinois.pdf, pagina 1. Per i due tour del Malinois, vedere anche CriteriGiudizio_Malinois_2023.pdf, pagina 12. Il criterio tecnico descrive il repertorio. La presenza dei tour sul foglio va verificata sulla copia in mano al giudice.

Il modulo alternativo del Bossù, le versioni con tour aggiuntivi e le copie Timbrado vengono salvati come trascrizioni manuali con official_sheet impostato a false. Lo storico conserva anche la provenienza e la disposizione delle voci. Aprire o modificare una scheda salvata riutilizza la sua struttura originale. Nessuna riscrittura dello storico, nessun cambiamento alle griglie di base.

## Collaudo

- 31 controlli SQL. I 30 controlli precedenti hanno restituito gli stessi risultati, comprese le 47 note del blocco 43.
- 458 specie, 40 razze, 910 collegamenti per identificativo, 576 modelli di base e 3.406 campi. I 972 casi di ricerca sono stati confrontati con il [registro del blocco 60](2026-12-29-block60-ricerche.csv).
- 113 ricerche a 390 pixel e 113 a 1.280 pixel, su Chromium. Prove aggiuntive per le 379 griglie di gruppo, inclusi dati incoerenti e fonti estranee.
- Otto percorsi simulati di creazione, riapertura e modifica, undici punteggi non validi respinti e sedici controlli generali sul salvataggio. Nessun accesso a soggetti o schede personali.
- Aggiornamento locale dalla 34.18.112 alla 34.18.113 con il service worker del progetto. Verificati rinvio, annullamento, conferma, rifiuto della versione assente e riapertura offline. La sessione era simulata.

Per riprodurre le prove, usare [l’esportazione del solo catalogo](../../tests/foi/export-italia.sql) nella cartella data e una copia della pagina precedente. Sono necessari Playwright e Chromium.

```sh
git show 6c8badbc21856b39d2566e94e6dcd66296685309:index.html > prima-del-63.html
node tests/foi/save-guard-qa.mjs
FOI_REPORT=ricerche.csv node tests/foi/browser-italia.cjs data
cmp ricerche.csv docs/foi/2026-12-29-block60-ricerche.csv
node tests/foi/pwa-italia.cjs prima-del-63.html
```

Per 120 voci esiste almeno un riferimento italiano, anche parziale o storico. Le altre 338 richiedono ancora una verifica sulla presenza di standard individuali. Rimangono aperti i quattro moduli e la prova della PWA installata su iPhone con account autenticato. Clienti, genetica e valutazione AI sono invariati.
