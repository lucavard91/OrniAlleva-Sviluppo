# Blocchi 32 e 33 · confronto con i moduli italiani

Solo OrniAlleva-Test-Ospiti. Copie dei moduli FOI conservate nell'archivio delle fonti originali, cartella Schede di Giudizio. Controllo incrociato con l'[elenco FOI](https://www.foi.it/schede-di-giudizio) e l'[aggiornamento del 18 maggio 2026](https://www.foi.it/nuove-schede-di-giudizio). Gli hash nelle query identificano le copie confrontate. I nomi dei file d'archivio possono avere spazi o suffissi diversi dall'indice. Nessun confronto binario con il server FOI in tempo reale.

| Blocco | Moduli | Griglie | Campi | Risultato |
|---|---|---:|---:|---|
| 31 | EFI di settembre | 142 | 639 | Scala conforme |
| 32 | Psittacidi G e H, ondulati A–F, colore 2026 | 393 | 2.376 | Scala conforme |
| 33 | 21 lisci e 15 arricciati | 36 | 320 | Scala conforme |
| 33 | Bossù Belga | 1 | 6 | Massimi uguali, coda attribuita diversamente |
| Residuo | Canto | 4 | 65 | Da trattare separatamente |

## Blocco 32

Verifica visiva e testuale di Psittacidi_2022.pdf, delle tre schede 2022 degli ondulati e delle cinque colonne del modulo Canarini_di_Colore_2026.pdf. 360 normali, 22 con ciuffo, 6 alternative per l'ondulato e 5 per i canarini di colore. Gli ordini numerici non consecutivi, a parità di sequenza univoca, sono conservati. La colonna dei bianchi dominanti comprende la voce soffusioni. Il modulo 2026 prevale sulle vecchie tabelle per la sola distribuzione dei punti.

[Scrittura limitata ai metadati](block32-scala.sql) e [test indipendente in lettura](../../tests/foi/block32-scale.sql). Prima 393 corrispondenti e zero annotate, dopo 393 annotate, zero difformi. 16 prove simulate di salvataggio superate.

## Blocco 33

Raffronto delle righe dei 37 moduli con i dati in ordine di visualizzazione. Per i lisci si sono normalizzati spazi e punteggiatura. Per gli arricciati sono stati distinti numeri di riga, misure e punti. Conservata la grafia corretta di “Condizioni generali” per il Padovano. Per il Salentino verificata la scheda 2026. Il nome dell'edizione del testo descrittivo non identifica l'anno della scheda. [Scrittura](block33-scala.sql) e [test](../../tests/foi/block33-scale.sql) su 36 griglie, 320 campi e zero discrepanze di scala. 16 test di salvataggio simulato superati.

### Bossù Belga

Il modulo Bossu_belga_08_2023.pdf, pagina 1, e le norme CFPL aggiornate nel 2023, pagine 71 e 73, assegnano la coda al piumaggio. Il [verbale del 23 settembre 2022](https://www.foi.it/news-documenti-pubblicazioni/verbali/ordine-dei-giudici/verbale-odg-23-settembre-2022.html) e il [resoconto del 19 marzo 2024](https://www.foi.it/verbale-odg-e-ccttnn-del-19-marzo-2024-1083) la associano alle zampe. I punti non cambiano. Non dichiarare superata una delle fonti senza ulteriore chiarimento FOI.

Il collegamento diretto è già occupato da una scheda storica. Il tentativo di assegnarlo alla griglia corrente è stato respinto dal vincolo di unicità. Mantenuto lo storico e registrato un riferimento separato, con nota di divergenza, [nel record corrente](block33-bossu.sql). [Test di collegamento](../../tests/foi/block33-bossu.sql) superato. Nessuna modifica delle schede compilate.

Le annotazioni attestano il confronto dei campi, senza convalidare mutazioni, appartenenza delle specie, categorie o descrizioni. Genetica, AI, Clienti e numero di release invariati.
