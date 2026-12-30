# Blocco 62 · Controllo delle 338 voci con la sola griglia di gruppo

Sviluppo, 30 dicembre 2026. La [versione 34.18.112](2026-12-30-master-block61-italia.md) è pubblicata. Confermati il canale development, il collegamento relativo, le note e la cronologia della release su Supabase. Il blocco 62 è un confronto in sola lettura.

[Registro nominativo delle 338 voci](2026-12-30-block62-ricerca.csv) · [30 controlli sul database](2026-12-30-block62-controlli.json) · [Verifica incrociata](../../tests/foi/block62-copertura.sql)

## Cosa si può concludere

Per 120 voci su 458 l’app permette di consultare almeno un riferimento italiano, compresi documenti storici o parziali e ratifiche. Per le altre 338 la ricerca si è estesa agli elenchi federali. La FOI distingue i pappagalli descritti individualmente da quelli giudicati in categorie collettive o senza standard. La presenza in un elenco o in un prospetto di gara, da sola, non dimostra l’esistenza di una descrizione individuale. L’assenza di un nome non esclude un’altra edizione o nomenclatura.

| Indice ricontrollato | Righe dell’elenco | Esito per le sole 338 voci |
|---|---:|---|
| [F · Fringillidi](https://www.foi.it/fringillidi-ed-affini.html) | 25 | 11 nomi compresi gli esempi espliciti in parentesi |
| [E · Estrildidi](https://www.foi.it/estrildidi-ed-affini.html) | 37 | 8 nomi, compreso il sinonimo Gola tagliata |
| [T · Tortore, colombi e quaglie](https://www.foi.it/tortore-colombi-quaglie-colini.html) | 11 | 3 nomi |
| [OP · Psittaciformi](https://www.foi.it/ondulati-ed-altri-psittaciformi) | 89 | Nessuna coincidenza esatta del binomio fra i 297 aperti. Resta a parte il caso echo |

Le 22 corrispondenze EFI erano già segnalate nelle note d’indice. Altre 19 voci EFI rimangono senza riscontro individuale in questi tre elenchi. Il Diamante modesto rientra tra le 120 voci con riferimenti dal [blocco 60](2026-12-29-master-block60-italia.md). Nessun doppio conteggio.

Nell’indice OP si distinguono 88 nomi scientifici e 64 binomi. Il [registro 58](2026-12-29-block58-psittaciformi.csv) riporta 330 grafie per 297 voci. Diventano 329 dopo aver uniformato le maiuscole in Micropsitta meeki. Per Psittacula eques la scheda su echo rimane riferita alla sola forma citata, con divergenza di taglia già segnalata nel [blocco 43](2026-12-28-master-block43-italia.md).

## Riscontri nei documenti esaminati

| Esito | Voci |
|---|---:|
| Ricerca aperta senza altro risultato specifico nel corpus | 316 |
| Omissione dichiarata nell’edizione consultata | 12 |
| Citazione in un documento dedicato ad altra specie | 5 |
| Nome a un rango tassonomico differente | 3 |
| Grafia discordante da verificare | 1 |
| Solo forma echo | 1 |
| Totale | **338** |

Le 379 griglie corrispondenti comprendono una griglia per ciascuno dei 297 psittaciformi e due per ciascuna delle 41 voci EFI. Complessivamente 178 voci hanno 451 rinvii ai prospetti 2026 dei blocchi 54 e 58. Le due griglie EFI della stessa specie contano una volta per i rinvii. Nel CSV, C indica i campionati, O le mostre ornitologiche e B il prospetto di tipo B degli psittaciformi. I codici vanno letti con le condizioni dei prospetti originali. Per l’Organetto rimangono separati i riferimenti del blocco 49.

## Due sottospecie da tenere separate

Due righe del [registro non abbinato](2026-12-29-block53-da-verificare.csv) hanno una descrizione dedicata nei [fascicoli OP](https://www.foi.it/standard-ondulati-ed-altri-psittaciformi-2026). I fascicoli riportano internamente la data 1 settembre 2014, versione 1.1. Le [impronte di controllo](2026-12-29-block58-fascicoli.csv) sono quelle dei documenti 185 e 197. Entrambe le sottospecie sono prive di una voce autonoma fra i taxa attivi e le forme del catalogo. Non rientrano nel calcolo delle 338.

- **Barnardius zonarius macgillivrayi**. Elenco CTN p. 5, fascicolo Barnardius pp. 1 e 3. La descrizione del tipo selvatico segnala fronte gialla, guance blu e tonalità meno intensa. La presenza di più sottospecie a pagina 3 richiede il controllo dell’intestazione. Nessuna estensione a barnardi, semitorquatus o zonarius.
- **Platycercus adscitus adscitus**. Elenco CTN p. 14, fascicolo Platycercus pp. 1 e 3. Per la forma nominale sono descritti testa giallo tenue e guance blu violacee. La sezione successiva di pagina 3 distingue palliceps, già presente nel catalogo, per la testa color oro e le guance chiare. Nessuna fusione delle due descrizioni.

## Riproduzione

Usare l’[esportazione anonima](../../tests/foi/export-italia.sql), la cartella dei PDF originali e un JSON con quattro array F, E, T, OP. Ciascun array contiene nell’ordine le voci puntate del relativo elenco sopra indicato, con eventuali parentesi ed esclusi menu e intestazioni. Il [controllo degli indici](../../tests/foi/indici-italia.py) confronta le impronte delle voci normalizzate prima di generare il registro. Quattro prove con una voce alterata, una per elenco, hanno interrotto il controllo lasciando intatto il CSV.

```sh
python3 tests/foi/indici-italia.py data archive indici.json
```

I primi 29 controlli SQL restituiscono gli stessi risultati del blocco 60, incluse le 47 note originali del blocco 43. Il trentesimo controlla la corrispondenza delle voci aperte con identificativi, nomi, numero di griglie e stato di verifica nei metadati. Restano aperti i [quattro moduli](2026-12-28-master-block44-italia.md) e il collaudo installato con account reale. Nessuna modifica a Clienti, genetica o valutazione AI.
