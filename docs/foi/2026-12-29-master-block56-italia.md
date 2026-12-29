# Blocco 56 · Scheda FOI dal soggetto registrato

Sviluppo, 29 dicembre 2026. [Matrice delle 576 griglie](2026-12-29-block56-griglie.csv) e [risultati dei 25 controlli SQL](2026-12-29-block56-controlli.json). Il collaudo riguarda il codice di Sviluppo con un’esportazione del catalogo e soggetti simulati. Nessun account, allevamento o giudizio reale è stato usato nelle prove.

## Risultati riproducibili

| Verifica | Risultato |
|---|---:|
| Specie con scheda proposta nel caso base | 384 |
| Specie con scelta esplicita fra più schede nel caso base | 74 |
| Razze provate a parte | 40 |
| Griglie correnti FOI aperte dal modulo | 576 |
| Campi con identificativo, posizione, etichetta e massimo verificati | 3.406 |
| Abbinamenti per identificativo confrontati con il testo | 910 |
| Voci Agapornis e Forpus verificate nel modulo | 501 |
| Ricerche dell’interfaccia a 390 e a 1280 pixel | 86 + 86 |

Ogni caso di specie usa il nome di catalogo e il relativo identificativo. Per il canarino domestico viene specificato Canarino di colore. Il caso base non specifica la mutazione. Quando ci sono alternative, si verifica che il pulsante non selezioni da solo la prima, poi si apre ogni griglia nel modulo. L’insieme include le razze e le opzioni per il canto. I 910 casi di confronto riguardano 40 identificativi di razza, 689 di mutazione, 165 di varietà e 16 di forma. Per le forme il test verifica la coerenza della griglia di gruppo, senza dedurne l’esistenza di una scheda autonoma.

I 4.069 campi correnti si dividono fra 3.406 nelle 576 griglie FOI e 663 in 104 altri modelli. Ulteriori 18 modelli correnti senza campi portano a 122 il numero di modelli separati. Restano fuori dal totale corrente 89 campi di versioni precedenti. Il [riscontro SQL](../../tests/foi/block56-soggetti.sql) verifica l’impronta ordinata di tutti i 3.406 campi, compresi nome, massimo e collegamenti a modello e specie. Nessuna scrittura aggiuntiva su Supabase in questo blocco. Il modulo usa i metadati già registrati nei blocchi 50 e 55.

## Cosa cambia per l’allevatore

Il modulo usa una copia dei dati del soggetto per recuperare le denominazioni mancanti dai collegamenti registrati. Un identificativo appartenente a un’altra specie o un nome che identifica una diversa voce di catalogo impedisce la proposta automatica. La varietà espositiva può essere usata in assenza del testo della mutazione. Nessuna anagrafica viene riscritta.

Per Agapornis e Forpus la scheda mostra il riscontro dell’[elenco FOI 2026](https://www.foi.it/standard-ondulati-ed-altri-psittaciformi-2026) anche senza una visita preliminare alla ricerca degli standard. I riferimenti di gara e le 244 sintesi del [blocco 55](2026-12-29-master-block55-italia.md) sono consultabili dal modulo. Per le 71 combinazioni che l’elenco indica come non giudicate viene segnalato il limite delle mostre italiane 2026, escluse le internazionali. Rimane disponibile la trascrizione di una scheda già ricevuta, anche di un’altra stagione. Il modulo conserva i dati storici senza applicare retroattivamente l’avviso. Se la fonte manca non viene attribuita una categoria. Un controllo impedisce al pulsante Home di inserirsi nelle schede aperte al caricamento.

## Limiti e ripetizione

[Prove in Chromium](../../tests/foi/browser-italia.cjs) con [esportazione del catalogo](../../tests/foi/export-italia.sql) e variabile FOI_FORMS per riprodurre il CSV. Verificate anche lettura e modifica simulata di uno storico con un criterio precedente, indisponibilità della fonte, nomi in conflitto e 16 protezioni di salvataggio. I test non coprono l’installazione su un telefono, la sessione autenticata o il salvataggio sul servizio remoto.

Il collaudo tecnico non convalida la fonte. Le 572 scale con massimi riscontrati e le quattro differenze aperte sono distinguibili nell’ultima colonna del CSV. Restano i casi [Bossù Belga, Malinois e le due schede Timbrado](2026-12-28-master-block44-italia.md). Le due copie del [modulo EFI di settembre](2026-12-28-master-block31-italia.md) riportano ancora 15 per il piumaggio. La distinzione fra 119 specie con riferimenti descrittivi e 339 con sola griglia riguarda ciò che è disponibile nel catalogo. Non dimostra l’assenza di altri fascicoli FOI.
