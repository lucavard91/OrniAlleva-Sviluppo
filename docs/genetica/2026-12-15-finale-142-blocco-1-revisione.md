# Genetica finale 142 — blocco 1, revisione parziale del 15 dicembre 2026

Solo Sviluppo. Nessuna modifica applicativa, CSS, patch o pubblicazione Clienti.

## Esito

13 associazioni con nuova nota di revisione salvata in Supabase (`ob_mutations.metadata.review_20261215_final142_block1`). Nessuna nuova autorizzazione al calcolo: 543/685 abilitate, 142 residue. I test matematici non costituiscono da soli una verifica biologica o un collaudo UI.

| Associazione | Esito |
|---|---|
| Roseicollis Jasp | AGASSCOM associa Jasp a Jade e Marbled X; Van der Zwan et al. (2019), p. 17, descrive Jade nella specie come autosomica recessiva su dati di allevamento. Motore AUTOSOMAL_RECESSIVE_V2 pronto, funzione SQL ob_recessive_cross_v1 verificata 9/9. Da completare il test specifico nel flusso app; nessuna attivazione. |
| Canarino Mogano | Opale e Mogano condividono la variante MLPH, possibili loci modificatori; non dedurre percentuali del fenotipo. |
| Roseicollis Pezzato Progressivo | Classificazioni di trasmissione non concordanti. |
| Fischeri Limone | Nomenclatura e identità del locus da riconciliare. |
| Fischeri Ciuffato | Sigla e locus ambigui. |
| Lilianae Ciuffato | Fattore transgenico nella fonte; presenza e corrispondenza da confermare. |
| Lilianae Pale | Simbolo e identità della variante non risolti. |
| Roseicollis Occhi Rossi | Fenotipo non identifica un locus. |
| Roseicollis Quartz | Distinzione dal Marbled da confermare. |
| Roseicollis Rubino | Locus distinto o combinazione da chiarire. |
| Roseicollis Snowy | Identità rispetto ad altri fenotipi da verificare. |
| Roseicollis Suffusione Rossa | Distinzione da alterazioni non genetiche da verificare. |
| Roseicollis Violet Tipo 2 | Distinzione genetica rispetto a Viola da confermare. |

## Fonti
- https://agasscom.org/site/en/standards-and-nomenclatures/original-mutations/group-1-agapornis-roseicollis/
- https://agasscom.org/site/en/standards-and-nomenclatures/original-mutations/group-3-agapornis-fischeri/
- https://agasscom.org/site/en/standards-and-nomenclatures/original-mutations/group-5-agapornis-lilianae/
- https://doi.org/10.2989/00306525.2018.1540446 (testo del PDF consultato; rendering pagina non disponibile)
- https://doi.org/10.1111/age.13331
- https://www.omia.org/OMIA001445/9135/
- https://aviculturist.org/birds/rosy-faced-lovebird/how-the-colour-genetics-work (sintesi indicizzata; apertura non disponibile)

## Test SQL
Tutti e nove gli incroci tra AA, Aa, aa confrontati con le attese mendeliane: 9/9. Non è stato svolto un test end-to-end UI. Nessun aggiornamento versione.
