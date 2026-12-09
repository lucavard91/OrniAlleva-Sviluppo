CREATE OR REPLACE VIEW public.ob_global_verified_genetic_rules WITH (security_invoker=true) AS
 SELECT g.id AS genetic_rule_id,
    g.taxon_id,
    m.name AS mutation_name,
    g.mutation_id,
    g.inheritance_mode,
    g.sex_linked,
    g.dominance,
    g.lethal,
    g.source_id,
        CASE
            WHEN (g.status <> 'VERIFIED'::text) THEN 'NOT_VERIFIED'::text
            WHEN (g.source_id IS NULL) THEN 'SOURCE_REQUIRED'::text
            WHEN COALESCE(g.carrier_inference_from_photo, false) THEN 'PHOTO_INFERENCE_BLOCKED'::text
            WHEN ((g.inheritance_mode = 'BLUE_LOCUS_ALLELIC'::text) AND (EXISTS ( SELECT 1
               FROM ob_taxa t
              WHERE ((t.id = m.taxon_id) AND (((t.scientific_name = 'Agapornis fischeri'::text) AND (m.name = 'Blu 1'::text)) OR ((t.scientific_name = 'Agapornis fischeri'::text) AND (m.name = 'Blu 2'::text)) OR ((t.scientific_name = 'Agapornis nigrigenis'::text) AND (m.name = 'Blu 1'::text)) OR ((t.scientific_name = 'Agapornis nigrigenis'::text) AND (m.name = 'Blu 2'::text)) OR ((t.scientific_name = 'Melopsittacus undulatus'::text) AND (m.name = 'Faccia Dorata'::text)) OR ((t.scientific_name = 'Melopsittacus undulatus'::text) AND (m.name = 'Faccia Gialla Tipo 1'::text)) OR ((t.scientific_name = 'Melopsittacus undulatus'::text) AND (m.name = 'Faccia Gialla Tipo 2'::text)) OR ((t.scientific_name = 'Psittacula cyanocephala'::text) AND (m.name = 'Aqua'::text)))))) AND ((g.metadata ->> 'runtime_model'::text) = 'SPECIES_AUTOSOMAL_ALLELIC_V1'::text) AND ((g.metadata ->> 'verified_rule_end_to_end_tested'::text) = 'true'::text) AND ((m.metadata ->> 'specific_runtime_tested'::text) = 'true'::text)) THEN 'READY'::text
            WHEN ((g.inheritance_mode = 'SEX_LINKED_COMBINATION'::text) AND (EXISTS ( SELECT 1
               FROM ob_taxa t
              WHERE ((t.id = m.taxon_id) AND (((t.scientific_name = 'Spinus cucullatus'::text) AND (m.name = 'Pastello Bruno'::text)) OR ((t.scientific_name = 'Spinus spinus'::text) AND (m.name = 'Pastello Bruno'::text)))))) AND ((g.metadata ->> 'runtime_model'::text) = 'Z_LINKED_TWO_LOCI_NO_DOUBLE_HET_V1'::text) AND ((g.metadata ->> 'verified_rule_end_to_end_tested'::text) = 'true'::text) AND ((m.metadata ->> 'specific_runtime_tested'::text) = 'true'::text)) THEN 'READY'::text
            WHEN ((g.inheritance_mode = 'AUTOSOMAL_SEX_LINKED_COMBINATION'::text) AND (EXISTS ( SELECT 1
               FROM ob_taxa t
              WHERE ((t.id = m.taxon_id) AND ((t.scientific_name = 'Platycercus elegans'::text) AND (m.name = 'Cannella-Blu'::text))))) AND ((g.metadata ->> 'runtime_model'::text) = 'AUTOSOMAL_BLUE_Z_CINNAMON_V1'::text) AND ((g.metadata ->> 'verified_rule_end_to_end_tested'::text) = 'true'::text) AND ((m.metadata ->> 'specific_runtime_tested'::text) = 'true'::text)) THEN 'READY'::text
            WHEN ((g.inheritance_mode = 'SEX_LINKED_COMBINATION'::text) AND (EXISTS ( SELECT 1
               FROM ob_taxa t
              WHERE ((t.id = m.taxon_id) AND (((t.scientific_name = 'Carduelis carduelis'::text) AND (m.name = 'Satiné'::text)) OR ((t.scientific_name = 'Chloris chloris'::text) AND (m.name = 'Satiné'::text)) OR ((t.scientific_name = 'Pyrrhula pyrrhula'::text) AND (m.name = 'Pastello Bruno'::text)) OR ((t.scientific_name = 'Acanthis flammea'::text) AND (m.name = 'Pastello Bruno'::text)))))) AND ((g.metadata ->> 'runtime_model'::text) = 'Z_LINKED_TWO_LOCI_NO_DOUBLE_HET_V1'::text) AND ((g.metadata ->> 'verified_rule_end_to_end_tested'::text) = 'true'::text) AND ((m.metadata ->> 'specific_runtime_tested'::text) = 'true'::text)) THEN 'READY'::text
            WHEN ((g.inheritance_mode = 'BLUE_LOCUS_ALLELIC'::text) AND (EXISTS ( SELECT 1
               FROM ob_taxa t
              WHERE ((t.id = m.taxon_id) AND (((t.scientific_name = 'Amazona aestiva'::text) AND (m.name = 'Parblue Italiano'::text)) OR ((t.scientific_name = 'Psittacula alexandri'::text) AND (m.name = 'Blu'::text)) OR ((t.scientific_name = 'Psittacula eupatria'::text) AND (m.name = 'Parblue Aqua'::text)) OR ((t.scientific_name = 'Psittacula eupatria'::text) AND (m.name = 'Turchese'::text)))))) AND ((g.metadata ->> 'runtime_model'::text) = 'SPECIES_AUTOSOMAL_ALLELIC_V1'::text) AND ((g.metadata ->> 'verified_rule_end_to_end_tested'::text) = 'true'::text) AND ((m.metadata ->> 'specific_runtime_tested'::text) = 'true'::text)) THEN 'READY'::text
            WHEN ((g.inheritance_mode = 'SEX_LINKED_COMBINATION'::text) AND (m.name = 'Isabella'::text) AND (EXISTS ( SELECT 1
               FROM ob_taxa t
              WHERE ((t.id = m.taxon_id) AND (t.scientific_name = ANY (ARRAY['Carduelis carduelis'::text, 'Chloris chloris'::text, 'Carduelis chloris'::text]))))) AND ((g.metadata ->> 'runtime_model'::text) = 'FRINGILLID_BRUNO_AGATA_NO_DOUBLE_HET_V1'::text) AND ((g.metadata ->> 'verified_rule_end_to_end_tested'::text) = 'true'::text) AND ((m.metadata ->> 'specific_runtime_tested'::text) = 'true'::text)) THEN 'READY'::text
            WHEN ((g.inheritance_mode = 'SEX_LINKED_COMBINATION'::text) AND (m.name = 'Isabella'::text) AND (EXISTS ( SELECT 1
               FROM ob_taxa t
              WHERE ((t.id = m.taxon_id) AND (t.scientific_name = 'Serinus canaria domestica'::text)))) AND ((g.metadata ->> 'runtime_model'::text) = 'CANARY_BRUNO_AGATA_NO_DOUBLE_HET_V1'::text) AND ((g.metadata ->> 'verified_rule_end_to_end_tested'::text) = 'true'::text) AND ((m.metadata ->> 'specific_runtime_tested'::text) = 'true'::text)) THEN 'READY'::text
            WHEN ((g.inheritance_mode = 'CONDITIONAL_LINEAGE'::text) AND (m.id = ANY (ARRAY['3176cf4b-6cfa-4d0a-a43d-021de671c9f2'::uuid, '814df123-83b7-4fe7-ba9a-e6f70cbeaf6e'::uuid, 'a1469c08-c80e-43a7-b001-9c8bd210af12'::uuid,'82702eac-5397-4786-873a-5adac274dae9'::uuid,'4940bf1a-f3db-4e47-ab03-dce9123231df'::uuid, '83320b14-d2de-40d3-aa7a-78ce56325a46'::uuid, '6abea7e3-0dbe-4a8b-b494-ea3066ab3d3e'::uuid, '50bc9fc5-3d1a-4a5a-9029-74ca6950799d'::uuid, 'cdf720ac-200b-45ba-8d01-1a922353f1d3'::uuid, '86314bc6-5f62-40c7-a4bd-53bad889c13a'::uuid, '82b4cd93-2682-4a3e-8039-f3d4460be900'::uuid, '3aa56ae5-a077-4c66-8653-769e3b40d24c'::uuid, 'ec981df2-b720-4341-b047-a5d34bb158d5'::uuid, 'e8443dac-c849-4c39-8ddb-913f6c762dc5'::uuid, '2a1f418d-393c-49cf-9df6-60695f18f7bc'::uuid, 'f72a712b-8955-4d71-bbf1-feb0661bba98'::uuid, '8583adb7-eb3a-4aec-8c80-e8f8c8727473'::uuid, 'ebda9ad0-72cc-475d-8df5-cc26fc23d2fd'::uuid, '0fa046fd-cd34-4c18-b8df-f41126a318d1'::uuid, '814a8313-b49d-4d6e-ba6a-28e29957e2aa'::uuid, '7070dca7-1246-4130-986a-f0a079747496'::uuid, '445901cc-bcfe-424f-939e-bc24c09879fb'::uuid, '441cacc1-e1e9-426d-9f2c-ec1648396083'::uuid])) AND ((g.metadata ->> 'runtime_model'::text) = 'EXPLICIT_LINEAGE_V1'::text) AND ((g.metadata ->> 'verified_rule_end_to_end_tested'::text) = 'true'::text) AND ((m.metadata ->> 'specific_runtime_tested'::text) = 'true'::text)) THEN 'READY'::text
            WHEN (lower(COALESCE((m.metadata ->> 'specific_engine_required'::text), 'false'::text)) = 'true'::text) THEN 'SPECIFIC_ENGINE_REQUIRED'::text
            WHEN (lower(COALESCE((g.metadata ->> 'phase_aware'::text), 'false'::text)) = 'true'::text) THEN 'PHASE_AWARE'::text
            WHEN (g.inheritance_mode = ANY (ARRAY['AUTOSOMAL_RECESSIVE'::text, 'AUTOSOMAL_DOMINANT'::text, 'AUTOSOMAL_INCOMPLETE_DOMINANT'::text, 'SEX_LINKED_RECESSIVE'::text, 'SEX_LINKED_DOMINANT'::text])) THEN 'READY'::text
            ELSE 'SPECIFIC_ENGINE_REQUIRED'::text
        END AS runtime_status,
        CASE
            WHEN ((g.inheritance_mode = 'CONDITIONAL_LINEAGE'::text) AND (m.id = ANY (ARRAY['3176cf4b-6cfa-4d0a-a43d-021de671c9f2'::uuid, '814df123-83b7-4fe7-ba9a-e6f70cbeaf6e'::uuid, 'a1469c08-c80e-43a7-b001-9c8bd210af12'::uuid,'82702eac-5397-4786-873a-5adac274dae9'::uuid,'4940bf1a-f3db-4e47-ab03-dce9123231df'::uuid, '83320b14-d2de-40d3-aa7a-78ce56325a46'::uuid, '6abea7e3-0dbe-4a8b-b494-ea3066ab3d3e'::uuid, '50bc9fc5-3d1a-4a5a-9029-74ca6950799d'::uuid, 'cdf720ac-200b-45ba-8d01-1a922353f1d3'::uuid, '86314bc6-5f62-40c7-a4bd-53bad889c13a'::uuid, '82b4cd93-2682-4a3e-8039-f3d4460be900'::uuid, '3aa56ae5-a077-4c66-8653-769e3b40d24c'::uuid, 'ec981df2-b720-4341-b047-a5d34bb158d5'::uuid, 'e8443dac-c849-4c39-8ddb-913f6c762dc5'::uuid, '2a1f418d-393c-49cf-9df6-60695f18f7bc'::uuid, 'f72a712b-8955-4d71-bbf1-feb0661bba98'::uuid, '8583adb7-eb3a-4aec-8c80-e8f8c8727473'::uuid, 'ebda9ad0-72cc-475d-8df5-cc26fc23d2fd'::uuid, '0fa046fd-cd34-4c18-b8df-f41126a318d1'::uuid, '814a8313-b49d-4d6e-ba6a-28e29957e2aa'::uuid, '7070dca7-1246-4130-986a-f0a079747496'::uuid, '445901cc-bcfe-424f-939e-bc24c09879fb'::uuid, '441cacc1-e1e9-426d-9f2c-ec1648396083'::uuid])) AND ((g.metadata ->> 'runtime_model'::text) = 'EXPLICIT_LINEAGE_V1'::text) AND ((g.metadata ->> 'verified_rule_end_to_end_tested'::text) = 'true'::text) AND ((m.metadata ->> 'specific_runtime_tested'::text) = 'true'::text)) THEN 'EXPLICIT_LINEAGE_V1'::text
            WHEN ((g.inheritance_mode = 'BLUE_LOCUS_ALLELIC'::text) AND (EXISTS ( SELECT 1
               FROM ob_taxa t
              WHERE ((t.id = m.taxon_id) AND (((t.scientific_name = 'Agapornis fischeri'::text) AND (m.name = 'Blu 1'::text)) OR ((t.scientific_name = 'Agapornis fischeri'::text) AND (m.name = 'Blu 2'::text)) OR ((t.scientific_name = 'Agapornis nigrigenis'::text) AND (m.name = 'Blu 1'::text)) OR ((t.scientific_name = 'Agapornis nigrigenis'::text) AND (m.name = 'Blu 2'::text)) OR ((t.scientific_name = 'Melopsittacus undulatus'::text) AND (m.name = 'Faccia Dorata'::text)) OR ((t.scientific_name = 'Melopsittacus undulatus'::text) AND (m.name = 'Faccia Gialla Tipo 1'::text)) OR ((t.scientific_name = 'Melopsittacus undulatus'::text) AND (m.name = 'Faccia Gialla Tipo 2'::text)) OR ((t.scientific_name = 'Psittacula cyanocephala'::text) AND (m.name = 'Aqua'::text)))))) AND ((g.metadata ->> 'runtime_model'::text) = 'SPECIES_AUTOSOMAL_ALLELIC_V1'::text) AND ((g.metadata ->> 'verified_rule_end_to_end_tested'::text) = 'true'::text) AND ((m.metadata ->> 'specific_runtime_tested'::text) = 'true'::text)) THEN 'SPECIES_AUTOSOMAL_ALLELIC_V1'::text
            WHEN ((g.inheritance_mode = 'SEX_LINKED_COMBINATION'::text) AND (EXISTS ( SELECT 1
               FROM ob_taxa t
              WHERE ((t.id = m.taxon_id) AND (((t.scientific_name = 'Spinus cucullatus'::text) AND (m.name = 'Pastello Bruno'::text)) OR ((t.scientific_name = 'Spinus spinus'::text) AND (m.name = 'Pastello Bruno'::text)))))) AND ((g.metadata ->> 'runtime_model'::text) = 'Z_LINKED_TWO_LOCI_NO_DOUBLE_HET_V1'::text) AND ((g.metadata ->> 'verified_rule_end_to_end_tested'::text) = 'true'::text) AND ((m.metadata ->> 'specific_runtime_tested'::text) = 'true'::text)) THEN 'Z_LINKED_TWO_LOCI_NO_DOUBLE_HET_V1'::text
            WHEN ((g.inheritance_mode = 'AUTOSOMAL_SEX_LINKED_COMBINATION'::text) AND (EXISTS ( SELECT 1
               FROM ob_taxa t
              WHERE ((t.id = m.taxon_id) AND ((t.scientific_name = 'Platycercus elegans'::text) AND (m.name = 'Cannella-Blu'::text))))) AND ((g.metadata ->> 'runtime_model'::text) = 'AUTOSOMAL_BLUE_Z_CINNAMON_V1'::text) AND ((g.metadata ->> 'verified_rule_end_to_end_tested'::text) = 'true'::text) AND ((m.metadata ->> 'specific_runtime_tested'::text) = 'true'::text)) THEN 'AUTOSOMAL_BLUE_Z_CINNAMON_V1'::text
            WHEN ((g.inheritance_mode = 'SEX_LINKED_COMBINATION'::text) AND (EXISTS ( SELECT 1
               FROM ob_taxa t
              WHERE ((t.id = m.taxon_id) AND (((t.scientific_name = 'Carduelis carduelis'::text) AND (m.name = 'Satiné'::text)) OR ((t.scientific_name = 'Chloris chloris'::text) AND (m.name = 'Satiné'::text)) OR ((t.scientific_name = 'Pyrrhula pyrrhula'::text) AND (m.name = 'Pastello Bruno'::text)) OR ((t.scientific_name = 'Acanthis flammea'::text) AND (m.name = 'Pastello Bruno'::text)))))) AND ((g.metadata ->> 'runtime_model'::text) = 'Z_LINKED_TWO_LOCI_NO_DOUBLE_HET_V1'::text) AND ((g.metadata ->> 'verified_rule_end_to_end_tested'::text) = 'true'::text) AND ((m.metadata ->> 'specific_runtime_tested'::text) = 'true'::text)) THEN 'Z_LINKED_TWO_LOCI_NO_DOUBLE_HET_V1'::text
            WHEN ((g.inheritance_mode = 'BLUE_LOCUS_ALLELIC'::text) AND (EXISTS ( SELECT 1
               FROM ob_taxa t
              WHERE ((t.id = m.taxon_id) AND (((t.scientific_name = 'Amazona aestiva'::text) AND (m.name = 'Parblue Italiano'::text)) OR ((t.scientific_name = 'Psittacula alexandri'::text) AND (m.name = 'Blu'::text)) OR ((t.scientific_name = 'Psittacula eupatria'::text) AND (m.name = 'Parblue Aqua'::text)) OR ((t.scientific_name = 'Psittacula eupatria'::text) AND (m.name = 'Turchese'::text)))))) AND ((g.metadata ->> 'runtime_model'::text) = 'SPECIES_AUTOSOMAL_ALLELIC_V1'::text) AND ((g.metadata ->> 'verified_rule_end_to_end_tested'::text) = 'true'::text) AND ((m.metadata ->> 'specific_runtime_tested'::text) = 'true'::text)) THEN 'SPECIES_AUTOSOMAL_ALLELIC_V1'::text
            WHEN ((g.inheritance_mode = 'SEX_LINKED_COMBINATION'::text) AND (m.name = 'Isabella'::text) AND (EXISTS ( SELECT 1
               FROM ob_taxa t
              WHERE ((t.id = m.taxon_id) AND (t.scientific_name = ANY (ARRAY['Carduelis carduelis'::text, 'Chloris chloris'::text, 'Carduelis chloris'::text]))))) AND ((g.metadata ->> 'runtime_model'::text) = 'FRINGILLID_BRUNO_AGATA_NO_DOUBLE_HET_V1'::text) AND ((g.metadata ->> 'verified_rule_end_to_end_tested'::text) = 'true'::text) AND ((m.metadata ->> 'specific_runtime_tested'::text) = 'true'::text)) THEN 'FRINGILLID_BRUNO_AGATA_NO_DOUBLE_HET_V1'::text
            WHEN ((g.inheritance_mode = 'SEX_LINKED_COMBINATION'::text) AND (m.name = 'Isabella'::text) AND (EXISTS ( SELECT 1
               FROM ob_taxa t
              WHERE ((t.id = m.taxon_id) AND (t.scientific_name = 'Serinus canaria domestica'::text)))) AND ((g.metadata ->> 'runtime_model'::text) = 'CANARY_BRUNO_AGATA_NO_DOUBLE_HET_V1'::text) AND ((g.metadata ->> 'verified_rule_end_to_end_tested'::text) = 'true'::text) AND ((m.metadata ->> 'specific_runtime_tested'::text) = 'true'::text)) THEN 'CANARY_BRUNO_AGATA_NO_DOUBLE_HET_V1'::text
            WHEN (lower(COALESCE((m.metadata ->> 'specific_engine_required'::text), 'false'::text)) = 'true'::text) THEN (m.metadata ->> 'required_engine'::text)
            WHEN (lower(COALESCE((g.metadata ->> 'phase_aware'::text), 'false'::text)) = 'true'::text) THEN 'Z_LINKED_PHASE_RUNTIME'::text
            WHEN (g.inheritance_mode = 'AUTOSOMAL_RECESSIVE'::text) THEN 'AUTOSOMAL_RECESSIVE_V2'::text
            WHEN (g.inheritance_mode = ANY (ARRAY['AUTOSOMAL_DOMINANT'::text, 'AUTOSOMAL_INCOMPLETE_DOMINANT'::text])) THEN 'AUTOSOMAL_FACTOR_RUNTIME'::text
            WHEN (g.inheritance_mode = 'SEX_LINKED_RECESSIVE'::text) THEN 'Z_LINKED_RECESSIVE_RUNTIME'::text
            WHEN (g.inheritance_mode = 'SEX_LINKED_DOMINANT'::text) THEN 'Z_LINKED_DOMINANT_RUNTIME'::text
            ELSE NULL::text
        END AS runtime_engine,
    false AS carrier_inference_from_photo
   FROM (ob_genetic_rules g
     JOIN ob_mutations m ON ((m.id = g.mutation_id)));
