# Blocco 50 · Agapornis e Forpus nelle mostre FOI 2026

Il 29 dicembre 2026 sono stati consultati l’[elenco OP](https://www.foi.it/standard-ondulati-ed-altri-psittaciformi-2026) del 30 luglio 2026, versione 1.0, pp. 2–5, e le [categorie italiane](https://www.foi.it/mostre-ornitologiche-giudici/categorie-a-concorso-2026-campionati-mostre-ornitologiche-mostre-internazionali.html) per campionati pp. 22–25, mostre ornitologiche pp. 11–12 e tipo B pp. 2–3. Mostre internazionali escluse. [Nomi e impronte degli originali](2026-12-29-originali-concorsi.csv). Le alternative per il colore sono censite separatamente. La loro presenza in questo inventario non equivale a verifica.

## Cosa cerca l’app

[Elenco analitico delle 501 ricerche](2026-12-29-block50-op.csv). Le colonne dei codici riportano prima Stamm e poi singolo, come nei moduli. La schermata privilegia il singolo e mostra anche il codice Stamm. Le 772 coppie di codici includono i raggruppamenti condivisi tra più soggetti e le alternative di sesso. Il codice non determina il punteggio.

- Su 156 denominazioni di mutazioni di 12 specie, 6 consentono un riscontro diretto, 16 identificano una serie o una condizione, 27 hanno un riscontro parziale, 93 non sono riscontrate nella sezione della specie e 14 riguardano specie senza sezione specifica nell’elenco. Nessuna esclusione dedotta per assenza.
- Le 26 varietà espositive già documentate conservano i 130 criteri e ora presentano le tre classificazioni di concorso.
- Le 319 ricerche aggiuntive comprendono 247 voci di colore o combinazione, 71 casi specie/termine con avviso di mancato giudizio e Isabella nel roseicollis, per la quale è prevista una categoria non ancora riconosciuta. Alcune voci mostrano solo le tabelle per cui il raggruppamento è stato individuato. La mancanza di un codice lascia la verifica aperta.
- La ricerca esatta dell’Albino distingue il roseicollis dagli altri casi citati a pagina 5. Per le combinazioni esplicitamente escluse non viene proposta la griglia nella consultazione. Non si bloccano né si modificano schede manuali o dati di allevamento. La ricerca di un nome genetico da solo non determina l’ammissione e non viene trasformata in una descrizione del tipo selvatico.

## Controlli

Su OrniAlleva-Test-Ospiti sono stati aggiunti [solo metadati](block50-op.sql) a 12 versioni già collegate a fonti FOI. [Controllo SQL](../../tests/foi/block50-op.sql) positivo, con confronto completo dei contenuti riletti e verifica delle impronte precedenti. Nessuna modifica alle tabelle genetiche, ai criteri o ai massimi. Il riesame SQL del blocco 43 ha restituito 47 registrazioni su 24 taxa e zero promozioni.

Su esportazione del catalogo, Chromium ha controllato le 501 risposte, i codici, le 165 varietà già presenti e le [972 righe di ricerca](2026-12-29-block50-ricerche.csv) con 1.624 prove di nome completo. Il risultato della colonna griglia riguarda il simulatore di trascrizione manuale. Superate 94 prove alle larghezze 390 e 1280, 16 aperture simulate e 16 test di protezione dei salvataggi. Restano da verificare la vigenza delle descrizioni, i casi ambigui e il comportamento con utente autenticato e PWA installata.
