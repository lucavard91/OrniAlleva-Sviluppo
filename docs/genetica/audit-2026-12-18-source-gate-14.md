# Master 100 — blocco 14: verifica delle fonti e protezione del calcolo (18/12/2026)

Ambiente: Sviluppo, progetto Supabase OrniAlleva-Test-Ospiti. Base app V34.18.89. Nessuna modifica a Clienti.

## Esito
14 associazioni precedentemente TEST_NON_VALIDATO sono state riesaminate e aggiornate in ob_mutations. I quattro flag prima assenti sono ora espliciti: requires_manual_genetic_review=true, pairing_prediction_allowed=false, specific_runtime_tested=false, offspring_calculation_enabled=false. Il campo master100_20261218_source_gate contiene classificazione, fonte, motivazione italiana e snapshot dei flag precedenti. Non è stata modificata l'ereditarietà, non sono state promosse regole o mutate le griglie FOI.

| Specie | Mutazione | Esito |
|---|---|---|
| Agapornis fischeri | Grigio | Identità non risolta rispetto a Slaty |
| Agapornis personatus | Cannella | Identità non risolta rispetto a terminologia Pastello/Pallid |
| Forpus coelestis | Viola | Presenza non confermata |
| Forpus conspicillatus | Blu | Evidenza specifica insufficiente |
| Forpus conspicillatus | Fattore Scuro | Linea in sviluppo segnalata da Tornatore; segregazione specifica da confermare |
| Forpus conspicillatus | Ino | Evidenza specifica insufficiente |
| Forpus passerinus | Blu | Segnalazione storica, senza segregazione verificata |
| Forpus passerinus | Fallow | Evidenza specifica insufficiente; non confondere con Dilute |
| Forpus passerinus | Fattore Scuro | Fonti discordanti, possibile confusione Misty |
| Forpus passerinus | Ino | Evidenza specifica insufficiente |
| Forpus xanthopterygius | Fattore Scuro | Evidenza specifica insufficiente |
| Forpus xanthopterygius | Ino | Resoconto storico suggerisce SLR, catalogo AR; verificare tassonomia e linea |
| Neophema elegans | Opalino | Presenza non confermata |
| Neophema splendida | Fattore Scuro | Evidenza specifica insufficiente; separare da Violet |

## Riferimenti
- Davide Tornatore, Les Oiseaux du Monde n. 394, febbraio 2022, pp. 22–24: https://fliphtml5.com/kpne/jkdh/22_02_ODM_NSL/ . L'autore riferisce Fattore Scuro in sviluppo in F. conspicillatus, ma esprime dubbi sulla distinzione da Misty in F. passerinus. NSL Ino è attribuito esplicitamente a F. coelestis.
- Resoconto storico ceco: https://forpus.estranky.cz/clanky/mutace/ . Segnala Blu storico in Passerinus e un possibile Lutino sesso-legato in Xanthopterygius.
- https://agasscom.org/site/en/standards-and-nomenclatures/original-mutations/group-3-agapornis-fischeri/
- https://www.abe-international.com/genetics/
- https://www.nbvv.nl/wp-content/uploads/forpus-coelestis-2008-2024.pdf (solo estratto indicizzato; non nuova verifica integrale)
- https://www.neophemastudiegroep.com/mutaties-algemeen/opaline-factor
- https://www.neophemastudiegroep.com/info/vederstructuur-mutaties

## Test di sicurezza SQL eseguito dopo aggiornamento
```sql
select count(*) filter (where c.stato_catalogo<>'SUPERSEDED' and c.mutation_id is not null) as active,
 count(*) filter(where c.previsione_autorizzata) as authorized,
 count(*) filter(where m.metadata ? 'master100_20261218_source_gate') as reviewed,
 count(*) filter(where m.metadata ? 'master100_20261218_source_gate'
 and c.previsione_autorizzata=false and c.motivo_controllo='REVISIONE_OBBLIGATORIA'
 and m.metadata->>'requires_manual_genetic_review'='true'
 and m.metadata->>'pairing_prediction_allowed'='false'
 and m.metadata->>'specific_runtime_tested'='false'
 and m.metadata->>'offspring_calculation_enabled'='false') as safety_checks_passed,
 count(*) filter(where m.metadata ? 'master100_20261218_source_gate' and c.previsione_autorizzata) as incorrectly_enabled
 from ob_app_genetic_catalog_v1 c join ob_mutations m on m.id=c.mutation_id;
```
Risultato reale: active=685, authorized=570, reviewed=14, safety_checks_passed=14, incorrectly_enabled=0. Non è un test end-to-end del motore o di iPhone.

Residui: 60 ereditarietà mancante, 31 catalogo da validare, 22 revisioni obbligatorie, 2 motore non pronto. Totale 115. Nessuna nuova autorizzazione, nessuna nuova versione app.
