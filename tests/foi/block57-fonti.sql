-- Sola lettura. Verifica delle impronte dei criteri e delle attribuzioni documentali.
WITH expected(cid,prior,proof) AS (VALUES
 ('8f5b230c-3700-4fbb-a96f-c3882b50cf96'::uuid,'76358fbc201bd2626c14378c93168cc6','a1cbdb89b6ece18fd261bba8570de73d'),
 ('95dc9145-c374-41bc-b801-fd94b03d6fcb'::uuid,'f820fa37cfb031b8f60d1baa5253d143','4532bd7088742e72406020f8862bd923'),
 ('7d6b823d-2adb-4604-99c3-0fd62577372d'::uuid,'1b2a978e6e76a69ea38433ca4169b853','af3cd17880085aa27133befc60fb5ea1'),
 ('c2325388-bed9-4f7c-af88-ac18e997f0c5'::uuid,'244c3fe4e155400160a8f39d63db44fc','d88ed3c143c83cbe05b968366e49c5b4'),
 ('4122e06a-1da4-47ce-8b4b-135df55aec8f'::uuid,'941cc353bd80b42e4ae60a4b6fbab557','cd9e1ac8365899fc450b4f39c160d1d5'),
 ('a07d4772-ec3e-44fb-bdc8-717e3cf6a962'::uuid,'9d9191f4518cda8c7bec235e53bae6aa','34ac5265c8f810eb81355250709d2762'),
 ('9ae431b4-251a-46a8-bd6e-406b043b6c6e'::uuid,'ce1a740259d536940ae4e43c45e0b999','127ff0798749624f69e7539a97c6f9bd'),
 ('609e01c0-69f8-4991-9328-b8a7ac22a6e0'::uuid,'0f0265a2f2d38afcae6be7efab75caf0','b349196dde3d912ae6929c73a302bf1d'),
 ('de8e1794-23e4-491d-b368-b3331060c0ad'::uuid,'616d8bb097381a472d3caf06df494f81','2ddfb26561ec9214f6b8116d17e3c2fb'),
 ('bd6d6ff3-bd79-4115-b6aa-65a8fac791cc'::uuid,'1da0b87a62860ce58a69a8af01b61fe7','c728c3d12df084117556108113960f8e'),
 ('c751f292-bbdd-41f6-9b92-14cfb8024bb8'::uuid,'a31d71e3f3a2b1e971fc36bb680fab42','de953b917980cf1ac4d8aa2b30dc37f0'),
 ('218f8036-ccfd-4f96-a196-c32750fadae1'::uuid,'bba424ecd3eff4d0ca388f6d80472232','b7bb5ddd7c6e98d597499fc3ebdc1831'),
 ('67d9861b-6a32-4651-9969-fb72c62e830b'::uuid,'92b8ccfd640f97ba9cf9c666010de0ca','83448bdd7ffe363656f596841da2d725'),
 ('494f1486-2647-44a5-a57c-dc4b7689d1e4'::uuid,'2748ae9e1453faaa0b69af12a11904f3','aa26afd0279d0b0e6e920ddc6cdc53fd'),
 ('fb048b4b-1a85-43d7-a404-2a19cbe355f5'::uuid,'20bb3718041691891be2e7a5c1ed1232','b28beb87b5abe1a901be07f65abc3e6a'),
 ('d5e403d1-3cd5-4a08-afc6-16420336cb00'::uuid,'3c32abf694f7c3c46c84f4b57ceeaf4d','58a7c136633ac5279a07f06c0e421902'),
 ('8dd71b6b-a914-4ba3-ae72-b9549424418d'::uuid,'eb2681ea3d47d6833f622dd3f192ca86','fd8d1d9a456e27aec5d31a405e7e232c'),
 ('e9188309-d4ce-4dae-94fb-db018617f546'::uuid,'4976148d3afaa1c45ca2a2efccaf2564','ce5d0e8ffd03954438fd7d274c2be36e'),
 ('dc122993-86c9-4012-9e7b-fd8d08c830e2'::uuid,'b4dd9c74c5dab33ecb8709984d80d3ae','499f60d11f9aa1203640c5977507387c'),
 ('e728c754-e6f1-4532-a9b4-358708bb00ed'::uuid,'0122d6c90e8c13558d7c445b72b19b66','1b96710bab449f316102eda333e2e405'),
 ('87495313-62ec-45a1-9050-061b4e838b1e'::uuid,'07eaa16b4abbaa1e05d5bf27abcf5200','0397c5f03210ca1fea0ef6d86bc5d176'),
 ('47cd4581-03ab-4582-b7b6-3cafb80210a7'::uuid,'5e7c0e9faaca0e8b850ac2434e34e00e','c304113eccbcff2200d7d5e2ac980d83'),
 ('5ceb2f07-21cd-4d8a-a6c1-06f4e368cb77'::uuid,'88036635130eee4edb06bff45edfeea4','4a254742908c3276032792d6affbc3d2'),
 ('e05568d7-40d2-433a-84e3-531811695748'::uuid,'3f26594a150532f42afa240913aa9509','ea975546b91fc9b5af99c7937dfa7726'),
 ('26219077-3309-471e-b7ea-bbcd011f72d8'::uuid,'eb4d46257185750f526f1d7c5128f62a','94dd5af37f2ee30b56684d5b46ca3cca'),
 ('a1d5b1b8-1076-470b-98db-3f4b891fd74d'::uuid,'588d7fa3640bfe91386a44c5f2fff496','351192f74616491e9f40d4b62d06c0d5'),
 ('d32efc81-fb1a-48e2-b942-4440ff6ce99d'::uuid,'7f58cd8f936c248c65f4b7bbbeb97537','a81d1368895468be40584c9c9435a5b4'),
 ('15a97627-3849-4b4a-a2da-f05722c24eaa'::uuid,'2de8aef81ae370654e60bcb1a990cd32','7f2f606acedaacbdbe3ab095edc43686'),
 ('6c719691-3538-46d2-866c-c0b49f19f8f0'::uuid,'04c620764be5f304fc24ba54812ea562','409adb93cb8e9cd8b1724b95acd096e0'),
 ('a2cff33b-b75c-4674-8787-8ac2549f3860'::uuid,'d289ee414e9e1942bb6fe7129b524a74','b9df0e898fe3ad56ff11b90aae4c9227'),
 ('4b12f738-fac3-4831-b932-28858c9b96ab'::uuid,'cc26aa1f71843da498b259f988cc7f58','3c3cde303ee832cb8d68e2dc382b4fc6'),
 ('4b984804-403c-4361-b9df-ba505b39a015'::uuid,'298b09c25f324a8ff91ccf6d1efc1ae6','3ebd608a051b59bb2175932af39c1084'),
 ('91c6250e-f066-40bc-9700-651342541515'::uuid,'20ebcd73d0c174a691a847fe5a21512c','7546531da9816603261a2cb150ee2197'),
 ('b950637b-d281-4391-9a1d-6ffcf93beb7a'::uuid,'95d230aeb9d187bee08ab371d884f77b','7360dd905b6b03dfc264700d38bb7490'),
 ('1db247c4-c6d5-4554-b875-1469871e2429'::uuid,'ccffa828fb53e7d4a4e31125c4a401d2','877aff1bebddebf7f7c050c381c34836'),
 ('403e6b94-ee4b-40e3-8294-e63c8a9e4cf6'::uuid,'17f8f27bc996c7fb136812791843d03b','4a43c36432624929e87484c292726f8f'),
 ('25aa2f7d-5ca3-4b5f-830b-5512d5766e32'::uuid,'ea27990439a3a6f5b5742fe10e4d0780','6663923f295450c704d18d7b2ce87365'),
 ('b863d97d-53e2-4726-9fbe-18a6687d6b74'::uuid,'0a6cd210231d52e3f6d59d141ffd714c','2f865b87517ab4add27ec541ea03794d'),
 ('b64aacd7-4f4b-42be-b86b-68cad2ea7a70'::uuid,'23a0b572a52180d08b7e02b8519eef62','842179b6102b3492145e65fa97733576'),
 ('4ce2f000-978d-4ba2-bc03-583788c99258'::uuid,'2457dd72f46efb0c84a9bfbfee943d7a','a88dcc11cf417bc263d74e2f129ade2c'),
 ('d330fadc-d683-46eb-b59b-319ed26c3c9d'::uuid,'89d0191441d5d7c8e8deca0d4ae8123f','7c602eb0bfc788e739c403576583dd3e'),
 ('73873448-089f-423a-9661-fab49cf5267f'::uuid,'1cd3f07e6abde6e25c73af7a7c33302a','cf0c53ceb52b649e2213a600baafdaf2'),
 ('cbe632c5-dad8-4928-8562-c11822ba50ee'::uuid,'94741f4cc6d4ee349efdf0fdce717de3','1913c2ee3d92943e583ef91a3cc0d8b8'),
 ('7e62f0f5-e99d-4547-b68a-a53b5ba31549'::uuid,'3fbfbee40dcd7e3b75bdc477189360aa','184603f6fabf013d9e35a6079b22647b'),
 ('f93d6d28-65ed-42ee-aab7-575cf7b9897b'::uuid,'bc50feb9b27221b9c407a1fa248a9dad','12b77b80eacee74c77493fd89325f0a1'),
 ('ec29c493-11d9-406c-8bde-118877cc11fb'::uuid,'e4f49a50bf294bf1ee53a7e768c643ca','b8391ad59b3cacb2a9b3f23b97415197'),
 ('17b7f5dc-103c-46d8-8d02-9e4394242ee8'::uuid,'760dabcfc94d1f347eeeef939164dcca','eb1ca37f23258c8174b0e04b3f2df330'),
 ('8d80474b-a9ab-46b0-96e2-a4b7462bd114'::uuid,'4c94b3b518b80308acdd1e38471c0214','6dd20a415ce03ce2b6d150796d327448'),
 ('df2fb40e-7645-451d-a8ae-c9551efc4a63'::uuid,'111bf366d16d52089b7050ee85ab706d','60dbd218aa73295eaa2db8267dba8391'),
 ('16f088e3-c3ca-42a0-bbc1-a4a33cc95dec'::uuid,'4726daf5bcf8cd8a500e2b1142e8eeb9','63d2d2b825ba4cb8866b95ce59b63c62'),
 ('774881b8-8963-4fe0-8655-7e4fa87180a5'::uuid,'5802042ce65fe062b9d20f5ae4134487','7a0d06c5e347323598b54d6702828591'),
 ('0985515f-0e70-4652-af52-f43f850410e3'::uuid,'63bbc27c8dafdfc110100c404591cbcd','2821d3e1bf07e1cc8bef09bb7fe0b355'),
 ('e79fdff8-034a-433c-ae3d-f4cf5cd4e4f4'::uuid,'b31f14093e63862501b24b9f7ad6ddc8','134e19eebb7d8055a3755884e1aa1357'),
 ('6b5d7c6e-9cdf-4f98-85f9-fa82b56d52ea'::uuid,'b1a85ebffc63c1a39c88233753c5a360','1add6c39ebddca2f332708b9d7bd4a5b'),
 ('91820dec-8b8f-41d1-b011-3439d2a3ea7a'::uuid,'a677f9c7e9159aaa80f06f4056831d22','0d58bd3e572d52945716fab7bab3acc9'),
 ('1872cbb8-2d7f-443f-b614-91281c7459bf'::uuid,'ae5e1c7ed803af7dfaebe005bb2bc9b7','3801c514d438ebbd1e3134900ca77710'),
 ('a86c8dc6-d974-470c-a0c7-83464c7159be'::uuid,'292fff408fed09f7b1ff750c25560c83','47f6de60c186c8540a04d3023a641c2d'),
 ('ffc2226b-ead8-4008-bc50-164748a17711'::uuid,'6f35f5da8501d31f26f0ecbed9c84b72','39974a4ea44fcdd075174eacacd87645'),
 ('09d3a8a4-c9c1-4b82-af4e-e69bfdfff65f'::uuid,'2a46df33777940ccc6386306d0287d28','c6927115baaa5aa4bcbc6fd0d87b622c'),
 ('19bc2067-8e7b-452e-ada1-fdecf0c8abe6'::uuid,'d2f5f061e76f448139afdb6d872c8470','fc31bd3a80b5dabb4a36ad0355a3c350'),
 ('f59c14b9-a81c-41b8-8c73-40cf777339a7'::uuid,'a3c1f3f20bb6ecd56e617591fa2fa14a','3a5fed0a1ea1a840e8803e5a871df4c9'),
 ('221466c7-4b8b-4af3-bda9-4a745cbf3aa2'::uuid,'458b240de77310282d619d214394c35b','853ca88da68fb6655e3e3aeadc8cc8d8'),
 ('db02b008-3f5e-4769-aec3-4f848bcc554c'::uuid,'8c01ea452bc40054ee30f458fdbdbc85','8e396d9dd1cd10bf35801fdd79776804'),
 ('1febe6d8-f652-4df2-9021-ef6b9bbe986e'::uuid,'27e97740ff40b34b91bdd359d71b7494','91be59a0cc55426ecc84e3d06cd69237'),
 ('8da79cf6-b48b-480f-a540-e0e7d4161921'::uuid,'5172281919d9535034e039667db7dbfd','9dcb014a87d46d84fd816bd13d17a1ed'),
 ('5274287f-87df-4da9-90a5-3112392e8db3'::uuid,'3630380b6d6b7120a96ffa6ccb5b1071','782fd4148836ceba5fe171deb3272b78'),
 ('e3f17e4e-010a-4e55-9131-b4a6e716dd46'::uuid,'3da09225ec2156cb9c39e1d62a8f4990','a5ab0b5803b7b468ec16ac7ed5a2ae26'),
 ('73bebf90-5e0b-49b8-abf3-c5b137689694'::uuid,'68e472c6f96545570ea2339c9b4c2af9','24c9fa976242ef0e437181e6c3b41c18'),
 ('fe68f217-6dc8-46ab-aead-4e375d526fcb'::uuid,'774ba164b95628968a102638e32bb773','36350fe1d93066e1dfda201f0b93a350'),
 ('cbb308a6-c90c-4f70-a9c2-643b5bb873c3'::uuid,'6325e62ec9d81a72215c80824754e36a','f3a176c76d88f24e782950f267d57728'),
 ('b9ca2e53-8762-42fe-adfe-029f0742203b'::uuid,'3dfe5507bb782db12af12fca498e4642','0cf525ece2810896a77ed847415d78c8'),
 ('f3b18458-2a92-4728-84ad-b2c9cb1e7cc7'::uuid,'c7446838d5fb0f98f9a9b8d6006d55df','05130cd3d50c991386979c5af7c7ec88'),
 ('47ed8054-30f4-467b-bc86-60399abdaa30'::uuid,'33b0944d24cd716d7878c55cc76cceee','e457c25a27e3b34e61b4385786fa42c1'),
 ('16284e07-0559-4a4c-84ff-b1bf43739210'::uuid,'6dfcbb664b9266dffa3c18c6e0a908dc','93ba18cdb075f5fddf0f757ead12a8f9'),
 ('1ca51bbc-4a95-4c04-a860-6d4eee07bb2e'::uuid,'94be321ba6a55fbe7426b0ce1fef3ab5','6d0e892167a74308a74bda6c7a249b2c'),
 ('5f40e889-4df9-467f-bbc1-4782628a6e79'::uuid,'c18d84a9211791036b8e43c17e2c2eb4','379dbc65d6d1c2c33a826bfd1f469fe0'),
 ('4499bebc-bdc5-4f80-a315-c59e0e1ef3bd'::uuid,'f070471865e8d22d12e466a74201d28f','df4b232fc78d1c8f1243596b7ea5e4fd'),
 ('3205c0da-b7df-469a-b197-6a3c9a479e0f'::uuid,'48170dd4400ede7c91bec0af21a83e00','0aad714db821be8327e2210df03616f8'),
 ('a028d886-f965-4e8f-9740-fddbecf34cf4'::uuid,'3c87c65efc98a09d60e0591a6d4e71c4','9dba67c05f66df1f5be9bd044c36d88d'),
 ('ffebb00c-81fe-4347-a13d-d4af07da6cef'::uuid,'eaf8288c2cf8844977d986900ffa0abb','77ef0c0d0d8613f0b2cfc78aa1b16dad'),
 ('629d604c-d781-4883-bcf5-f9befc898283'::uuid,'609254c478e2b5ee0cbfd965e34354b5','82b67f7100579cbc25956c898e44f32e'),
 ('344674aa-3289-4359-965c-73ec4e299c80'::uuid,'fba21d025348cf128fcc8b923e238f2a','c4274c70433f56b136b4a6213c00e135'),
 ('7f28cc0a-1f9a-4647-8058-c281cc0687d5'::uuid,'50d2079cdbd94bc6cb994c8ce9a8374a','a23004d9acc250cc904c718f17a12522'),
 ('7350148d-094d-4f44-a8e2-22d8983f13dc'::uuid,'3f0ed5c9d20d2e8cbddb1267f28814af','779e4bba63836f04952e64103f8a68cb'),
 ('5c3a0b58-d3a4-499c-8101-934dff9f7f2d'::uuid,'3d282e5a1ccccf1a9fc89930a1997d9d','2e17032410f69579402fa009ba5ab15e'),
 ('c704e197-60b5-4803-a380-fcb3b57b0312'::uuid,'f3f1ffaa9dde3841c2ff5974b2ff0e99','57ee126843a61a15b6dfece7fca142a3'),
 ('9f38989b-787d-4c55-9677-c020b4ceae12'::uuid,'2bac1ec69ce0ae845531dcfa32e4d0c0','10d2d08fda911a23119b8a861aabfde3'),
 ('cd34450a-c21b-4331-a873-37e86cf5b62e'::uuid,'e09f0c213b8df393f8d4a384fe7dd7f8','1351f0f77ce567bad6a562c7471ff293'),
 ('efe61ce5-8d0b-4ded-9d2e-e09dd994c4ae'::uuid,'7b76f0b747266d57678ae19949ccbdf4','6ba2e666417c203ef29287dcfd4a2c78'),
 ('0c6e7482-52fd-45f0-a4d8-bc0d79bbf423'::uuid,'8a3a415961556e2bdea53c79198e5f20','1d3f07c29f57e829de546b0ab0f57f38'),
 ('424f8878-c40c-42e3-a24f-8192485fd83f'::uuid,'51fa451e43166e6b18ca60bebd3d6c2a','4d614541f33405ac7e267b3c3085407a'),
 ('8ea94224-62b8-437c-8b0b-3fbef56a2be4'::uuid,'3e1e4509e1b3c95203759830ffae2536','c260c7e93ce1cfc1b2dae6774c643195'),
 ('8277aba0-9fdb-41fb-b32f-4bb48694a3ff'::uuid,'a104fc1546a8d2310d9023b78e2f3710','72a26d7e50495863f998eca59093318a'),
 ('dd2aa694-6f72-4466-b68a-c7482470744e'::uuid,'6ecd152b927e609617764bfeccee6f45','53de40b629adc1a7135a4685e4ea9118'),
 ('65c676f7-ac67-4dcf-9b44-78bc8085c7fa'::uuid,'a503c29e66f2cb77c61968923a044908','0a7ffb973bce6887c100637f249dbb14'),
 ('01ed5eaf-9ae3-4aa1-b343-d7a5eafcda2b'::uuid,'90b8ff777d24cc17ce421c0ad899a0c4','4d4791ef71d61b5b2b653d25158f08b7'),
 ('50606758-5373-46b7-8e4f-769379a6d4d2'::uuid,'125394b27a6c2044fa421f58cd545e2c','fbd7ecb077e8d6b94db88024620f1d32'),
 ('dfdfa48e-e277-4527-8913-c06af801a76b'::uuid,'5653026bf82187171d0906b7fbdeb07a','cd54d4645bfd4dfabb8525ece2921d84'),
 ('f247a881-812d-4c70-af33-d1cfbe392742'::uuid,'a0f386c7bd39f46b8ca5444e581696e6','7d3c61a96813da5ca64ce655b36c0f42'),
 ('8223891e-bce8-460e-91fd-933d3b98254a'::uuid,'3c0c533fe3bd4013d22d512af617d249','4d4ef3e29005ca6908ea5c6e7b725966'),
 ('bac1c280-ef97-4f03-ab38-3e58ee637614'::uuid,'c110cad9a0a32c8004edc55bf5ee9eb2','8d2610f428cf0f5a5f735fa86d189029'),
 ('f083d98e-4cdd-4883-8401-7fdc83e87648'::uuid,'768ab7d4092d200207e2a6a8471ba01b','d7f09fed3182586299147c44849201b9'),
 ('8313fe9a-1643-4b6b-951c-3aa8142304d4'::uuid,'ac7cb992e4d46595f46a563979806d76','15311ddc841999112d8aacb011a08330'),
 ('f06fdc21-a67f-473f-9ccd-69408808de7d'::uuid,'f4a456ec603ffdbaf332b34efc94d576','dbb19b3c0fbd4c0fbf7bf199fdb5922b'),
 ('caad2431-be3e-43a5-9d60-ee911549be62'::uuid,'cd7a83ba122cc7b08afca6dc584365e0','f9f2a36c50e3d09bd334829bc2398a5a'),
 ('53474b10-460a-462f-9442-5cbac7cb9391'::uuid,'532434a321dce552b55b7c0c4fbb78a2','45311cd2be1ca5a2b63f7d010ca32fb7'),
 ('b5ee51ff-9a70-4e3c-83d8-179709878ac9'::uuid,'fed979eb4cbb930d715ebd893e1ac5f2','de56d756334af69f9af45cf79ca233d8'),
 ('e7c1be75-c5bd-479d-a9bc-f254175b372d'::uuid,'8499459d6ef21f2c32283daa9a972761','338fa9b0466844399e4dbf772c0b5702')
), src AS (
 SELECT id AS cid,metadata->'foi_italia_page57' doc FROM public.ob_standard_criteria WHERE metadata?'foi_italia_page57'
), matches AS (
 SELECT c.id,v.id vid,v.taxon_id, d.doc,c.metadata->'foi_italia_page57' stored,e.prior
 FROM src d JOIN expected e USING(cid)
 JOIN public.ob_standard_criteria c ON c.id=d.cid
 JOIN public.ob_standard_versions v ON v.id=c.standard_version_id AND v.is_current AND v.organization_id='FOI'
 JOIN public.ob_standard_versions origin ON origin.id=(d.doc->>'source_version_id')::uuid
  AND origin.is_current AND origin.organization_id='FOI' AND origin.taxon_id=v.taxon_id
 JOIN public.ob_sources s ON s.id=origin.source_id AND s.organization_id='FOI'
 JOIN public.ob_taxa t ON t.id=v.taxon_id AND t.active AND t.group_code='EFI'
 WHERE md5((to_jsonb(c)-'updated_at'-'metadata'||jsonb_build_object('metadata',c.metadata-'foi_italia_page57'))::text)=e.prior
 AND md5(d.doc::text)=e.proof
 AND d.doc->>'criterion_id'=c.id::text AND d.doc->>'version_id'=v.id::text
 AND d.doc->>'taxon_id'=v.taxon_id::text AND d.doc->'full_validation'='false'::jsonb
 AND (d.doc->>'scope'='COMMON')=(origin.id<>v.id)
 AND c.metadata->>'source_document'=d.doc->>'document'
 AND origin.metadata#>>'{foi_italia_pdf_block34,sha256}'=d.doc->>'sha256'
 AND origin.metadata#>>'{foi_italia_pdf_block34,document}'=d.doc->>'document'
 AND origin.metadata#>>'{foi_italia_pdf_block34,edition}'=d.doc->>'edition'
 AND (NOT c.metadata?'foi_italia_page57' OR c.metadata->'foi_italia_page57'=d.doc)
), counts AS (
 SELECT count(*) criteri,count(DISTINCT vid) versioni,count(DISTINCT taxon_id) specie,
 count(DISTINCT doc->>'sha256') fascicoli,count(DISTINCT doc->>'publication_item') voci_avviso,
 count(*) FILTER(WHERE doc->>'scope'='COMMON') comuni,
 count(*) FILTER(WHERE doc->>'scope'='VARIETY') specifici,
 count(*) FILTER(WHERE doc?'qualification') tolleranze,
 count(*) FILTER(WHERE doc?'non_judgment') non_giudizio,
 count(*) FILTER(WHERE doc?'admission') ammissione,
 count(*) FILTER(WHERE stored=doc) presenti FROM matches
), result AS (
 SELECT criteri=108 AND versioni=19 AND specie=4 AND fascicoli=12 AND voci_avviso=16 AND comuni=56 AND specifici=32
 AND tolleranze=1 AND non_giudizio=2 AND ammissione=1 AS ready,* FROM counts
)
SELECT ready AND presenti=108 AS ok, * FROM result;
