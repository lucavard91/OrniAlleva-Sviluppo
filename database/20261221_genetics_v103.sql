-- Sviluppo 34.18.103. Apply 20261221_transmission_v103_view.sql first.
-- A single guarded transaction. Retain the previous reviews in metadata.
DO $activation$
DECLARE
  z jsonb; mid uuid; gid uuid; old_m text; old_g text; props jsonb;
  tx boolean; engine text; scope text; link text; tx_count int := 0;
  planned uuid[] := '{}'; before_ids uuid[]; after_ids uuid[]; expected_ids uuid[];
  reviewed uuid[] := '{}'; classified uuid[] := '{}';
  unresolved text; total_active int;
BEGIN
  SELECT array_agg(mutation_id ORDER BY mutation_id) INTO before_ids
    FROM public.ob_app_genetic_catalog_v1 WHERE previsione_autorizzata;
  IF cardinality(before_ids) IS DISTINCT FROM 613 THEN RAISE EXCEPTION 'Catalog baseline changed'; END IF;

  FOR z IN SELECT value FROM jsonb_array_elements($data$[
  {
    "species": "Agapornis roseicollis",
    "common_name": "Agapornis roseicollis",
    "mutation": "Blu",
    "source": "SRC_OA_20261221_V103_AGAPORNIS_ROSEICOLLIS_BLU",
    "citation": "AGASSCOM, gruppo 1, Blue b e standard del Roseicollis",
    "links": [
      "https://agasscom.org/site/en/standards-and-nomenclatures/original-mutations/group-1-agapornis-roseicollis/",
      "https://aviculturist.org/birds/rosy-faced-lovebird/mutations/blue",
      "https://www.nbvv.nl/wp-content/uploads/Agapornis-roseicollis-deel-1-2008-2024-1.pdf#page=20"
    ],
    "inh": "AUTOSOMAL_TRANSMISSION_ONLY",
    "dominance": null,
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
      "engine": "AUTOSOMAL_TRANSMISSION_ONLY_V1",
      "scope": "Il blu da mostra può derivare dalla selezione del Turchese. Questo modello riguarda solo l’allele b della tabella AGASSCOM, la cui presenza nella specie è discussa. Per Aqua o Turchese scegli la rispettiva regola. Solo copie ereditate, senza previsione del colore.",
      "scope_label": "Blu (b)",
      "requires_explicit_genotypes": true,
      "excluded_parent_traits": [
        "aqua",
        "turchese",
        "turquoise",
        "parblue",
        "avorio"
      ],
      "transmission_only": true,
      "lineage_confirmation": "Confermo l’allele b identificato separatamente da Aqua e Turchese, senza altri alleli della serie.",
      "phenotype_inference": false,
      "carrier_inference": false,
      "dose_labels": {
        "AA": "Nessuna copia della variante Blu (b)",
        "Aa": "Una copia della variante Blu (b)",
        "aa": "Due copie della variante Blu (b)"
      }
    },
    "prior_mutation_md5": "93ac0f09651c7b161ca71a9124adf8ca",
    "prior_rule_md5": "ef40c1770faff578a2edb02d0bf496b3"
  },
  {
    "species": "Amadina fasciata",
    "common_name": "Amadina fasciata",
    "mutation": "Grigio",
    "source": "SRC_OA_20261221_V103_AMADINA_FASCIATA_GRIGIO",
    "citation": "NBvV, tabella delle mutazioni, Bandvink, nota 3",
    "links": [
      "https://www.nbvv.nl/wp-content/uploads/Gedomesticeerde-Afr-en-Azi-prachtvinken-mutatiebestand-2007-2024-1.pdf#page=4",
      "https://www.nbvv.nl/wp-content/uploads/Afrikaanse-Prachtvinken-en-Crithagra-soorten-2019-2025.pdf#page=9"
    ],
    "inh": "AUTOSOMAL_TRANSMISSION_ONLY",
    "dominance": null,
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
      "engine": "AUTOSOMAL_TRANSMISSION_ONLY_V1",
      "scope": "La NBvV descrive un modello recessivo ma segnala che la mutazione Grigio è ancora incerta. Un soggetto grigiastro, un Opale o una selezione di colore non dimostrano la presenza del fattore. Solo copie ereditate, senza previsione del colore.",
      "scope_label": "Grigio",
      "requires_explicit_genotypes": true,
      "excluded_parent_traits": [
        "opale",
        "opaal",
        "opal",
        "isabel"
      ],
      "transmission_only": true,
      "lineage_confirmation": "Confermo un singolo fattore Grigio autosomico documentato nella linea, distinto da Opale.",
      "phenotype_inference": false,
      "carrier_inference": false,
      "dose_labels": {
        "AA": "Nessuna copia della variante Grigio",
        "Aa": "Una copia della variante Grigio",
        "aa": "Due copie della variante Grigio"
      }
    },
    "prior_mutation_md5": "ac3fa312227278147edf16525a74a020",
    "prior_rule_md5": "e8cd732a573a92b7494870a83e7d19c1"
  },
  {
    "species": "Amazona auropalliata",
    "common_name": "Amazzone nuca gialla",
    "mutation": "Cinnamon-like",
    "source": "SRC_OA_20261221_V103_AMAZONA_AUROPALLIATA_CINNAMON_LIKE",
    "citation": "DNA Lab, Yellow-naped Amazon, Cinnamon Like",
    "links": [
      "https://dnalab.co.il/en/product-tag/cinnamon-like/",
      "https://dnalab.co.il/en/product/yellow-naped-amazon/"
    ],
    "inh": "DOCUMENTED_MARKER_TRANSMISSION",
    "dominance": null,
    "sex_linked": null,
    "male": {
      "allowed": [
        "AA",
        "Aa",
        "aa",
        "ZZ",
        "ZmZ",
        "ZmZm"
      ],
      "genotype_required": true,
      "photo_carrier_inference": false
    },
    "female": {
      "allowed": [
        "AA",
        "Aa",
        "aa",
        "ZW",
        "ZmW"
      ],
      "genotype_required": true,
      "photo_carrier_inference": false
    },
    "offspring": {
      "engine": "MARKER_TRANSMISSION_BY_REPORT_V1",
      "scope": "Il laboratorio elenca Cinnamon-like per l’Amazzone nuca gialla. Il nome non indica su quale cromosoma si trovi la variante. Servono due referti che specifichino lo stesso marcatore, la posizione e il numero di copie. Solo copie ereditate, senza previsione del colore.",
      "scope_label": "Cinnamon-like",
      "requires_explicit_genotypes": true,
      "excluded_parent_traits": [
        "cannella",
        "lutino",
        "ibrido"
      ],
      "transmission_only": true,
      "lineage_confirmation": "Confermo lo stesso marcatore Cinnamon-like nei referti di entrambi i genitori, con cromosoma e copie indicati.",
      "phenotype_inference": false,
      "carrier_inference": false,
      "dose_labels": {
        "AA": "Nessuna copia della variante Cinnamon-like",
        "Aa": "Una copia della variante Cinnamon-like",
        "aa": "Due copie della variante Cinnamon-like"
      },
      "concordant_chromosomes_required": true,
      "same_marker_required": true,
      "documented_parental_reports_required": true
    },
    "prior_mutation_md5": "5f8f849b3aba021ab46d9d267cdeff76",
    "prior_rule_md5": "fae3b2923ef4cc3ea421fe36fc190e0a"
  },
  {
    "species": "Amazona auropalliata",
    "common_name": "Amazzone nuca gialla",
    "mutation": "Lutino (NSL Ino)",
    "source": "SRC_OA_20261221_V103_AMAZONA_AUROPALLIATA_LUTINO_NSL_INO",
    "citation": "DNA Lab, Yellow-naped Amazon, Lutino (NSL)",
    "links": [
      "https://dnalab.co.il/en/product-tag/lutino-nsl/",
      "https://dnalab.co.il/en/product/yellow-naped-amazon/"
    ],
    "inh": "AUTOSOMAL_TRANSMISSION_ONLY",
    "dominance": null,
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
      "engine": "AUTOSOMAL_TRANSMISSION_ONLY_V1",
      "scope": "Il laboratorio elenca Lutino NSL. Serve conferma autosomica della stessa variante nei due genitori. Un soggetto giallo o un referto senza numero di copie non consentono il calcolo. Solo copie ereditate, senza previsione del colore.",
      "scope_label": "Lutino NSL",
      "requires_explicit_genotypes": true,
      "excluded_parent_traits": [
        "sesso-legato",
        "ino legato al sesso",
        "cinnamon-like"
      ],
      "transmission_only": true,
      "lineage_confirmation": "Confermo la stessa variante autosomica Lutino NSL e il numero di copie riportato per entrambi i genitori.",
      "phenotype_inference": false,
      "carrier_inference": false,
      "dose_labels": {
        "AA": "Nessuna copia della variante Lutino NSL",
        "Aa": "Una copia della variante Lutino NSL",
        "aa": "Due copie della variante Lutino NSL"
      }
    },
    "prior_mutation_md5": "09f7d50ac4d728a9155386d1453ecaff",
    "prior_rule_md5": "605acadb5aae613bda57e73f954e13cd"
  },
  {
    "species": "Bolborhynchus lineola",
    "common_name": "Bolborhynchus lineola",
    "mutation": "Cannella",
    "source": "SRC_OA_20261221_V103_BOLBORHYNCHUS_LINEOLA_CANNELLA",
    "citation": "Birds Evolution Pro, Lineolated Parrot e Lineolated Parakeet Society",
    "links": [
      "https://www.birdsevolutionpro.com/en/genetic-calculator/bolborhynchus-lineola",
      "https://linniesociety.org/about-linnies/colors/",
      "https://az-agz-farben-genetik.jimdofree.com/katharin-graufl/"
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
      "scope": "Questo modello riguarda solo la linea Cinnamon sul cromosoma Z. In Belgio anche il Grigio Ala veniva chiamato Cannella. Se si tratta di Grigio Ala usa la sua regola. Solo copie ereditate, senza previsione del colore.",
      "scope_label": "Cannella",
      "requires_explicit_genotypes": true,
      "excluded_parent_traits": [
        "grigio ala",
        "greywing",
        "graywing",
        "diluito dominante"
      ],
      "transmission_only": true,
      "lineage_confirmation": "Confermo la variante Cinnamon sul cromosoma Z, distinta dal Grigio Ala.",
      "phenotype_inference": false,
      "carrier_inference": false
    },
    "prior_mutation_md5": "9e88c888e936f4937620109fba4875ef",
    "prior_rule_md5": "3a5db336faa856a5b6aa059d25a24064"
  },
  {
    "species": "Linaria cannabina",
    "common_name": "Fanello",
    "mutation": "Agata",
    "source": "SRC_OA_20261221_V103_LINARIA_CANNABINA_AGATA",
    "citation": "NeorniLab, Linaria cannabina, agate1",
    "links": [
      "https://www.neornilab.be/analyses/linaria-cannabina-common-linnet"
    ],
    "inh": "DOCUMENTED_MARKER_TRANSMISSION",
    "dominance": null,
    "sex_linked": null,
    "male": {
      "allowed": [
        "AA",
        "Aa",
        "aa",
        "ZZ",
        "ZmZ",
        "ZmZm"
      ],
      "genotype_required": true,
      "photo_carrier_inference": false
    },
    "female": {
      "allowed": [
        "AA",
        "Aa",
        "aa",
        "ZW",
        "ZmW"
      ],
      "genotype_required": true,
      "photo_carrier_inference": false
    },
    "offspring": {
      "engine": "MARKER_TRANSMISSION_BY_REPORT_V1",
      "scope": "NeorniLab elenca il test agate1 per il Fanello. La sola dicitura Agata non stabilisce la trasmissione. Usa i dati dei referti, senza applicare la regola del Cardellino o del Canarino. Solo copie ereditate, senza previsione del colore.",
      "scope_label": "Agata (agate1)",
      "requires_explicit_genotypes": true,
      "excluded_parent_traits": [
        "bruno",
        "brown",
        "satiné",
        "isabella"
      ],
      "transmission_only": true,
      "lineage_confirmation": "Confermo due referti per lo stesso marcatore agate1 con cromosoma e copie indicati per ciascun genitore.",
      "phenotype_inference": false,
      "carrier_inference": false,
      "dose_labels": {
        "AA": "Nessuna copia della variante Agata (agate1)",
        "Aa": "Una copia della variante Agata (agate1)",
        "aa": "Due copie della variante Agata (agate1)"
      },
      "concordant_chromosomes_required": true,
      "same_marker_required": true,
      "documented_parental_reports_required": true
    },
    "prior_mutation_md5": "8b60472dc360ee951dd3148d79bcc6e8",
    "prior_rule_md5": "1b1f206663a15fee6b96411b690ec803"
  },
  {
    "species": "Neophema elegans",
    "common_name": "Neophema elegans",
    "mutation": "Viola",
    "source": "SRC_OA_20261221_V103_NEOPHEMA_ELEGANS_VIOLA",
    "citation": "Birds Evolution Pro, Elegant Parrot e Neophema Studiegroep",
    "links": [
      "https://birdsevolutionpro.com/en/genetic-calculator/neophema-elegans",
      "https://www.neophemastudiegroep.com/info/vederstructuur-mutaties",
      "https://www.neophemastudiegroep.com/de-neophemasoorten/elegantparkiet"
    ],
    "inh": "AUTOSOMAL_TRANSMISSION_ONLY",
    "dominance": null,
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
      "engine": "AUTOSOMAL_TRANSMISSION_ONLY_V1",
      "scope": "La linea Viola dell’Elegante non è confermata in modo uniforme nelle fonti. La tinta della fronte e l’intensità del verde non identificano il fattore. Solo copie ereditate, senza previsione del colore.",
      "scope_label": "Viola",
      "requires_explicit_genotypes": true,
      "excluded_parent_traits": [
        "fattore scuro",
        "dark factor",
        "splendida",
        "ibrido"
      ],
      "transmission_only": true,
      "lineage_confirmation": "Confermo il fattore Viola autosomico in una linea documentata di Neophema elegans.",
      "phenotype_inference": false,
      "carrier_inference": false,
      "dose_labels": {
        "AA": "Nessuna copia della variante Viola",
        "Aa": "Una copia della variante Viola",
        "aa": "Due copie della variante Viola"
      }
    },
    "prior_mutation_md5": "0e1602da2be8787451ed67b2c2992d36",
    "prior_rule_md5": "3bc3d3eabc9922530f61570ecf841eee"
  },
  {
    "species": "Neophema petrophila",
    "common_name": "Neophema petrophila",
    "mutation": "Cannella",
    "source": "SRC_OA_20261221_V103_NEOPHEMA_PETROPHILA_CANNELLA",
    "citation": "Birds Evolution Pro, Rock Parrot e Neophema Studiegroep",
    "links": [
      "https://birdsevolutionpro.com/en/genetic-calculator/neophema-petrophila",
      "https://www.neophemastudiegroep.com/de-neophemasoorten/rotsparkiet",
      "https://dokumen.pub/a-guide-to-colour-mutations-and-genetics-in-parrots-9780958726658.html"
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
      "scope": "Il gruppo di studio descrive Cannella e Fallow come probabili. Questa simulazione vale solo per la linea Cinnamon legata allo Z. Gli occhi rossi da soli non permettono di distinguerla da Fallow. Solo copie ereditate, senza previsione del colore.",
      "scope_label": "Cannella",
      "requires_explicit_genotypes": true,
      "excluded_parent_traits": [
        "fallow",
        "isabella",
        "ibrido"
      ],
      "transmission_only": true,
      "lineage_confirmation": "Confermo la linea Cinnamon di Neophema petrophila sul cromosoma Z, distinta da Fallow.",
      "phenotype_inference": false,
      "carrier_inference": false
    },
    "prior_mutation_md5": "20466d29ccecdd4d9e7c4ff73d8780d6",
    "prior_rule_md5": "539e725945c7d099605992664d60824a"
  },
  {
    "species": "Neophema petrophila",
    "common_name": "Neophema petrophila",
    "mutation": "Fallow",
    "source": "SRC_OA_20261221_V103_NEOPHEMA_PETROPHILA_FALLOW",
    "citation": "Birds Evolution Pro, Rock Parrot e Neophema Studiegroep",
    "links": [
      "https://birdsevolutionpro.com/en/genetic-calculator/neophema-petrophila",
      "https://www.neophemastudiegroep.com/de-neophemasoorten/rotsparkiet",
      "https://dokumen.pub/a-guide-to-colour-mutations-and-genetics-in-parrots-9780958726658.html"
    ],
    "inh": "AUTOSOMAL_TRANSMISSION_ONLY",
    "dominance": null,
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
      "engine": "AUTOSOMAL_TRANSMISSION_ONLY_V1",
      "scope": "La presenza di Fallow nel Parrocchetto di roccia resta incerta. Occorre identificare lo stesso fattore autosomico recessivo in entrambi i genitori. Sono escluse le combinazioni tra tipi diversi di Fallow. Solo copie ereditate, senza previsione del colore.",
      "scope_label": "Fallow",
      "requires_explicit_genotypes": true,
      "excluded_parent_traits": [
        "cannella",
        "cinnamon",
        "ibrido"
      ],
      "transmission_only": true,
      "lineage_confirmation": "Confermo una sola variante Fallow autosomica di Neophema petrophila, distinta da Cinnamon.",
      "phenotype_inference": false,
      "carrier_inference": false,
      "dose_labels": {
        "AA": "Nessuna copia della variante Fallow",
        "Aa": "Una copia della variante Fallow",
        "aa": "Due copie della variante Fallow"
      }
    },
    "prior_mutation_md5": "10def29cc082a5aeeb0ec46319f84c34",
    "prior_rule_md5": "a0ded7ca34d14c8c0e196621f2273e91"
  },
  {
    "species": "Platycercus elegans",
    "common_name": "Rosella cremisi",
    "mutation": "Opalino",
    "source": "SRC_OA_20261221_V103_PLATYCERCUS_ELEGANS_OPALINO",
    "citation": "Birds Evolution Pro, Crimson Rosella e NBvV, Pennant rosella",
    "links": [
      "https://www.birdsevolutionpro.com/en/genetic-calculator/platycercus-elegans",
      "https://www.nbvv.nl/wp-content/uploads/rosella-parkieten-2016-2024.pdf#page=23"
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
      "scope": "Il calcolatore di riferimento elenca l’Opalino sullo Z, mentre la NBvV non lo include nell’elenco della Rosella cremisi. Sono esclusi gli ibridi e la Rosella comune. Solo copie ereditate, senza previsione del colore.",
      "scope_label": "Opalino",
      "requires_explicit_genotypes": true,
      "excluded_parent_traits": [
        "eximius",
        "rosella comune",
        "ibrido",
        "ibrida"
      ],
      "transmission_only": true,
      "lineage_confirmation": "Confermo una linea documentata di Platycercus elegans con Opalino legato allo Z.",
      "phenotype_inference": false,
      "carrier_inference": false
    },
    "prior_mutation_md5": "1a8551f019a6a3fc8ed8c0d4870bedf2",
    "prior_rule_md5": "9c0834d496937e710b1f84df740698a2"
  },
  {
    "species": "Cyanoramphus novaezelandiae",
    "common_name": "Kakariki fronte rossa",
    "mutation": "Ino Autosomico",
    "source": "SRC_OA_20261221_V103_CYANORAMPHUS_NOVAEZELANDIAE_INO_AUTOSOMICO",
    "citation": "Birds Evolution Pro, Red-crowned Parakeet e NBvV, Kakariki",
    "links": [
      "https://birdsevolutionpro.com/en/genetic-calculator/cyanoramphus-novaezelandiae",
      "https://www.nbvv.nl/wp-content/uploads/Kakariki-2014-2024-1.pdf#page=9"
    ],
    "inh": "AUTOSOMAL_TRANSMISSION_ONLY",
    "dominance": null,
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
      "engine": "AUTOSOMAL_TRANSMISSION_ONLY_V1",
      "scope": "Il termine Lutino nel Kakariki può descrivere anche una combinazione di Cannella e Fallow. Serve un fattore NSL autonomo già identificato nel fronte rossa. Non vale per Ino legato allo Z. Solo copie ereditate, senza previsione del colore.",
      "scope_label": "Ino autosomico (NSL)",
      "requires_explicit_genotypes": true,
      "excluded_parent_traits": [
        "cannella",
        "cinnamon",
        "fallow",
        "sesso-legato",
        "ino legato al sesso",
        "forbesi",
        "auriceps"
      ],
      "transmission_only": true,
      "lineage_confirmation": "Confermo il singolo fattore Ino autosomico nel fronte rossa, distinto da Ino legato allo Z e da Cannella con Fallow.",
      "phenotype_inference": false,
      "carrier_inference": false,
      "dose_labels": {
        "AA": "Nessuna copia della variante Ino autosomico (NSL)",
        "Aa": "Una copia della variante Ino autosomico (NSL)",
        "aa": "Due copie della variante Ino autosomico (NSL)"
      }
    },
    "prior_mutation_md5": "49a16a32972ca56276af646823636f46",
    "prior_rule_md5": "8cbefd5b8676c5d8975973e810b1e72a"
  },
  {
    "species": "Neophema elegans",
    "common_name": "Neophema elegans",
    "mutation": "Blu",
    "source": "SRC_OA_20261221_V103_NEOPHEMA_ELEGANS_BLU",
    "citation": "Birds Evolution Pro, Elegant Parrot e Neophema Studiegroep",
    "links": [
      "https://birdsevolutionpro.com/en/genetic-calculator/neophema-elegans",
      "https://www.neophemastudiegroep.com/de-neophemasoorten/elegantparkiet"
    ],
    "inh": "AUTOSOMAL_TRANSMISSION_ONLY",
    "dominance": null,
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
      "engine": "AUTOSOMAL_TRANSMISSION_ONLY_V1",
      "scope": "Il gruppo di studio non elenca Blu tra le linee confermate dell’Elegante. Il calcolo presuppone una linea Blu autosomica identificata in Neophema elegans. Restano esclusi Turchese e altri alleli della serie. Solo copie ereditate, senza previsione del colore.",
      "scope_label": "Blu",
      "requires_explicit_genotypes": true,
      "excluded_parent_traits": [
        "turchese",
        "turquoise",
        "aqua",
        "parblue",
        "splendida",
        "ibrido"
      ],
      "transmission_only": true,
      "lineage_confirmation": "Confermo la variante Blu autosomica documentata in Neophema elegans, senza altri alleli della serie.",
      "phenotype_inference": false,
      "carrier_inference": false,
      "dose_labels": {
        "AA": "Nessuna copia della variante Blu",
        "Aa": "Una copia della variante Blu",
        "aa": "Due copie della variante Blu"
      }
    },
    "prior_mutation_md5": "d604561f2e9c0a816421e7d1554df3b7",
    "prior_rule_md5": "3605ed57a936ba1f5779520b5e545b1f"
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
    IF tx THEN
      tx_count := tx_count+1;
      IF engine <> 'Z_TRANSMISSION_ONLY_V1' AND (z->'offspring'->'dose_labels' ?& ARRAY['AA','Aa','aa']) IS NOT TRUE THEN
        RAISE EXCEPTION 'Missing copy counts';
      END IF;
    END IF;
    IF NOT tx OR engine NOT IN ('AUTOSOMAL_TRANSMISSION_ONLY_V1','Z_TRANSMISSION_ONLY_V1','MARKER_TRANSMISSION_BY_REPORT_V1')
      OR z->'offspring'->>'phenotype_inference' IS DISTINCT FROM 'false' OR z->'offspring'->>'carrier_inference' IS DISTINCT FROM 'false'
      THEN RAISE EXCEPTION 'Expected copy counts only'; END IF;
    IF nullif(z->'offspring'->>'lineage_confirmation','') IS NULL OR link IS NULL OR scope IS NULL OR engine IS NULL OR tx IS NULL THEN RAISE EXCEPTION 'Missing documentation'; END IF;
    INSERT INTO public.ob_sources(id,title,url,status,metadata)
    VALUES(z->>'source',z->>'citation',link,'VERIFIED',
       jsonb_build_object('release','34.18.103','supporting_sources',z->'links','scope',scope,
         'transmission_only',tx,'requires_explicit_genotypes',true,'taxon',z->>'species','mutation',z->>'mutation'));

    props := jsonb_build_object(
      'ui_explanation_it',scope,'ui_explanation_source',link,'genetic_calculation_enabled',true,
      'verified_rule_remaining_blocker',null,'genetic_audit_note',scope,
      'calculation_scope','CONDITIONAL_ALLELE_COUNTS_ONLY',
      'verified_scope','Documented genotype transmission arithmetic only',
      'species_occurrence_confirmed',null,'lineage_evidence_required',true,'carrier_inference',false,
      'source_verified',true,'inheritance_verified',false,'inheritance_mode_verified',false,
      'inheritance_rule_verified',false,'specific_runtime_tested',true,'pairing_prediction_allowed',true,
      'offspring_calculation_enabled',true,'offspring_calculation_allowed',true,'genetic_prediction_allowed',true,
      'requires_manual_genetic_review',false,'genetic_engine_validation_pending',false,
      'genetic_validation_required',false,'runtime_specific_test_pending',false,'requires_review',false,
      'calculation_ready',true,'model_template_runtime_regression_pending',false,'carrier_inference_from_photo',false,
      'phase_aware',false,'source_reference',link,'runtime_model',engine,'validated_prediction_scope',scope,
      'runtime_validation_scope',scope,'specific_engine_required',true,'required_engine',engine,
      'previsione_genetica','AUTORIZZATA_AMBITO_LIMITATO','fonte_url',link,'ereditarieta_da_validare',true,
      'genetics_review_state','VERIFIED_CONDITIONAL_COPY_MODEL_ONLY','document_review_status','VERIFIED_CONDITIONAL_COPY_MODEL_ONLY',
      'verified_rule_end_to_end_tested',true,'runtime_integration_tested',true,
      'phenotype_prediction_allowed',NOT tx,'lineage_confirmation_required',true,'genetic_audit_prediction_allowed',true,
      'requires_explicit_genotypes',true,'transmission_only',tx,
      'review_20261221_v103',jsonb_build_object('sources',z->'links','mode',z->>'inh','scope',scope,
        'test','tests/genetics/check-release98.cjs','test_context','DOM, explicit parental genotypes',
        'supersedes_previous_decisions_only_within_scope',true));

    -- Preserve previous attributions and the reason for the original hold.
    UPDATE public.ob_mutations SET status='VERIFIED',inheritance_mode=z->>'inh',
      sex_linked=(z->>'sex_linked')::boolean,dominance=z->>'dominance',source_id=z->>'source',
      metadata=coalesce(metadata,'{}'::jsonb)||props||jsonb_build_object('before_v103',
        jsonb_build_object('status',status,'source_id',source_id,'mode',inheritance_mode,
          'previous_explanation',metadata->'ui_explanation_it','review_note',metadata->'genetic_audit_note',
          'blocker',metadata->'verified_rule_remaining_blocker')) WHERE id=mid;
    UPDATE public.ob_genetic_rules SET status='VERIFIED',inheritance_mode=z->>'inh',
      sex_linked=(z->>'sex_linked')::boolean,dominance=z->>'dominance',source_id=z->>'source',
      rule_type=CASE WHEN tx THEN 'VARIANT_TRANSMISSION_ONLY' ELSE 'MUTATION_INHERITANCE' END,
      male_rule=z->'male',female_rule=z->'female',offspring_rule=z->'offspring',
      carrier_inference_from_photo=false,
      metadata=coalesce(metadata,'{}'::jsonb)||props||jsonb_build_object('before_v103',
        jsonb_build_object('status',status,'source_id',source_id,'mode',inheritance_mode,
          'previous_explanation',metadata->'ui_explanation_it','review_note',metadata->'genetic_audit_note',
          'blocker',metadata->'verified_rule_remaining_blocker')) WHERE id=gid;
  END LOOP;
  -- Explanations and three documented exclusions are separate from the 12 models.
  FOR z IN SELECT value FROM jsonb_array_elements($review$[
  {
    "common": "Forpus conspicillatus",
    "species": "Forpus conspicillatus",
    "name": "Blu",
    "old_m": "e8e9e93d69429d40a1eb19fbf87edc42",
    "old_g": "2fedd9f95fb35c68d23b286c6b35a22b",
    "note": "Per il Forpus dagli occhiali mancano dati di trasmissione per questa variante. Le regole del Forpus coelestis non sono trasferibili automaticamente.",
    "source": "https://www.nbvv.nl/wp-content/uploads/forpus-dwergpapegaaien-overige-soorten-2008-2020-1.pdf",
    "secondary": null,
    "kind": null
  },
  {
    "common": "Forpus conspicillatus",
    "species": "Forpus conspicillatus",
    "name": "Ino",
    "old_m": "f27d84a5731539bc320531ea4bf8e600",
    "old_g": "0a275c3699e49c700884efd905544ff4",
    "note": "Per il Forpus dagli occhiali mancano dati di trasmissione per questa variante. Le regole del Forpus coelestis non sono trasferibili automaticamente.",
    "source": "https://www.nbvv.nl/wp-content/uploads/forpus-dwergpapegaaien-overige-soorten-2008-2020-1.pdf",
    "secondary": null,
    "kind": null
  },
  {
    "common": "Forpus passerinus",
    "species": "Forpus passerinus",
    "name": "Blu",
    "old_m": "0144af296496e4f33a78073d2c75586b",
    "old_g": "127cf225984ceab163da520d3f962dc9",
    "note": "Serve una linea documentata di Forpus passerinus con esiti degli incroci. La segnalazione di Misty e le foto di soggetti chiari non identificano questa variante.",
    "source": "https://www.nbvv.nl/wp-content/uploads/forpus-dwergpapegaaien-overige-soorten-2008-2020-1.pdf",
    "secondary": null,
    "kind": null
  },
  {
    "common": "Forpus passerinus",
    "species": "Forpus passerinus",
    "name": "Fallow",
    "old_m": "4a60592aa2d1b33313f589e2da389546",
    "old_g": "556b3c53c100146d9c0557b384e50745",
    "note": "Serve una linea documentata di Forpus passerinus con esiti degli incroci. La segnalazione di Misty e le foto di soggetti chiari non identificano questa variante.",
    "source": "https://www.nbvv.nl/wp-content/uploads/forpus-dwergpapegaaien-overige-soorten-2008-2020-1.pdf",
    "secondary": null,
    "kind": null
  },
  {
    "common": "Forpus passerinus",
    "species": "Forpus passerinus",
    "name": "Ino",
    "old_m": "cadc300978401f04ca4a7ec798da4842",
    "old_g": "645b7fe2e83da4363db936aff9e406d0",
    "note": "Serve una linea documentata di Forpus passerinus con esiti degli incroci. La segnalazione di Misty e le foto di soggetti chiari non identificano questa variante.",
    "source": "https://www.nbvv.nl/wp-content/uploads/forpus-dwergpapegaaien-overige-soorten-2008-2020-1.pdf",
    "secondary": null,
    "kind": null
  },
  {
    "common": "Forpus xanthopterygius",
    "species": "Forpus xanthopterygius",
    "name": "Fattore Scuro",
    "old_m": "1134ffc72c2891fde938b8eaa3284523",
    "old_g": "fd5dcc9026141657d2e14417b66e639d",
    "note": "Nel Forpus xanthopterygius serve distinguere il fattore Scuro da una tonalità più carica. Manca una serie di incroci con il numero di fattori noto.",
    "source": "https://www.nbvv.nl/wp-content/uploads/forpus-dwergpapegaaien-overige-soorten-2008-2020-1.pdf",
    "secondary": null,
    "kind": null
  },
  {
    "common": "Neophema elegans",
    "species": "Neophema elegans",
    "name": "Opalino",
    "old_m": "15d0d13524a0843769628a82c0285149",
    "old_g": "bcf6c133b82d4a6a302c56d8ebac124e",
    "note": "Per questa variante mancano incroci documentati in Neophema elegans. Le regole di altri Neophema non bastano per prevederne la trasmissione.",
    "source": "https://www.neophemastudiegroep.com/de-neophemasoorten/elegantparkiet",
    "secondary": null,
    "kind": null
  },
  {
    "common": "Neophema elegans",
    "species": "Neophema elegans",
    "name": "Pallid",
    "old_m": "80562bcee40224be38a697c9a90a2894",
    "old_g": "14ecce13e6266a68a2b70ceb8f7df1a1",
    "note": "Per questa variante mancano incroci documentati in Neophema elegans. Le regole di altri Neophema non bastano per prevederne la trasmissione.",
    "source": "https://www.neophemastudiegroep.com/de-neophemasoorten/elegantparkiet",
    "secondary": null,
    "kind": null
  },
  {
    "common": "Neophema elegans",
    "species": "Neophema elegans",
    "name": "Turchese",
    "old_m": "25fbb5b672c5aabde62bf837dbe83205",
    "old_g": "1fa254b0c7d37e16e16fcd43407b71fa",
    "note": "Per questa variante mancano incroci documentati in Neophema elegans. Le regole di altri Neophema non bastano per prevederne la trasmissione.",
    "source": "https://www.neophemastudiegroep.com/de-neophemasoorten/elegantparkiet",
    "secondary": null,
    "kind": null
  },
  {
    "common": "Neophema splendida",
    "species": "Neophema splendida",
    "name": "Fattore Scuro",
    "old_m": "b1c64421c573d7f7b51625e78948dd1a",
    "old_g": "da897ee568688966378cc1f4145cd96f",
    "note": "Nello Splendido un verde più scuro può essere dovuto a Viola. Serve identificare il fattore Scuro separatamente.",
    "source": "https://www.kbof.be/uploads/Standaardeisen/Internationale_standaard_neophema-versie_KBOF_2014.pdf#page=11",
    "secondary": null,
    "kind": null
  },
  {
    "common": "Agapornis canus",
    "species": "Agapornis canus",
    "name": "Ino",
    "old_m": "e39400d3f6ec868aeeccc4ff96df0cdd",
    "old_g": "bb0b2ff4692ca51aedbdb3424cae2ad8",
    "note": "La tabella di Agapornis canus lascia incerta l’ereditarietà di Ino. Occorre identificare la linea prima di scegliere un modello.",
    "source": "https://agasscom.org/site/en/standards-and-nomenclatures/original-mutations/group-8-agapornis-canus/",
    "secondary": null,
    "kind": null
  },
  {
    "common": "Agapornis fischeri",
    "species": "Agapornis fischeri",
    "name": "Antracite",
    "old_m": "25d07e119d7467c068c5183ab9b62f52",
    "old_g": "5827dc78993e159a8385533fcd0c2a56",
    "note": "Manca la conferma di una linea Antracite nel Fischeri. Grigio, Slaty e Scuro hanno regole distinte.",
    "source": "https://agasscom.org/site/en/standards-and-nomenclatures/original-mutations/group-3-agapornis-fischeri/",
    "secondary": null,
    "kind": null
  },
  {
    "common": "Agapornis pullarius",
    "species": "Agapornis pullarius",
    "name": "Misty",
    "old_m": "0daabb30e4af5caed2fe0030a1a0b36b",
    "old_g": "f8d1543f00e60215177e50d42bb5f118",
    "note": "La tabella per Agapornis pullarius non chiarisce come distinguere e trasmettere Misty nella linea in esame.",
    "source": "https://agasscom.org/site/en/standards-and-nomenclatures/original-mutations/group-7-agapornis-pullarius/",
    "secondary": null,
    "kind": null
  },
  {
    "common": "Amadina testa rossa",
    "species": "Amadina erythrocephala",
    "name": "Pastello",
    "old_m": "408b69799601c91edde25bc57a74dc3c",
    "old_g": "55376d726a44979627b5faf95ec94cb5",
    "note": "Manca una regola documentata per Pastello in Amadina erythrocephala. Una colorazione diluita da sola non identifica la variante.",
    "source": "https://birdsevolutionpro.com/en/genetic-calculator/amadina-erythrocephala",
    "secondary": null,
    "kind": null
  },
  {
    "common": "Amazzone ali arancioni",
    "species": "Amazona amazonica",
    "name": "Lutino (NSL Ino)",
    "old_m": "9506b62d0d9dbd493e20947c3e36abb6",
    "old_g": "2dd9d4aeff6e84807d849e7b18a1b097",
    "note": "Per Amazona amazonica il laboratorio segnala una ricerca in corso. L’analisi di un’altra Amazzone non consente di assegnare il genotipo.",
    "source": "https://www.neornilab.be/it/analisi/amazona-amazonica-amazzone-dalle-ali-arancioni",
    "secondary": null,
    "kind": null
  },
  {
    "common": "Cardellino",
    "species": "Carduelis carduelis",
    "name": "Alabastro",
    "old_m": "c8bab5f8e9dd3c5fccc694a1fe89af91",
    "old_g": "c8191c6f698e7850b3d04c0165f4c50f",
    "note": "La descrizione di Alabastro nel Cardellino non stabilisce la trasmissione. Servono incroci reciproci con parentela e risultati registrati.",
    "source": "https://www.eljilgueroparva.es/p/jilguero-alabastro.html",
    "secondary": null,
    "kind": null
  },
  {
    "common": "Diamante di Coloria",
    "species": "Erythrura coloria",
    "name": "Avorio",
    "old_m": "8254f405ca4e950e8b0c98ff218af5f6",
    "old_g": "104f3180d46d84bd35883c5fa5069904",
    "note": "La categoria espositiva del Coloria non stabilisce la trasmissione dell’Avorio. Manca una linea con incroci documentati.",
    "source": "https://www.parrotfinchesclub.com/mutazioni-approvate-foi/",
    "secondary": null,
    "kind": null
  },
  {
    "common": "Diamante Quadricolore",
    "species": "Erythrura prasina",
    "name": "Avorio",
    "old_m": "4cdafe0ec94498ac33146231d97e8aff",
    "old_g": "16ad9d03014666c2bceb88e1cda77023",
    "note": "La descrizione di una forma gialla del Quadricolore non dimostra che si tratti di Avorio. Occorrono identificazione della variante e dati sugli incroci.",
    "source": "https://allevamentoeneaciccarelli.com/altri-estrildidi-2/genere-erythrura/diamante-quadricolore/",
    "secondary": null,
    "kind": null
  },
  {
    "common": "Neophema pulchella",
    "species": "Neophema pulchella",
    "name": "Petto Arancio",
    "old_m": "b3ac966f13d905c057a15c7d78f8ea2e",
    "old_g": "e10c7af185d841461744d3476d3a255c",
    "note": "Serve confermare Petto Arancio nel Neophema pulchella. I dati relativi a Neophema splendida non bastano.",
    "source": "https://www.kbof.be/uploads/Standaardeisen/Internationale_standaard_neophema-versie_KBOF_2014.pdf",
    "secondary": null,
    "kind": null
  },
  {
    "common": "Neopsephotus bourkii",
    "species": "Neopsephotus bourkii",
    "name": "Dun Fallow",
    "old_m": "20183786adc6a43cbf7b8d9dca7dfd4e",
    "old_g": "ab21703f62bcf1e519523e272339d7bb",
    "note": "Per il Bourke bisogna distinguere Dun Fallow da Bronze e Pale Fallow. Manca l’identificazione certa della linea Dun.",
    "source": "https://www.kbof.be/uploads/Standaardeisen/Internationale_standaard_neophema-versie_KBOF_2014.pdf",
    "secondary": null,
    "kind": null
  },
  {
    "common": "Rosella cremisi",
    "species": "Platycercus elegans",
    "name": "Viola",
    "old_m": "496c4beb4cf191fb555d20135119ff9d",
    "old_g": "99a803949efdc560731b09f533e3e421",
    "note": "Nella Rosella cremisi i riflessi violacei non identificano da soli un fattore Viola ereditabile. Servono dati di trasmissione della linea.",
    "source": "https://www.nbvv.nl/wp-content/uploads/rosella-parkieten-2016-2024.pdf",
    "secondary": null,
    "kind": null
  },
  {
    "common": "Rosella comune",
    "species": "Platycercus eximius",
    "name": "Aqua",
    "old_m": "b3e2c8d3ea743f83186683f74cc4a3df",
    "old_g": "a2fc70a71e65c09d5a46844d14b65f98",
    "note": "Una segnalazione generica di Parblue nella Rosella comune non identifica il singolo allele. Occorre distinguere Aqua da Turchese.",
    "source": "https://www.birdsevolutionpro.com/en/genetic-calculator/platycercus-eximius",
    "secondary": null,
    "kind": null
  },
  {
    "common": "Rosella comune",
    "species": "Platycercus eximius",
    "name": "Turchese",
    "old_m": "a3902498a75e11d9bed8a1d4c839a6f8",
    "old_g": "9a6c38516cc8ba2d146ea17e66718696",
    "note": "Una segnalazione generica di Parblue nella Rosella comune non identifica il singolo allele. Occorre distinguere Aqua da Turchese.",
    "source": "https://www.birdsevolutionpro.com/en/genetic-calculator/platycercus-eximius",
    "secondary": null,
    "kind": null
  },
  {
    "common": "Rosella comune",
    "species": "Platycercus eximius",
    "name": "Fallow Bronzo",
    "old_m": "0220e6b5ba31b675b632a21e915463fe",
    "old_g": "c7fa1827cf2142aca3dd5b89ffcead9f",
    "note": "La denominazione Fallow nella Rosella comune non identifica da sola la variante Bronzo. Manca la conferma della linea.",
    "source": "https://www.scribd.com/document/729144177/Livro-A-Guide-to-Rosellas-and-Their-Mutations",
    "secondary": null,
    "kind": null
  },
  {
    "common": "Rosella comune",
    "species": "Platycercus eximius",
    "name": "Viola",
    "old_m": "c14e9339927390c664f7708a938f88bc",
    "old_g": "1e90738d68f74a8e3ed788528cf14473",
    "note": "Serve documentare il fattore Viola in Platycercus eximius separatamente dalle altre specie di rosella e dai riflessi del piumaggio.",
    "source": "https://www.nbvv.nl/wp-content/uploads/rosella-parkieten-2016-2024.pdf",
    "secondary": null,
    "kind": null
  },
  {
    "common": "Parrocchetto Regina",
    "species": "Polytelis anthopeplus",
    "name": "Occhio Nero Giallo",
    "old_m": "53a426e160f021a3f89ca5cf58899df9",
    "old_g": "9fa5eb6d3953dbe9049ab4dc8c1d4885",
    "note": "Occhio Nero Giallo descrive un aspetto compatibile con cause diverse, compreso il doppio fattore Edged. Scegli la variante specifica soltanto se documentata.",
    "source": "https://www.ifauna.cz/okrasne-ptactvo/clanky/r/detail/7366/8161-papousek-horsky-kourovy-polytelis-anthopeplus",
    "secondary": "https://dribbr.app/atlas/species/polytelis-anthopeplus/",
    "kind": "PHENOTYPE_NOT_UNIQUE"
  },
  {
    "common": "Parrocchetto di Barraband",
    "species": "Polytelis swainsonii",
    "name": "Isabel",
    "old_m": "018f095281ad767cdaa791af239658e9",
    "old_g": "9ad4a30634fdd45a763871f13f3d5ed3",
    "note": "Isabel nel Barraband è usato anche per Cannella. Il nome da solo non identifica una seconda mutazione. Usa Cannella solo con linea confermata.",
    "source": "https://birdsevolutionpro.com/en/genetic-calculator/polytelis-swainsonii",
    "secondary": "https://dokumen.pub/a-guide-to-colour-mutations-and-genetics-in-parrots-9780958726658.html",
    "kind": "AMBIGUOUS_LINE_NAME"
  },
  {
    "common": "Pyrrhura molinae",
    "species": "Pyrrhura molinae",
    "name": "Fattore Scuro",
    "old_m": "af7e1be16fa4c22ea2298f93fd6884f4",
    "old_g": "5dec6f12ed84876eab398ab1b6b841d7",
    "note": "Una linea inizialmente ritenuta Scuro è stata identificata come Viola. Per il fattore Scuro occorre la conferma indipendente della linea.",
    "source": "https://www.pyrrhuras.net/en/blog/green-cheecked-conure/new-violet-mutation-in-the-green-cheeked-conure",
    "secondary": null,
    "kind": null
  },
  {
    "common": "Diamante Mandarino",
    "species": "Taeniopygia guttata",
    "name": "Grizzle",
    "old_m": "0df9a8b8eb2247c1228be55f64bbabb1",
    "old_g": "77ee07f97c28cffbb2c60dc305451632",
    "note": "Per Grizzle nel Diamante Mandarino le fonti riportano modelli ereditari discordanti. Manca una regola unica per stimare le percentuali della prole.",
    "source": "https://www.zebrafinch.com/NewZebra/Grizzle.html",
    "secondary": "https://www.birdsevolutionpro.com/en/genetic-calculator/taeniopygia-guttata",
    "kind": "CONFLICTING_INHERITANCE"
  },
  {
    "common": "Kakariki di Forbes",
    "species": "Cyanoramphus forbesi",
    "name": "Blu 1",
    "old_m": "e386e835ab9424988f0d89756a0ac7f3",
    "old_g": "469d2212b7a529c3c9928c5f66095169",
    "note": "La scheda di origine rimanda a Cyanoramphus auriceps. Per il Kakariki di Forbes serve documentazione specifica di Cyanoramphus forbesi. I dati delle due specie restano separati.",
    "source": "https://www.foi.it/download.html?e=pdf&n=CTN_OP_STANDARD_Cyanoramphus_2015#page=1",
    "secondary": "https://dribbr.app/atlas/species/cyanoramphus-forbesi/",
    "kind": null
  },
  {
    "common": "Kakariki di Forbes",
    "species": "Cyanoramphus forbesi",
    "name": "Blu 2",
    "old_m": "a9d3b5280a9687571a0b2a55a3708c43",
    "old_g": "256987f3a7644e1d5da2aacb485daad8",
    "note": "La scheda di origine rimanda a Cyanoramphus auriceps. Per il Kakariki di Forbes serve documentazione specifica di Cyanoramphus forbesi. I dati delle due specie restano separati.",
    "source": "https://www.foi.it/download.html?e=pdf&n=CTN_OP_STANDARD_Cyanoramphus_2015#page=1",
    "secondary": "https://dribbr.app/atlas/species/cyanoramphus-forbesi/",
    "kind": null
  },
  {
    "common": "Kakariki di Forbes",
    "species": "Cyanoramphus forbesi",
    "name": "Chiaro a Occhi Scuri",
    "old_m": "a4b0d3717d984d35c3ba421673fc29b3",
    "old_g": "991f5a4f23bc7218504f74ca0d90ca85",
    "note": "La scheda di origine rimanda a Cyanoramphus auriceps. Per il Kakariki di Forbes serve documentazione specifica di Cyanoramphus forbesi. I dati delle due specie restano separati.",
    "source": "https://www.foi.it/download.html?e=pdf&n=CTN_OP_STANDARD_Cyanoramphus_2015#page=1",
    "secondary": "https://dribbr.app/atlas/species/cyanoramphus-forbesi/",
    "kind": null
  },
  {
    "common": "Kakariki di Forbes",
    "species": "Cyanoramphus forbesi",
    "name": "Cinnamon",
    "old_m": "0808bac01a37841e66062ed15c0b12d2",
    "old_g": "4c3d3485e28755829eaccc89291aee4d",
    "note": "La scheda di origine rimanda a Cyanoramphus auriceps. Per il Kakariki di Forbes serve documentazione specifica di Cyanoramphus forbesi. I dati delle due specie restano separati.",
    "source": "https://www.foi.it/download.html?e=pdf&n=CTN_OP_STANDARD_Cyanoramphus_2015#page=1",
    "secondary": "https://dribbr.app/atlas/species/cyanoramphus-forbesi/",
    "kind": null
  },
  {
    "common": "Kakariki di Forbes",
    "species": "Cyanoramphus forbesi",
    "name": "Edged Dominante",
    "old_m": "8140c0e49459ce1f4377fbebc0c56640",
    "old_g": "022b2f912b9d89bb200b9643b6732955",
    "note": "La scheda di origine rimanda a Cyanoramphus auriceps. Per il Kakariki di Forbes serve documentazione specifica di Cyanoramphus forbesi. I dati delle due specie restano separati.",
    "source": "https://www.foi.it/download.html?e=pdf&n=CTN_OP_STANDARD_Cyanoramphus_2015#page=1",
    "secondary": "https://dribbr.app/atlas/species/cyanoramphus-forbesi/",
    "kind": null
  },
  {
    "common": "Kakariki di Forbes",
    "species": "Cyanoramphus forbesi",
    "name": "Fallow Pallido",
    "old_m": "d114586b465da3239544f93af2d1a901",
    "old_g": "aebaf621ecfc5c45ae01a74cc29e3979",
    "note": "La scheda di origine rimanda a Cyanoramphus auriceps. Per il Kakariki di Forbes serve documentazione specifica di Cyanoramphus forbesi. I dati delle due specie restano separati.",
    "source": "https://www.foi.it/download.html?e=pdf&n=CTN_OP_STANDARD_Cyanoramphus_2015#page=1",
    "secondary": "https://dribbr.app/atlas/species/cyanoramphus-forbesi/",
    "kind": null
  },
  {
    "common": "Kakariki di Forbes",
    "species": "Cyanoramphus forbesi",
    "name": "Ino Autosomico",
    "old_m": "7d9b36747f670d185514423f947df4c5",
    "old_g": "396b66e07df7458d5675c59036cfaf0f",
    "note": "La scheda di origine rimanda a Cyanoramphus auriceps. Per il Kakariki di Forbes serve documentazione specifica di Cyanoramphus forbesi. I dati delle due specie restano separati.",
    "source": "https://www.foi.it/download.html?e=pdf&n=CTN_OP_STANDARD_Cyanoramphus_2015#page=1",
    "secondary": "https://dribbr.app/atlas/species/cyanoramphus-forbesi/",
    "kind": null
  },
  {
    "common": "Kakariki di Forbes",
    "species": "Cyanoramphus forbesi",
    "name": "Ino Sesso-Legato",
    "old_m": "95118f577dae0fcbfc9b224906040ec4",
    "old_g": "8f815140ac4bf73376c948c8ecd0e353",
    "note": "La scheda di origine rimanda a Cyanoramphus auriceps. Per il Kakariki di Forbes serve documentazione specifica di Cyanoramphus forbesi. I dati delle due specie restano separati.",
    "source": "https://www.foi.it/download.html?e=pdf&n=CTN_OP_STANDARD_Cyanoramphus_2015#page=1",
    "secondary": "https://dribbr.app/atlas/species/cyanoramphus-forbesi/",
    "kind": null
  },
  {
    "common": "Kakariki di Forbes",
    "species": "Cyanoramphus forbesi",
    "name": "Pezzato Recessivo",
    "old_m": "7172100ef3c2cfbd0404db102b998332",
    "old_g": "a37ba89a395284d240ad507c23e413f6",
    "note": "La scheda di origine rimanda a Cyanoramphus auriceps. Per il Kakariki di Forbes serve documentazione specifica di Cyanoramphus forbesi. I dati delle due specie restano separati.",
    "source": "https://www.foi.it/download.html?e=pdf&n=CTN_OP_STANDARD_Cyanoramphus_2015#page=1",
    "secondary": "https://dribbr.app/atlas/species/cyanoramphus-forbesi/",
    "kind": null
  },
  {
    "common": "Kakariki di Forbes",
    "species": "Cyanoramphus forbesi",
    "name": "Spangle",
    "old_m": "4c887a1e17fcd54ca2de031af7d4962f",
    "old_g": "a8f6e82dffd375c55d6f1ea03647b26d",
    "note": "La scheda di origine rimanda a Cyanoramphus auriceps. Per il Kakariki di Forbes serve documentazione specifica di Cyanoramphus forbesi. I dati delle due specie restano separati.",
    "source": "https://www.foi.it/download.html?e=pdf&n=CTN_OP_STANDARD_Cyanoramphus_2015#page=1",
    "secondary": "https://dribbr.app/atlas/species/cyanoramphus-forbesi/",
    "kind": null
  },
  {
    "common": "Kakariki di Forbes",
    "species": "Cyanoramphus forbesi",
    "name": "Turchese",
    "old_m": "37f90dca4c4074a359acc366a8d010b8",
    "old_g": "2b7817d6e8c6a02b24edb0f97bd414fd",
    "note": "La scheda di origine rimanda a Cyanoramphus auriceps. Per il Kakariki di Forbes serve documentazione specifica di Cyanoramphus forbesi. I dati delle due specie restano separati.",
    "source": "https://www.foi.it/download.html?e=pdf&n=CTN_OP_STANDARD_Cyanoramphus_2015#page=1",
    "secondary": "https://dribbr.app/atlas/species/cyanoramphus-forbesi/",
    "kind": null
  },
  {
    "common": "Kakariki fronte rossa",
    "species": "Cyanoramphus novaezelandiae",
    "name": "Blu 1",
    "old_m": "b008db6f9a84058ab6a6dae8896510aa",
    "old_g": "4a745612bae7f13ee9cd81e69aef1063",
    "note": "Nel Kakariki fronte rossa i numeri 1 e 2 non identificano con certezza Aqua e Turchese. Scegli solo l’allele documentato nella linea.",
    "source": "https://www.nbvv.nl/wp-content/uploads/Kakariki-2014-2024-1.pdf#page=11",
    "secondary": null,
    "kind": null
  },
  {
    "common": "Kakariki fronte rossa",
    "species": "Cyanoramphus novaezelandiae",
    "name": "Blu 2",
    "old_m": "341f2ddeec8b478c7e4bf7e4e6e92a8e",
    "old_g": "30d024e68566a7e8089ff0e5bb548912",
    "note": "Nel Kakariki fronte rossa i numeri 1 e 2 non identificano con certezza Aqua e Turchese. Scegli solo l’allele documentato nella linea.",
    "source": "https://www.nbvv.nl/wp-content/uploads/Kakariki-2014-2024-1.pdf#page=11",
    "secondary": null,
    "kind": null
  },
  {
    "common": "Parrocchetto monaco",
    "species": "Myiopsitta monachus",
    "name": "Blu 1",
    "old_m": "7efb5c0eee4cd60e2edbbb6196416aa7",
    "old_g": "dfde068e455967d98a94b71067381740",
    "note": "Nel Monaco il numero attribuito a Blu non documenta l’allele. Verifica se si tratta di Blu, Aqua o Turchese.",
    "source": "https://www.quakerparakeets.net/genetic-basics-1",
    "secondary": null,
    "kind": null
  },
  {
    "common": "Parrocchetto monaco",
    "species": "Myiopsitta monachus",
    "name": "Blu 2",
    "old_m": "84154f738a2341e25b6e75e59974e3e2",
    "old_g": "79a3193de7c1d05922304deb36a2bd2f",
    "note": "Nel Monaco il numero attribuito a Blu non documenta l’allele. Verifica se si tratta di Blu, Aqua o Turchese.",
    "source": "https://www.quakerparakeets.net/genetic-basics-1",
    "secondary": null,
    "kind": null
  }
]$review$::jsonb) LOOP
    SELECT m.id, g.id, md5(to_jsonb(m)::text), md5(to_jsonb(g)::text)
      INTO STRICT mid, gid, old_m, old_g
    FROM public.ob_taxa t JOIN public.ob_mutations m ON m.taxon_id=t.id
    JOIN public.ob_genetic_rules g ON g.taxon_id=t.id AND g.mutation_id=m.id
    WHERE t.scientific_name=z->>'species' AND t.common_name=z->>'common' AND m.name=z->>'name'
    FOR UPDATE OF m,g;
    IF old_m IS DISTINCT FROM z->>'old_m' OR old_g IS DISTINCT FROM z->>'old_g'
       OR mid=ANY(before_ids||planned||reviewed) OR nullif(z->>'note','') IS NULL OR nullif(z->>'source','') IS NULL THEN
      RAISE EXCEPTION 'Review target changed: %, %',z->>'species',z->>'name';
    END IF;
    reviewed := array_append(reviewed,mid);
    props := jsonb_build_object('ui_explanation_it',z->>'note','ui_explanation_source',z->>'source',
       'review_20261221_v103',jsonb_build_object('reason_it',z->>'note','source',z->>'source','secondary',z->>'secondary',
         'classification',coalesce(z->>'kind','PENDING'),'calculation_enabled',false,'reviewable',true));
    IF z->>'kind' IS NOT NULL THEN
      classified := array_append(classified,mid);
      props := props||jsonb_build_object(
        'genetic_management_v1',jsonb_build_object('date','2026-12-21','state','NON_CALCOLABILE',
          'reason_it',z->>'note','source',z->>'source','source_secondary',z->>'secondary',
          'evidence_level',z->>'kind','reviewable',true,'calculation_enabled',false),
        'pairing_prediction_allowed',false,'offspring_calculation_enabled',false,'offspring_calculation_allowed',false,
        'genetic_prediction_allowed',false,'genetic_calculation_enabled',false,'phenotype_prediction_allowed',false);
    END IF;
    UPDATE public.ob_mutations SET metadata=coalesce(metadata,'{}'::jsonb)||props||jsonb_build_object('review_before_v103',
      jsonb_build_object('reason_it',metadata->'ui_explanation_it','source',metadata->'ui_explanation_source')) WHERE id=mid;
    UPDATE public.ob_genetic_rules SET metadata=coalesce(metadata,'{}'::jsonb)||props||jsonb_build_object('review_before_v103',
      jsonb_build_object('reason_it',metadata->'ui_explanation_it','source',metadata->'ui_explanation_source')) WHERE id=gid;
  END LOOP;
  IF cardinality(reviewed)<>44 OR cardinality(classified)<>3 OR
     (SELECT count(*) FROM public.ob_app_genetic_catalog_v1 c JOIN public.ob_mutations m ON m.id=c.mutation_id
       WHERE c.stato_catalogo<>'SUPERSEDED' AND NOT c.previsione_autorizzata AND
         m.metadata->'genetic_management_v1'->>'state'='NON_CALCOLABILE' AND
         m.metadata->'genetic_management_v1'->>'calculation_enabled'='false' AND
         nullif(m.metadata->'genetic_management_v1'->>'source','') IS NOT NULL) <> 19 THEN
    RAISE EXCEPTION 'Invalid review membership';
  END IF;
  SELECT string_agg(c.specie||' '||c.mutazione||' ('||coalesce(c.motivo_controllo,'?')||')',', ') INTO unresolved
    FROM public.ob_app_genetic_catalog_v1 c WHERE c.mutation_id=ANY(planned) AND c.previsione_autorizzata IS NOT TRUE;
  IF unresolved IS NOT NULL THEN RAISE EXCEPTION 'Not authorized: %',unresolved; END IF;
  IF tx_count<>12 OR cardinality(planned) <> 12 OR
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
