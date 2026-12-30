-- Esecuzione unica in Sviluppo. Solo riferimenti di consultazione, nessun cambio alle griglie.
DO $apply$
DECLARE created_n integer; changed_n integer;
BEGIN
WITH target AS (
 SELECT * FROM jsonb_to_recordset($src$[
 {
  "id": "src:foi:efi:verbale:2018-06-09",
  "title": "Verbale CTN EFI 9 giugno 2018",
  "url": "https://www.foi.it/download.html?e=pdf&n=Verbale_CTN_EFI_2018_06_09",
  "d": null,
  "hash": "1a49bfec001d20b323404e4fae194fda",
  "payload": {
   "id": "src:foi:efi:verbale:2018-06-09",
   "issuer": "FOI",
   "kind": "CTN",
   "checked_on": "2026-12-30",
   "standard_confirmed": false,
   "admission_confirmed": false,
   "scoring": false,
   "web": "https://www.foi.it/news-documenti-pubblicazioni/verbali/verbali-commissioni-tecniche-nazionali/verbale-ctn-efi-n-1-2018.html",
   "targets": [
    {
     "id": "03d73b56-f941-400a-a3be-402a432c0e1e",
     "scientific": "Rhodospiza obsoleta",
     "scope": "TROMBETTIERI"
    },
    {
     "id": "1bc22466-099f-4bf9-8af3-d4f4423a4486",
     "scientific": "Carpodacus rubicilla",
     "scope": "CARPODACHI"
    },
    {
     "id": "52d02d98-0c8c-42d3-98bc-7aaa5204a3d6",
     "scientific": "Carpodacus roseus",
     "scope": "CARPODACHI"
    },
    {
     "id": "6715a2aa-5ff5-4352-8911-67d3a3fc406e",
     "scientific": "Loxia curvirostra",
     "scope": "LOXIA"
    },
    {
     "id": "70a82415-8af1-48c3-8670-2d6d7cacc6e4",
     "scientific": "Pinicola enucleator",
     "scope": "PINICOLA"
    },
    {
     "id": "7d462967-e52b-4e9d-bcd2-ac1491e8e953",
     "scientific": "Carpodacus erythrinus",
     "scope": "CARPODACHI"
    },
    {
     "id": "cefbb72d-3a74-4bdb-8eaf-c38a0702860d",
     "scientific": "Acanthis flammea",
     "scope": "ORGANETTO"
    },
    {
     "id": "e3a32a38-2e22-45a9-bb49-ae0774a1e570",
     "scientific": "Carpodacus sibiricus",
     "scope": "CARPODACHI"
    }
   ]
  }
 },
 {
  "id": "src:foi:cdf:2018-11-23",
  "title": "CDF FOI · 23 e 24 novembre 2018",
  "url": "https://www.foi.it/news-documenti-pubblicazioni/verbali/consiglio-direttivo-federale/verbale-cdf-23-e-24-novembre-2018.html",
  "d": "2018-11-23",
  "hash": null,
  "payload": {
   "id": "src:foi:cdf:2018-11-23",
   "issuer": "FOI",
   "kind": "CDF",
   "checked_on": "2026-12-30",
   "standard_confirmed": false,
   "admission_confirmed": false,
   "scoring": false,
   "ctn": "src:foi:efi:verbale:2018-06-09",
   "odg": "src:foi:odg:2019-02-02"
  }
 },
 {
  "id": "src:foi:odg:2019-02-02",
  "title": "Ordine dei Giudici FOI · 2 febbraio 2019",
  "url": "https://www.foi.it/verbale-odg-2-febbraio-2019",
  "d": "2019-02-02",
  "hash": null,
  "payload": {
   "id": "src:foi:odg:2019-02-02",
   "issuer": "FOI",
   "kind": "ODG",
   "checked_on": "2026-12-30",
   "standard_confirmed": false,
   "admission_confirmed": false,
   "scoring": false,
   "cdf": "src:foi:cdf:2018-11-23"
  }
 },
 {
  "id": "src:foi:archive:ctn_op_standard_barnardius_2025.pdf",
  "title": "FOI — CTN_OP_STANDARD_Barnardius_2025.pdf",
  "url": "https://www.foi.it/standard-ondulati-ed-altri-psittaciformi-2026",
  "d": null,
  "hash": "c26f187664a816f11849d07c482fd3a7",
  "payload": {
   "id": "src:foi:archive:ctn_op_standard_barnardius_2025.pdf",
   "issuer": "FOI",
   "kind": "SOTTOSPECIE",
   "checked_on": "2026-12-30",
   "standard_confirmed": false,
   "admission_confirmed": false,
   "scoring": false,
   "scientific": "Barnardius zonarius macgillivrayi",
   "names": [
    "Parrocchetto di Cloncurry",
    "Parr. di Cloncurry",
    "Barnardius z. macgillivrayi",
    "B. zonarius macgillivrayi"
   ],
   "characters": [
    [
     "Colore del maschio",
     "Il dorso è verde. La fronte è gialla, senza la fascia rossa. Le guance sono blu e sul ventre spicca una banda gialla."
    ],
    [
     "Confronto con il tipo di riferimento",
     "Le tinte sono più tenui e la taglia è leggermente minore. La descrizione è relativa alla sottospecie."
    ],
    [
     "Femmina",
     "Il fascicolo la descrive come simile al maschio."
    ]
   ],
   "document": "CTN_OP_STANDARD_Barnardius_2025.pdf",
   "sha256": "fc551a9828fbd4c539b3d044cf81ed0620a3de57fddfec58015a5be3c9eb3f83",
   "page": 3,
   "edition": "01/09/2014 · v1.1",
   "index_page": 5,
   "standalone": false
  }
 },
 {
  "id": "src:foi:archive:ctn_op_standard_platycercus_2025.pdf",
  "title": "FOI — CTN_OP_STANDARD_Platycercus_2025.pdf",
  "url": "https://www.foi.it/standard-ondulati-ed-altri-psittaciformi-2026",
  "d": null,
  "hash": "42d78cde23249f966e810beec160652e",
  "payload": {
   "id": "src:foi:archive:ctn_op_standard_platycercus_2025.pdf",
   "issuer": "FOI",
   "kind": "SOTTOSPECIE",
   "checked_on": "2026-12-30",
   "standard_confirmed": false,
   "admission_confirmed": false,
   "scoring": false,
   "scientific": "Platycercus adscitus adscitus",
   "names": [
    "Rosella guance blu",
    "Rosella a guance blu",
    "Platycercus a. adscitus"
   ],
   "characters": [
    [
     "Testa e guance",
     "Nel maschio testa e collo sono giallo tenue. Le guance e la gola tendono al blu violaceo. Sono possibili minute macchie bianche sulla fronte."
    ],
    [
     "Corpo e ali",
     "Il petto sfuma dal viola al blu del ventre. Il groppone è giallo, il sottocoda rosso. Sul dorso nero si distinguono ampie orlature chiare."
    ],
    [
     "Femmina",
     "Somiglia al maschio. Presenta una fascia sotto l’ala e il becco è più piccolo."
    ],
    [
     "Struttura e posizione",
     "Corpo robusto, spalle larghe e petto arrotondato. Le ali aderiscono senza incrociarsi. L’inclinazione indicata sul posatoio è di 70°."
    ],
    [
     "Taglia",
     "Il fascicolo indica 30 cm, con la femmina leggermente più piccola."
    ],
    [
     "Piumaggio e condizione",
     "Penne compatte e integre, senza apici rotti né penne in crescita sulle ali o nella coda. Aspetto pulito e vivace."
    ],
    [
     "Zampe e dita",
     "Il documento richiede dita e unghie integre. Una mancanza anche parziale è indicata come motivo di non giudicabilità."
    ]
   ],
   "document": "CTN_OP_STANDARD_Platycercus_2025.pdf",
   "sha256": "2c2c684d396a5d54207919fe93f306754f44c65fd8e1fad0bc77b2c098199bd3",
   "page": 3,
   "edition": "01/09/2014 · v1.1",
   "index_page": 14,
   "standalone": false
  }
 }
]$src$::jsonb) AS x(id text,title text,url text,d date,hash text,payload jsonb)
), links AS (
 SELECT (item->>'id')::uuid AS id,item->>'scientific' AS scientific,item->>'scope' AS scope
 FROM target CROSS JOIN LATERAL jsonb_array_elements(payload->'targets') item
), inspected AS (
 SELECT x.*,s.id AS source_found,s.metadata->'foi_italia_supplement63' AS current_data,
   (s.id IS NOT NULL AND s.organization_id='FOI' AND s.status='VERIFIED' AND s.title=x.title AND s.url=x.url
      AND ((x.hash IS NULL AND s.document_date=x.d AND s.version_label=left(x.d::text,4))
        OR (x.hash IS NOT NULL AND md5((s.metadata-'foi_italia_supplement63')::text)=x.hash))
      AND (x.payload->>'kind'<>'SOTTOSPECIE' OR s.metadata->>'sha256'=x.payload->>'sha256')) AS valid
 FROM target x LEFT JOIN public.ob_sources s ON s.id=x.id
), efi AS (
 SELECT l.id,l.scope,j.id AS template_id,j.metadata->>'grid_code' AS grid
 FROM links l JOIN public.ob_taxa t ON t.id=l.id AND t.scientific_name=l.scientific AND t.group_code='EFI' AND t.active
 JOIN public.ob_judging_sheet_templates j ON j.taxon_id=l.id AND j.is_current AND j.official_sheet AND j.organization_id='FOI'
 AND j.status='VERIFIED' AND j.source_id='src:foi:efi:scheda-2026-09-07'
 AND j.metadata#>>'{foi_italia_efi_scope60,taxon_id}'=l.id::text
 AND j.metadata#>>'{foi_italia_efi_scope60,scientific}'=l.scientific
 AND j.metadata#>>'{foi_italia_grid_block31,state}'='FOI_PRINTED_SCALE_CHECKED'
), guard AS (
 SELECT (SELECT count(*)=5 AND bool_and(payload->>'id'=id AND payload->>'issuer'='FOI'
  AND payload->'standard_confirmed'='false'::jsonb AND payload->'admission_confirmed'='false'::jsonb
  AND payload->'scoring'='false'::jsonb) FROM target)
 AND (SELECT count(*)=2 AND sum(jsonb_array_length(payload->'characters'))=10 FROM target
  WHERE payload->>'kind'='SOTTOSPECIE' AND NOT EXISTS(SELECT FROM public.ob_taxa WHERE active AND lower(scientific_name)=lower(payload->>'scientific'))
  AND NOT EXISTS(SELECT FROM public.ob_taxon_forms WHERE active AND lower(scientific_name)=lower(payload->>'scientific')))
 AND (SELECT count(*)=16 AND count(DISTINCT id)=8 AND count(DISTINCT (id,grid))=16 AND count(DISTINCT template_id)=16
  AND count(*) FILTER(WHERE scope='LOXIA')=2 FROM efi) AS ready
)
, eligible AS (
 SELECT ready AND (SELECT count(*)=3 FROM inspected WHERE hash IS NOT NULL AND valid AND current_data IS NULL)
 AND (SELECT count(*)=2 FROM inspected WHERE hash IS NULL AND source_found IS NULL)
 AND NOT EXISTS (SELECT FROM public.ob_sources WHERE metadata?'foi_italia_supplement63') AS ready FROM guard
), added AS (
 INSERT INTO public.ob_sources(id,organization_id,title,url,document_date,version_label,status,metadata)
 SELECT id,'FOI',title,url,d,left(d::text,4),'VERIFIED',
   jsonb_build_object('document_type','minutes','scope','historical_only','foi_italia_supplement63',payload)
 FROM target CROSS JOIN eligible WHERE ready AND hash IS NULL RETURNING id
), changed AS (
 UPDATE public.ob_sources s SET metadata=jsonb_set(s.metadata,'{foi_italia_supplement63}',x.payload,true)
 FROM inspected x CROSS JOIN eligible WHERE ready AND s.id=x.id AND x.hash IS NOT NULL AND x.valid
 AND md5(s.metadata::text)=x.hash AND NOT s.metadata?'foi_italia_supplement63' RETURNING s.id
)
SELECT (SELECT count(*) FROM added),(SELECT count(*) FROM changed) INTO created_n,changed_n;
IF (created_n,changed_n)<>(2,3) THEN RAISE EXCEPTION 'Stato delle fonti inatteso. Operazione annullata.'; END IF;
END;
$apply$;
