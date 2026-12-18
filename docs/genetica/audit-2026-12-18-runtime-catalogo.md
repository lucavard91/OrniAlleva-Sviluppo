# Master 100 — riconciliazione runtime/catalogo, 18 dicembre 2026

Base: V34.18.89 (d8c5fa76ab3368f140dbd854118a1e8f207e67e1). Il commit successivo relativo alle email non è stato modificato.

## Conteggio effettivo su Supabase Sviluppo
- 710 righe in ob_mutations, di cui 25 SUPERSEDED (conservate per riferimenti storici).
- 685 associazioni attive; 570 con previsione_autorizzata=true; 115 residue.
- 60 ereditarietà mancante; 31 catalogo da validare; 14 test non validato; 8 revisione obbligatoria; 2 motore non pronto.
- Il riepilogo runtime riporta 590 READY: 20 sono tecnicamente instradabili, ma non autorizzate nella vista applicativa. READY non equivale a collaudo né prova genetica specifica.

## Blocco tecnico: 20 READY non autorizzate
| Specie | Mutazione | Motivo effettivo |
|---|---|---|
| Agapornis fischeri | Grigio | Test non validato; possibile sinonimo Slaty, audit precedente |
| Agapornis personatus | Cannella | Test non validato; identità della linea non risolta |
| Agapornis roseicollis | Ciuffato | Revisione obbligatoria; multifattorialità possibile |
| Agapornis roseicollis | Occhi Rossi | Revisione obbligatoria; fenotipo non identifica il locus |
| Agapornis roseicollis | Quartz | Revisione obbligatoria; possibile allelismo/sinonimo |
| Agapornis roseicollis | Snowy | Revisione obbligatoria; prova specifica insufficiente |
| Agapornis roseicollis | Violet Tipo 2 | Revisione obbligatoria; identità non risolta |
| Forpus coelestis | Viola | Test non validato; NBvV 2024 indica non ancora presente |
| Forpus conspicillatus | Blu | Test non validato; fonte generica MUTAVI da verificare per la specie |
| Forpus conspicillatus | Fattore Scuro | Test non validato; fonte generica MUTAVI |
| Forpus conspicillatus | Ino | Test non validato; fonte generica MUTAVI |
| Forpus passerinus | Blu | Test non validato; fonte generica MUTAVI |
| Forpus passerinus | Fallow | Test non validato; identità della linea da verificare |
| Forpus passerinus | Fattore Scuro | Test non validato; fonte generica MUTAVI |
| Forpus passerinus | Ino | Test non validato; fonte generica MUTAVI |
| Forpus xanthopterygius | Fattore Scuro | Test non validato; fonte generica MUTAVI |
| Forpus xanthopterygius | Ino | Test non validato; fonte generica MUTAVI |
| Neophema elegans | Opalino | Test non validato; assente dall'elenco specifico del gruppo di studio |
| Neophema splendida | Fattore Scuro | Test non validato; gruppo di studio distingue fattore scuro e viola e segnala incertezza sulla presenza |
| Neopsephotus bourkii | Faded | Revisione obbligatoria; fonti discordanti già registrate |

## Riscontri e candidati ulteriori
- Neophema elegans: l'elenco specifico del gruppo di studio non comprende Opalino, Blu, Turchese o Pallid. L'assenza non dimostra inesistenza; non promuovere automaticamente. Viola: il gruppo riporta un'unica esperienza possibile, non conferma conclusiva. https://www.neophemastudiegroep.com/de-neophemasoorten/elegantparkiet ; https://www.neophemastudiegroep.com/info/vederstructuur-mutaties
- Neophema splendida: il medesimo gruppo descrive ereditarietà incompletamente dominante del fattore scuro in generale ma dubita della presenza della linea nella specie in Europa. Non confondere con Violet. https://www.neophemastudiegroep.com/info/vederstructuur-mutaties
- Forpus coelestis: NBvV 2024 p.4 indica Violet non ancora presente (testo indicizzato; nessuna nuova attestazione di segregazione). https://www.nbvv.nl/wp-content/uploads/forpus-coelestis-2008-2024.pdf
- Neopsephotus bourkii Faded: il riferimento NBvV elenca il nome nella tabella generale; il database registra già un conflitto con Fürst 2011. Nessuna nuova risoluzione della linea. https://www.nbvv.nl/wp-content/uploads/Bourkeparkiet-2015-2025.pdf ; https://v-assets.cdnsw.com/fs/Root/crcdn-thesepsittacides.pdf
- Psittacula eupatria Ino: NeorniLab 24/03/2026 conferma varianti recessive Z-linked, con alleli distinti e limiti per eterozigoti composti. La voce canonica Ino Sesso-Legato è già autorizzata; non conteggiare una nuova associazione senza verificare lo storico. https://www.neornilab.be/blog/sl-ino-lutino-psittacula-eupatria-krameri
- Platycercus elegans Opalino: la rivista Les Oiseaux du Monde n.397 maggio 2022 attribuisce esplicitamente Opalino a eximius e icterotis, non lo elenca per Pennant. Non estendere la regola generale KBOF a questa specie senza evidenza specifica. https://fliphtml5.com/kpne/xbik/22_05_ODM_NSL/ ; https://www.kbof.be/uploads/Standaardeisen/Internationale_standaard_Rosellas_-_versie_KBOF_2013.pdf
- PDF: tentativi screenshot KBOF/NBvV falliti; non considerare le immagini verificate.

## Esito
Audit strutturale e ricerca mirata, non collaudo end-to-end. Nessuna nuova abilitazione, nessun cambio dei flag, nessuna nuova versione applicativa. Nessuna modifica a Clienti. Non utilizzare il conteggio READY come percentuale di completamento.
