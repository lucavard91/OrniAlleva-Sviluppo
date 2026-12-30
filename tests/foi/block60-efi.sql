-- Sola lettura. Controlla contenuto, provenienza, vecchie griglie e assenza di nuovi punteggi.
WITH src AS (
 SELECT $doc${
 "foi_italia_review": {
  "state": "FOI_SOURCE_REVIEW_REQUIRED",
  "review_date": "2026-12-29",
  "source_organization": "FOI",
  "official_italian_standard_confirmed": false,
  "edition_and_scope_validation": "PENDING"
 },
 "foi_italia_pdf_block60": {
  "document": "Diamante_Zebrato_scheda.pdf",
  "edition": "CTN IEI · 2008",
  "state": "FOI_DOCUMENT_LOCATED",
  "sha256": "a164d7f3084e573acf4dcb331ebe650dfaa1c12451eec902307577af9f774a48",
  "pages": "1–2",
  "checked_on": "2026-12-29",
  "full_validation": false,
  "scope": "Scheda storica del tipo ancestrale. Il fascicolo chiama questa specie anche Diamante zebrato. Per la mutazione Agata scegli la voce dedicata."
 },
 "foi_italia_efi_profiles": {
  "base": "94",
  "block": 60,
  "dating": "historical",
  "edition": "CTN IEI · 2008",
  "scope": "FOI_EXTRACT_REVIEW_REQUIRED",
  "version_id": "f7f814a0-7c2a-436e-9e97-ff717b61dd5b",
  "taxon_id": "e04d6d40-9164-4e52-b0c8-5d19d71bafcd",
  "documents": {
   "94": {
    "pdf": "Diamante_Zebrato_scheda.pdf",
    "sha256": "a164d7f3084e573acf4dcb331ebe650dfaa1c12451eec902307577af9f774a48",
    "length": 2
   }
  },
  "common": [
   {
    "label": "Struttura e taglia",
    "text": "Lunghezza complessiva di 10–11 cm. Corpo slanciato, petto ben sviluppato e dorso diritto dal collo alla coda. La coda è graduata e ha le due penne centrali più lunghe.",
    "page": 1,
    "source": "94"
   },
   {
    "label": "Piumaggio",
    "text": "Penne morbide, lisce, complete e aderenti al corpo.",
    "page": 2,
    "source": "94"
   },
   {
    "label": "Portamento",
    "text": "Sul posatoio il soggetto è tranquillo e piuttosto eretto, con un’inclinazione indicativa di 50–60 gradi.",
    "page": 2,
    "source": "94"
   },
   {
    "label": "Condizioni generali",
    "text": "Becco e zampe puliti e privi di scaglie. Penne integre e pulite, senza difetti irreversibili.",
    "page": 2,
    "source": "94"
   }
  ],
  "profiles": [
   {
    "name": "Agata",
    "aliases": [
     "Agate"
    ],
    "mutation_id": "3fa58e63-72aa-4666-b628-42dc2d2e151d",
    "note": "Il fascicolo descrive le differenze di colore e del becco rispetto al tipo ancestrale. Non indica una scala di punteggi per la singola mutazione.",
    "items": [
     {
      "label": "Tonalità di fondo",
      "text": "Il bruno si schiarisce fino a un marrone chiaro con una sfumatura rosata.",
      "page": 1,
      "source": "94"
     },
     {
      "label": "Testa e coda",
      "text": "Il vertice, la parte alta del capo e la coda rimangono sensibilmente più scuri del fondo.",
      "page": 1,
      "source": "94"
     },
     {
      "label": "Becco",
      "text": "Nella descrizione dell’Agata il becco è color carne.",
      "page": 1,
      "source": "94"
     }
    ]
   }
  ],
  "notices": [
   {
    "name": "Bruno",
    "mutation_id": "410f15ef-6992-4d15-80d8-8d7e14fccdd3",
    "url": "",
    "reference": "Diamante_Zebrato_scheda.pdf",
    "page": 1,
    "text": "La scheda del 2008 descrive l’ancestrale e la mutazione Agata. Il bruno indicato nel testo è anche un colore del piumaggio. Manca qui una descrizione specifica della mutazione Bruno."
   }
  ],
  "admission_confirmed": false,
  "edition_confirmed": false,
  "checked_on": "2026-12-29"
 },
 "official_description_document": "Diamante_Zebrato_scheda.pdf",
 "official_description_url": "https://www.foi.it/standard-estrildidi-fringillidi-ibridi-ed-affini",
 "current_edition_confirmed": false,
 "ai_numeric_scoring_allowed": false,
 "full_descriptive_standard_verified": false
}$doc$::jsonb AS meta
), items AS (
 SELECT * FROM jsonb_to_recordset($data$[
 {
  "id": "c8d1ca3e-5606-4609-ac69-d67facbbcd1b",
  "standard_version_id": "f7f814a0-7c2a-436e-9e97-ff717b61dd5b",
  "criterion_name": "Struttura e taglia",
  "ideal": "Lunghezza complessiva di 10–11 cm. Corpo slanciato, petto ben sviluppato e dorso diritto dal collo alla coda. La coda è graduata e ha le due penne centrali più lunghe.",
  "defects": "Corpo esile o sproporzionato, testa piccola o piatta, dorso incurvato, sterno sporgente e coda corta.",
  "sort_order": 1,
  "official_max": null,
  "exclusions": null,
  "metadata": {
   "source_document": "Diamante_Zebrato_scheda.pdf",
   "source_page": 1,
   "source_edition": "CTN IEI · 2008",
   "source_url": "https://www.foi.it/standard-estrildidi-fringillidi-ibridi-ed-affini",
   "phenotype_scope": "Ancestrale",
   "foi_italia_review": {
    "state": "FOI_CRITERION_REVIEW_REQUIRED",
    "review_date": "2026-12-29"
   },
   "foi_italia_page60": {
    "taxon_id": "e04d6d40-9164-4e52-b0c8-5d19d71bafcd",
    "version_id": "f7f814a0-7c2a-436e-9e97-ff717b61dd5b",
    "criterion_id": "c8d1ca3e-5606-4609-ac69-d67facbbcd1b",
    "sha256": "a164d7f3084e573acf4dcb331ebe650dfaa1c12451eec902307577af9f774a48",
    "defects_page": 2
   }
  }
 },
 {
  "id": "cb7e033e-c4f6-4b58-93fd-6fda30540c07",
  "standard_version_id": "f7f814a0-7c2a-436e-9e97-ff717b61dd5b",
  "criterion_name": "Testa e dimorfismo",
  "ideal": "La calotta bruno rossiccia scura parte dal becco, arriva alla nuca e scende fino a metà occhio. Le redini sono nere. Nel maschio la bavetta misura circa 7 mm. La femmina ne è priva e può mostrare un sottile sopracciglio bianco.",
  "defects": "Calotta incompleta, bianco troppo esteso attorno all’occhio, bavetta irregolare o interrotta nel maschio.",
  "sort_order": 2,
  "official_max": null,
  "exclusions": null,
  "metadata": {
   "source_document": "Diamante_Zebrato_scheda.pdf",
   "source_page": 1,
   "source_edition": "CTN IEI · 2008",
   "source_url": "https://www.foi.it/standard-estrildidi-fringillidi-ibridi-ed-affini",
   "phenotype_scope": "Ancestrale",
   "foi_italia_review": {
    "state": "FOI_CRITERION_REVIEW_REQUIRED",
    "review_date": "2026-12-29"
   },
   "foi_italia_page60": {
    "taxon_id": "e04d6d40-9164-4e52-b0c8-5d19d71bafcd",
    "version_id": "f7f814a0-7c2a-436e-9e97-ff717b61dd5b",
    "criterion_id": "cb7e033e-c4f6-4b58-93fd-6fda30540c07",
    "sha256": "a164d7f3084e573acf4dcb331ebe650dfaa1c12451eec902307577af9f774a48",
    "defects_page": 2
   }
  }
 },
 {
  "id": "bb904add-a657-4fb8-a5d5-7973e83e12c5",
  "standard_version_id": "f7f814a0-7c2a-436e-9e97-ff717b61dd5b",
  "criterion_name": "Zebrature e ventre",
  "ideal": "Nel maschio le barre iniziano sotto la bavetta, nella femmina sotto il becco. Attraversano il petto e proseguono sui fianchi fino alla coda. Il ventre è bianco nel maschio e meno candido nella femmina.",
  "defects": "Barre sottili, spezzate o poco intense, con inizio troppo in basso.",
  "sort_order": 3,
  "official_max": null,
  "exclusions": null,
  "metadata": {
   "source_document": "Diamante_Zebrato_scheda.pdf",
   "source_page": 1,
   "source_edition": "CTN IEI · 2008",
   "source_url": "https://www.foi.it/standard-estrildidi-fringillidi-ibridi-ed-affini",
   "phenotype_scope": "Ancestrale",
   "foi_italia_review": {
    "state": "FOI_CRITERION_REVIEW_REQUIRED",
    "review_date": "2026-12-29"
   },
   "foi_italia_page60": {
    "taxon_id": "e04d6d40-9164-4e52-b0c8-5d19d71bafcd",
    "version_id": "f7f814a0-7c2a-436e-9e97-ff717b61dd5b",
    "criterion_id": "bb904add-a657-4fb8-a5d5-7973e83e12c5",
    "sha256": "a164d7f3084e573acf4dcb331ebe650dfaa1c12451eec902307577af9f774a48",
    "defects_page": 2
   }
  }
 },
 {
  "id": "33a3e1e6-416f-43df-a36d-c55b4f9a5143",
  "standard_version_id": "f7f814a0-7c2a-436e-9e97-ff717b61dd5b",
  "criterion_name": "Dorso, ali e coda",
  "ideal": "Sul dorso bruno uniforme le screziature del sopraccoda diventano più tonde verso la coda. Le macchie chiare sulle copritrici e sulle remiganti formano una fila lungo l’ala. Le timoniere esterne sono bruno scuro con punta bianca, le centrali nere.",
  "defects": "Disegno incompleto su ali, sopraccoda o timoniere. Macchie tendenti al beige o coda troppo chiara.",
  "sort_order": 4,
  "official_max": null,
  "exclusions": null,
  "metadata": {
   "source_document": "Diamante_Zebrato_scheda.pdf",
   "source_page": 1,
   "source_edition": "CTN IEI · 2008",
   "source_url": "https://www.foi.it/standard-estrildidi-fringillidi-ibridi-ed-affini",
   "phenotype_scope": "Ancestrale",
   "foi_italia_review": {
    "state": "FOI_CRITERION_REVIEW_REQUIRED",
    "review_date": "2026-12-29"
   },
   "foi_italia_page60": {
    "taxon_id": "e04d6d40-9164-4e52-b0c8-5d19d71bafcd",
    "version_id": "f7f814a0-7c2a-436e-9e97-ff717b61dd5b",
    "criterion_id": "33a3e1e6-416f-43df-a36d-c55b4f9a5143",
    "sha256": "a164d7f3084e573acf4dcb331ebe650dfaa1c12451eec902307577af9f774a48",
    "defects_page": 2
   }
  }
 },
 {
  "id": "ecea2c5c-8afe-4e22-ae44-1739cb5087e1",
  "standard_version_id": "f7f814a0-7c2a-436e-9e97-ff717b61dd5b",
  "criterion_name": "Colore ancestrale e parti nude",
  "ideal": "Il bruno è più scuro sulla coda che sul dorso. Occhi neri e zampe color carne. La mandibola superiore è nera, quella inferiore ha il margine inferiore nero e i lati color carne.",
  "defects": "Bruno pallido, calotta povera di riflessi rossicci, becco chiaro nella parte superiore o colorazione ancora giovanile.",
  "sort_order": 5,
  "official_max": null,
  "exclusions": null,
  "metadata": {
   "source_document": "Diamante_Zebrato_scheda.pdf",
   "source_page": 1,
   "source_edition": "CTN IEI · 2008",
   "source_url": "https://www.foi.it/standard-estrildidi-fringillidi-ibridi-ed-affini",
   "phenotype_scope": "Ancestrale",
   "foi_italia_review": {
    "state": "FOI_CRITERION_REVIEW_REQUIRED",
    "review_date": "2026-12-29"
   },
   "foi_italia_page60": {
    "taxon_id": "e04d6d40-9164-4e52-b0c8-5d19d71bafcd",
    "version_id": "f7f814a0-7c2a-436e-9e97-ff717b61dd5b",
    "criterion_id": "ecea2c5c-8afe-4e22-ae44-1739cb5087e1",
    "sha256": "a164d7f3084e573acf4dcb331ebe650dfaa1c12451eec902307577af9f774a48",
    "defects_page": 2
   }
  }
 },
 {
  "id": "b84033b9-de08-40bd-8297-2d23e195a982",
  "standard_version_id": "f7f814a0-7c2a-436e-9e97-ff717b61dd5b",
  "criterion_name": "Piumaggio",
  "ideal": "Penne morbide, lisce, complete e aderenti al corpo.",
  "defects": "Piumaggio opaco, scomposto o troppo abbondante sui fianchi, remiganti o timoniere mancanti, muta incompleta.",
  "sort_order": 6,
  "official_max": null,
  "exclusions": null,
  "metadata": {
   "source_document": "Diamante_Zebrato_scheda.pdf",
   "source_page": 2,
   "source_edition": "CTN IEI · 2008",
   "source_url": "https://www.foi.it/standard-estrildidi-fringillidi-ibridi-ed-affini",
   "phenotype_scope": "Ancestrale",
   "foi_italia_review": {
    "state": "FOI_CRITERION_REVIEW_REQUIRED",
    "review_date": "2026-12-29"
   },
   "foi_italia_page60": {
    "taxon_id": "e04d6d40-9164-4e52-b0c8-5d19d71bafcd",
    "version_id": "f7f814a0-7c2a-436e-9e97-ff717b61dd5b",
    "criterion_id": "b84033b9-de08-40bd-8297-2d23e195a982",
    "sha256": "a164d7f3084e573acf4dcb331ebe650dfaa1c12451eec902307577af9f774a48",
    "defects_page": 2
   }
  }
 },
 {
  "id": "0a6a240b-123d-48d7-aed6-e873a252a62e",
  "standard_version_id": "f7f814a0-7c2a-436e-9e97-ff717b61dd5b",
  "criterion_name": "Portamento",
  "ideal": "Sul posatoio il soggetto è tranquillo e piuttosto eretto, con un’inclinazione indicativa di 50–60 gradi.",
  "defects": "Posizione bassa, instabilità sul posatoio, nervosismo o permanenza sul fondo della gabbia.",
  "sort_order": 7,
  "official_max": null,
  "exclusions": null,
  "metadata": {
   "source_document": "Diamante_Zebrato_scheda.pdf",
   "source_page": 2,
   "source_edition": "CTN IEI · 2008",
   "source_url": "https://www.foi.it/standard-estrildidi-fringillidi-ibridi-ed-affini",
   "phenotype_scope": "Ancestrale",
   "foi_italia_review": {
    "state": "FOI_CRITERION_REVIEW_REQUIRED",
    "review_date": "2026-12-29"
   },
   "foi_italia_page60": {
    "taxon_id": "e04d6d40-9164-4e52-b0c8-5d19d71bafcd",
    "version_id": "f7f814a0-7c2a-436e-9e97-ff717b61dd5b",
    "criterion_id": "0a6a240b-123d-48d7-aed6-e873a252a62e",
    "sha256": "a164d7f3084e573acf4dcb331ebe650dfaa1c12451eec902307577af9f774a48",
    "defects_page": 2
   }
  }
 },
 {
  "id": "8e2c1c15-f076-4b10-a08f-328dd23feaae",
  "standard_version_id": "f7f814a0-7c2a-436e-9e97-ff717b61dd5b",
  "criterion_name": "Condizioni generali",
  "ideal": "Becco e zampe puliti e privi di scaglie. Penne integre e pulite, senza difetti irreversibili.",
  "defects": "Penne spezzate o sporche, scaglie sul becco o sulle zampe e anello sporco.",
  "sort_order": 8,
  "official_max": null,
  "exclusions": null,
  "metadata": {
   "source_document": "Diamante_Zebrato_scheda.pdf",
   "source_page": 2,
   "source_edition": "CTN IEI · 2008",
   "source_url": "https://www.foi.it/standard-estrildidi-fringillidi-ibridi-ed-affini",
   "phenotype_scope": "Ancestrale",
   "foi_italia_review": {
    "state": "FOI_CRITERION_REVIEW_REQUIRED",
    "review_date": "2026-12-29"
   },
   "foi_italia_page60": {
    "taxon_id": "e04d6d40-9164-4e52-b0c8-5d19d71bafcd",
    "version_id": "f7f814a0-7c2a-436e-9e97-ff717b61dd5b",
    "criterion_id": "8e2c1c15-f076-4b10-a08f-328dd23feaae",
    "sha256": "a164d7f3084e573acf4dcb331ebe650dfaa1c12451eec902307577af9f774a48",
    "defects_page": 2
   }
  }
 }
]$data$::jsonb)
 AS c(id uuid,standard_version_id uuid,criterion_name text,ideal text,defects text,sort_order integer,metadata jsonb)
), review AS (
 SELECT key::uuid taxon_id,value ev FROM jsonb_each($survey${
 "cefbb72d-3a74-4bdb-8eaf-c38a0702860d": {
  "taxon_id": "cefbb72d-3a74-4bdb-8eaf-c38a0702860d",
  "scientific": "Acanthis flammea",
  "issuer": "FOI",
  "checked_on": "2026-12-29",
  "standard_confirmed": false,
  "category_confirmed": false,
  "documents": 114,
  "pages": 317,
  "state": "RICERCA_APERTA"
 },
 "bba28489-e0f9-45c3-ba2b-208d33b698ef": {
  "taxon_id": "bba28489-e0f9-45c3-ba2b-208d33b698ef",
  "scientific": "Amadina fasciata",
  "issuer": "FOI",
  "checked_on": "2026-12-29",
  "standard_confirmed": false,
  "category_confirmed": false,
  "documents": 114,
  "pages": 317,
  "state": "CITAZIONE_INDIRETTA",
  "document": "Amadina-Testa-Rossa_Standard_2023.pdf",
  "sha256": "148cc9a51bb68aa9774ad9e14a0725bc6d5b896087f7607cc7331e6c2096f19f",
  "page": 2,
  "note": "Il documento sull’Amadina testa rossa cita il Gola tagliata tra le specie dello stesso genere."
 },
 "039c8ed6-b846-418a-809c-12eb880defbd": {
  "taxon_id": "039c8ed6-b846-418a-809c-12eb880defbd",
  "scientific": "Carduelis citrinella",
  "issuer": "FOI",
  "checked_on": "2026-12-29",
  "standard_confirmed": false,
  "category_confirmed": false,
  "documents": 114,
  "pages": 317,
  "state": "RICERCA_APERTA"
 },
 "7ef53ba2-f788-46c7-912e-a68dd8aacd6b": {
  "taxon_id": "7ef53ba2-f788-46c7-912e-a68dd8aacd6b",
  "scientific": "Carduelis corsicana",
  "issuer": "FOI",
  "checked_on": "2026-12-29",
  "standard_confirmed": false,
  "category_confirmed": false,
  "documents": 114,
  "pages": 317,
  "state": "RICERCA_APERTA"
 },
 "7d462967-e52b-4e9d-bcd2-ac1491e8e953": {
  "taxon_id": "7d462967-e52b-4e9d-bcd2-ac1491e8e953",
  "scientific": "Carpodacus erythrinus",
  "issuer": "FOI",
  "checked_on": "2026-12-29",
  "standard_confirmed": false,
  "category_confirmed": false,
  "documents": 114,
  "pages": 317,
  "state": "RICERCA_APERTA"
 },
 "52d02d98-0c8c-42d3-98bc-7aaa5204a3d6": {
  "taxon_id": "52d02d98-0c8c-42d3-98bc-7aaa5204a3d6",
  "scientific": "Carpodacus roseus",
  "issuer": "FOI",
  "checked_on": "2026-12-29",
  "standard_confirmed": false,
  "category_confirmed": false,
  "documents": 114,
  "pages": 317,
  "state": "RICERCA_APERTA"
 },
 "1bc22466-099f-4bf9-8af3-d4f4423a4486": {
  "taxon_id": "1bc22466-099f-4bf9-8af3-d4f4423a4486",
  "scientific": "Carpodacus rubicilla",
  "issuer": "FOI",
  "checked_on": "2026-12-29",
  "standard_confirmed": false,
  "category_confirmed": false,
  "documents": 114,
  "pages": 317,
  "state": "RICERCA_APERTA"
 },
 "e3a32a38-2e22-45a9-bb49-ae0774a1e570": {
  "taxon_id": "e3a32a38-2e22-45a9-bb49-ae0774a1e570",
  "scientific": "Carpodacus sibiricus",
  "issuer": "FOI",
  "checked_on": "2026-12-29",
  "standard_confirmed": false,
  "category_confirmed": false,
  "documents": 114,
  "pages": 317,
  "state": "RICERCA_APERTA"
 },
 "b108bec1-82d6-4154-ba75-042af460b574": {
  "taxon_id": "b108bec1-82d6-4154-ba75-042af460b574",
  "scientific": "Chloris ambigua",
  "issuer": "FOI",
  "checked_on": "2026-12-29",
  "standard_confirmed": false,
  "category_confirmed": false,
  "documents": 114,
  "pages": 317,
  "state": "RICERCA_APERTA"
 },
 "5e676e2d-be64-4419-8ab0-0de82754580d": {
  "taxon_id": "5e676e2d-be64-4419-8ab0-0de82754580d",
  "scientific": "Chloris sinica",
  "issuer": "FOI",
  "checked_on": "2026-12-29",
  "standard_confirmed": false,
  "category_confirmed": false,
  "documents": 114,
  "pages": 317,
  "state": "RICERCA_APERTA"
 },
 "446b16a1-3eb0-4339-ae04-b7b193ab5c2f": {
  "taxon_id": "446b16a1-3eb0-4339-ae04-b7b193ab5c2f",
  "scientific": "Coccothraustes coccothraustes",
  "issuer": "FOI",
  "checked_on": "2026-12-29",
  "standard_confirmed": false,
  "category_confirmed": false,
  "documents": 114,
  "pages": 317,
  "state": "RICERCA_APERTA"
 },
 "ee3ce3a2-d484-4fee-8f13-ce52e76445b7": {
  "taxon_id": "ee3ce3a2-d484-4fee-8f13-ce52e76445b7",
  "scientific": "Coturnix japonica",
  "issuer": "FOI",
  "checked_on": "2026-12-29",
  "standard_confirmed": false,
  "category_confirmed": false,
  "documents": 114,
  "pages": 317,
  "state": "RICERCA_APERTA"
 },
 "29039152-3781-4875-b66e-86bb85f494c2": {
  "taxon_id": "29039152-3781-4875-b66e-86bb85f494c2",
  "scientific": "Crithagra dorsostriata",
  "issuer": "FOI",
  "checked_on": "2026-12-29",
  "standard_confirmed": false,
  "category_confirmed": false,
  "documents": 114,
  "pages": 317,
  "state": "RICERCA_APERTA"
 },
 "8034abe9-4222-4848-ba79-08a32c87214e": {
  "taxon_id": "8034abe9-4222-4848-ba79-08a32c87214e",
  "scientific": "Crithagra flaviventris",
  "issuer": "FOI",
  "checked_on": "2026-12-29",
  "standard_confirmed": false,
  "category_confirmed": false,
  "documents": 114,
  "pages": 317,
  "state": "RICERCA_APERTA"
 },
 "096c0715-3808-4c71-bc82-ff5863340fd4": {
  "taxon_id": "096c0715-3808-4c71-bc82-ff5863340fd4",
  "scientific": "Crithagra leucopygia",
  "issuer": "FOI",
  "checked_on": "2026-12-29",
  "standard_confirmed": false,
  "category_confirmed": false,
  "documents": 114,
  "pages": 317,
  "state": "RICERCA_APERTA"
 },
 "465b9a8d-47f5-4ee6-b46e-fee22560f440": {
  "taxon_id": "465b9a8d-47f5-4ee6-b46e-fee22560f440",
  "scientific": "Crithagra mozambica",
  "issuer": "FOI",
  "checked_on": "2026-12-29",
  "standard_confirmed": false,
  "category_confirmed": false,
  "documents": 114,
  "pages": 317,
  "state": "RICERCA_APERTA"
 },
 "cd3046e6-98f9-4d00-9cbb-319fc493d74c": {
  "taxon_id": "cd3046e6-98f9-4d00-9cbb-319fc493d74c",
  "scientific": "Crithagra sulphurata",
  "issuer": "FOI",
  "checked_on": "2026-12-29",
  "standard_confirmed": false,
  "category_confirmed": false,
  "documents": 114,
  "pages": 317,
  "state": "RICERCA_APERTA"
 },
 "f875fc7b-c514-4ca7-a80d-f5be76db8e40": {
  "taxon_id": "f875fc7b-c514-4ca7-a80d-f5be76db8e40",
  "scientific": "Emblema pictum",
  "issuer": "FOI",
  "checked_on": "2026-12-29",
  "standard_confirmed": false,
  "category_confirmed": false,
  "documents": 114,
  "pages": 317,
  "state": "RICERCA_APERTA"
 },
 "21571cc5-8ca3-4c59-8112-e6d45ed6670a": {
  "taxon_id": "21571cc5-8ca3-4c59-8112-e6d45ed6670a",
  "scientific": "Euodice cantans",
  "issuer": "FOI",
  "checked_on": "2026-12-29",
  "standard_confirmed": false,
  "category_confirmed": false,
  "documents": 114,
  "pages": 317,
  "state": "RICERCA_APERTA"
 },
 "e0de1186-5bfd-416e-8154-5e5d85874944": {
  "taxon_id": "e0de1186-5bfd-416e-8154-5e5d85874944",
  "scientific": "Euodice malabarica",
  "issuer": "FOI",
  "checked_on": "2026-12-29",
  "standard_confirmed": false,
  "category_confirmed": false,
  "documents": 114,
  "pages": 317,
  "state": "CITAZIONE_INDIRETTA",
  "document": "Passero_del_Giappone_scheda.pdf",
  "sha256": "3489b3c3555bd431fddccf0b4d6b3085b11cbecf45be75a3303361de22186787",
  "page": 1,
  "note": "Il documento sul Passero del Giappone cita il Becco di piombo nell’introduzione."
 },
 "bb8681e8-6cee-494c-b8db-0562b99310d6": {
  "taxon_id": "bb8681e8-6cee-494c-b8db-0562b99310d6",
  "scientific": "Fringilla montifringilla",
  "issuer": "FOI",
  "checked_on": "2026-12-29",
  "standard_confirmed": false,
  "category_confirmed": false,
  "documents": 114,
  "pages": 317,
  "state": "RICERCA_APERTA"
 },
 "f11bae91-f36c-42f1-ab3c-fca0ad475ff3": {
  "taxon_id": "f11bae91-f36c-42f1-ab3c-fca0ad475ff3",
  "scientific": "Geopelia striata",
  "issuer": "FOI",
  "checked_on": "2026-12-29",
  "standard_confirmed": false,
  "category_confirmed": false,
  "documents": 114,
  "pages": 317,
  "state": "CITAZIONE_INDIRETTA",
  "document": "Standard-Tortora-Diamantina.pdf",
  "sha256": "690184e39f8818c2a6d689ab96c2033faf4fa8517514190fb869a9a8a478f0c5",
  "page": 2,
  "note": "La scheda della Tortora diamantina menziona la Tortora zebrata tra le specie dello stesso genere."
 },
 "fe950bad-1868-47c2-b292-2327e531bec8": {
  "taxon_id": "fe950bad-1868-47c2-b292-2327e531bec8",
  "scientific": "Granatina granatina",
  "issuer": "FOI",
  "checked_on": "2026-12-29",
  "standard_confirmed": false,
  "category_confirmed": false,
  "documents": 114,
  "pages": 317,
  "state": "RICERCA_APERTA"
 },
 "75201243-930d-4698-a6db-d1355da96e27": {
  "taxon_id": "75201243-930d-4698-a6db-d1355da96e27",
  "scientific": "Granatina ianthinogaster",
  "issuer": "FOI",
  "checked_on": "2026-12-29",
  "standard_confirmed": false,
  "category_confirmed": false,
  "documents": 114,
  "pages": 317,
  "state": "RICERCA_APERTA"
 },
 "21121308-f593-44e8-a45e-8b6d962301c6": {
  "taxon_id": "21121308-f593-44e8-a45e-8b6d962301c6",
  "scientific": "Lonchura castaneothorax",
  "issuer": "FOI",
  "checked_on": "2026-12-29",
  "standard_confirmed": false,
  "category_confirmed": false,
  "documents": 114,
  "pages": 317,
  "state": "RICERCA_APERTA"
 },
 "6715a2aa-5ff5-4352-8911-67d3a3fc406e": {
  "taxon_id": "6715a2aa-5ff5-4352-8911-67d3a3fc406e",
  "scientific": "Loxia curvirostra",
  "issuer": "FOI",
  "checked_on": "2026-12-29",
  "standard_confirmed": false,
  "category_confirmed": false,
  "documents": 114,
  "pages": 317,
  "state": "RICERCA_APERTA"
 },
 "70a82415-8af1-48c3-8670-2d6d7cacc6e4": {
  "taxon_id": "70a82415-8af1-48c3-8670-2d6d7cacc6e4",
  "scientific": "Pinicola enucleator",
  "issuer": "FOI",
  "checked_on": "2026-12-29",
  "standard_confirmed": false,
  "category_confirmed": false,
  "documents": 114,
  "pages": 317,
  "state": "RICERCA_APERTA"
 },
 "03d73b56-f941-400a-a3be-402a432c0e1e": {
  "taxon_id": "03d73b56-f941-400a-a3be-402a432c0e1e",
  "scientific": "Rhodospiza obsoleta",
  "issuer": "FOI",
  "checked_on": "2026-12-29",
  "standard_confirmed": false,
  "category_confirmed": false,
  "documents": 114,
  "pages": 317,
  "state": "RICERCA_APERTA"
 },
 "1aa66021-2b4d-40d1-a0fd-b50b66d8f14c": {
  "taxon_id": "1aa66021-2b4d-40d1-a0fd-b50b66d8f14c",
  "scientific": "Serinus serinus",
  "issuer": "FOI",
  "checked_on": "2026-12-29",
  "standard_confirmed": false,
  "category_confirmed": false,
  "documents": 114,
  "pages": 317,
  "state": "CITAZIONE_INDIRETTA",
  "document": "CANARINO_SELVATICO_2025.pdf",
  "sha256": "4afa4ba8baeca0cbf8c94d65c0a6f50ff68b91ed318c270553967bd4f85dde4e",
  "page": 2,
  "note": "Il fascicolo del Canarino selvatico elenca il Verzellino e lo usa per un confronto di struttura."
 },
 "6e9b87be-29da-46ba-a402-a5d114a84b56": {
  "taxon_id": "6e9b87be-29da-46ba-a402-a5d114a84b56",
  "scientific": "Spinus atratus",
  "issuer": "FOI",
  "checked_on": "2026-12-29",
  "standard_confirmed": false,
  "category_confirmed": false,
  "documents": 114,
  "pages": 317,
  "state": "RICERCA_APERTA"
 },
 "37ceb6ea-6d02-4a01-bbcc-a2eeb543efae": {
  "taxon_id": "37ceb6ea-6d02-4a01-bbcc-a2eeb543efae",
  "scientific": "Spinus notatus",
  "issuer": "FOI",
  "checked_on": "2026-12-29",
  "standard_confirmed": false,
  "category_confirmed": false,
  "documents": 114,
  "pages": 317,
  "state": "RICERCA_APERTA"
 },
 "0c39a50d-0a3a-4a95-9c5a-7ec77b64a465": {
  "taxon_id": "0c39a50d-0a3a-4a95-9c5a-7ec77b64a465",
  "scientific": "Spinus tristis",
  "issuer": "FOI",
  "checked_on": "2026-12-29",
  "standard_confirmed": false,
  "category_confirmed": false,
  "documents": 114,
  "pages": 317,
  "state": "RICERCA_APERTA"
 },
 "371b8519-c3d4-4f20-a399-f2284428c1d3": {
  "taxon_id": "371b8519-c3d4-4f20-a399-f2284428c1d3",
  "scientific": "Spinus xanthogastrus",
  "issuer": "FOI",
  "checked_on": "2026-12-29",
  "standard_confirmed": false,
  "category_confirmed": false,
  "documents": 114,
  "pages": 317,
  "state": "RICERCA_APERTA"
 },
 "08fd5093-b7fd-4da4-9fed-9db67fc40d75": {
  "taxon_id": "08fd5093-b7fd-4da4-9fed-9db67fc40d75",
  "scientific": "Stagonopleura guttata",
  "issuer": "FOI",
  "checked_on": "2026-12-29",
  "standard_confirmed": false,
  "category_confirmed": false,
  "documents": 114,
  "pages": 317,
  "state": "RICERCA_APERTA"
 },
 "35e314f0-3f90-4c14-a361-7087b2cc13d3": {
  "taxon_id": "35e314f0-3f90-4c14-a361-7087b2cc13d3",
  "scientific": "Synoicus chinensis",
  "issuer": "FOI",
  "checked_on": "2026-12-29",
  "standard_confirmed": false,
  "category_confirmed": false,
  "documents": 114,
  "pages": 317,
  "state": "RICERCA_APERTA"
 },
 "74d676ca-e4d4-4afc-a7bb-e03a06c6b4eb": {
  "taxon_id": "74d676ca-e4d4-4afc-a7bb-e03a06c6b4eb",
  "scientific": "Turdus iliacus",
  "issuer": "FOI",
  "checked_on": "2026-12-29",
  "standard_confirmed": false,
  "category_confirmed": false,
  "documents": 114,
  "pages": 317,
  "state": "RICERCA_APERTA"
 },
 "aa4e9a04-5b2c-4d6d-8dae-ee78db7ed25f": {
  "taxon_id": "aa4e9a04-5b2c-4d6d-8dae-ee78db7ed25f",
  "scientific": "Turdus merula",
  "issuer": "FOI",
  "checked_on": "2026-12-29",
  "standard_confirmed": false,
  "category_confirmed": false,
  "documents": 114,
  "pages": 317,
  "state": "RICERCA_APERTA"
 },
 "6bfb97f5-85dd-43fb-a1c0-b3b90888fcf5": {
  "taxon_id": "6bfb97f5-85dd-43fb-a1c0-b3b90888fcf5",
  "scientific": "Turdus philomelos",
  "issuer": "FOI",
  "checked_on": "2026-12-29",
  "standard_confirmed": false,
  "category_confirmed": false,
  "documents": 114,
  "pages": 317,
  "state": "CITAZIONE_INDIRETTA",
  "document": "Tortora-Comune_Europea_Standard_2023.pdf",
  "sha256": "764c9893cfdf310c69e9637c91a89aaaf8896b9a70c1b0519d63a8a07171e132",
  "page": 4,
  "note": "La scheda della Tortora comune europea cita il Tordo bottaccio a proposito della nidificazione."
 },
 "fbb0f654-f845-483e-afc4-8cb89099c020": {
  "taxon_id": "fbb0f654-f845-483e-afc4-8cb89099c020",
  "scientific": "Uraeginthus angolensis",
  "issuer": "FOI",
  "checked_on": "2026-12-29",
  "standard_confirmed": false,
  "category_confirmed": false,
  "documents": 114,
  "pages": 317,
  "state": "RICERCA_APERTA"
 },
 "9f54f921-9ec7-49f1-9b8e-ed5e2ae0d1c0": {
  "taxon_id": "9f54f921-9ec7-49f1-9b8e-ed5e2ae0d1c0",
  "scientific": "Uraeginthus bengalus",
  "issuer": "FOI",
  "checked_on": "2026-12-29",
  "standard_confirmed": false,
  "category_confirmed": false,
  "documents": 114,
  "pages": 317,
  "state": "RICERCA_APERTA"
 },
 "05a7418c-5f29-48b6-a667-0c80a78417c9": {
  "taxon_id": "05a7418c-5f29-48b6-a667-0c80a78417c9",
  "scientific": "Uraeginthus cyanocephalus",
  "issuer": "FOI",
  "checked_on": "2026-12-29",
  "standard_confirmed": false,
  "category_confirmed": false,
  "documents": 114,
  "pages": 317,
  "state": "RICERCA_APERTA"
 }
}$survey$::jsonb)
), targets AS (
 SELECT j.id,j.taxon_id,j.metadata->'foi_italia_efi_scope60' old,r.ev,
        md5((j.metadata-'foi_italia_efi_scope60')::text) fingerprint
 FROM review r JOIN public.ob_taxa t ON t.id=r.taxon_id AND t.active AND t.group_code='EFI'
 JOIN public.ob_judging_sheet_templates j ON j.taxon_id=t.id AND j.official_sheet AND j.is_current
 WHERE j.status='VERIFIED' AND j.organization_id='FOI' AND j.source_id='src:foi:efi:scheda-2026-09-07'
 AND j.metadata#>>'{foi_italia_grid_block31,state}'='FOI_PRINTED_SCALE_CHECKED'
 AND t.id::text=r.ev->>'taxon_id' AND t.scientific_name=r.ev->>'scientific' AND r.ev->>'issuer'='FOI'
 AND r.ev->'standard_confirmed'='false'::jsonb AND r.ev->'category_confirmed'='false'::jsonb
 AND NOT EXISTS(SELECT FROM public.ob_standard_versions v JOIN public.ob_sources s ON s.id=v.source_id AND s.organization_id='FOI'
   WHERE v.taxon_id=t.id AND v.is_current AND v.metadata#>>'{foi_italia_review,state}' IN ('FOI_SOURCE_REVIEW_REQUIRED','FOI_VIGENTE_VERIFICATO'))
 AND (SELECT sum(official_max)=100 AND jsonb_agg(jsonb_build_array(criterion_name,official_max) ORDER BY sort_order)=j.metadata#>'{foi_italia_grid_block31,scale}'
   FROM public.ob_judging_sheet_fields WHERE template_id=j.id)
), guard AS (
 SELECT (SELECT count(*)=82 AND count(DISTINCT id)=82 AND count(DISTINCT taxon_id)=41
 AND md5(string_agg(id::text||':'||fingerprint,'|' ORDER BY id))='29b09deb4084f26da74e0dab0816809d'
 AND count(*) FILTER(WHERE ev->>'state'='CITAZIONE_INDIRETTA')=10
 AND bool_and(old IS NULL OR old=ev) FROM targets)
 AND EXISTS(SELECT FROM public.ob_taxa WHERE id='e04d6d40-9164-4e52-b0c8-5d19d71bafcd' AND active AND group_code='EFI' AND scientific_name='Aidemosyne modesta')
 AND EXISTS(SELECT FROM public.ob_sources WHERE id='FOI_EFI_CURRENT' AND organization_id='FOI' AND status='VERIFIED'
  AND url='https://www.foi.it/standard-estrildidi-fringillidi-ibridi-ed-affini')
 AND (SELECT count(*)=2 AND count(DISTINCT j.metadata->>'grid_code')=2 FROM public.ob_judging_sheet_templates j WHERE j.taxon_id='e04d6d40-9164-4e52-b0c8-5d19d71bafcd'
  AND j.is_current AND j.status='VERIFIED' AND j.organization_id='FOI' AND j.official_sheet AND j.source_id='src:foi:efi:scheda-2026-09-07'
  AND j.metadata#>>'{foi_italia_grid_block31,state}'='FOI_PRINTED_SCALE_CHECKED'
  AND (SELECT sum(official_max)=100 AND jsonb_agg(jsonb_build_array(criterion_name,official_max) ORDER BY sort_order)=j.metadata#>'{foi_italia_grid_block31,scale}'
   FROM public.ob_judging_sheet_fields WHERE template_id=j.id))
 AND (SELECT count(*)=2 FROM src CROSS JOIN LATERAL jsonb_array_elements(
     (meta#>'{foi_italia_efi_profiles,profiles}')||(meta#>'{foi_italia_efi_profiles,notices}')) e
     JOIN public.ob_mutations m ON m.taxon_id='e04d6d40-9164-4e52-b0c8-5d19d71bafcd' AND m.id::text=e->>'mutation_id' AND m.name=e->>'name' AND m.status<>'SUPERSEDED')
 AND (SELECT count(*)=8 AND count(DISTINCT id)=8 AND count(DISTINCT sort_order)=8 AND bool_and(standard_version_id='f7f814a0-7c2a-436e-9e97-ff717b61dd5b'
    AND metadata#>>'{foi_italia_page60,criterion_id}'=id::text AND metadata#>>'{foi_italia_page60,taxon_id}'='e04d6d40-9164-4e52-b0c8-5d19d71bafcd'
    AND metadata#>>'{foi_italia_page60,version_id}'=standard_version_id::text AND metadata->>'source_page' IN ('1','2')
    AND metadata#>>'{foi_italia_page60,sha256}'=s.meta#>>'{foi_italia_pdf_block60,sha256}') FROM items CROSS JOIN src s)
 AS ready,
 NOT EXISTS(SELECT FROM public.ob_standard_versions WHERE id='f7f814a0-7c2a-436e-9e97-ff717b61dd5b' OR (is_current AND taxon_id='e04d6d40-9164-4e52-b0c8-5d19d71bafcd' AND
  (source_id='FOI_EFI_CURRENT' OR metadata#>>'{foi_italia_review,state}' IN ('FOI_SOURCE_REVIEW_REQUIRED','FOI_VIGENTE_VERIFICATO'))))
 AND NOT EXISTS(SELECT FROM public.ob_standard_criteria WHERE id IN (SELECT id FROM items))
 AND NOT EXISTS(SELECT FROM targets WHERE old IS NOT NULL) AS empty
)
, checks AS (
 SELECT ready, (SELECT count(*) FROM public.ob_standard_versions v CROSS JOIN src s WHERE v.id='f7f814a0-7c2a-436e-9e97-ff717b61dd5b' AND v.is_current
  AND v.metadata=s.meta AND v.taxon_id='e04d6d40-9164-4e52-b0c8-5d19d71bafcd' AND v.organization_id='FOI' AND v.source_id='FOI_EFI_CURRENT'
  AND v.status='PARTIAL' AND v.title='Diamante modesto · Ancestrale' AND v.version_label='CTN IEI · 2008'
  AND v.mutation_id IS NULL AND v.form_id IS NULL AND v.exhibition_variant_id IS NULL AND v.breed_id IS NULL) documenti,
 (SELECT count(*) FROM items c JOIN public.ob_standard_criteria i ON i.id=c.id AND i.standard_version_id=c.standard_version_id
  AND i.criterion_name=c.criterion_name AND i.ideal=c.ideal AND i.defects=c.defects AND i.metadata=c.metadata
  AND i.sort_order=c.sort_order AND i.official_max IS NULL AND i.official_range IS NULL AND i.exclusions IS NULL
  AND NOT i.ai_enabled AND NOT i.numeric_scoring_enabled) criteri,
 (SELECT count(*) FROM public.ob_standard_criteria WHERE standard_version_id='f7f814a0-7c2a-436e-9e97-ff717b61dd5b') totale,
 (SELECT count(*) FROM targets WHERE old=ev) schede, (SELECT count(DISTINCT taxon_id) FROM targets WHERE old=ev) specie_aperte,
 (SELECT count(DISTINCT taxon_id) FROM targets WHERE old=ev AND ev->>'state'='CITAZIONE_INDIRETTA') citazioni,
 (SELECT count(*) FROM public.ob_judging_sheet_templates WHERE metadata?'foi_italia_efi_scope60') note_totali
 FROM guard
)
SELECT ready AND documenti=1 AND criteri=8 AND totale=8 AND schede=82 AND specie_aperte=41 AND citazioni=5 AND note_totali=82 AS ok,* FROM checks;
