-- Sviluppo. I verbali sono quelli identificati nel blocco 43. Nessun campo di punteggio da aggiornare.
WITH proof AS (SELECT '{"taxon_id":"cefbb72d-3a74-4bdb-8eaf-c38a0702860d","scientific_name":"Acanthis flammea","checked_on":"2026-12-29","scope":"HISTORICAL_MINUTES_ONLY","category_confirmed":false,"standard_confirmed":false,"variants":[{"variant_id":"130ec06b-3fac-4029-a7a2-3139624d416f","name":"Bruno","aliases":[],"note":"La riorganizzazione discussa nel 2018 distingue Bruno da Pastello Bruno. La voce Bruno non fornisce da sola i caratteri cromatici da valutare.","refs":[1]},{"variant_id":"498a1991-235c-47fe-a7f2-130fb008609b","name":"Ancestrale","aliases":[],"note":"Nel 2018 la prima voce riportava il nome della specie senza specificare la mutazione. Per i campionati italiani e regionali il CDF nel 2020 ha distinto due gruppi di sottospecie. La sola dicitura Ancestrale non permette di scegliere fra i due.","refs":[1,2]},{"variant_id":"4d69385a-38f1-4366-8d59-1f23d50fa375","name":"Pastello Bruno","aliases":[],"note":"Il verbale del 2018 distingue questa voce sia da Bruno sia da Pastello Nero-Bruno. Non applicare i caratteri descrittivi delle altre due varietà.","refs":[1]},{"variant_id":"78619e1f-d1af-4ae6-b629-40c377d97a22","name":"Scuro","aliases":["Scuro su base Nero-Bruna"],"note":"Il verbale specifica la base nero-bruna. Segnala che Scuro può mascherare il rosso del petto anche dopo il primo anno. Questa osservazione riguarda il dimorfismo e non individua una penalità.","refs":[1]},{"variant_id":"78a26057-d024-42c8-a2a9-f5de6d2abafa","name":"Pastello Nero-Bruno","aliases":[],"note":"Nel verbale del 2018 il Pastello su base nero-bruna è distinto da Pastello Bruno. La sola parola Pastello lascia aperta la scelta della base.","refs":[1]},{"variant_id":"9c7ae541-78a8-4054-9089-4e74f6dd535f","name":"Altre mutazioni e combinazioni ammesse","aliases":[],"note":"La voce raccoglie più combinazioni. Il nome del gruppo non descrive un fenotipo e non autorizza ogni possibile combinazione per la mostra in corso.","refs":[1]},{"variant_id":"abb9d9bd-445e-47d3-a8d3-4ba41efa9a4e","name":"Perlato","aliases":[],"note":"Nel 2018 la CTN menziona il Perlato tra le varietà per le quali preparare uno standard e tra le categorie proposte. Per ricavarne i caratteri occorre il testo tecnico successivo.","refs":[1]},{"variant_id":"cb903ff9-08ac-401f-9369-4ba8581f0f37","name":"Phaeomelanico","aliases":["Phaeo"],"note":"La CTN nel 2018 distingue il Phaeomelanico dal Perlato e ne cita lo standard tra i lavori da svolgere. Manca qui il testo definitivo per descriverne il piumaggio.","refs":[1]}],"forms":[{"form_id":"b1876545-4df2-4ce6-95c0-77886055773f","name":"Cabaret","scientific_name":"Acanthis flammea cabaret","note":"Nel 2020 il CDF raggruppava cabaret e flammea per il Campionato Italiano e i campionati regionali. Nel verbale tecnico del 2018 il rosso del petto è indicativo del sesso solo dopo il primo anno e con le limitazioni ricordate per Scuro.","refs":[1,2]},{"form_id":"bde2a1ee-3072-42c7-9e00-c075ff5331d1","name":"Exilipes","scientific_name":"Acanthis flammea exilipes","note":"Nel 2020 il CDF raggruppava rostrata, exilipes e hornemanni per il Campionato Italiano e i campionati regionali. Secondo la CTN nel 2018 il rosso del petto non permetteva di distinguere con certezza i sessi in queste forme nemmeno da adulti.","refs":[1,2]},{"form_id":"b8a41970-e543-4c96-bbec-9ce67805e2ad","name":"Flammea","scientific_name":"Acanthis flammea flammea","note":"Nel 2020 il CDF raggruppava cabaret e flammea per il Campionato Italiano e i campionati regionali. Nel verbale tecnico del 2018 il rosso del petto è indicativo del sesso solo dopo il primo anno e con le limitazioni ricordate per Scuro.","refs":[1,2]},{"form_id":"b4175c44-9811-4a49-8bbb-48434468d63f","name":"Hornemanni","scientific_name":"Acanthis flammea hornemanni","note":"Nel 2020 il CDF raggruppava rostrata, exilipes e hornemanni per il Campionato Italiano e i campionati regionali. Secondo la CTN nel 2018 il rosso del petto non permetteva di distinguere con certezza i sessi in queste forme nemmeno da adulti.","refs":[1,2]},{"form_id":"d6885394-4073-45ee-9675-5f2137ee9127","name":"Rostrata","scientific_name":"Acanthis flammea rostrata","note":"Nel 2020 il CDF raggruppava rostrata, exilipes e hornemanni per il Campionato Italiano e i campionati regionali. Secondo la CTN nel 2018 il rosso del petto non permetteva di distinguere con certezza i sessi in queste forme nemmeno da adulti.","refs":[1,2]}]}'::jsonb doc), targets(id,grid,previous_hash) AS (VALUES
('ece7bfe7-6d56-49fc-9ef1-05fc31bc3acb'::uuid,'EFI_STANDARD','d44e1cec2fa0dd9e4c850cf197192a84'),
('0ee00bec-ad97-47a9-a193-0acb91d38305'::uuid,'EFI_WHITE','40ecb2a9b717ab26b61e86b1c9c5536c')
), match AS (
 SELECT j.id,x.grid,p.doc,j.metadata->'foi_italia_organetto_block49' previous,j.metadata#>'{foi_italia_scope_block43,refs}' refs
 FROM targets x JOIN public.ob_judging_sheet_templates j ON j.id=x.id AND j.metadata->>'grid_code'=x.grid
 CROSS JOIN proof p JOIN public.ob_taxa t ON t.id=(p.doc->>'taxon_id')::uuid AND t.active
 WHERE t.id=j.taxon_id AND t.scientific_name=p.doc->>'scientific_name' AND t.group_code='EFI'
 AND j.organization_id='FOI' AND j.is_current AND j.official_sheet AND j.status='VERIFIED'
 AND j.source_id='src:foi:efi:scheda-2026-09-07'
 AND j.metadata#>>'{foi_italia_scope_block43,scope}'='HISTORICAL_MINUTES_ONLY'
 AND md5((j.metadata-'foi_italia_organetto_block49')::text)=x.previous_hash
 AND (SELECT count(*)=CASE x.grid WHEN 'EFI_WHITE' THEN 4 ELSE 5 END AND sum(official_max)=100
   AND count(*) FILTER(WHERE lower(criterion_name)='piumaggio' AND official_max=15)=1
   FROM public.ob_judging_sheet_fields WHERE template_id=j.id)
), variants AS (
 SELECT v.id FROM proof p CROSS JOIN LATERAL jsonb_array_elements(p.doc->'variants') i
 JOIN public.ob_exhibition_variants v ON v.id=(i->>'variant_id')::uuid
   AND v.taxon_id='cefbb72d-3a74-4bdb-8eaf-c38a0702860d' AND v.active AND v.name=i->>'name'
 WHERE length(i->>'note')>40 AND jsonb_typeof(i->'refs')='array'
), forms AS (
 SELECT f.id FROM proof p CROSS JOIN LATERAL jsonb_array_elements(p.doc->'forms') i
 JOIN public.ob_taxon_forms f ON f.id=(i->>'form_id')::uuid AND f.taxon_id='cefbb72d-3a74-4bdb-8eaf-c38a0702860d'
   AND f.name=i->>'name' AND f.scientific_name=i->>'scientific_name' AND f.active
 WHERE length(i->>'note')>40
), guard AS (
 SELECT (SELECT count(*)=2 AND count(DISTINCT refs)=1 AND bool_and(previous IS NULL OR previous=doc) FROM match)
 AND (SELECT count(DISTINCT id)=8 FROM variants) AND (SELECT count(DISTINCT id)=5 FROM forms)
 AND (SELECT count(*)=8 FROM public.ob_exhibition_variants WHERE active AND taxon_id='cefbb72d-3a74-4bdb-8eaf-c38a0702860d')
 AND (SELECT count(*)=5 FROM public.ob_taxon_forms WHERE active AND taxon_id='cefbb72d-3a74-4bdb-8eaf-c38a0702860d')
 AS ok
)
UPDATE public.ob_judging_sheet_templates j
 SET metadata=j.metadata||jsonb_build_object('foi_italia_organetto_block49',x.doc)
 FROM match x CROSS JOIN guard g WHERE j.id=x.id AND g.ok AND x.previous IS NULL
 AND NOT (j.metadata ? 'foi_italia_organetto_block49') AND md5(j.metadata::text)=(SELECT previous_hash FROM targets WHERE id=j.id)
RETURNING j.id,x.grid;
