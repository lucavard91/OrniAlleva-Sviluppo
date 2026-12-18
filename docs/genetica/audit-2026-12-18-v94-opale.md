# MASTER-100 — V34.18.94 (18 dicembre 2026)

Solo Sviluppo, progetto pystaqeovjgbfmraaxnl. Commit motore originale: c42ccda34cac232fc0ea51f9fce4f9bbe9e073f9. Commit versione: bb5b2f39bec18100149a9eae7f860dbd9b61a405.

## Quattro risoluzioni effettive

- Geopelia cuneata — Opale (Silver/Argento). Calcolo condizionato al fattore Silver recessivo identificato; genotipi certi, nessuna combinazione con altri fattori. American Dove Association, DoveLine marzo/aprile 2009, Silver Diamond Dove: https://ringneckdove.com/Wilmer%27s%20WebPage/first_pages/WJM_Award_Mar-Apr.pdf#page=2 ; NBvV 2017–2025 pp.6–7, Pastel AR e descrizione del pigmento: https://www.nbvv.nl/wp-content/uploads/Diamantduif-2017-2025.pdf ; ponte nomenclaturale Opale/Silver: https://zooloexoticos.wordpress.com/2018/07/25/geopelia-cuneata-tortolita-diamantina-o-paloma-diamantina/ ; fonte allevatoriale francese indicizzata: https://colombestourterelles.forumactif.org/t6296-suivi-elevage-colombe-diamant-marbre . Non dedurre il genotipo dal fenotipo.
- Cyanoramphus novaezelandiae — Mottle: NBvV, sezione 4.1 dedicata al Kakariki fronte rossa, dichiara multifattoriale. https://www.nbvv.nl/wp-content/uploads/Kakariki-2014-2024-1.pdf#page=9 . Classificazione genetic_management_v1, previsione disabilitata.
- Nymphicus hollandicus — Pezzato Progressivo: fenomeno osservato ma non ancora stabilito come mutazione riproducibile, non assimilare al pezzato recessivo. https://www.cockatielgenetics.com/mottled-progressive-pied/ .
- Melopsittacus undulatus — Spangle Melanistico: variazione fenotipica, cause e segregazione specifica non definite. John Mulley, https://northeastbudgerigarsociety.com/wp-content/uploads/2024/03/Magazine-Master-April-2022.pdf#page=12 ; Kathy Manton, ANBC novembre 2025 https://anbc.org.au/gazette-nov-2025/ . Spangle ordinario distinto e invariato.

Fonti PDF: testo estratto consultato; tentativi di screenshot non riusciti. Fonti allevatoriali e standard, non prove molecolari. Classificazioni sempre rivedibili.

## 19 ulteriori casi: triage preliminare, non autorizzati

- Diamante Mandarino Grizzle: https://www.zebrafinch.com/NewZebra/Grizzle.html (estratto indicizzato: segregazione recessiva spesso ipotizzata, eccezioni osservate, ipotesi due geni). Mantenere aperto per distinguere linee; non classificare definitivamente.
- Bourke Dun Fallow e Faded: https://www.bourkes-parakeet.nl/pg/fallow.html e https://www.abap.be/la-perruche-de-bourkes/ ; nomenclatura Fallow contestata, Faded AR in conflitto con tesi Fürst che riporta sesso-legata. Nessuna nuova abilitazione.
- Gould Fallow: https://gouldianfinch.gr/pol/?p=4776 ; cronologia descrive AR ma precedenti revisioni registrano contrasto con Japanese Red Eyed SLR. Necessaria identificazione certa della linea.
- Barraband Isabel: https://www.nbvv.nl/wp-content/uploads/Overige-Australische-Parkieten-2010-2023.pdf#page=7 distingue Cinnamon SLR da Isabel ignoto; calcolatore commerciale li assimila. Mantenere separati.
- Fischer Faccia Arancio: https://lovebirdgenetics.com/blog/yellow-face-lovebird-genetics/ ; estratto aggiornato indica lista OGVZW 17 agosto 2025 con locus of AR, ma pagina integrale recuperata riporta modello discordante e fonti più vecchie descrivono incomplete dominance. Recuperare lista OGVZW primaria.
- Cardellino Pezzato e Alabastro: https://cardueliscarduelis.net/it/genetica e https://www.ilmondodelcardellino.it/il-cardellino/ ; non confondere Favato e generico Pezzato, nessuna prova nuova per Alabastro.
- Fanello Agata, Organetto Perlato: https://www.hobbynaturaornitologia.com/it/dettaglio-news.php e https://www.calabriaportal.com/specie-allevate-24ar/organetto-cabaret-pastello.html ; presenza/denominazioni non bastano per concludere segregazione.
- Neophema pulchella Petto Arancio: https://www.kbof.be/uploads/Standaardeisen/Internationale_standaard_neophema-versie_KBOF_2014.pdf#page=85 distingue selezione del rosso. Non equivale necessariamente alla voce Petto Arancio.
- Pyrrhura molinae Fattore Scuro: https://www.pyrrhuras.net/en/blog/green-cheecked-conure/new-violet-mutation-in-the-green-cheeked-conure ; caso inizialmente chiamato Scuro poi identificato Viola. NBvV Pyrrhura 2018–2024 matrice specie non conferma Dark.
- Rosella cremisi Opalino, Viola: https://www.nbvv.nl/wp-content/uploads/rosella-parkieten-2016-2024.pdf#page=5 ; matrice non conferma Opalino di Pennant, nessuna nuova prova Viola.
- Amadina fasciata Grigio, Amadina erythrocephala Pastello: ricerca preliminare di cataloghi e fonti di allevamento, segregazione non accertata. Non classificare come non calcolabile per mancanza di fonti.
- Erythrura coloria Avorio, Erythrura prasina Avorio: https://www.parrotfinchesclub.com/parrot-finches-european-club/ ; nessuna nuova prova di ereditarietà specifica.
- Psephotellus varius Grigio Dominante: ricerca preliminare, standard NBvV Psephotus/Psephotellus/Northiella non sufficiente a trasferire modello tra specie.

## Verifiche e rilascio

Eseguite 72 asserzioni: nove incroci autosomici nella linea Silver (sette asserzioni ciascuno), sei casi di input invalidi/incompatibili, due verifiche selettori e una verifica di integrità modifica. Funzioni originali v21Options/v21LineageRows/v21Autosomal. La vista ob_global_verified_genetic_rules mantiene security_invoker=true; aggiunte due condizioni specifiche per Opale (stato ed engine), migrazione genetic_opale_silver_explicit_lineage_v1. Query post-modifica conferma READY, EXPLICIT_LINEAGE_V1, TEST_VALIDATO e previsione autorizzata. Le tre nuove classificazioni non predittive non autorizzate. Funzione originale v239ManagementCounts eseguita sui dati effettivi: 6/6 asserzioni. Nessuna sovrapposizione tra calcolabili e non calcolabili. Versione 34.18.94 e storico registrati su Supabase Sviluppo. Nessun test browser/iPhone o verifica deploy Pages; Clienti invariato.

| Indicatore | Prima | Dopo |
|---|---:|---:|
| Totali | 710 | 710 |
| Superate | 25 | 25 |
| Attive | 685 | 685 |
| Calcolabili | 572 | 573 |
| Non calcolabili | 11 | 14 |
| Gestite | 583 | 587 |
| Aperte | 102 | 98 |

Prossimo obiettivo: nuove evidenze positive per le 98 associazioni aperte.
