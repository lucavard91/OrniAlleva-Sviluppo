# Audit della ricerca Standard FOI – 26 dicembre 2026

Sviluppo 34.18.111. Verifica del codice JS con dati catalogo reali e adattatore DOM minimale; helper etichette mockati, non è un test nel browser. Modalità EXACT indica corrispondenza della denominazione, non completezza descrittiva. RELATED indica documento correlato, FALLBACK riferimento generale, NONE nessun risultato. Nessuna modifica all'AI. Prima verifica: 4 ricerche Ciuffolotto senza risultati per rank SPECIES maiuscolo; corretto confronto case-insensitive e ripetuti i test.

## Esito finale
{
  "modes": {
    "FALLBACK": 107,
    "RELATED": 42,
    "EXACT": 16
  },
  "wrong": [],
  "regression": {
    "n": 18,
    "passed": 18
  },
  "generalTaxa": {
    "n": 458,
    "withOwn": 103,
    "withoutOwn": 355,
    "wrong": 0
  }
}

## Dettaglio delle varietà

| Specie | Varietà | Modalità | Documenti | Taxon errato |
|---|---|---|---:|---:|
| Cardinalino del Venezuela | Pastello | FALLBACK | 1 | 0 |
| Lucherino europeo | Pastello | FALLBACK | 1 | 0 |
| Cardellino | Mascherato | FALLBACK | 1 | 0 |
| Verdone | Ambra | FALLBACK | 1 | 0 |
| Amadina testa rossa | Ancestrale | FALLBACK | 1 | 0 |
| Diamante di Gould | Blu | RELATED | 1 | 0 |
| Diamante di Gould | Blu Pastello S.F. | FALLBACK | 1 | 0 |
| Diamante di Gould | Blu Pastello | FALLBACK | 1 | 0 |
| Diamante di Gould | Blu Petto Bianco | FALLBACK | 1 | 0 |
| Verdone | Diluito D.F. | FALLBACK | 1 | 0 |
| Ciuffolotto | Ancestrale | FALLBACK | 1 | 0 |
| Ciuffolotto | Bruno | RELATED | 1 | 0 |
| Ciuffolotto | Pastello | RELATED | 1 | 0 |
| Diamante di Gould | Ancestrale | FALLBACK | 1 | 0 |
| Diamante di Gould | Petto Bianco | RELATED | 1 | 0 |
| Diamante Codalunga | Topazio | RELATED | 1 | 0 |
| Diamante Codalunga | Grigio | RELATED | 1 | 0 |
| Passero del Giappone | Rossobruno | FALLBACK | 1 | 0 |
| Passero del Giappone | Rossogrigio | FALLBACK | 1 | 0 |
| Passero del Giappone | Perla Grigio | FALLBACK | 1 | 0 |
| Passero del Giappone | Perla Bruno | FALLBACK | 1 | 0 |
| Passero del Giappone | Moka Bruno Ali chiare | FALLBACK | 1 | 0 |
| Passero del Giappone | Ino | RELATED | 1 | 0 |
| Diamante Codalunga | Altre varietà | FALLBACK | 1 | 0 |
| Diamante Codalunga | Ancestrale | FALLBACK | 1 | 0 |
| Diamante Codalunga | Ino | RELATED | 1 | 0 |
| Diamante Codalunga | Feo | FALLBACK | 1 | 0 |
| Tortora dal collare africana | Onice | EXACT | 1 | 0 |
| Diamante Codalunga | Bruno | RELATED | 1 | 0 |
| Diamante di Gould | Blu Petto Bianco Pastello S.F. | FALLBACK | 1 | 0 |
| Diamante di Gould | Pastello S.F. | FALLBACK | 1 | 0 |
| Diamante di Gould | Petto Bianco Pastello S.F. | FALLBACK | 1 | 0 |
| Diamante di Gould | Blu Petto Bianco Pastello | FALLBACK | 1 | 0 |
| Diamante di Gould | Pastello | RELATED | 1 | 0 |
| Diamante di Gould | Petto Bianco Pastello | FALLBACK | 1 | 0 |
| Tortora diamantina | Classico | RELATED | 1 | 0 |
| Diamante di Bichenow | Ancestrale | RELATED | 1 | 0 |
| Carpodaco messicano | Torba | RELATED | 1 | 0 |
| Carpodaco messicano | Ancestrale | RELATED | 1 | 0 |
| Carpodaco messicano | Opale | RELATED | 1 | 0 |
| Carpodaco messicano | Feomelanico | RELATED | 1 | 0 |
| Carpodaco messicano | Grigio | RELATED | 1 | 0 |
| Lucherino testa nera | Diluito | RELATED | 1 | 0 |
| Lucherino testa nera | Topazio | RELATED | 1 | 0 |
| Lucherino testa nera | Classico | FALLBACK | 1 | 0 |
| Diamante Mandarino | Charcoal Grigio Mascherato | EXACT | 1 | 0 |
| Diamante Mandarino | Charcoal Grigio Guancia Nera | EXACT | 1 | 0 |
| Tortora dal collare africana | Ino | EXACT | 1 | 0 |
| Tortora dal collare africana | Feo | EXACT | 1 | 0 |
| Tortora dal collare africana | Albino | EXACT | 1 | 0 |
| Tortora dal collare africana | Agata | EXACT | 1 | 0 |
| Tortora dal collare africana | Diluito | EXACT | 1 | 0 |
| Diamante Mandarino | Charcoal Grigio Diluito | EXACT | 1 | 0 |
| Diamante Mandarino | Charcoal Grigio Dorso Chiaro | EXACT | 1 | 0 |
| Diamante Mandarino | Charcoal Bruno Dorso Chiaro | EXACT | 1 | 0 |
| Diamante Mandarino | Charcoal Bruno Mascherato | EXACT | 1 | 0 |
| Diamante Mandarino | Charcoal Bruno | EXACT | 1 | 0 |
| Diamante Mandarino | Charcoal Grigio | EXACT | 1 | 0 |
| Diamante di Gould | Testa nera | FALLBACK | 1 | 0 |
| Canarino | Phaeo intenso rosso avorio maschio | FALLBACK | 41 | 0 |
| Agapornis personatus | Verde oliva | FALLBACK | 1 | 0 |
| Canarino | Isabella jaspe S.F. mosaico rosso avorio maschio | FALLBACK | 41 | 0 |
| Canarino | Isabella jaspe S.F. brinato giallo | FALLBACK | 41 | 0 |
| Agapornis roseicollis | Avorio cobalto | FALLBACK | 1 | 0 |
| Canarino | Isabella jaspe S.F. intenso rosso avorio | FALLBACK | 41 | 0 |
| Agapornis roseicollis | Avorio malva | FALLBACK | 1 | 0 |
| Canarino | Isabella jaspe S.F. mosaico rosso avorio femmina | FALLBACK | 41 | 0 |
| Canarino | Isabella jaspe S.F. mosaico giallo femmina | FALLBACK | 41 | 0 |
| Agapornis nigrigenis | Cobalto viola | FALLBACK | 1 | 0 |
| Diamante di Gould | Blu testa nera | FALLBACK | 1 | 0 |
| Agapornis roseicollis | Avorio blu | FALLBACK | 1 | 0 |
| Lucherino europeo | Avorio | FALLBACK | 1 | 0 |
| Canarino | Isabella jaspe S.F. mosaico giallo maschio | FALLBACK | 41 | 0 |
| Canarino | Isabella jaspe S.F. intenso giallo | FALLBACK | 41 | 0 |
| Agapornis fischeri | Verde scuro | FALLBACK | 1 | 0 |
| Diamante di Gould | Petto bianco testa rossa | FALLBACK | 1 | 0 |
| Canarino | Isabella jaspe S.F. brinato rosso | FALLBACK | 41 | 0 |
| Canarino | Isabella jaspe S.F. brinato giallo avorio | FALLBACK | 41 | 0 |
| Canarino | Isabella jaspe S.F. mosaico rosso femmina | FALLBACK | 41 | 0 |
| Canarino | Isabella jaspe S.F. intenso rosso | FALLBACK | 41 | 0 |
| Agapornis nigrigenis | Verde scuro | FALLBACK | 1 | 0 |
| Diamante di Gould | Petto bianco testa nera | FALLBACK | 1 | 0 |
| Canarino | Isabella jaspe S.F. mosaico giallo avorio femmina | FALLBACK | 41 | 0 |
| Canarino | Isabella jaspe S.F. mosaico giallo avorio maschio | FALLBACK | 41 | 0 |
| Agapornis personatus | Verde scuro | FALLBACK | 1 | 0 |
| Agapornis lilianae | Cobalto viola | FALLBACK | 1 | 0 |
| Lucherino europeo | Altre varietà | FALLBACK | 1 | 0 |
| Diamante di Gould | Testa rossa | FALLBACK | 1 | 0 |
| Agapornis fischeri | Cobalto viola | FALLBACK | 1 | 0 |
| Agapornis nigrigenis | Cobalto | FALLBACK | 1 | 0 |
| Diamante di Gould | Pastello petto bianco testa nera | FALLBACK | 1 | 0 |
| Agapornis nigrigenis | Verde oliva | FALLBACK | 1 | 0 |
| Agapornis lilianae | Cobalto | FALLBACK | 1 | 0 |
| Agapornis nigrigenis | Malva | FALLBACK | 1 | 0 |
| Cardellino | Ancestrale | RELATED | 1 | 0 |
| Diamante di Gould | Petto bianco testa gialla | FALLBACK | 1 | 0 |
| Agapornis lilianae | Verde oliva | FALLBACK | 1 | 0 |
| Diamante di Gould | Blu testa nera petto bianco | FALLBACK | 1 | 0 |
| Agapornis lilianae | Malva | FALLBACK | 1 | 0 |
| Agapornis roseicollis | Verde oliva | FALLBACK | 1 | 0 |
| Agapornis roseicollis | Verde scuro | FALLBACK | 1 | 0 |
| Agapornis personatus | Cobalto viola | FALLBACK | 1 | 0 |
| Cardellino | Agata | RELATED | 1 | 0 |
| Diamante di Gould | Testa gialla | FALLBACK | 1 | 0 |
| Canarino | Isabella jaspe S.F. mosaico rosso maschio | FALLBACK | 41 | 0 |
| Agapornis roseicollis | Avorio cobalto viola | FALLBACK | 1 | 0 |
| Agapornis fischeri | Verde oliva | FALLBACK | 1 | 0 |
| Agapornis fischeri | Cobalto | FALLBACK | 1 | 0 |
| Diamante di Gould | Pastello testa nera | FALLBACK | 1 | 0 |
| Canarino | Phaeo intenso rosso avorio femmina | FALLBACK | 41 | 0 |
| Verdone | Isabella | RELATED | 1 | 0 |
| Canarino | Isabella jaspe S.F. brinato rosso avorio | FALLBACK | 41 | 0 |
| Agapornis personatus | Cobalto | FALLBACK | 1 | 0 |
| Agapornis personatus | Malva | FALLBACK | 1 | 0 |
| Diamante di Gould | Blu testa chiara | FALLBACK | 1 | 0 |
| Agapornis lilianae | Verde scuro | FALLBACK | 1 | 0 |
| Diamante di Gould | Blu testa chiara petto bianco | FALLBACK | 1 | 0 |
| Canarino | Isabella jaspe S.F. intenso giallo avorio | FALLBACK | 41 | 0 |
| Agapornis fischeri | Malva | FALLBACK | 1 | 0 |
| Cardinalino del Venezuela | Ancestrale | FALLBACK | 1 | 0 |
| Cardinalino del Venezuela | Bruno | RELATED | 1 | 0 |
| Cardinalino del Venezuela | Pastello-Bruno | FALLBACK | 1 | 0 |
| Cardinalino del Venezuela | Diluito S.F. | FALLBACK | 1 | 0 |
| Cardinalino del Venezuela | Diluito D.F. | FALLBACK | 1 | 0 |
| Cardinalino del Venezuela | Topazio | RELATED | 1 | 0 |
| Lucherino europeo | Ancestrale | FALLBACK | 1 | 0 |
| Lucherino europeo | Bruno | FALLBACK | 1 | 0 |
| Lucherino europeo | Pastello-Bruno | FALLBACK | 1 | 0 |
| Lucherino europeo | Diluito S.F. | FALLBACK | 1 | 0 |
| Lucherino europeo | Diluito D.F. | FALLBACK | 1 | 0 |
| Cardellino | Albino | RELATED | 1 | 0 |
| Cardellino | Bruno | RELATED | 1 | 0 |
| Cardellino | Giallo | RELATED | 1 | 0 |
| Cardellino | Isabella | RELATED | 1 | 0 |
| Cardellino | Lutino | RELATED | 1 | 0 |
| Cardellino | Opale | RELATED | 1 | 0 |
| Cardellino | Pastello | RELATED | 1 | 0 |
| Cardellino | Satiné | RELATED | 1 | 0 |
| Cardellino | Testa Bianca | RELATED | 1 | 0 |
| Verdone | Ancestrale | RELATED | 1 | 0 |
| Verdone | Bruno | RELATED | 1 | 0 |
| Verdone | Diluito S.F. | FALLBACK | 1 | 0 |
| Verdone | Lutino | RELATED | 1 | 0 |
| Verdone | Pastello | RELATED | 1 | 0 |
| Verdone | Satiné | RELATED | 1 | 0 |
| Ciuffolotto | Pastello Bruno | FALLBACK | 1 | 0 |
| Organetto | Ancestrale | RELATED | 1 | 0 |
| Organetto | Bruno | RELATED | 1 | 0 |
| Organetto | Pastello Bruno | FALLBACK | 1 | 0 |
| Organetto | Pastello Nero-Bruno | FALLBACK | 1 | 0 |
| Organetto | Perlato | FALLBACK | 1 | 0 |
| Organetto | Phaeomelanico | FALLBACK | 1 | 0 |
| Organetto | Scuro | RELATED | 1 | 0 |
| Passero del Giappone | Rosso Grigio Pastello | FALLBACK | 1 | 0 |
| Passero del Giappone | Rosso Grigio Ali chiare | FALLBACK | 1 | 0 |
| Passero del Giappone | Rosso Bruno Ali chiare | FALLBACK | 1 | 0 |
| Passero del Giappone | Moka Grigio Pastello | FALLBACK | 1 | 0 |
| Passero del Giappone | Rosso Bruno Pastello | FALLBACK | 1 | 0 |
| Passero del Giappone | Ino Grigio | FALLBACK | 1 | 0 |
| Passero del Giappone | Moka Grigio Ali chiare | FALLBACK | 1 | 0 |
| Lucherino testa nera | Altre mutazioni e combinazioni ammesse | FALLBACK | 1 | 0 |
| Verdone | Mascherato | RELATED | 1 | 0 |
| Organetto | Altre mutazioni e combinazioni ammesse | FALLBACK | 1 | 0 |
| Tortora dal collare africana | Testa Bianca – Eumelanica | EXACT | 1 | 0 |
| Tortora dal collare africana | Picchiettato | EXACT | 1 | 0 |
