# FOI ITALIA – Blocco 22 – 28 dicembre 2026

Solo Sviluppo, progetto OrniAlleva-Test-Ospiti. Non utilizzare documentazione estera come standard FOI. Il blocco riguarda la corrispondenza delle razze, le edizioni indicate e la preparazione alla verifica integrale dei criteri. Nessun nuovo standard dichiarato vigente o completo.

## Fonti FOI
- https://www.foi.it/circolari/circolare-n-3-2026.html : elenchi CTN di aprile/maggio 2026, 22 denominazioni CFPL (Crested/Crest-Bred accorpati come in catalogo), 15 CFPA, 3 canto. Corrispondenza esatta o normalizzazione di denominazione. Il riscontro riguarda la lista delle razze/anelli, NON i criteri descrittivi e NON le singole classi a concorso. Indicazioni per campagna anelli 2027 registrate separatamente in metadata, non sovrascritti eventuali valori di altre stagioni. Melado Tinerfeño: tipo X 3,1 mm, modifica dal tipo B indicata dalla circolare.
- https://www.foi.it/canarini-f-p-l e https://www.foi.it/canarini-f-p-a : elenchi riconoscimenti; 23 denominazioni lisci con Crested e Crest-Bred separati, 22 record raggruppati nel catalogo.
- https://www.foi.it/mostre-ornitologiche-giudici/standard/standard-canarini-di-forma-e-posizione-lisci-edizione-2020.html : aggiornamento CTN pubblicato 30 giugno 2023.
- https://www.foi.it/standard-canarini-di-forma-e-posizione-arricciati-2020 : versione 1 ottobre 2020; TorZuino, standard pubblicato 3 ottobre 2023. https://www.foi.it/news-documenti-pubblicazioni/verbali/consiglio-direttivo-federale/verbale-cdf-14-e-15-aprile-2023.html : ratifica adozione standard e scheda TorZuino. https://www.foi.it/news-documenti-pubblicazioni/verbali/ordine-dei-giudici/verbale-odg-del-22-giugno-2024.html : richiesta di integrazione da presentare a COM/OMJ, non prova dell'adozione dell'integrazione.
- https://www.foi.it/mostre-ornitologiche-giudici/standard/standard-canarini-di-colore-2024-aggiornamento-standard-provvisorio-jaspe-doppio-fattore.html : indice standard 2024 e aggiornamento provvisorio Jaspe doppio fattore.
- https://www.foi.it/schede-di-giudizio : griglie ufficiali, tra cui Colore 2026. Non confondere griglia con standard descrittivo.
- Gli allegati PDF integrali più recenti non sono stati recuperati nel blocco; non sono stati riscritti criteri o penalità. Il file storico CFPL 2018 rintracciato in Library non è sufficiente per confermare le edizioni aggiornate.

## Modifiche confermate
- 40 ob_breeds con metadata.foi_italia_breed_review.state=FOI_CTN_LIST_MATCH, scope BREED_NAME_AND_RING_LIST_ONLY, standard_content_verified=false.
- 41 ob_standard_versions correnti annotati in metadata.foi_italia_canary_review_block22 (40 razze + canarino di colore generale); content_validation=PENDING, current_edition_confirmed=false. Registrata necessità di confronto TorZuino 2023 con record etichettato CFPA 2020. Conservate le descrizioni e le versioni esistenti, nessuna promozione a FOI_VIGENTE_VERIFICATO.
- Fiorentino storico preservato e non contato tra le 40 razze.
- 10/10 test SQL riusciti: 40 corrispondenze, gruppi 22/15/3, 41 record, tutti pendenti, aggiornamento TorZuino, anello Melado, 245 record e 1571 criteri conservati, 576 griglie e 637 previsioni conservate.
- Nessuna modifica Clienti, AI, genetica, frontend o versione. Nessun collaudo browser in questo blocco.
- Al termine, 0 record esplicitamente marcati FOI_VIGENTE_VERIFICATO secondo il nuovo criterio: non significa che le descrizioni precedenti siano tutte errate, significa che il confronto integrale di edizione e ambito non è ancora completato.

## Prossimo lavoro
Recuperare originali FOI per testo e griglie, confrontare criteri e punteggi per ogni razza, prima di convalidare; riconciliare varietà di colore con standard 2024, aggiornamento Jaspe e categorie a concorso 2026; ripetere per EFI, psittaciformi e canto. Non aumentare il numeratore degli standard ufficiali usando soli indici, liste o riferimenti esteri.
