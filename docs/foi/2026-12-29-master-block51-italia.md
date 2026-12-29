# Blocco 51 · Categorie 2026 per le varietà EFI dell’app

Sviluppo, 29 dicembre 2026. Consultate le [tabelle ufficiali FOI](https://www.foi.it/mostre-ornitologiche-giudici/categorie-a-concorso-2026-campionati-mostre-ornitologiche-mostre-internazionali.html), campionati italiani e regionali pp. 11–13, 16–17 e 25 e mostre ornitologiche pp. 6, 7, 9 e 12. I riferimenti comprendono le sezioni FH, GH e O. [Impronte dei PDF](2026-12-29-originali-concorsi.csv). Non estendere alle mostre internazionali.

[Confronto delle 121 varietà](2026-12-29-block51-efi.csv). Il codice sinistro è Stamm, quello destro è singolo. Le 389 occorrenze rimandano a 189 coppie distinte per tabella. Sono state registrate 63 corrispondenze con voci nominate, 25 voci soggette a condizioni, 16 raggruppamenti e 17 casi per cui il gruppo costituisce solo un riferimento da verificare. La classificazione del riscontro appartiene all’app. Il modulo non decide la categoria di iscrizione.

- Per l’Organetto ancestrale le cinque sottospecie sono collegate alle due righe pertinenti. Nel campionato i singoli Cabaret e Flammea ricadono in GH40, Rostrata, Exilipes e Hornemanni in GH42. Nella mostra ordinaria i singoli ancestrali hanno GH16 e i mutati GH18. Restano distinti i verbali storici del blocco 49. Il campo storico category_confirmed rimane falso perché indica ciò che il solo verbale dimostra.
- Per il Cardellino la dicitura Mascherato compare come ex Eumo. Il riferimento GH83/GH84 non dimostra l’approvazione di un testo descrittivo. Testa Bianca e Giallo hanno una limitazione alla base indicata nel prospetto.
- Per il Diamante di Gould la schermata elenca le alternative in base a sesso, testa e fattore. Per il Diamante Codalunga distingue acuticauda e hecki. Per il Lucherino europeo evidenzia il limite relativo al Diluito. Le voci dubbie come Charcoal, Ambra e Albino del Cardellino restano da accertare.
- La sezione O riporta i limiti relativi a ibridi, pezzati e columbiformi di forma e posizione.

## Scrittura e prove

[Inserimento in Sviluppo](block51-efi.sql) limitato a un nuovo attributo per ciascuna varietà espositiva. Nessun cambio a nome, stato, qualifica di standard, genetica o punteggi. Per 11 voci il vecchio identificativo di provenienza non rinvia a una fonte classificata FOI. È stato preservato come provenienza del nome e non è usato come prova. Le nuove informazioni stagionali provengono dai due PDF federali, con impronte separate.

[Test SQL](../../tests/foi/block51-efi.sql) superato e dati riletti su 121 varietà, 16 specie e 5 sottospecie. Chromium ha controllato le 389 occorrenze nelle schermate delle 121 varietà, le 17 cautele, le cinque selezioni di sottospecie e i casi negativi di identificazione. Conservati i controlli su testi e fonti storiche. Superate le 165 aperture delle varietà, le 501 ricerche OP, le 1.624 ricerche per nome, 120 prove su 390 e 1280 pixel e 16 aperture simulate del modulo. Superati i 16 test di protezione dei salvataggi. La [matrice delle 972 ricerche](2026-12-29-block50-ricerche.csv) è invariata. Test con esportazione del catalogo, senza login o pubblicazione su Clienti.
