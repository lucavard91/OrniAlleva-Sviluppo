# OrniAlleva Sviluppo — blocco 50, 5 dicembre 2026

Versione 34.18.32. Stato: **importato e verificato nel database di Sviluppo**.

Punto di partenza verificato: 700 associazioni attive, 357 abilitate, 343 residue. Questo blocco comprende 50 nuove associazioni e la revisione separata di 20 voci non abilitate. Esito effettivo: **407 abilitate e 293 residue**.

## Ambito e verifica

Ogni regola tratta il solo carattere selezionato rispetto all’allele ancestrale, con genotipi parentali espliciti. Le percentuali sono probabilità al concepimento. Gli incroci tra alleli diversi e le combinazioni di mutazioni restano esclusi. Le schede standard candidate non autorizzano punteggi FOI/COM.

Test del gestore Calcola e del rendering effettivi: 411 incroci confrontati con risultati attesi indipendenti e 350 casi negativi. I casi negativi coprono genotipi sconosciuti o invalidi, autorizzazione assente, errore database e specie del genitore incompatibile. Catalogo: 407 associazioni mappate. Snapshot Ospite e test dei motori preesistenti superati. Importazione simulata in transazione e annullata: 50 autorizzate, 20 voci in revisione ancora escluse.

Comando ripetibile: `node tests/genetics/check-batch51.cjs index.html database/audits/20261205_batch50.json`.

## Associazioni del blocco

AR = autosomica recessiva; SLR = recessiva legata al sesso; ID = dominanza incompleta.

