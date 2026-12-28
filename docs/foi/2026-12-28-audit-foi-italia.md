# Audit FOI Italia – 28 dicembre 2026

## Obiettivo vincolante
OrniAlleva è destinata alle mostre italiane FOI. Solo standard, criteri, categorie e schede di giudizio FOI vigenti, oppure documenti internazionali esplicitamente recepiti dalla FOI e con evidenza del recepimento, possono essere classificati come ufficiali per l'Italia. Le fonti estere non equivalgono a standard FOI, non devono comparire come tali né concorrere alla percentuale di completamento ufficiale. Conservare i dati esteri in archivio separato e non utilizzarli per punteggi o consigli di selezione presentati come FOI. Non alterare genetica né Clienti.

## Riscontro SQL su Sviluppo dopo blocco 21
- 458 taxa attivi, 189 con record correnti, 269 senza record; 245 record correnti, 1571 criteri.
- 172 record (116 taxa) con fonte organizzazione FOI; di questi 22 record su 22 taxa sono solo griglia di gruppo e descrizione non FOI (12 estera, 10 naturalistica). Rimangono 150 record su 94 taxa candidati a descrizione FOI, non convalida integrale.
- 134 record su 80 taxa con fonte FOI e status VERIFIED; 132 con scope FOI_HISTORICAL_VERIFICATION, 2 FOI_TEXT_EDITION_UNCONFIRMED. Nessuno dei 134 ha metadata.current_edition_confirmed esplicitamente true: ciò non implica che nessuna edizione sia vigente, ma che non è stata attestata con questo campo.
- 72 record su 72 taxa esclusivamente esteri: COM_OMJ 11, KBOF_BE 54, NBVV 7. Sono PARTIAL, da escludere dal numeratore FOI.
- 1 record VERIFIED senza fonte risolta: Lucherino testa nera, source_id src:foi:file:lucherino_testanera.pdf. Riparare il riferimento soltanto dopo confronto con documento FOI ufficiale.
- 32 criteri individuati con indicatori esteri in 11 record FOI UNVERIFIED: Carpodaco codalunga (3), Conuro Nanday (2), Lori arcobaleno (2), Parrocchetto reale australiano (6), Amadina fasciata (3), Conuro testa dorata (2), Lori petto squamato (2), Diamante guttato (3), Becco di piombo (3), Diamante modesto (3), Becco d'argento (3). Non eliminare: isolare e verificare.
- 40 razze a catalogo, tutte con collegamento diretto a record VERIFIED con fonte FOI. 689 mutazioni non SUPERSEDED (714 complessive di cui 25 superate), soltanto 8 con collegamento diretto a record VERIFIED di fonte FOI. 165 varietà espositive attive, 161 marcate standardized; 16 con collegamento diretto a record VERIFIED con fonte FOI. I collegamenti diretti non misurano la copertura integrale: una fonte generale può contenere molte varietà e combinazioni.
- 576 griglie ufficiali correnti per 458 taxa con organization_id e fonte FOI e status VERIFIED, da ricontrollare contro edizione, categoria, ambito e regole. La copertura delle griglie non equivale a quella delle descrizioni.
- Frontend index.html (sezione circa righe 5040–5390): il caricamento include i riferimenti non SUPERSEDED indipendentemente dall'organizzazione; obStandardScopeLabel e obOpenStandard separano alcuni riferimenti integrativi, ma la ricerca è mista. Inoltre tre letture canarini di colore sono incorporate nel codice (OB_COLOUR_READINGS) e necessitano verifica rispetto ai testi FOI e alla griglia 2026. Non dichiarare modalità solo FOI già implementata.

## Fonti ufficiali da usare
- https://www.foi.it/standard : standard pubblicati dalle CTN.
- https://www.foi.it/standard-estrildidi-fringillidi-ibridi-ed-affini : documenti e varietà EFI, inclusi aggiornamenti 2023–2025.
- https://www.foi.it/ondulati-ed-altri-psittaciformi : elenco degli standard individuali; la FOI dichiara che molte specie sono giudicabili anche senza standard individuale.
- https://www.foi.it/standard-ondulati-ed-altri-psittaciformi-2026
- https://www.foi.it/mostre-ornitologiche-giudici/schede-di-giudizio.html : schede adottate alle mostre.
- Categorie a concorso e verbali CTN ufficiali per aggiornamenti, deroghe e riconoscimenti.

## Nuovo piano di accettazione
1. Costruire il repertorio dei documenti ufficiali FOI vigenti per categoria, specie, razza, forma, mutazione/varietà e sesso dove pertinente; registrare fonte, pagina, edizione, aggiornamenti, ambito e stato di verifica.
2. Ricontrollare i 150 record candidati FOI, incluse tutte le fonti archiviate, i 22 record di gruppo, il riferimento mancante del Lucherino testa nera, i 32 criteri misti, e le letture hardcoded. Non assumere che VERIFIED storico = vigente.
3. Separare i 72 riferimenti esteri dalla consultazione principale FOI, non usarli come sostituti dello standard. Nessuna cancellazione irreversibile.
4. Verificare sistematicamente le 40 razze, le 689 mutazioni attive e le 165 varietà espositive (senza alterare genetica); distinguere esatto standard, descrizione collettiva, solo griglia, non riconosciuto/da verificare. Non attribuire automaticamente standard a tutte le mutazioni genetiche.
5. Il denominatore ufficiale è il repertorio delle classi e dei documenti applicabili FOI, non semplicemente 458 taxa. 100% gestione significa ogni voce classificata correttamente; 100% standard ufficiali significa ogni documento applicabile verificato. Non inventare standard dove la FOI non ne ha.
6. Verificare ricerca specie/razza/mutazione, corrispondenza delle griglie alle categorie e assenza di fallback esteri presentati come FOI. Collaudare anche con browser autenticato prima di trasferire a Clienti.

Audit in sola lettura su Supabase e frontend; nessuna modifica applicativa, nessuna cancellazione e nessuna modifica Clienti. Registrato il presente documento per continuità del lavoro. Sviluppo precedente V34.18.111.
