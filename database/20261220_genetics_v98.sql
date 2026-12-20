-- Sviluppo 34.18.98. Apply 20261220_transmission_v98_view.sql first.
-- A single guarded transaction. Retain the previous reviews in metadata.
DO $activation$
DECLARE
  z jsonb; mid uuid; gid uuid; old_m text; old_g text; props jsonb;
  tx boolean; engine text; scope text; link text; is_pi boolean;
  planned uuid[] := '{}'; before_ids uuid[]; after_ids uuid[]; expected_ids uuid[];
  unresolved text; total_active int;
BEGIN
  SELECT array_agg(mutation_id ORDER BY mutation_id) INTO before_ids
    FROM public.ob_app_genetic_catalog_v1 WHERE previsione_autorizzata;
  IF cardinality(before_ids) IS DISTINCT FROM 575 THEN RAISE EXCEPTION 'Catalog baseline changed'; END IF;

  FOR z IN SELECT value FROM jsonb_array_elements($data$[
  {
    "species": "Carduelis carduelis",
    "common_name": "Cardellino",
    "mutation": "Pezzato",
    "source": "SRC_OA_20261220_CARDUELIS_CARDUELIS",
    "citation": "NBvV, Europese Cultuurvogels, pp. 5 e 20 — Dominant bont",
    "links": [
      "https://www.nbvv.nl/wp-content/uploads/Europese-Cultuurvogels-mutatiedeel-2012-2020.pdf"
    ],
    "inh": "AUTOSOMAL_INCOMPLETE_DOMINANT",
    "dominance": "INCOMPLETE_DOMINANT",
    "sex_linked": false,
    "male": {
      "allowed": [
        "AA",
        "Aa",
        "aa"
      ],
      "genotype_required": true,
      "photo_carrier_inference": false
    },
    "female": {
      "allowed": [
        "AA",
        "Aa",
        "aa"
      ],
      "genotype_required": true,
      "photo_carrier_inference": false
    },
    "offspring": {
      "engine": "AUTOSOMAL_FACTOR_RUNTIME",
      "scope": "Solo il fattore Pi descritto dalla NBvV. Un fattore dà la macchia bianca sotto il becco, due danno il piumaggio bianco con maschera rossa e specchi alari gialli. Una pezzatura generica non identifica il fattore.",
      "scope_label": "Pezzato dominante Pi",
      "requires_explicit_genotypes": true,
      "excluded_parent_traits": [
        "pezzato recessivo",
        "recessive pied",
        "testa bianca",
        "albino"
      ],
      "transmission_only": false,
      "dose_labels": {
        "aa": "Senza fattore Pi",
        "Aa": "Pezzato Pi singolo fattore (gola bianca)",
        "AA": "Pezzato Pi doppio fattore (bianco con maschera rossa e specchi alari gialli)"
      }
    },
    "prior_mutation_md5": "3e4a96b006fe3a9c55aa1198c542d44d",
    "prior_rule_md5": "c2b76e26ac22c76333eac9fb561c3611"
  },
  {
    "species": "Acanthis flammea",
    "common_name": "Organetto",
    "mutation": "Perlato",
    "source": "SRC_OA_20261220_ACANTHIS_FLAMMEA",
    "citation": "B. Cretskens, Vererving, esempio Barmsijs, Gepareld. Éleveur de Carduélinés, Sizerin",
    "links": [
      "https://studylibnl.com/doc/1323648/vererving---de-barmsijs-meeuwen",
      "https://www.eleveur-de-carduelines.com/article/especes-en-mutations-de-couleurs-observees-dans-les-elevages/",
      "https://www.foi.it/verbale-ctn-efi-n-2-2018"
    ],
    "inh": "AUTOSOMAL_RECESSIVE",
    "dominance": "RECESSIVE",
    "sex_linked": false,
    "male": {
      "allowed": [
        "AA",
        "Aa",
        "aa"
      ],
      "genotype_required": true,
      "photo_carrier_inference": false
    },
    "female": {
      "allowed": [
        "AA",
        "Aa",
        "aa"
      ],
      "genotype_required": true,
      "photo_carrier_inference": false
    },
    "offspring": {
      "engine": "AUTOSOMAL_RECESSIVE_V2",
      "scope": "Solo Perlato recessivo (Perlé o Gepareld). Il Pastello legato al sesso è un altro carattere. Esclusi Pastello Perlato ed Ecaillé non identificato.",
      "scope_label": "Perlato (Perlé)",
      "requires_explicit_genotypes": true,
      "excluded_parent_traits": [
        "pastel",
        "ecaill",
        "phaeo"
      ],
      "transmission_only": false
    },
    "prior_mutation_md5": "ba15af1347b4c34f671ab4cb0e640099",
    "prior_rule_md5": "4059ed71520e2f971e291f81e804f22e"
  },
  {
    "species": "Forpus passerinus",
    "common_name": "Forpus passerinus",
    "mutation": "Fattore Scuro",
    "source": "SRC_OA_20261220_FORPUS_PASSERINUS",
    "citation": "T. Martin, A Guide to Colour Mutations and Genetics in Parrots, Dark Factor, pp. 81–82, 245 e indice Forpus passerinus",
    "links": [
      "https://dokumen.pub/a-guide-to-colour-mutations-and-genetics-in-parrots-9780958726658.html",
      "https://www.forpus.it/MutazioniAltreSpecie.html",
      "https://www.nbvv.nl/wp-content/uploads/forpus-dwergpapegaaien-overige-soorten-2008-2020-1.pdf"
    ],
    "inh": "AUTOSOMAL_INCOMPLETE_DOMINANT",
    "dominance": "INCOMPLETE_DOMINANT",
    "sex_linked": false,
    "male": {
      "allowed": [
        "AA",
        "Aa",
        "aa"
      ],
      "genotype_required": true,
      "photo_carrier_inference": false
    },
    "female": {
      "allowed": [
        "AA",
        "Aa",
        "aa"
      ],
      "genotype_required": true,
      "photo_carrier_inference": false
    },
    "offspring": {
      "engine": "AUTOSOMAL_FACTOR_RUNTIME",
      "scope": "Solo linea europea Dark Factor D identificata, con numero di copie noto per entrambi i genitori. Il calcolo distingue zero, uno o due fattori. Esclusi Misty, altri scurimenti e previsione della tinta.",
      "scope_label": "Fattore Scuro D",
      "requires_explicit_genotypes": true,
      "excluded_parent_traits": [
        "misty",
        "khaki",
        "grigio",
        "grey",
        "viola",
        "violet"
      ],
      "transmission_only": false
    },
    "prior_mutation_md5": "94aec095b225a3997c42b83f750f174a",
    "prior_rule_md5": "83b6fecde008386d22e987de7eb1b301"
  },
  {
    "species": "Neopsephotus bourkii",
    "common_name": "Neopsephotus bourkii",
    "mutation": "Faded",
    "source": "SRC_OA_20261220_NEOPSEPHOTUS_BOURKII",
    "citation": "T. Martin, Faded or Isabel, pp. 72–73, 238 e indice Bourke. ABAP, La perruche de Bourkes",
    "links": [
      "https://dokumen.pub/a-guide-to-colour-mutations-and-genetics-in-parrots-9780958726658.html",
      "https://www.abap.be/la-perruche-de-bourkes/",
      "https://v-assets.cdnsw.com/fs/Root/crcdn-thesepsittacides.pdf#page=123"
    ],
    "inh": "AUTOSOMAL_RECESSIVE",
    "dominance": "RECESSIVE",
    "sex_linked": false,
    "male": {
      "allowed": [
        "AA",
        "Aa",
        "aa"
      ],
      "genotype_required": true,
      "photo_carrier_inference": false
    },
    "female": {
      "allowed": [
        "AA",
        "Aa",
        "aa"
      ],
      "genotype_required": true,
      "photo_carrier_inference": false
    },
    "offspring": {
      "engine": "AUTOSOMAL_RECESSIVE_V2",
      "scope": "Solo Faded australiano autosomico recessivo identificato per genealogia. Fürst riporta una trasmissione legata al sesso per il nome Faded nel Bourke. Se la linea è incerta, non usare questo calcolo.",
      "scope_label": "Faded australiano",
      "requires_explicit_genotypes": true,
      "excluded_parent_traits": [
        "cannella",
        "cinnamon",
        "fallow",
        "pallid",
        "pastello",
        "sesso-legato",
        "sex-linked"
      ],
      "transmission_only": false
    },
    "prior_mutation_md5": "fab3fdac3dcaa109fda37227201409f2",
    "prior_rule_md5": "bb92e38fa15d903896a604314da1b1a7"
  },
  {
    "species": "Pionites melanocephalus",
    "common_name": "Caique testa nera",
    "mutation": "Parblue",
    "source": "SRC_OA_20261220_PIONITES_MELANOCEPHALUS",
    "citation": "J. Welch, Australian Birdkeeper 35(6), Mutations. DNA Lab, Black-headed Caique",
    "links": [
      "https://www.scribd.com/document/613600619/AustralianBirdkeeperVolume35Issue6December2022January2023-UserUpload-net",
      "https://dnalab.co.il/en/product/black-headed-caique-pionites-melanocephalus/",
      "https://dokumen.pub/a-guide-to-colour-mutations-and-genetics-in-parrots-9780958726658.html"
    ],
    "inh": "AUTOSOMAL_RECESSIVE",
    "dominance": "RECESSIVE",
    "sex_linked": false,
    "male": {
      "allowed": [
        "AA",
        "Aa",
        "aa"
      ],
      "genotype_required": true,
      "photo_carrier_inference": false
    },
    "female": {
      "allowed": [
        "AA",
        "Aa",
        "aa"
      ],
      "genotype_required": true,
      "photo_carrier_inference": false
    },
    "offspring": {
      "engine": "AUTOSOMAL_RECESSIVE_V2",
      "scope": "Solo Parblue Turchese della stessa linea recessiva rispetto all’ancestrale. Esclusi Blu, altre varianti e ibridi. Il colore da solo non identifica il genotipo.",
      "scope_label": "Parblue Turchese",
      "requires_explicit_genotypes": true,
      "excluded_parent_traits": [
        "blu integrale",
        "true blue",
        "blue1",
        "blue2",
        "blu scuro",
        "ibrido",
        "hybrid"
      ],
      "transmission_only": false
    },
    "prior_mutation_md5": "a540cf509d8f8812e1470aed7c785db8",
    "prior_rule_md5": "ba636a8618721aa83be4f980f96ffd57"
  },
  {
    "species": "Trichoglossus moluccanus",
    "common_name": "Lori arcobaleno",
    "mutation": "Parblue",
    "source": "SRC_OA_20261220_TRICHOGLOSSUS_MOLUCCANUS",
    "citation": "Breeding Mutations, p. 109, Lorikeets. DNA Lab, Rainbow Lorikeet. Court e Chapman, Australian Birdkeeper 33(5)",
    "links": [
      "https://fliphtml5.com/kvkvo/vuyz/Bredding_Mutations/",
      "https://dnalab.co.il/en/product/rainbow-lorikeet/",
      "https://fliphtml5.com/uhqmq/ptat/Australian_Birdkeeper_-_October_-_November_2020/",
      "https://dokumen.pub/a-guide-to-colour-mutations-and-genetics-in-parrots-9780958726658.html"
    ],
    "inh": "AUTOSOMAL_RECESSIVE",
    "dominance": "RECESSIVE",
    "sex_linked": false,
    "male": {
      "allowed": [
        "AA",
        "Aa",
        "aa"
      ],
      "genotype_required": true,
      "photo_carrier_inference": false
    },
    "female": {
      "allowed": [
        "AA",
        "Aa",
        "aa"
      ],
      "genotype_required": true,
      "photo_carrier_inference": false
    },
    "offspring": {
      "engine": "AUTOSOMAL_RECESSIVE_V2",
      "scope": "Solo variante Parblue Turchese identificata rispetto all’ancestrale. Blu integrale, Blue-fronted e combinazioni tra varianti restano esclusi.",
      "scope_label": "Parblue Turchese",
      "requires_explicit_genotypes": true,
      "excluded_parent_traits": [
        "blu integrale",
        "blue-fronted",
        "blue fronted",
        "fronte blu",
        "blue1",
        "blue2",
        "lutino",
        "melanico"
      ],
      "transmission_only": false
    },
    "prior_mutation_md5": "eef44bcb1a0cf6e7a3decafb90a4d7f9",
    "prior_rule_md5": "ecf8a33541be026de994b8d1b52b4200"
  },
  {
    "species": "Psittacus erithacus",
    "common_name": "Pappagallo cenerino",
    "mutation": "Cinnamon",
    "source": "SRC_OA_20261220_PSITTACUS_ERITHACUS",
    "citation": "Ampligen, scheda Psittacus erithacus e guida ai test NeorniLab, Canela",
    "links": [
      "https://www.ampligen.com.br/mutacao-de-cor-de-aves-dna",
      "https://www.ampligen.com.br/criadores/mutacao-de-cor-de-aves/mutacao-cinnamon-para-papagaio-do-congo"
    ],
    "inh": "SEX_LINKED_RECESSIVE",
    "dominance": "RECESSIVE",
    "sex_linked": true,
    "male": {
      "allowed": [
        "ZZ",
        "ZmZ",
        "ZmZm"
      ],
      "genotype_required": true,
      "photo_carrier_inference": false
    },
    "female": {
      "allowed": [
        "ZW",
        "ZmW"
      ],
      "genotype_required": true,
      "photo_carrier_inference": false
    },
    "offspring": {
      "engine": "Z_LINKED_RECESSIVE_RUNTIME",
      "scope": "Solo cinnamon1 del Cenerino con genotipi certi. Il maschio può essere portatore, la femmina ha un solo cromosoma Z. Esclusi Cinnamon-like e schiarimenti di origine incerta.",
      "scope_label": "Cannella (cinnamon1)",
      "requires_explicit_genotypes": true,
      "excluded_parent_traits": [
        "cinnamon-like",
        "cinnamon like",
        "cinnamon2",
        "timneh"
      ],
      "transmission_only": false
    },
    "prior_mutation_md5": "e94a4d9bdd037cf713ba25826f5bf400",
    "prior_rule_md5": "8fbb67c1f6caffe0fadef637d0c7257a"
  },
  {
    "species": "Amazona aestiva",
    "common_name": "Amazzone fronte blu",
    "mutation": "Parblue Acquamarina",
    "source": "SRC_OA_20261220_AMAZONA_AESTIVA",
    "citation": "NeorniLab, Amazona aestiva, Blue Aquamarine. Ampligen, Azul. F. Janeczek, 2022",
    "links": [
      "https://www.neornilab.be/analyses/amazona-aestiva-blue-fronted-amazon",
      "https://www.ampligen.com.br/mutacao-de-cor-de-aves-dna",
      "https://www.wwbirds.co.za/dir/blue-fronted-and-red-lored-amazon-mutations/"
    ],
    "inh": "BLUE_LOCUS_ALLELIC",
    "dominance": "RECESSIVE",
    "sex_linked": false,
    "male": {
      "allowed": [
        "WT/WT",
        "WT/blue3",
        "blue3/blue3",
        "WT/blue4",
        "blue4/blue4"
      ],
      "genotype_required": true,
      "photo_carrier_inference": false
    },
    "female": {
      "allowed": [
        "WT/WT",
        "WT/blue3",
        "blue3/blue3",
        "WT/blue4",
        "blue4/blue4"
      ],
      "genotype_required": true,
      "photo_carrier_inference": false
    },
    "offspring": {
      "engine": "SPECIES_AUTOSOMAL_ALLELIC_V1",
      "scope": "Solo blue3 oppure blue4 rispetto all’ancestrale, con variante confermata. Esclusi blue3 con blue4 e la serie italiana blue1 e blue2. Il calcolo indica le copie ereditate, senza prevedere la tinta.",
      "scope_label": "Acquamarina",
      "requires_explicit_genotypes": true,
      "excluded_parent_traits": [
        "italiano",
        "italian blue",
        "blue1",
        "blue2"
      ],
      "transmission_only": true,
      "alleles": [
        "WT",
        "blue3",
        "blue4"
      ],
      "phenotypes": {
        "WT/WT": "Ancestrale",
        "WT/blue3": "Ancestrale",
        "blue3/blue3": "Due copie di blue3",
        "WT/blue4": "Ancestrale",
        "blue4/blue4": "Due copie di blue4"
      },
      "unlisted_crosses": "BLOCK_ENTIRE_CROSS",
      "unknown_phenotypes_allowed": false,
      "double_heterozygote_allowed": false
    },
    "prior_mutation_md5": "8f88e66b93df4ec81f9da732148ec66e",
    "prior_rule_md5": "8fc889e4ed54c4cc5ddcdadee1685590"
  },
  {
    "species": "Psittacula alexandri",
    "common_name": "Parrocchetto petto rosso",
    "mutation": "Aqua",
    "source": "SRC_OA_20261220_PSITTACULA_ALEXANDRI",
    "citation": "NeorniLab, Psittacula alexandri, Aqua. Ampligen, Mustache blue2",
    "links": [
      "https://www.neornilab.be/analyses/psittacula-alexandri-red-breasted-parakeet",
      "https://www.ampligen.com.br/criadores/mutacao-de-cor-de-aves/mutacao-blue2-no-mustache"
    ],
    "inh": "BLUE_LOCUS_ALLELIC",
    "dominance": "RECESSIVE",
    "sex_linked": false,
    "male": {
      "allowed": [
        "WT/WT",
        "WT/blue2",
        "blue2/blue2"
      ],
      "genotype_required": true,
      "photo_carrier_inference": false
    },
    "female": {
      "allowed": [
        "WT/WT",
        "WT/blue2",
        "blue2/blue2"
      ],
      "genotype_required": true,
      "photo_carrier_inference": false
    },
    "offspring": {
      "engine": "SPECIES_AUTOSOMAL_ALLELIC_V1",
      "scope": "Solo blue2 identificato nel test, rispetto all’ancestrale. NeorniLab lo elenca come Aqua e Ampligen indica Blu per l’omozigote. Il calcolo indica le copie di blue2, senza attribuire una tinta. Esclusi blue1, blue3 e gli incroci tra varianti.",
      "scope_label": "Aqua (blue2)",
      "requires_explicit_genotypes": true,
      "excluded_parent_traits": [
        "blue1",
        "blue3",
        "blu integrale",
        "parblue"
      ],
      "transmission_only": true,
      "alleles": [
        "WT",
        "blue2"
      ],
      "phenotypes": {
        "WT/WT": "Ancestrale",
        "WT/blue2": "Ancestrale",
        "blue2/blue2": "Due copie di blue2"
      },
      "unlisted_crosses": "BLOCK_ENTIRE_CROSS",
      "unknown_phenotypes_allowed": false,
      "double_heterozygote_allowed": false
    },
    "prior_mutation_md5": "53ff24ddfd1ddc47c3089dacab569b28",
    "prior_rule_md5": "2ba13178cf6f8ba84a9835f3944481f1"
  },
  {
    "species": "Agapornis roseicollis",
    "common_name": "Agapornis roseicollis",
    "mutation": "Violet Tipo 2",
    "source": "SRC_OA_20261220_AGAPORNIS_ROSEICOLLIS",
    "citation": "AGASSCOM, gruppo 1, Violet Type 2",
    "links": [
      "https://agasscom.org/site/en/standards-and-nomenclatures/original-mutations/group-1-agapornis-roseicollis/"
    ],
    "inh": "AUTOSOMAL_INCOMPLETE_DOMINANT",
    "dominance": "INCOMPLETE_DOMINANT",
    "sex_linked": false,
    "male": {
      "allowed": [
        "AA",
        "Aa",
        "aa"
      ],
      "genotype_required": true,
      "photo_carrier_inference": false
    },
    "female": {
      "allowed": [
        "AA",
        "Aa",
        "aa"
      ],
      "genotype_required": true,
      "photo_carrier_inference": false
    },
    "offspring": {
      "engine": "AUTOSOMAL_FACTOR_RUNTIME",
      "scope": "Solo fattore americano V2 identificato secondo AGASSCOM. Si calcola il numero di copie nella stessa linea. Esclusi Viola danese, linee miste e previsioni sulla tinta. Non si presume che i due tipi siano indipendenti.",
      "scope_label": "Viola americano V2",
      "requires_explicit_genotypes": true,
      "excluded_parent_traits": [
        "danese",
        "danish",
        "viola tipo 1",
        "violet type 1",
        "fattore scuro"
      ],
      "transmission_only": false
    },
    "prior_mutation_md5": "4786e6eed586d1d1a06af7a5582ea1d3",
    "prior_rule_md5": "6fa49d19502db8b7720ba35ad23a7210"
  },
  {
    "species": "Erythrura gouldiae",
    "common_name": "Diamante di Gould",
    "mutation": "Fallow",
    "source": "SRC_OA_20261220_ERYTHRURA_GOULDIAE",
    "citation": "Gouldianfinch, cronologia 1967. D. Crawford, The Lutino Gouldian Finch. NFSS, 2005, p. 29",
    "links": [
      "https://gouldianfinch.gr/pol/?p=4776",
      "https://australiangouldian.com/articles-by-don-crawford/the-lutino-gouldian-finch/",
      "https://www.nfss.org/pdf/journal/2005/Nov_Dec.pdf#page=29"
    ],
    "inh": "AUTOSOMAL_RECESSIVE",
    "dominance": "RECESSIVE",
    "sex_linked": false,
    "male": {
      "allowed": [
        "AA",
        "Aa",
        "aa"
      ],
      "genotype_required": true,
      "photo_carrier_inference": false
    },
    "female": {
      "allowed": [
        "AA",
        "Aa",
        "aa"
      ],
      "genotype_required": true,
      "photo_carrier_inference": false
    },
    "offspring": {
      "engine": "AUTOSOMAL_RECESSIVE_V2",
      "scope": "Solo Fallow autosomico recessivo confermato in genealogia. Occhi rossi e nome commerciale non identificano la linea. Esclusi Lutino, Ino, Japanese Red Eyed e Fallow non tipizzato.",
      "scope_label": "Fallow recessivo",
      "requires_explicit_genotypes": true,
      "excluded_parent_traits": [
        "lutino",
        "ino",
        "japanese",
        "giapponese",
        "occhi rossi",
        "red eyed",
        "cinnamon",
        "cannella"
      ],
      "transmission_only": false
    },
    "prior_mutation_md5": "7eabbb8aec215f76b83a685b786b356e",
    "prior_rule_md5": "83230d0574c2421fabf7fbf8be58eb6c"
  },
  {
    "species": "Erythrura coloria",
    "common_name": "Diamante di Coloria",
    "mutation": "Lutino",
    "source": "SRC_OA_20261220_ERYTHRURA_COLORIA",
    "citation": "E. Ciccarelli, Diamante Coloria. Papegaai Amadine, Erythrura coloria",
    "links": [
      "https://allevamentoeneaciccarelli.com/altri-estrildidi-2/genere-erythrura/diamante-coloria/",
      "https://papegaaiamadine.webnode.nl/news/coloria-of-veelkleuren-papegaai-amadine/"
    ],
    "inh": "SEX_LINKED",
    "dominance": null,
    "sex_linked": true,
    "male": {
      "allowed": [
        "ZZ",
        "ZmZ",
        "ZmZm"
      ],
      "genotype_required": true,
      "photo_carrier_inference": false
    },
    "female": {
      "allowed": [
        "ZW",
        "ZmW"
      ],
      "genotype_required": true,
      "photo_carrier_inference": false
    },
    "offspring": {
      "engine": "Z_TRANSMISSION_ONLY_V1",
      "scope": "Solo trasmissione della variante Lutino legata al cromosoma Z con genotipi noti. La dominanza non è documentata. Si indicano le copie ereditate per sesso, senza prevedere il colore né classificare i portatori.",
      "scope_label": "Lutino sul cromosoma Z",
      "requires_explicit_genotypes": true,
      "excluded_parent_traits": [
        "verde mare",
        "sea green",
        "avorio",
        "ivory"
      ],
      "transmission_only": true,
      "phenotype_inference": false,
      "carrier_inference": false
    },
    "prior_mutation_md5": "15c6b3991f37c73720781100dcd0f481",
    "prior_rule_md5": "f0572550039b41e5af3eb05267a42d40"
  }
]$data$::jsonb) LOOP
    SELECT m.id, g.id, md5(to_jsonb(m)::text), md5(to_jsonb(g)::text)
      INTO STRICT mid, gid, old_m, old_g
    FROM public.ob_taxa t JOIN public.ob_mutations m ON m.taxon_id=t.id
    JOIN public.ob_genetic_rules g ON g.taxon_id=t.id AND g.mutation_id=m.id
    WHERE t.scientific_name=z->>'species' AND t.common_name=z->>'common_name' AND m.name=z->>'mutation'
    FOR UPDATE OF m, g;
    IF old_m IS DISTINCT FROM z->>'prior_mutation_md5' OR old_g IS DISTINCT FROM z->>'prior_rule_md5'
      OR mid=ANY(before_ids) OR mid=ANY(planned) THEN
      RAISE EXCEPTION 'Already enabled or changed: % %',z->>'species',z->>'mutation';
    END IF;
    planned := array_append(planned,mid);
    link := z->'links'->>0;
    engine := z->'offspring'->>'engine';
    scope := z->'offspring'->>'scope';
    tx := (z->'offspring'->>'transmission_only')::boolean;
    is_pi := z->>'species'='Carduelis carduelis' AND z->>'mutation'='Pezzato';
    IF link IS NULL OR scope IS NULL OR engine IS NULL OR tx IS NULL THEN RAISE EXCEPTION 'Missing documentation'; END IF;
    INSERT INTO public.ob_sources(id,title,url,status,metadata)
    VALUES(z->>'source',z->>'citation',link,'VERIFIED',
       jsonb_build_object('release','34.18.98','supporting_sources',z->'links','scope',scope,
         'transmission_only',tx,'requires_explicit_genotypes',true,'taxon',z->>'species','mutation',z->>'mutation'));

    props := jsonb_build_object(
      'source_verified',true,'inheritance_verified',true,'inheritance_mode_verified',true,
      'inheritance_rule_verified',true,'specific_runtime_tested',true,'pairing_prediction_allowed',true,
      'offspring_calculation_enabled',true,'offspring_calculation_allowed',true,'genetic_prediction_allowed',true,
      'requires_manual_genetic_review',false,'genetic_engine_validation_pending',false,
      'genetic_validation_required',false,'runtime_specific_test_pending',false,'requires_review',false,
      'calculation_ready',true,'model_template_runtime_regression_pending',false,'carrier_inference_from_photo',false,
      'phase_aware',false,'source_reference',link,'runtime_model',engine,'validated_prediction_scope',scope,
      'runtime_validation_scope',scope,'specific_engine_required',tx,'required_engine',engine,
      'previsione_genetica','AUTORIZZATA_AMBITO_LIMITATO','fonte_url',link,'ereditarieta_da_validare',false,
      'genetics_review_state','VERIFIED_LIMITED_SCOPE','document_review_status','VERIFIED_LIMITED_SCOPE',
      'verified_rule_end_to_end_tested',true,'runtime_integration_tested',true,
      'phenotype_prediction_allowed',NOT tx,'genetic_audit_prediction_allowed',true,
      'requires_explicit_genotypes',true,'transmission_only',tx,
      'review_20261220_v98',jsonb_build_object('sources',z->'links','mode',z->>'inh','scope',scope,
        'test','tests/genetics/check-release98.cjs','test_context','DOM, explicit parental genotypes',
        'supersedes_previous_decisions_only_within_scope',true));

    UPDATE public.ob_mutations SET status='VERIFIED',inheritance_mode=z->>'inh',
      sex_linked=(z->>'sex_linked')::boolean,dominance=z->>'dominance',source_id=z->>'source',
      metadata=coalesce(metadata,'{}'::jsonb)||props WHERE id=mid;
    UPDATE public.ob_genetic_rules SET status='VERIFIED',inheritance_mode=z->>'inh',
      sex_linked=(z->>'sex_linked')::boolean,dominance=z->>'dominance',source_id=z->>'source',
      rule_type=CASE WHEN tx THEN 'VARIANT_TRANSMISSION_ONLY' ELSE 'MUTATION_INHERITANCE' END,
      male_rule=z->'male',female_rule=z->'female',offspring_rule=z->'offspring',
      carrier_inference_from_photo=false, lethal=CASE WHEN is_pi THEN false ELSE lethal END,
      metadata=coalesce(metadata,'{}'::jsonb)||props WHERE id=gid;
  END LOOP;
  SELECT string_agg(c.specie||' '||c.mutazione||' ('||coalesce(c.motivo_controllo,'?')||')',', ') INTO unresolved
    FROM public.ob_app_genetic_catalog_v1 c WHERE c.mutation_id=ANY(planned) AND c.previsione_autorizzata IS NOT TRUE;
  IF unresolved IS NOT NULL THEN RAISE EXCEPTION 'Not authorized: %',unresolved; END IF;
  IF cardinality(planned) <> 12 OR
    (SELECT count(DISTINCT mutation_id) FROM public.ob_global_verified_genetic_rules
       WHERE mutation_id=ANY(planned) AND runtime_status='READY') <> 12 THEN
    RAISE EXCEPTION 'Runtime not ready for all twelve models';
  END IF;
  SELECT array_agg(x ORDER BY x) INTO expected_ids FROM unnest(before_ids||planned) AS x;
  SELECT array_agg(mutation_id ORDER BY mutation_id) FILTER (WHERE previsione_autorizzata),
    count(*) FILTER (WHERE mutation_id IS NOT NULL AND stato_catalogo <> 'SUPERSEDED') INTO after_ids,total_active
    FROM public.ob_app_genetic_catalog_v1;
  IF after_ids IS DISTINCT FROM expected_ids OR total_active <> 685 OR
    (SELECT array_agg(mutation_id ORDER BY mutation_id) FROM public.ob_global_genetic_safety_v1 WHERE previsione_autorizzata)
       IS DISTINCT FROM expected_ids THEN
    RAISE EXCEPTION 'Unexpected change to the catalog or permissions';
  END IF;
END $activation$;
SELECT count(*) FILTER (WHERE previsione_autorizzata) AS enabled,
  count(*) FILTER (WHERE mutation_id IS NOT NULL AND stato_catalogo<>'SUPERSEDED') AS active
FROM public.ob_app_genetic_catalog_v1;