| Specie | Mutazione | Modello | Fonte |
|---|---|---|---|
| Agapornis fischeri | Blu | AR | [Riferimento](https://www.nbvv.nl/wp-content/uploads/Agapornis-fischeri-2019-2026.pdf) — PDF p. 6, species-specific recessive table |
| Agapornis fischeri | Turchese | AR | [Riferimento](https://www.nbvv.nl/wp-content/uploads/Agapornis-fischeri-2019-2026.pdf) — PDF p. 6, species-specific recessive table |
| Agapornis fischeri | Ino | AR | [Riferimento](https://www.nbvv.nl/wp-content/uploads/Agapornis-fischeri-2019-2026.pdf) — PDF p. 6, species-specific recessive table |
| Agapornis fischeri | DEC | AR | [Riferimento](https://www.nbvv.nl/wp-content/uploads/Agapornis-fischeri-2019-2026.pdf) — PDF p. 6, species-specific recessive table |
| Agapornis fischeri | Pastello | AR | [Riferimento](https://www.nbvv.nl/wp-content/uploads/Agapornis-fischeri-2019-2026.pdf) — PDF p. 6, species-specific recessive table |
| Agapornis fischeri | Pale | SLR | [Riferimento](https://www.nbvv.nl/wp-content/uploads/Agapornis-fischeri-2019-2026.pdf) — PDF p. 8, sex-linked recessive table |
| Agapornis nigrigenis | Blu | AR | [Riferimento](https://www.nbvv.nl/wp-content/uploads/Agapornis-Nigrigenis-2019-2024-1.pdf) — PDF p. 6, species-specific recessive table |
| Agapornis nigrigenis | Turchese | AR | [Riferimento](https://www.nbvv.nl/wp-content/uploads/Agapornis-Nigrigenis-2019-2024-1.pdf) — PDF p. 6, species-specific recessive table |
| Agapornis nigrigenis | Ino | AR | [Riferimento](https://www.nbvv.nl/wp-content/uploads/Agapornis-Nigrigenis-2019-2024-1.pdf) — PDF p. 6, species-specific recessive table |
| Agapornis nigrigenis | DEC | AR | [Riferimento](https://www.nbvv.nl/wp-content/uploads/Agapornis-Nigrigenis-2019-2024-1.pdf) — PDF p. 6, species-specific recessive table |
| Agapornis nigrigenis | Pastello | AR | [Riferimento](https://www.nbvv.nl/wp-content/uploads/Agapornis-Nigrigenis-2019-2024-1.pdf) — PDF p. 6, species-specific recessive table |
| Agapornis personatus | Blu | AR | [Riferimento](https://www.nbvv.nl/wp-content/uploads/Agapornis-personatus-2019-2026.pdf) — PDF p. 7, recessive table |
| Agapornis personatus | Turchese | AR | [Riferimento](https://www.nbvv.nl/wp-content/uploads/Agapornis-personatus-2019-2026.pdf) — PDF p. 7, recessive table |
| Agapornis personatus | Ino | AR | [Riferimento](https://www.nbvv.nl/wp-content/uploads/Agapornis-personatus-2019-2026.pdf) — PDF p. 7, recessive table |
| Agapornis personatus | DEC | AR | [Riferimento](https://www.nbvv.nl/wp-content/uploads/Agapornis-personatus-2019-2026.pdf) — PDF p. 7, recessive table |
| Agapornis personatus | Pastello | AR | [Riferimento](https://www.nbvv.nl/wp-content/uploads/Agapornis-personatus-2019-2026.pdf) — PDF p. 7, recessive table |
| Agapornis personatus | Edged | ID | [Riferimento](https://www.nbvv.nl/wp-content/uploads/Agapornis-personatus-2019-2026.pdf) — PDF p. 8, incomplete dominance and single/double factor |
| Agapornis personatus | Euwing | ID | [Riferimento](https://www.nbvv.nl/wp-content/uploads/Agapornis-personatus-2019-2026.pdf) — PDF p. 8, incomplete dominance and single/double factor |
| Agapornis lilianae | DEC | AR | [Riferimento](https://www.nbvv.nl/wp-content/uploads/Agapornis-Lilianae-2019-2024-1.pdf) — PDF pp. 5, 8 (printed pp. 4, 7), recessive table and species occurrence |
| Agapornis lilianae | Turchese | AR | [Riferimento](https://www.nbvv.nl/wp-content/uploads/Agapornis-Lilianae-2019-2024-1.pdf) — PDF p. 8 species occurrence; turquoise recessive relative to wild type, NBvV Nigrigenis p. 6 |
| Agapornis roseicollis | Ino | SLR | [Riferimento](https://www.nbvv.nl/wp-content/uploads/Agapornis-roseicollis-deel-1-2008-2024-1.pdf) — PDF p. 8, sex-linked table and wild/pale/pallid/ino allelic order; wild versus selected allele only |
| Agapornis roseicollis | Pallid | SLR | [Riferimento](https://www.nbvv.nl/wp-content/uploads/Agapornis-roseicollis-deel-1-2008-2024-1.pdf) — PDF p. 8, sex-linked table and wild/pale/pallid/ino allelic order; wild versus selected allele only |
| Agapornis roseicollis | Pale | SLR | [Riferimento](https://www.nbvv.nl/wp-content/uploads/Agapornis-roseicollis-deel-1-2008-2024-1.pdf) — PDF p. 8, sex-linked table and wild/pale/pallid/ino allelic order; wild versus selected allele only |
| Agapornis roseicollis | Aqua | AR | [Riferimento](https://www.nbvv.nl/wp-content/uploads/Agapornis-roseicollis-deel-1-2008-2024-1.pdf) — PDF p. 9, autosomal recessive table; other blue-locus alleles excluded |
| Agapornis roseicollis | Turchese | AR | [Riferimento](https://www.nbvv.nl/wp-content/uploads/Agapornis-roseicollis-deel-1-2008-2024-1.pdf) — PDF p. 9, autosomal recessive table; other blue-locus alleles excluded |
| Agapornis roseicollis | Maschera Arancio | AR | [Riferimento](https://www.nbvv.nl/wp-content/uploads/Agapornis-roseicollis-deel-1-2008-2024-1.pdf) — PDF p. 9, autosomal recessive table; other blue-locus alleles excluded |
| Agapornis roseicollis | Pale Fallow | AR | [Riferimento](https://www.nbvv.nl/wp-content/uploads/Agapornis-roseicollis-deel-1-2008-2024-1.pdf) — PDF p. 9, autosomal recessive table; other blue-locus alleles excluded |
| Agapornis roseicollis | Faccia Pallida | ID | [Riferimento](https://www.nbvv.nl/wp-content/uploads/Agapornis-roseicollis-deel-1-2008-2024-1.pdf) — PDF p. 10, pale headed explicitly incompletely dominant |
| Diamante Mandarino | Bruno | SLR | [Riferimento](https://www.nbvv.nl/wp-content/uploads/Zebravinken-deel-1-2014-2025.pdf) — PDF pp. 8-9, sex-linked formulas and dominance relative to wild type; no heteroallelic crosses |
| Diamante Mandarino | Dorso Chiaro | SLR | [Riferimento](https://www.nbvv.nl/wp-content/uploads/Zebravinken-deel-1-2014-2025.pdf) — PDF pp. 8-9, sex-linked formulas and dominance relative to wild type; no heteroallelic crosses |
| Diamante Mandarino | Mascherato | SLR | [Riferimento](https://www.nbvv.nl/wp-content/uploads/Zebravinken-deel-1-2014-2025.pdf) — PDF pp. 8-9, sex-linked formulas and dominance relative to wild type; no heteroallelic crosses |
| Diamante Mandarino | Ino | SLR | [Riferimento](https://www.nbvv.nl/wp-content/uploads/Zebravinken-deel-1-2014-2025.pdf) — PDF pp. 8-9, sex-linked formulas and dominance relative to wild type; no heteroallelic crosses |
| Diamante Mandarino | Topazio | AR | [Riferimento](https://www.nbvv.nl/wp-content/uploads/Zebravinken-deel-2-2014-2025.pdf) — PDF p. 5, Topaas: autosomal recessive |
| Padda | Mascherato | SLR | [Riferimento](https://www.nbvv.nl/wp-content/uploads/Rijstvogels-2023-2025.pdf) — PDF p. 8, Agaat: Italian masked name and sex-linked recessive inheritance |
| Padda | Bianco | AR | [Riferimento](https://www.nbvv.nl/wp-content/uploads/Gedomesticeerde-Afr-en-Azi-prachtvinken-mutatiebestand-2007-2024-1.pdf) — PDF p. 4, Rijstvogel / Wit and breeding survey note 6; pied background excluded |
| Parrocchetto Port Lincoln | Blu | AR | [Riferimento](https://www.nbvv.nl/wp-content/uploads/Overige-Australische-Parkieten-2010-2023.pdf) — PDF p. 28, explicit species-specific blue inheritance |
| Parrocchetto ventotto | Blu | AR | [Riferimento](https://www.nbvv.nl/wp-content/uploads/Overige-Australische-Parkieten-2010-2023.pdf) — PDF p. 32, explicit species-specific blue inheritance |
| Parrocchetto Regina | Blu | AR | [Riferimento](https://www.nbvv.nl/wp-content/uploads/Overige-Australische-Parkieten-2010-2023.pdf) — PDF p. 15, explicit species-specific blue inheritance |
| Parrocchetto di Barraband | Pastello | AR | [Riferimento](https://www.nbvv.nl/wp-content/uploads/Overige-Australische-Parkieten-2010-2023.pdf) — PDF p. 53, explicit pastel inheritance |
| Parrocchetto monaco | Blu | AR | [Riferimento](https://www.quakerparakeets.net/genetic-basics-1) — Breeder genetic basics, Recessive; crosses with wild allele only |
| Parrocchetto monaco | Ino Sesso-Legato | SLR | [Riferimento](https://www.quakerparakeets.net/genetic-basics-1) — Breeder genetic basics, Sex-linked and reciprocal crosses; excludes NSL ino |
| Parrocchetto monaco | Opalino | SLR | [Riferimento](https://www.quakerparakeets.net/genetic-basics-1) — Breeder genetic basics, Sex-linked and reciprocal crosses; excludes NSL ino |
| Parrocchetto monaco | Pallid | SLR | [Riferimento](https://www.quakerparakeets.net/genetic-basics-1) — Breeder genetic basics, Sex-linked and reciprocal crosses; excludes NSL ino |
| Parrocchetto veloce | Faded | AR | [Riferimento](https://www.vogelproblemen.nl/Swiftparkiet.htm) — Adri van Kooten, NBvV judge, Mutaties: Faded autosomal recessive |
| Ondulato di colore | Blu | AR | [Riferimento](https://www.ornitho-mutations.bestofbreeds.com/gen1.pdf) — PDF p. 1, blue alleles recessive; one selected blue allele versus wild, no blue1/blue2 mixing |
| Ondulato di colore | Pallid | SLR | [Riferimento](https://www.ornitho-mutations.bestofbreeds.com/gen1.pdf) — PDF p. 2, sex-linked clearbody/Pallid; excludes other ino-locus alleles |
| Ondulato di colore | Antracite | ID | [Riferimento](https://www.nbvv.nl/wp-content/uploads/Kleurgrasparkiet-2017-2026.pdf) — PDF p. 194, Anthracite explicitly incompletely dominant |
| Ondulato di colore | Misty | ID | [Riferimento](https://www2.kbofonline.be/website_media/Standaardeisen/Parkieten/2021_STANDAARD_Kleurgrasparkieten1.pdf) — PDF p. 138, Misty explicitly autosomal incomplete dominant, single/double factor |
| Amadina fasciata | Opale | AR | [Riferimento](https://www.nbvv.nl/wp-content/uploads/Gedomesticeerde-Afr-en-Azi-prachtvinken-mutatiebestand-2007-2024-1.pdf) — PDF p. 4, Bandvink row, autosomal recessive matrix |
| Ciuffolotto | Topazio | AR | [Riferimento](https://www.nbvv.nl/wp-content/uploads/Europese-Cultuurvogels-mutatiedeel-2012-2020.pdf) — PDF pp. 5, 15, Goudvink Topaas recessive; other alleles excluded |

## Voci riesaminate e ancora escluse

Non sono sottratte alle residue e non aumentano le associazioni abilitate. I candidati duplicati richiedono riconciliazione del catalogo, senza creare nuove regole.

| Specie | Voce | Motivo |
|---|---|---|
| Amadina fasciata | Grigio | La fonte segnala esplicitamente come incerta la presenza della mutazione (nota 3). |
| Agapornis roseicollis | Blu | Lo standard descrive verifiche sperimentali; non basta per autorizzare il nome generico Blu. |
| Agapornis lilianae | Pale | Manca conferma specifica della presenza e trasmissione per lilianae nella matrice consultata. |
| Agapornis personatus | Cannella | Le fonti consultate non concordano sulla presenza di una recessiva sesso-legata con questo nome. |
| Agapornis fischeri | Aqua | Il nome esatto non è confermato dalla tabella genetica specifica consultata; vietato sostituirlo con una mutazione simile. |
| Agapornis fischeri | Dun Fallow | Il nome esatto non è confermato dalla tabella genetica specifica consultata; vietato sostituirlo con una mutazione simile. |
| Agapornis personatus | Dun Fallow | Il nome esatto non è confermato dalla tabella genetica specifica consultata; vietato sostituirlo con una mutazione simile. |
| Canarino | Mogano | La descrizione fenotipica non basta a stabilire una regola mendeliana unica per il calcolatore. |
| Agapornis fischeri | Ala Grigia Dominante Sesso-Legata | La dominanza legata al sesso richiede un motore e genotipi dedicati. |
| Canarino | Ala Grigia | Va riconciliata la definizione del fattore rispetto a Pastello e al fondo melanico prima di abilitare il nome generico. |
| Agapornis fischeri | Chiaro a Occhi Scuri | Da riconciliare con DEC; non conteggiato come nuova associazione abilitata. |
| Agapornis fischeri | Ino Autosomico | Da riconciliare con Ino; non conteggiato come nuova associazione abilitata. |
| Agapornis nigrigenis | Chiaro a Occhi Scuri | Da riconciliare con DEC; non conteggiato come nuova associazione abilitata. |
| Agapornis nigrigenis | Ino Autosomico | Da riconciliare con Ino; non conteggiato come nuova associazione abilitata. |
| Agapornis personatus | Ewing | Da riconciliare con Euwing; non conteggiato come nuova associazione abilitata. |
| Ondulato di colore | Texas Clearbody | Da riconciliare con Pallid; non conteggiato come nuova associazione abilitata. |
| Ondulato di colore | Ino Sesso-Legato | Da riconciliare con Ino; non conteggiato come nuova associazione abilitata. |
| Ondulato di colore | Violet | Da riconciliare con Viola; non conteggiato come nuova associazione abilitata. |
| Ondulato di colore | Grigio Dominante | Da riconciliare con Grigio; non conteggiato come nuova associazione abilitata. |
| Diamante Mandarino | Petto Bianco | Da riconciliare con Pinguino; non conteggiato come nuova associazione abilitata. |

Fonti e motivazioni puntuali sono anche nei file JSON del blocco. La transazione conserva i metadati precedenti delle 50 associazioni e aggiorna solo annotazioni di revisione per le altre 20.

Clienti non è oggetto di modifiche.

## Ricevuta finale

Importazione verificata il 5 dicembre 2026: 50/50 associazioni autorizzate, 50/50 con mutazione, regola e fonte VERIFIED; 50/50 con ereditarietà, dominanza e legame al sesso coerenti. Le 20 voci riesaminate restano disabilitate e comprese nelle 293 residue.

Pubblicazione completata: [commit a3101c5](https://github.com/lucavard91/OrniAlleva-Sviluppo/commit/a3101c521e984b6b4d519cecfa0401352867a804), workflow Pages 47546451349 riuscito. HTML e catalogo Ospite pubblicati corrispondono esattamente ai file verificati. Le 407 autorizzazioni lette dal database coincidono con lo snapshot del catalogo.
