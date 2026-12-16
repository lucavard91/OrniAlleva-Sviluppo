# Genetica e Portatori — Sviluppo 34.18.66

Data: 16 dicembre 2026. Solo Sviluppo. Codice: commit 3864577b7a4ad364ec638435bc2d0c4f9e47bfb2 (nuova sezione), 2ba316e68164d05a759f1c66b75c91fce4866d58 (versione di collaudo). Nessun CSS modificato, registro V21_GENETIC_RULES identico, nessuna modifica Clienti. Cinque schermate interne, ricerca soggetti/portatori per numero RNA anno, select nativi, messaggi di errore espliciti, origine non registrata trattata come incerta, verifica genealogica con conferma e conservazione dei portatori già salvati. 42 script controllati sintatticamente; 18/18 prove funzionali con DOM e backend simulati, incluso calcolo recessivo 50/50, genotipo ignoto, permesso negato e errori di caricamento. Non eseguito collaudo browser/iPhone.

## Causa verificata del blocco su Sviluppo
La vista security_invoker ob_global_genetic_safety_v1 e le sue dipendenze di solo catalogo non erano leggibili da authenticated. In Clienti i grant erano già presenti; non si presume la stessa causa del problema UI. Applicata su Sviluppo la migrazione restore_approved_genetic_catalog_read. Tutte le tabelle coinvolte nel catalogo hanno RLS, nessuna concessione su soggetti o altri dati personali. Le dipendenze di ob_subject_catalog sono solo tabelle globali di catalogo, non soggetti degli allevatori. Nessun SECURITY DEFINER aggiunto.

```sql
grant select on public.ob_global_genetic_safety_v1, public.ob_global_catalog_quality_v1, public.ob_global_genetic_runtime_router, public.ob_global_mutation_runtime_state, public.ob_global_verified_genetic_rules, public.ob_psittaciformi_allelic_mutation_runtime, public.ob_subject_catalog to authenticated;
grant select (id,taxon_id,locus_code,locus_name,inheritance_mode,source_id,status,metadata) on public.ob_allelic_loci to authenticated;
grant select (locus_id,mutation_id,allele_code,status,metadata) on public.ob_allelic_locus_mutations to authenticated;
create policy ob_genetic_catalog_approved_read on public.ob_allelic_loci for select to authenticated using ((select auth.uid()) is not null and case when coalesce(((select auth.jwt())->>'is_anonymous')::boolean,false) then (select public.ob_guest_session_valid()) else exists(select 1 from public.profili_utenti p where p.user_id=(select auth.uid()) and p.attivo is true and p.approvato_at is not null and p.sospeso_at is null) end);
create policy ob_genetic_catalog_approved_read on public.ob_allelic_locus_mutations for select to authenticated using ((select auth.uid()) is not null and case when coalesce(((select auth.jwt())->>'is_anonymous')::boolean,false) then (select public.ob_guest_session_valid()) else exists(select 1 from public.profili_utenti p where p.user_id=(select auth.uid()) and p.attivo is true and p.approvato_at is not null and p.sospeso_at is null) end);
```

Verifica SQL con ruolo authenticated e claim di profilo approvato: 553 autorizzazioni, Bianco Recessivo Canarino presente. Claim di identità non approvata: 0 righe. Anon: SELECT negato. Nessun INSERT/UPDATE concesso su ob_allelic_loci. Nessuna modifica alle formule genetiche, contatore 553/685. Non trasferire indiscriminatamente grant e policy a Clienti: verificare schema e permessi esistenti prima del rilascio.

## Stato release
La versione 34.18.66 è presente nel repository; la pubblicazione HTTP esterna non è risultata verificabile e i controlli workflow/status GitHub non hanno restituito risultati. Aggiorna ora non attivato in questa sessione (release attiva precedente 34.18.65). La verifica sul dispositivo è ancora necessaria.