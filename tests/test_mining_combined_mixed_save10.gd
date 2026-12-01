extends SceneTree

const BUNDLE_FIXTURE := "res://test-results/e1-combined-mining-large-round10-a/mixed_fixture/fixture_bundle_west04.json"
const FrameBundle = preload("res://tests/mining_bundle_combined10.gd")
const FROZEN := {"res://assets/art/action_v6/mining_frame_family_candidate01/north_crystal_deep01/body_north_material_preparation_K0.png": "acd488e0f9ef98697435c32acb4fc57d2638a156d306e45e70deebaf1ae9577b", "res://assets/art/action_v6/mining_frame_family_candidate01/north_crystal_deep01/body_north_material_preparation_K1.png": "fd4f9d9cabb6ceec6297e5534877e783e9b0beeba7153c6dc3f335c9bdca1ca6", "res://assets/art/action_v6/mining_frame_family_candidate01/north_crystal_deep01/north_crystal_deep_k2.png": "74093fdacfd9d79b3c142d37aa30d2a9d62c3aaac88f9e33ca684e6b1da402f7", "res://assets/art/action_v6/mining_frame_family_candidate01/north_crystal_deep01/north_crystal_middle_k2.png": "3e5ca70f400fdd5ee8532ae7a794934c6fd816134a33c8d7681152ee1ccd59d2", "res://assets/art/action_v6/mining_frame_family_candidate01/north_crystal_deep01/north_crystal_near_k2.png": "dd593ec2545dec34e6b745b4273b2f87c2e25c70d71a1fbcec163d7981ecfd28", "res://assets/art/action_v6/mining_frame_family_candidate01/north_crystal_deep01/north_material_far_k2.png": "27716846e101628cfb230e5bfbb2cf9f659d12eb1963aef573b63f6edea5e204", "res://assets/art/action_v6/mining_frame_family_candidate01/north_reach01/body_large_0ms.png": "a57ec365844d6f0d8a8bcf9fc9d242f63e60d3a1bc368b93196d45b4cf5867f4", "res://assets/art/action_v6/mining_frame_family_candidate01/north_reach01/body_large_100ms.png": "b603aec853a1f36187ce72a3038fa300d4f13c7600acb205d38802a2f4974cb2", "res://assets/art/action_v6/mining_frame_family_candidate01/north_reach01/body_large_140ms.png": "4c4e9f3d34b2a3ddb0bcff2bbbbc142ca0ca2901eb5c96473e696488b67f96e0", "res://assets/art/action_v6/mining_frame_family_candidate01/northeast_reach01/impact_grips01.png": "06a0b820b722d88690a42801ee76f105d079e95c12700ddfeccda060c4813a17", "res://assets/art/action_v6/mining_frame_family_candidate01/northeast_reach01/recovery_grips01.png": "77d78f83369eebad6da65287e7c048a9a52189a0553c2a3775414fb18e9b4719", "res://assets/art/action_v6/mining_frame_family_candidate01/northeast_supplement01/grips.png": "84d13719b6b038739a4d3a6c6150d381712acf5529053d2c3f1f4196808d2038", "res://assets/art/action_v6/mining_frame_family_candidate01/northeast_supplement01/recovery.png": "4ec8b779a03bec06edc9cc2bbed6ab149916abb37206ce83f9f86f68d2b33104", "res://assets/art/action_v6/mining_frame_family_candidate01/northeast_supplement01/vertex.png": "956102685a56bfeac5e8219e9da6462ecd1433b68c2a4b4c4d792321a638a9fb", "res://assets/art/action_v6/mining_frame_family_candidate01/northeast_wrist01/impact_recovery.png": "4db6978b4dfb0e3d59c4599f24cf7dd52fc9734452f8b41f7334ad2001fe2450", "res://assets/art/action_v6/mining_frame_family_candidate01/northeast_wrist01/impact_recovery_authored.png": "c68afca918f5d25335378ab9394d6620b894de54b56449e8d547a3e7531e1953", "res://assets/art/action_v6/mining_frame_family_candidate01/northeast_wrist01/windup_stone_corridors.png": "7b3f5b60838194f6e23311caf040ff9ff2db8ba9a5edc210b2cd75c4205f65a4", "res://assets/art/action_v6/mining_frame_family_candidate01/northwest_edge01/body_100ms.png": "03f9cd7e2ec9bec997672b8f4d314738e0bc3aaa5b6df84de8fd7f3620922ccc", "res://assets/art/action_v6/mining_frame_family_candidate01/northwest_edge01/body_140ms.png": "126d18cf39a665a7830b9179433baf24db641313c9a41062ed5696584e5e7117", "res://assets/art/action_v6/mining_frame_family_candidate01/northwest_edge01/body_180ms.png": "3674294741d6344c3d2f9688a00c19ff3fc580d79cdae53ba720eb1317afcdb3", "res://assets/art/action_v6/mining_frame_family_candidate01/northwest_front01/body_140ms.png": "8d43a9f7d67e9db6dae5697aa56c90f0b66a746d1867ce1dbb83708ccaa8bb7c", "res://assets/art/action_v6/mining_frame_family_candidate01/northwest_large_corridor01/arms_140.png": "01ff17157254e653e6883f79e923c68d4a1d55a78b0fd28ed4667fb6ac65857d", "res://assets/art/action_v6/mining_frame_family_candidate01/northwest_large_corridor01/arms_180.png": "00763d9836fde8ebfb64321e7216bbc26f56ed65e0dfcd590fdecf8aeaf199b2", "res://assets/art/action_v6/mining_frame_family_candidate01/northwest_large_extreme01/extreme_140.png": "05f716a5bec385b05f57e7d0cd1af318eafe837313e8e2eda9850740786a7241", "res://assets/art/action_v6/mining_frame_family_candidate01/northwest_large_extreme01/extreme_180.png": "44f14e3f6b9ff2ab3c15ce62a8730155ab504ad2d7955276f737d37ad857a588", "res://assets/art/action_v6/mining_frame_family_candidate01/northwest_large_right01/right_140.png": "b47c420d23356bebb2631b05586d33c5cb8f75129d7b36b2f63c01d7fcd17700", "res://assets/art/action_v6/mining_frame_family_candidate01/northwest_large_right01/right_180.png": "5bfd59560b79a86b0adc55ecae79a2ac9b8d8cff93274783bff17c465d556015", "res://assets/art/action_v6/mining_frame_family_candidate01/northwest_rates02/reach_140.png": "2ea9fde58216fc46ef5c5578ed1560bef36084e7b2d6953c8b76de85bcc7c2b8", "res://assets/art/action_v6/mining_frame_family_candidate01/northwest_rates02/reach_180.png": "e84367b5d310c8eb669425ae6d995a60dae810cf1c2d9c065fa368bb0d22dc7c", "res://assets/art/action_v6/mining_frame_family_candidate01/northwest_windup01/body_0ms.png": "1b31e46b11b6e0a912c81d8e862e2d4b85a29135d51368a34c1fa748dd11b69e", "res://assets/art/action_v6/mining_frame_family_candidate01/northwest_windup01/body_100ms.png": "364df33a86931507348ede5c9d12b99dbcda5c64f602904e8647480f87fe47c8", "res://assets/art/action_v6/mining_frame_family_candidate01/south_cuff01/body.png": "d1554a2bb8d10a36949cb407141af185ee61b6da123d884d064451091a9c535b", "res://assets/art/action_v6/mining_frame_family_candidate01/south_cuff01/body_extended.png": "5505d68620d8a542846a579afbd9412f60786717a93cfd493eaff548b26f272d", "res://assets/art/action_v6/mining_frame_family_candidate01/south_large_deep01/south_large_poses01.png": "9ddcfab1ac283db5c1012913a30a9a24d4d277c894b2b2f3e95d3f16e3a379ae", "res://assets/art/action_v6/mining_frame_family_candidate01/southeast_cuffs02/body_left.png": "096c91138efcda540117f3035a69fc066f8e31dd3d721ef19c9d9219a8b2835d", "res://assets/art/action_v6/mining_frame_family_candidate01/southeast_cuffs02/body_right.png": "a8cb844c1d516490947e0e6f64c590157197cddc5e5857a0fa1081db46e88a98", "res://assets/art/action_v6/mining_frame_family_candidate01/southeast_holdout_long01/body.png": "237e9d0d411baf40e3fb5763fd7f920f948a0234201035efd3e93f9207cf7608", "res://assets/art/action_v6/mining_frame_family_candidate01/southeast_holdout_short01/body.png": "34432d326f270d436349b211b7e2782d344623914f408e5f2a2a1979bf1e40e4", "res://assets/art/action_v6/mining_frame_family_candidate01/west/west_variants04.json": "806fa2baaa01e2475742689b2757266aed8ac744e7dfed188d5b900474749fd1", "res://assets/art/action_v6/mining_frame_family_candidate01/west_reach01/impact.png": "570e52553e285b3ed5d5093d72e5c1a8d53a3bd5aecd48a2d91c8617260d95d4", "res://assets/art/action_v6/mining_frame_family_candidate01/west_reach01/recovery.png": "454456d5996d6f237ba4bb55dee949cd5b9f728243874836bd7d27f8962d83bf", "res://assets/art/action_v6/mining_frame_family_candidate01/west_reach01/registration01.json": "dd3ea4e7415f9286c5a8f06322f4c7b5c3d0e62f8284bc407ef31968ca0cf259", "res://assets/art/action_v6/mining_publication.json": "e46c98092b182a75236f8a2d9e4a115b513317e1b04c7dc45bd36726174ec30b", "res://assets/art/tile_resources_v1/large_family01/copper_2x2/take02/source.png": "23d03a8ba3aa15884fa96380487502bec368d1243af687cadfee5c56d7a8b93f", "res://assets/art/tile_resources_v1/pilot_stone01/source.png": "293cdd956925e1c817d73275271c39cbe2c0ecf02ca01a5a78bd7dae336df300", "res://assets/art/tile_resources_v1/small_family02/copper/take01/source.png": "08a10229373f9d9c94dd103dcbda6834c536ac7a162ffc0a7cc66f06e75f53c2", "res://assets/art/tile_resources_v1/small_family02/crystal/take02/source.png": "63073664953e32e5cb47bbd6355f7a1929c071ae293d2bd944ba0ab325b8025e", "res://assets/art/tile_resources_v1/small_family02/iron/take01/source.png": "7bf7aa027f8b394009d13d55917ca784e0e9d48701246c9da105f552bc52975b", "res://docs/evidence/e1_mining_frame_integration_20261112/bundle01/authored01/copper_1x1_fixture01.json": "568c38ad3e55c942fe800e67e741472ef88f484b4c360c52b93010ed0c9739e6", "res://docs/evidence/e1_mining_frame_integration_20261112/bundle01/authored01/copper_2x2_fixture01.json": "6c43049f2b2d19187fa63080d5ca3ba6db2a489098d5e2b896e80d39a4f44977", "res://docs/evidence/e1_mining_frame_integration_20261112/bundle01/follow02/prepare_follows02.py": "52ac748099dce0b52fbebbc2cf71a84764a508072a6d62eb706f533e46cc9e50", "res://docs/evidence/e1_mining_frame_integration_20261112/bundle01/materials01/angles01/combined01/choose_southwest01.gd.txt": "f0d577410a873faa7ac4f5795da3317b93ad0d6549c5d64763bbf654b6ec1982", "res://docs/evidence/e1_mining_frame_integration_20261112/bundle01/materials01/angles01/combined01/run_combined_mining01.py": "91f72b738567d1f845e6444e3e041650765ceb23ce70313c534df8cf3591e6c7", "res://docs/evidence/e1_mining_frame_integration_20261112/bundle01/materials01/angles01/combined02/choose_west_small01.gd.txt": "76a0f4cb986fb10e25d4e5e4da8df4911c3c067c08b75093ffb12185bac8a038", "res://docs/evidence/e1_mining_frame_integration_20261112/bundle01/materials01/angles01/combined02/run_combined_mining02.py": "cab45d713ae92da111b9592dfb4bdd0053278583410c612384d7e5163c5c5270", "res://docs/evidence/e1_mining_frame_integration_20261112/bundle01/materials01/angles01/combined02/west_paid01.gd.txt": "8d5dd28ba07eaee738eb630458d483022367b4908b6514bd123eb8df251d9ae5", "res://docs/evidence/e1_mining_frame_integration_20261112/bundle01/materials01/angles01/combined03/run_combined_mining03.py": "dfe84becb50b29b38c05de7b352565a0464953c0c70cb563c50059a7eab150dc", "res://docs/evidence/e1_mining_frame_integration_20261112/bundle01/materials01/angles01/combined04/run_combined_mining04.py": "c1a3252caa619b1029c63872a0e1b40aff4c51172d01e0549a5f5522c0aff7e3", "res://docs/evidence/e1_mining_frame_integration_20261112/bundle01/materials01/angles01/combined05/run_combined_mining05.py": "9c3a55d48b416dac93467a4936ab6ea2fca3b69210895dc757873f4c077e777a", "res://docs/evidence/e1_mining_frame_integration_20261112/bundle01/materials01/angles01/combined06/run_combined_mining06.py": "3b8ebd44e642e40d43a7075c9c9b04a2fe3be6adc29c3431f66d995e20817690", "res://docs/evidence/e1_mining_frame_integration_20261112/bundle01/materials01/angles01/combined07/run_combined_mining07.py": "8ea0f856adf705101b7f4674e204dfc578464426fe719702ee551b36190a7135", "res://docs/evidence/e1_mining_frame_integration_20261112/bundle01/materials01/angles01/combined08/run_combined_mining08.py": "9eca08b648f336d9e0cf119b571418ad947083cac387612848619ae808c3e336", "res://docs/evidence/e1_mining_frame_integration_20261112/bundle01/materials01/angles01/combined09/run_combined_mining09.py": "82a9c0cbd8d153957da1f24e2fa685662f7a54d9119bb3963cd34cfffe66c453", "res://docs/evidence/e1_mining_frame_integration_20261112/bundle01/materials01/angles01/combined10/run_combined_mining10.py": "05c65bbd57fc4427f118fea657d5a39fcb0bdad2574194485a2ef800a2c0b895", "res://docs/evidence/e1_mining_frame_integration_20261112/bundle01/materials01/angles01/northeast_windup01/k2_recovery01/authored01/atlas_receipt01.json": "60739cbfa5110d96d1a4fe99884543da76be75f9bcac60acbe1e304c60716a35", "res://docs/evidence/e1_mining_frame_integration_20261112/bundle01/materials01/angles01/northeast_windup01/k2_recovery01/authored01/impact_recovery_authored.png": "c68afca918f5d25335378ab9394d6620b894de54b56449e8d547a3e7531e1953", "res://docs/evidence/e1_mining_frame_integration_20261112/bundle01/materials01/angles01/northeast_windup01/k2_recovery01/authored01/impact_recovery_authored.png.import": "d29c8f74bb6a3bb023d6e237fc8f05d0182d1ba94a02b7b2b9e30bfb0b57dc2f", "res://docs/evidence/e1_mining_frame_integration_20261112/bundle01/materials01/angles01/northeast_windup01/k2_recovery01/impact_recovery.png": "4db6978b4dfb0e3d59c4599f24cf7dd52fc9734452f8b41f7334ad2001fe2450", "res://docs/evidence/e1_mining_frame_integration_20261112/bundle01/materials01/angles01/northeast_windup01/k2_recovery01/impact_recovery.png.import": "1ee86dc02390e4643b90ae4c131fdf971bb777752f26d7d94cc4941a48ff7b21", "res://docs/evidence/e1_mining_frame_integration_20261112/bundle01/materials01/angles01/northeast_windup01/k2_recovery01/native01.zip": "fdbfcb7a564f73e1bacbe1ff73a8195f08784b691742d1b2e536eef1e8cd696b", "res://docs/evidence/e1_mining_frame_integration_20261112/bundle01/materials01/angles01/northeast_windup01/k2_recovery01/ne_k2_recovery_increment01.patch": "eefb0ae55dc5abe6de5168a680e31fa4246d6f27a012bbea2db14e669d6a6c6a", "res://docs/evidence/e1_mining_frame_integration_20261112/bundle01/materials01/angles01/northeast_windup01/wrist_integration03/native01.zip": "c19a3e9d51edfaa68c4d7a1a2dd935ba7cb064b9eb290b3c9eccd590229f4625", "res://docs/evidence/e1_mining_frame_integration_20261112/bundle01/materials01/angles01/northeast_windup01/wrist_integration03/ne_windup_candidate03.patch": "fdba6ebec5382b7ff06c983b9b704228147ee525e13fe0b7bbb6eb58e84cc8ba", "res://docs/evidence/e1_mining_frame_integration_20261112/bundle01/materials01/angles01/northeast_windup01/wrist_integration03/windup_stone_corridors.png": "7b3f5b60838194f6e23311caf040ff9ff2db8ba9a5edc210b2cd75c4205f65a4", "res://docs/evidence/e1_mining_frame_integration_20261112/bundle01/materials01/angles01/northeast_windup01/wrist_integration03/windup_stone_corridors.png.import": "3b6c9e74ef5ab2e85c59ecc2d0c0e6ca470c313ef284acc6982884e314d142c7", "res://docs/evidence/e1_mining_frame_integration_20261112/bundle01/materials01/angles01/seed_sweep01/cell_mark01/frame_contact_cell_bounds01.gd.txt": "8b42ff5f710ef07e19687086bbc6fba9a8b1bee01bdfdf06cd38deea67c7b706", "res://docs/evidence/e1_mining_frame_integration_20261112/bundle01/materials01/angles01/sight_corner01/continuous01/crystal_corner_paid01.gd.txt": "1ea03f770420a48dc02567e8866e2075df79c1c88dd6751b99f6f64a5e16a994", "res://docs/evidence/e1_mining_frame_integration_20261112/bundle01/materials01/angles01/sight_corner01/continuous01/world_mining_sight01.gd.txt": "d6b6480da402a1c1c0542c141c42bb98c82b259c730b424dd31ba5913bbee055", "res://docs/evidence/e1_mining_frame_integration_20261112/bundle01/materials01/angles01/southern_fractional01/choose_southwest_large07.gd.txt": "3ab71dd33a097510b0bdb2b4bdd2af8eeb838c19a3d751dcbe26e2900fdedb82", "res://docs/evidence/e1_mining_frame_integration_20261112/bundle01/materials01/angles01/southern_fractional01/k2_only03/art_receipt01.json": "a5227ecd1062ac51a9382bcb317c62301899941603d50efd6fae6c37dfaca390", "res://docs/evidence/e1_mining_frame_integration_20261112/bundle01/materials01/angles01/southern_fractional01/k2_only03/south_large_deep01.gd.txt": "ad97bc26f9d6bdfbbd7fa517b935cedd591f6046cbdbcef9f4ace2704ae86478", "res://docs/evidence/e1_mining_frame_integration_20261112/bundle01/materials01/angles01/southern_fractional01/k2_only03/south_large_poses01.png": "9ddcfab1ac283db5c1012913a30a9a24d4d277c894b2b2f3e95d3f16e3a379ae", "res://docs/evidence/e1_mining_frame_integration_20261112/bundle01/materials01/angles01/southern_fractional01/south_large_k2_only01.gd.txt": "944cdc96780eb6e09b93d9ac021d8f709e4638b20c785a1c6ec9908026eb21fe", "res://docs/evidence/e1_mining_frame_integration_20261112/bundle01/materials01/angles01/southwest_reach01/candidate01.gd.txt": "9a510faa9042dc627150282cdbba5b35c53ea1cdd98f5e8b763fb726b9db3954", "res://docs/evidence/e1_mining_frame_integration_20261112/bundle01/materials01/crystal_1x1_fixture01.json": "3a91e545b428e178a1ef8d3bd0c15d2418d9e37a0c23216831bfdb00eab41ad3", "res://docs/evidence/e1_mining_frame_integration_20261112/bundle01/materials01/fixture_surfaces01.json": "2dae0090fe384ae8d6bc630e5f737013b67c2b3a834953dca4037e3cbd969333", "res://docs/evidence/e1_mining_frame_integration_20261112/bundle01/materials01/iron_1x1_fixture01.json": "21fe44288111f683f8922044da8cec4fc6cc1411e7309090471a2d2d777be114", "res://docs/evidence/e1_mining_frame_integration_20261112/bundle01/materials01/mixed_floor_small_reload01.gd.txt": "155677d654320c814878c5dee963186f3495c088c9b288f1f91b259874c34985", "res://docs/evidence/e1_mining_frame_integration_20261112/bundle01/materials01/run_mixed_floor_save01.py": "21cd58931326c46bf9bd201f4dc412a7eb5d670fa256f22811f9a9fad76b57fc", "res://docs/evidence/e1_mining_frame_integration_20261112/bundle01/materials01/stone_1x1_fixture01.json": "4dda90eb23376437357f810491d269b37d34bd7c11069a03e4e17bf84c730f91", "res://docs/evidence/e1_mining_frame_integration_20261112/east01/corridor01/east_corridor01.gd.txt": "73ff52095cec5915cac2807be95fa3f863d5f4451b5dd34ff38947c2e067c1a9", "res://docs/evidence/e1_mining_frame_integration_20261112/north01/crystal_deep01/art_receipt01.json": "56473be64253d4ed9278d538ba910a3f9703df2aef8025cc51a3907ee0b9e4f3", "res://docs/evidence/e1_mining_frame_integration_20261112/north01/crystal_deep01/generated_helper01.gd.txt": "76de8d5547fa61c08982898a082b80af471ea16c7b05d42afb156a0c21217f58", "res://docs/evidence/e1_mining_frame_integration_20261112/north01/crystal_deep01/north_crystal_deep_k2.png": "74093fdacfd9d79b3c142d37aa30d2a9d62c3aaac88f9e33ca684e6b1da402f7", "res://docs/evidence/e1_mining_frame_integration_20261112/north01/crystal_deep01/north_crystal_middle_k2.png": "3e5ca70f400fdd5ee8532ae7a794934c6fd816134a33c8d7681152ee1ccd59d2", "res://docs/evidence/e1_mining_frame_integration_20261112/north01/crystal_deep01/north_crystal_near_k2.png": "dd593ec2545dec34e6b745b4273b2f87c2e25c70d71a1fbcec163d7981ecfd28", "res://docs/evidence/e1_mining_frame_integration_20261112/north01/crystal_small14401/north_crystal_family.gd.txt": "ce4b743d72f8f421feb123b9ea868a3f16fec2f10f55534d9478e7ca3e3458df", "res://docs/evidence/e1_mining_frame_integration_20261112/north01/crystal_small14401/north_crystal_helper.gd.txt": "76a2989e0ccd11529a223375ddf56fc17a99755106dac47851f098e763355f22", "res://docs/evidence/e1_mining_frame_integration_20261112/north01/material_small01/body_north_material_preparation_K0.png": "acd488e0f9ef98697435c32acb4fc57d2638a156d306e45e70deebaf1ae9577b", "res://docs/evidence/e1_mining_frame_integration_20261112/north01/material_small01/body_north_material_preparation_K1.png": "fd4f9d9cabb6ceec6297e5534877e783e9b0beeba7153c6dc3f335c9bdca1ca6", "res://docs/evidence/e1_mining_frame_integration_20261112/north01/material_small01/family_far_preparation01.gd.txt": "2f255ce217e8e0fb19dcf99a226e6646fe42d956cb0a2255b993eafaf989d85b", "res://docs/evidence/e1_mining_frame_integration_20261112/north01/material_small01/generated_helper01.gd.txt": "33d9c0a3da16fe267a33a15567ea5490c4868be008f423f567bec514a184f082", "res://docs/evidence/e1_mining_frame_integration_20261112/north01/material_small01/north_material_far_k2.png": "27716846e101628cfb230e5bfbb2cf9f659d12eb1963aef573b63f6edea5e204", "res://docs/evidence/e1_mining_frame_integration_20261112/north01/material_small01/north_small_materials.gd.txt": "ef00348b5692434b519c8f63c423d0b59ce14a96426c527489d24d4b11486dac", "res://docs/evidence/e1_mining_frame_integration_20261112/northwest01/corridor01/northwest_corridor01.gd.txt": "5a367fd4f2a51b4f70b6fecf1820ccec1323adeeb1aaa27e93620cec222ae9b6", "res://docs/evidence/e1_mining_frame_integration_20261112/northwest01/corridor01/trace_nw_corridor01.gd.txt": "71267f229a41f15cae4f4718a0f6666813a0c58081efe8cb52d32596f7bfd58c", "res://docs/evidence/e1_mining_frame_integration_20261112/northwest01/large_corridor01/arms_140.png": "01ff17157254e653e6883f79e923c68d4a1d55a78b0fd28ed4667fb6ac65857d", "res://docs/evidence/e1_mining_frame_integration_20261112/northwest01/large_corridor01/arms_180.png": "00763d9836fde8ebfb64321e7216bbc26f56ed65e0dfcd590fdecf8aeaf199b2", "res://docs/evidence/e1_mining_frame_integration_20261112/northwest01/large_corridor01/atlas01.json": "5473ae9d3481b340b2cb8680bd2384d1b5ea27808708f313da5f7105acfdd46f", "res://docs/evidence/e1_mining_frame_integration_20261112/northwest01/large_corridor01/northwest_large_corridor01.gd.txt": "dc714d2432e152d21528218de85cf74cfd0fef3c5fa8aafd48e31ef19611af5d", "res://docs/evidence/e1_mining_frame_integration_20261112/northwest01/large_corridor01/run_nw_large_corridor01.py": "32263fac20cb0f58c15b4515cd985ebe69e6e8bd9033637dc2349df561acf0cc", "res://docs/evidence/e1_mining_frame_integration_20261112/northwest01/large_extreme01/atlas01.json": "507e4684358d1a0ad37991c266090da5960d448c007c636a61f46932b92821e3", "res://docs/evidence/e1_mining_frame_integration_20261112/northwest01/large_extreme01/extreme_140.png": "05f716a5bec385b05f57e7d0cd1af318eafe837313e8e2eda9850740786a7241", "res://docs/evidence/e1_mining_frame_integration_20261112/northwest01/large_extreme01/extreme_180.png": "44f14e3f6b9ff2ab3c15ce62a8730155ab504ad2d7955276f737d37ad857a588", "res://docs/evidence/e1_mining_frame_integration_20261112/northwest01/large_extreme01/northwest_large_extreme01.gd.txt": "ef1dbd6179419658867fb6f3aa6c6e572a9fe93f9a595810d48d7f059c1915b4", "res://docs/evidence/e1_mining_frame_integration_20261112/northwest01/large_right01/atlas01.json": "839bdbb02ddf52c2ac2d60529f57e149fa4f4b10336a25df2560eefdb4783c96", "res://docs/evidence/e1_mining_frame_integration_20261112/northwest01/large_right01/northwest_large_right01.gd.txt": "9e6115e540fa1c70a251568203bf31d47935d042a2b1e42ec6705e0e01002da6", "res://docs/evidence/e1_mining_frame_integration_20261112/northwest01/large_right01/right_140.png": "b47c420d23356bebb2631b05586d33c5cb8f75129d7b36b2f63c01d7fcd17700", "res://docs/evidence/e1_mining_frame_integration_20261112/northwest01/large_right01/right_180.png": "5bfd59560b79a86b0adc55ecae79a2ac9b8d8cff93274783bff17c465d556015", "res://docs/evidence/e1_mining_frame_integration_20261112/northwest01/large_right01/run_nw_large_right01.py": "8cf40456297a41d37d52a257ed68c6d5a7ad7a304d66f17f0f90d7ad01d204cf", "res://docs/evidence/e1_mining_frame_integration_20261112/northwest01/rates02/atlas01.json": "ffa6148f1a358f8b49084f9cf0e4ca969b86bf69da07cd55ee24f2d13270fbef", "res://docs/evidence/e1_mining_frame_integration_20261112/northwest01/rates02/northwest_rates02.gd.txt": "8b228b034d4ef8bb732ac2ccac391f78e5f2b16c82e7994802bfb0596aa10bd0", "res://docs/evidence/e1_mining_frame_integration_20261112/northwest01/rates02/reach_140.png": "2ea9fde58216fc46ef5c5578ed1560bef36084e7b2d6953c8b76de85bcc7c2b8", "res://docs/evidence/e1_mining_frame_integration_20261112/northwest01/rates02/reach_180.png": "e84367b5d310c8eb669425ae6d995a60dae810cf1c2d9c065fa368bb0d22dc7c", "res://docs/evidence/e1_mining_frame_integration_20261112/south01/corridor02/south_corridor02.gd.txt": "564fe3f704fb1c45e5555b453526179e4c1614addff9d099ef18194ea02f8c13", "res://docs/evidence/e1_mining_frame_integration_20261112/southeast01/corridors01/candidate04.gd.txt": "16b4eb87b2e80c86858dae8ccb627b6494763b8620c584ea99bf0079d1aa65d2", "res://docs/evidence/e1_mining_frame_integration_20261112/southeast01/corridors01/holdout_large01/candidate06.gd.txt": "c896a96633ff8b39236de833663dc42f5b66e92291c3797fb949ab184c87e56c", "res://docs/evidence/e1_mining_frame_integration_20261112/southeast01/corridors01/holdout_large01/long_cuff01/body_long.png": "237e9d0d411baf40e3fb5763fd7f920f948a0234201035efd3e93f9207cf7608", "res://docs/evidence/e1_mining_frame_integration_20261112/southeast01/corridors01/holdout_large01/long_cuff01/candidate08.gd.txt": "9049cb626ed6038560441e3c63cd7fe81f1f651f5a18919e5d6c8fac4188a8ae", "res://docs/evidence/e1_mining_frame_integration_20261112/southeast01/corridors01/holdout_large01/long_cuff01/source_receipt01.json": "323d5fa7d6d8556d8f7618e0fa8af27ec0a4239e6de64b1b9f376575d91bd77f", "res://docs/evidence/e1_mining_frame_integration_20261112/southeast01/corridors01/holdout_large01/short_cuff01/body_short.png": "34432d326f270d436349b211b7e2782d344623914f408e5f2a2a1979bf1e40e4", "res://docs/evidence/e1_mining_frame_integration_20261112/southeast01/corridors01/holdout_large01/short_cuff01/candidate07.gd.txt": "c5d7e55ef8e79bf2c4f5dec268adfcc6582b408273d60bb6d4d13fda33f58b50", "res://docs/evidence/e1_mining_frame_integration_20261112/southeast01/corridors01/holdout_large01/short_cuff01/source_receipt01.json": "ced96d61024d4fdcc7ed67487093ef47ec6688fb5e82ffae276fec4c1936f2e1", "res://docs/evidence/e1_mining_frame_integration_20261112/southeast01/corridors01/holdout_small01/candidate11.gd.txt": "252a17ca00df617d50e77ce7e65458c6b495ddd7e5306362d67c539cfb00d502", "res://docs/evidence/e1_mining_frame_integration_20261112/southeast01/corridors01/rates01/candidate05.gd.txt": "5ff867ba94ee084a744099fa9e097a237d747b230e7dc5053cd270786d3a61e1", "res://docs/evidence/e1_mining_frame_integration_20261112/west_gap04/west_variants05.json": "67708f65f7d090b342ce48e34bd77bfd984fa9c694f98eb9395f6871c07472e7", "res://docs/evidence/e1_mining_progression_20261112/run_candidate_campaign01.py": "bb33bc0f242c3d788920f6ff05bed95acbbe0d6327eb4504c4a7d1c918a67bd9", "res://scenes/main.tscn": "184e520204960312e73c7da8115ff8ea34278048ed100e7c219b0b12c9cc3950", "res://scripts/main.gd": "74167b3a6e1e1bda50e7adc909e8562e71796e9ba85a16da20e5f501f8f54d26", "res://scripts/mining_family_catalog.gd": "f1010994cbea9155a5677306ba112537084c413ed40ac9fea5f8b364f78fba97", "res://scripts/mining_frame_bundle.gd": "1c63ef17d00b3ba51cdd99603be6328551fb15222ff9a802b2cd1329da36b790", "res://scripts/mining_frame_contact.gd": "a99edc1b6846fae0668f451ad112793ad75fc39a8765ef7fec31c81aa7cebd63", "res://scripts/mining_frame_family.gd": "6ffa8f04f74c469e0fb9c8ec616a5f1ac3f27cd1d1e4bf5af4dde6458a5f5984", "res://scripts/mining_frame_north.gd": "686fd3805c6728407b7c8ad7a3ce18ace69042ad776fe0da0a03077be56d08f7", "res://scripts/mining_frame_northeast_reach.gd": "5152ad5a849cf640674c467b66ba8a26f77ef3c0f05dbbc81e08d6d33a3088a3", "res://scripts/mining_frame_northeast_supplement.gd": "d7786181c1b6a784c74a4b541cc87190eaeafef43fa3576fdd8fb829f4ac20a0", "res://scripts/mining_frame_northwest_edge.gd": "ba40443d7f31c0f969377b6517c05ab92a85af3f881bcd20c849574c156516c8", "res://scripts/mining_frame_northwest_front.gd": "8cc13848b676de372b31ef3a0ec3b41587f9560f01044fddf36fded95cac2401", "res://scripts/mining_frame_northwest_windup.gd": "3d90a342ef20b3fbbdd5a1793fa32e3b1d28135997d6199959ed30c8f1eb2140", "res://scripts/mining_frame_south.gd": "650ef519eb5c25d4766e59aef1bb2fc034b8b3a334654570f8c831a351be7c71", "res://scripts/mining_frame_southeast.gd": "f4b7452d7bb200e968b8ee5e08661e1f06d90ff37dcb5d21def46bfcd70bfed5", "res://scripts/mining_frame_southwest.gd": "f19a1a4030317d9f0f91a03ddb09768143c97f84219150400b4d35b294782543", "res://scripts/mining_frame_west.gd": "750f06e7a423c3e154b64d64d984b5339c77e18d5c3841ce0b889aaa7afb042f", "res://scripts/mining_frame_west_reach.gd": "3d8d686d5dc181b962c39bb171fe766e23bb06d3ad7ac2551207c0f26b56fd49", "res://scripts/review/contact_fx_witness_depth01.gd": "4c4131e3f56031753965bc87538500aee02523f40de49c592f01064d2302c873", "res://scripts/world.gd": "0afd5a481d0d4021fbdd786acb9180f187056af6e1e3c27d3560b823f4db7f27", "res://test-results/e1-combined-mining-large-round10-a/mixed_fixture/fixture_bundle_west04.json": "6c27ebee54ee82909f4cd703424eec69bb357987723dfbc0111c144885a8ba27", "res://test-results/e1-combined-mining-se-ne-b/fixture/fixture_bundle_west04.json": "b31b8a7f98cde595623a294f2e13ea33c8373fff9d2a43d7aefa8beabf55f796", "res://tests/main_mining_campaign_candidate01.gd": "d0243b4938f3d0bc43452697f56dc61938fdd33b7c5141083f11738908bd4933", "res://tests/main_mining_combined03.gd": "a4f9fce0943d42814afce68bf21e2aa4f41f9f6adf15cacc1298a6895cde6445", "res://tests/main_mining_combined04.gd": "b4e72abf01540c34f781d63061f5d5984d268104912f2b06fc82d6ed208b9e34", "res://tests/main_mining_combined05.gd": "03b1c1b45af11445a5f515728e52e8957de45ea98c85368d4f37da789f6db430", "res://tests/main_mining_combined06.gd": "1a39bb3ab8e4ec8bad899d3ad6ecfce12c5146b2777dda27823c772de9bd55b6", "res://tests/main_mining_combined07.gd": "3c4de08f3315c48e9c535a61d9fa1a8bbf6b32705f50cc61f01ad3c846c8da12", "res://tests/main_mining_combined08.gd": "a7cc7aa9172ba5a64c7a94968b30a54097ac5617fa067d82286523de2445680c", "res://tests/main_mining_combined09.gd": "2f4d9fbdeaeb4a4b89749eb3100a2e241e92c689ce9255d2c65890a466d65296", "res://tests/main_mining_combined10.gd": "ac062cd786ff155520cd891a25feb88a3ffa2bb3c144bd13128ef4457d36da2b", "res://tests/main_mining_mixed_floor_save01.gd": "d0243b4938f3d0bc43452697f56dc61938fdd33b7c5141083f11738908bd4933", "res://tests/mining_bundle_combined03.gd": "a5b4f58a3dbe19e03bda3f5154736517dcd533ede50dffae1c1601703d311832", "res://tests/mining_bundle_combined04.gd": "fe3c89d461068a553c0de379e3863019e34d060156a6bedb5fcadc53cab2590e", "res://tests/mining_bundle_combined05.gd": "c3e43cd22d61b76972c89f8e4a8450fdb05f417182bce14189579c1ab3228e5a", "res://tests/mining_bundle_combined06.gd": "85c4aa3fa4ff3ac34ccf250bb81be8e537103ec716c45fec7f0f1a6b2d4e6b6b", "res://tests/mining_bundle_combined07.gd": "89db8d0b0960d8f946b3ba0dbcb0e76d97b5120a6ef80fbcb86e07f9bd849e7b", "res://tests/mining_bundle_combined08.gd": "dfdcc6546ff7446a88c57195ada94d70a3ea6a75f9a6584746e552c56376316d", "res://tests/mining_bundle_combined09.gd": "bd63b81456bd641978d525e4a5357fa9a2a24a7a9eb3a51d0a3f08f8cce5f56a", "res://tests/mining_bundle_combined10.gd": "15a26b0a1c443feccc295a1f7ca34a09489fafc7fa71192b18ab25a82e343423", "res://tests/mining_campaign_bundle_fixture01.gd": "c523f4b9a80b91bbf319caa633570d5618dcbded2de10e8bd18c80d03b3c480f", "res://tests/mining_campaign_candidate01.tscn": "b31b5711a9f1501a200577e9e219f6bb227d1cbb50e109029f805579793941cf", "res://tests/mining_combined03.tscn": "1294e6a7f902991d2a2d6095f188abb336c42e27e606b4df1b8b7c63cd2cb060", "res://tests/mining_combined04.tscn": "0ba73d5a2c8e42e712d118b9ed9f53dc4ceec3bb7a21cd51f3a8c507dec2bb21", "res://tests/mining_combined05.tscn": "a19d303babe16026f0e77e9341d5ce07518998620829bc3a6014fce63566010c", "res://tests/mining_combined06.tscn": "3552903024c17cfcbefa8e16bccbf3df20c560d73b640d88e72c2dec18a53c04", "res://tests/mining_combined07.tscn": "38f5d331d16559412cc102ede4430f782228f22a258b65f4f1c7b2ea8cfcfcab", "res://tests/mining_combined08.tscn": "1f298ef67a7430d2a1eadc08998616fba856879b18e506f4cedcf643a1f06eb2", "res://tests/mining_combined09.tscn": "81f4ac5931ac6693c0f6e1b74883898d468d14799b2e2e60dd4030a265b5761f", "res://tests/mining_combined10.tscn": "b35fd38003e8d06afd40fb8c53afe9252809c47e56ee488b93e7d77123966b41", "res://tests/mining_contact_combined03.gd": "53886d0b36613b11f7ba090bd912e4ad967037d372981a861a1ac2d66e5e6e66", "res://tests/mining_east_combined03.gd": "9938b3756a608801d744fcf083c960c67997c3fc6eae73d412a91a7c9a789a85", "res://tests/mining_family_combined03.gd": "9d9df6805675d1f5e3bcb09d822a12629d11e715c79e42973c164dfc64e2ea0c", "res://tests/mining_family_combined04.gd": "1e11f8de519e693d8a7352e530293532a673f63ca9c46e419e0b58fd27f3c8bd", "res://tests/mining_family_combined05.gd": "ec7725a61a964c3ff07b68e394af8c0b3cea502f6b6c901e8cf15aa41587f840", "res://tests/mining_family_combined06.gd": "0efb95fc195b87bb9e16b1784afb130a255e63a0674404dc115c25c2e535003b", "res://tests/mining_family_combined07.gd": "511b2b6e500cddc55956a863823f771a1df75bbe11ea80f094d9e038f58b5faf", "res://tests/mining_family_combined08.gd": "65fa2a0b76ffb7796bf285a3921aac41cdf955fe2727903deb1dee3a7ec09691", "res://tests/mining_family_combined09.gd": "dbf9c3ac60b64aec8d419941ed875f1c5667551e22a2bfbee5e2c071e57dd798", "res://tests/mining_family_combined10.gd": "79ddd704ad660f23640101d9132556edde1a5c98bec984b76946c371b57c450a", "res://tests/mining_feedback_production01.gd": "776e63ae1c5b314808c45c62b1e88d061585bb4479d45de43ccb9a89f30b419f", "res://tests/mining_frame_catalog_candidate01.gd": "087fe90a456b7d7588039eb3d1f8ee00126ac1d12da3a29b1ce1f64b3f5390a3", "res://tests/mining_mixed_floor_fixture01.gd": "965ed5dc3ccf8a92a902527b229e435a630c230e5db5c559dc663080c8b85bb6", "res://tests/mining_north_combined07.gd": "bef4bfe29b44983de594c7482b12754fee504bffc3e300da5412fb5d301bc1ed", "res://tests/mining_north_combined09.gd": "3a2373929e508da3cc58b952036501d42b3c02c031596fe7d1be148643168899", "res://tests/mining_north_deep_combined08.gd": "c94a33217aad0ea44871da8e4aed904a25ffcc86e63ef739fb0d55faf1100f0f", "res://tests/mining_north_deep_combined09.gd": "bf83d0f27981f20b5c894c05392bbec673fb3116cfb462fa9fb92bd500648c52", "res://tests/mining_northeast_small_impact_combined05.gd": "0dbca3e174da53292613d286cb3546609088863a616ffb95fac1b4ff8a1d1a25", "res://tests/mining_northeast_small_impact_combined06.gd": "ddab21988f2c7f5c5ea0fa09f61313f79c61eb8d1f3a759958dea52dacb1d375", "res://tests/mining_northeast_windup_combined03.gd": "bbefb29f18c869beb08e6414f1415a786846c3928a80462bc8d98277ea8e90f7", "res://tests/mining_northwest_combined04.gd": "4781e1dbd1587e5c6344770db6f51e15b85121813665bd201efd448b73a00166", "res://tests/mining_northwest_extreme_combined09.gd": "1fa6bfa1a60d7e7838393ccad078ad0a1f071bb2415ead5e4e88f2b71a3fa4e1", "res://tests/mining_northwest_extreme_combined10.gd": "8ddf4770c63883c93e911fea0c8ed45ead8d0d774290d86ebf1b09083a567fac", "res://tests/mining_northwest_large_combined08.gd": "fd8dcc3453ba9a1ba5a2c08ef3fca3c5b91c6ef0988571be982e0ce465d0a113", "res://tests/mining_northwest_rates_combined07.gd": "121468b53bac8d1a2bc4a8ce021d0075974019814360f2c28acb1a1ba1d28f90", "res://tests/mining_northwest_right_combined10.gd": "79bb0b4b9b79368a7548a8518010ed6b58310a68e5b1e89fae827edf4e20bd57", "res://tests/mining_south_combined03.gd": "564fe3f704fb1c45e5555b453526179e4c1614addff9d099ef18194ea02f8c13", "res://tests/mining_south_combined06.gd": "fbba0e6d33e114d740ceec1ce2cceb2b4989758a901fc7c302ab0f134821cabf", "res://tests/mining_south_combined09.gd": "c28e4256196572a151a334d0858dff20e493098030103877a6b3a56b4a0d5bfa", "res://tests/mining_south_combined10.gd": "920027d8731786b97055468b743ac016c09d988d61f418150e1aa2742e04f184", "res://tests/mining_southeast_combined03.gd": "16b4eb87b2e80c86858dae8ccb627b6494763b8620c584ea99bf0079d1aa65d2", "res://tests/mining_southeast_combined06.gd": "5ff867ba94ee084a744099fa9e097a237d747b230e7dc5053cd270786d3a61e1", "res://tests/mining_southeast_combined07.gd": "c896a96633ff8b39236de833663dc42f5b66e92291c3797fb949ab184c87e56c", "res://tests/mining_southeast_combined08.gd": "c5d7e55ef8e79bf2c4f5dec268adfcc6582b408273d60bb6d4d13fda33f58b50", "res://tests/mining_southeast_combined09.gd": "9049cb626ed6038560441e3c63cd7fe81f1f651f5a18919e5d6c8fac4188a8ae", "res://tests/mining_southeast_combined10.gd": "252a17ca00df617d50e77ce7e65458c6b495ddd7e5306362d67c539cfb00d502", "res://tests/mining_southwest_combined03.gd": "f2e9aeaa038b65a06ea550030d71feedb8bf7a93a1a565ef99186a4217313c1e", "res://tests/mining_southwest_combined06.gd": "279b1617bf10b326da4d8db93e846a3dba34632c0fb20507f0d182d373297f9a", "res://tests/mining_southwest_combined07.gd": "3f3673bc58c4d78bfe712f3dc9b8826cdbf546c65ddb617381a8c164150a96dc", "res://tests/test_copper_large_main_flow.gd": "84f2d4af35081f18e6d8ab05abb42a02d81faf3802c24648c7d471901f03c1dc", "res://tests/test_mining_campaign_bundle_probe01.gd": "091a8374dcbc5dff24c538d108235bab0e18c7c8a1615b016a64dc97c429ccef", "res://tests/test_mining_mixed_floor_probes01.gd": "51bf4dbfe5f1d84dc9cc0081f335f98558933ab5a354326deb5afbe1341c741f", "res://tests/world_mining_combined03.gd": "0fbb32376a24c365e01ef0b89108c759999e0228f9e6d3978343054e67ce9456"}
const ACTIVE_FRAME_FAMILY := "lunavale_mining_joint_four_static01"
## Opt-in copper2x2 take02 in a generated V2 floor through normal Main.
## Explicit copper1x1+2x2 art review is reinstalled on every scene creation.
## No resource/entity/HP/actor writes and no enemy override/clear are permitted.
const Driver = preload("res://tests/real_input_driver.gd")
const Shutdown = preload("res://tests/scene_shutdown.gd")
const Grid = preload("res://scripts/world_grid.gd")
const Intent = preload("res://scripts/work_intent.gd")
const Dispatch = preload("res://scripts/generation/dungeon_generator_dispatch.gd")
const PUBLISHED_FAMILY := "Lunavale_family_review03"
const PUBLISHED_PROFILE := "res://assets/art/action_v6/mining_lunavale_family02/full_approved01/profile_approved01.json"
const PUBLISHED_SHA := "fca2d75ca6387a7f968bec3388907cdaf00d1b24a3a83be9cc3dcb16c85682ae"
const SMALL_VARIANT := "res://assets/art/tile_resources_v1/small_family02/copper/take01/variant_pending01.json"
const LARGE_VARIANT := "res://assets/art/tile_resources_v1/large_family01/copper_2x2/take02/variant_pending02.json"
const SMALL_SOURCE := "res://assets/art/tile_resources_v1/small_family02/copper/take01/source.png"
const LARGE_SOURCE := "res://assets/art/tile_resources_v1/large_family01/copper_2x2/take02/source.png"
const INPUT_PINS := {
	SMALL_VARIANT:"a8821ebc1c515afc7fce7e67af221641fc1860c08c2053367e3bebb13c472e89",
	LARGE_VARIANT:"4f26ffd9f47b958a83fcf859d4c3a31885448234ad598ef973eca73d310069c5",
	SMALL_SOURCE:"08a10229373f9d9c94dd103dcbda6834c536ac7a162ffc0a7cc66f06e75f53c2",
	LARGE_SOURCE:"23d03a8ba3aa15884fa96380487502bec368d1243af687cadfee5c56d7a8b93f"
}
const CAPABILITIES := ["copper/1x1", "copper/2x2"]
const SIZES := [Vector2i.ONE, Vector2i(2, 2)]
const STEPS := [Vector2i.UP, Vector2i.RIGHT, Vector2i.DOWN, Vector2i.LEFT]
var main: Node
var game: Node
var driver: RefCounted
var output_root := ""
var owned_root := ""
var old_override := ""
var owns_override := false
var checks := 0
var failures: Array[String] = []
var source_before: Dictionary = {}
var stages: Array[Dictionary] = []
var strike_rows: Array[Dictionary] = []
var driver_sessions: Array[Dictionary] = []
var teardown_rows: Array[Dictionary] = []
var canonical: Dictionary = {}
var ore_id := ""
var ore_origin := Vector2i.ZERO
var first_cell := Grid.INVALID_CELL
var namespace_id := ""
var normal_publication: Dictionary = {}
var neighbors_before: Dictionary = {}
var review_pack: Dictionary = {}
var review_installs: Array[Dictionary] = []
var pose_rows: Array[Dictionary] = []

func _initialize() -> void:
	_run.call_deferred()

func _check(condition: bool, label: String) -> bool:
	checks += 1
	if not condition:
		failures.append(label)
		if driver != null: driver.mark("assertion_failed", {"message":label})
	return condition

func _run() -> void:
	var token := "%d_%d" % [OS.get_process_id(),Time.get_ticks_usec()]
	for argument: String in OS.get_cmdline_user_args():
		if argument.begins_with("--evidence-root=") and output_root.is_empty():
			output_root = argument.trim_prefix("--evidence-root=")
		else:
			push_error("Only one --evidence-root is supported; this harness makes no art capture")
			quit(2); return
	if output_root.is_empty(): output_root="res://test-results/copper_large_main_"+token
	if not output_root.begins_with("res://test-results/") or ".." in output_root or "\\" in output_root or DirAccess.dir_exists_absolute(output_root) or FileAccess.file_exists(output_root):
		push_error("Use a fresh bounded project test-results directory")
		quit(2); return
	if DirAccess.make_dir_recursive_absolute(output_root)!=OK:
		push_error("Cannot create evidence directory")
		quit(2); return
	game=root.get_node_or_null("Game")
	if not _check(game!=null,"Actual Game autoload exists"):
		await _finish(); return
	old_override=str(game.save_override)
	if not _check(old_override.is_empty(),"No other session owns the save override"):
		await _finish(); return
	owned_root="user://copper_large_main_"+token
	if not _check(not DirAccess.dir_exists_absolute(owned_root) and DirAccess.make_dir_recursive_absolute(owned_root)==OK,"Create exclusively owned progress directory"):
		await _finish(); return
	game.save_override=owned_root+"/state.json";owns_override=true
	source_before=_hashes()
	for path: String in FROZEN:
		if not _check(source_before[path]==FROZEN[path],"Signed candidate input: "+path):
			await _finish(); return
	for path: String in INPUT_PINS:
		if not _check(FileAccess.get_sha256(path)==INPUT_PINS[path],"Exact source/variant input:"+path):
			await _finish(); return
	root.size=Vector2i(960,540);root.content_scale_size=Vector2i(960,540)
	if not await _create_main():
		await _finish(); return
	if not await driver.activate_button("Nova história") or not await driver.activate_button("Abrir a porta"):
		await _finish(); return
	if not _check(main.started and not main.ui.modal and game.world_seed==81427 and game.day==1 and game.equipment==0,"Real title/prologue starts normal seed/day/starter"):
		await _finish(); return
	if not _check(game.has_method("select_dungeon_generation"),"Production Game exposes explicit generation selection before first floor"):
		await _finish(); return
	var selected: Dictionary=game.select_dungeon_generation(2,CAPABILITIES,SIZES,false)
	if not _check(bool(selected.get("valid",false)),"Explicit opt-in V2 selection accepts exact capacities/sizes:"+str(selected.get("reason_code",""))):
		await _finish(); return
	canonical=Dispatch.generate(2,"82424",1,false,CAPABILITIES,SIZES)
	if not _check(canonical.valid,"Independent canonical V2 reference generates for actual world seed/day"):
		await _finish(); return
	# Controlled entry uses the public production transition and its true spawn.
	# This fixture does not claim portal access/unlock or human discoverability.
	main.set_region("mine",Vector2.ZERO,false,1,false)
	if not _check(_in_floor() and main.world.configuration_error.is_empty(),"Normal Main/World first entry builds V2 floor without configuration error"):
		await _finish(); return
	if not _check(main.world.data==canonical.data,"World retains the literal canonical V2 layout without adding V1 cell fields"):
		await _finish(); return
	_check(main.hero==Grid.center(main.world.data.spawn),"Entry retains the generator's true spawn; no actor placement fixture")
	_check(main.enemies.size()==canonical.data.enemies.size(),"Normal Main instantiates every canonical enemy without clearing or a combat override")
	_check(main.world.resources.size()==canonical.data.ores.size()+canonical.data.chests.size(),"Normal World consumes complete canonical ore and chest rosters")
	_check(main.mining_family_review_snapshot().is_empty(),"Published mining family has no review injection")
	if not _check_review_coverage():
		await _finish(); return
	normal_publication=main.mining_family_production_snapshot().duplicate(true)
	namespace_id=str(game.current_dungeon_namespace())
	_check(namespace_id.begins_with("g2:"),"Active ordinal namespace explicitly belongs to generator2")
	var large: Dictionary=_choose_copper(Vector2i(2,2))
	if not _check(not large.is_empty(),"Unmodified generated roster contains a reachable real copper2x2"):
		await _finish(); return
	ore_id=str(large.id);ore_origin=large.tile_origin
	neighbors_before=_neighbors()
	_check(int(large.hp)==2 and game.get_resource_hp(ore_id,2)==2,"Generated shared initial HP is2")
	_check(_footprint_count(ore_id)==4,"One generated ID owns exactly four cells")
	for cell: Vector2i in _cells():
		_check(main.world.navigation.is_point_solid(cell) and not main.world.walkable(Grid.center(cell)),"AStar and real body collision reserve cell "+str(cell))
	_stage("generated_before_hit")
	var options: Array[Dictionary]=_approaches(ore_origin,Grid.INVALID_CELL)
	if not _check(not options.is_empty(),"First generated footprint has a navigable exterior approach"):
		await _finish(); return
	first_cell=options[0].cell
	if not await _approach(options[0]) or not await _strike(first_cell,2,1,0,0):
		await _finish(); return
	_check(_neighbors()==neighbors_before,"First strike leaves all other generated resources intact")
	_stage("partial_hp1")
	var saved_position: Vector2=main.hero
	var partial_inventory: Dictionary=game.inventory.duplicate(true)
	var partial_skills: Dictionary=game.skills.duplicate(true)
	if not await _save_via_pause("partial"):
		await _finish(); return
	var partial_sha:=FileAccess.get_sha256(game.save_override)
	await _destroy_main()
	if not await _create_main():
		await _finish(); return
	if not _check(main.ui.screen_id=="title" and not main.started,"Fresh normal Main opens title with existing isolated progress") or not await driver.activate_button("Continuar"):
		await _finish(); return
	if not _check(_in_floor() and not main.ui.modal,"Continue reconstructs active floor1 through normal load path"):
		await _finish(); return
	_check(bool(game.last_load_result.get("success",false)) and str(game.last_load_result.get("reason_code",""))=="loaded","Continue loads the actual primary save without backup recovery or lossy generator recovery")
	_check(FileAccess.get_sha256(game.save_override)==partial_sha,"Continue reads without rewriting the partial save file")
	_check(main.world.data==canonical.data and str(game.current_dungeon_namespace())==namespace_id,"Continue preserves complete canonical layout and generator namespace")
	_check(main.enemies.size()==canonical.data.enemies.size(),"Continue reconstructs the complete enemy roster without a V1-only cell assumption")
	_check(main.hero.distance_to(saved_position)<0.01,"Continue restores the naturally reached saved position")
	_check(_number_maps_equal(game.inventory,partial_inventory) and _number_maps_equal(game.skills,partial_skills),"Continue preserves inventory and skill values exactly in the JSON numeric domain")
	_check(game.get_resource_hp(ore_id,2)==1 and int(_resource(ore_id).get("hp",-1))==1,"Continue loads shared HP1 in Game ledger and rebuilt World resource")
	_check(main.mining_family_production_snapshot()==normal_publication and main.mining_family_review_snapshot().is_empty(),"Continue uses the same published normal mining family")
	_check(_neighbors()==neighbors_before,"Continue preserves every unrelated generated resource")
	if not _check_review_coverage():
		await _finish(); return
	_stage("continued_hp1")
	options=_approaches(ore_origin,first_cell)
	if not _check(not options.is_empty(),"A different occupied cell has an accessible real exterior approach"):
		await _finish(); return
	var second_cell: Vector2i=options[0].cell
	if not await _approach(options[0]) or not await _strike(second_cell,1,0,1,8):
		await _finish(); return
	_check(second_cell!=first_cell and bool(game.removed.get(ore_id,false)),"Second occupied cell depletes the same shared ID exactly once")
	_check(_neighbors()==neighbors_before,"Depletion never damages/removes unrelated resources")
	_check(_footprint_count(ore_id)==0,"Removed ID no longer owns any cell")
	for cell: Vector2i in _cells():
		_check(not main.world.navigation.is_point_solid(cell) and main.world.walkable(Grid.center(cell)),"Depletion releases AStar and real collision together for "+str(cell))
	if not await _strike(second_cell,0,0,0,0):
		await _finish(); return
	_stage("depleted_and_empty_gesture")
	for cell: Vector2i in _cells():
		if not _check(await driver.walk_to(Grid.center(cell),2.0),"Normal input walks through released footprint cell "+str(cell)):
			await _finish(); return
		if not _check(_in_floor(),"Walking released footprint remains in the same live floor"):
			await _finish(); return
	_check(main.world.data==canonical.data,"Strikes/removal/traversal never rewrite canonical layout")
	if not await _save_via_pause("removed"):
		await _finish(); return
	_stage("removed_saved")
	var removed_sha:=FileAccess.get_sha256(game.save_override)
	var removed_position: Vector2=main.hero
	var removed_inventory: Dictionary=game.inventory.duplicate(true)
	var removed_skills: Dictionary=game.skills.duplicate(true)
	await _destroy_main()
	if not await _create_main():
		await _finish(); return
	if not _check(main.ui.screen_id=="title" and not main.started,"Third normal Main opens title for removed save") or not await driver.activate_button("Continuar"):
		await _finish(); return
	if not _check(_in_floor() and not main.ui.modal,"Continue reconstructs removed floor through normal load path"):
		await _finish(); return
	_check(bool(game.last_load_result.get("success",false)) and str(game.last_load_result.get("reason_code",""))=="loaded","Removed Continue loads primary without recovery")
	_check(FileAccess.get_sha256(game.save_override)==removed_sha,"Removed Continue does not rewrite saved bytes")
	_check(main.world.data==canonical.data and str(game.current_dungeon_namespace())==namespace_id,"Removed Continue preserves canonical layout and V2 namespace")
	_check(main.enemies.size()==canonical.data.enemies.size(),"Removed Continue rebuilds full unchanged enemy roster")
	_check(main.hero.distance_to(removed_position)<0.01,"Removed Continue restores naturally reached position")
	_check(bool(game.removed.get(ore_id,false)) and game.get_resource_hp(ore_id,2)==0,"Removed ledger and shared HP0 survive Continue")
	_check(_number_maps_equal(game.inventory,removed_inventory) and _number_maps_equal(game.skills,removed_skills),"Removed Continue never reapplies copper or mining XP")
	_check(_neighbors()==neighbors_before,"Removed Continue preserves all unrelated resources")
	_check(_footprint_count(ore_id)==0,"Removed Continue does not restore footprint ownership")
	_check(main.mining_family_production_snapshot()==normal_publication and main.mining_family_review_snapshot().is_empty(),"Third scene retains unchanged published mining family")
	if not _check_review_coverage():
		await _finish(); return
	for cell: Vector2i in _cells():
		_check(not main.world.navigation.is_point_solid(cell) and main.world.walkable(Grid.center(cell)),"Removed Continue releases collision and navigation:"+str(cell))
		if not _check(await driver.walk_to(Grid.center(cell),2.0),"Normal input traverses removed footprint after Continue:"+str(cell)):
			await _finish(); return
		if not _check(_in_floor() and not main.ui.modal,"Ambient enemies remain live during removed traversal"):
			await _finish(); return
	# The last traversal ends at bottom-right. Aim left into bottom-left, now empty.
	var empty_cell: Vector2i=ore_origin+Vector2i.DOWN
	driver.steer(Vector2.LEFT);driver.step();driver.release_all();driver.step()
	if not _check(main._frame_cell(main.work_intent("pickaxe")).get("reached")==empty_cell,"Real facing selects freed cell after removed Continue") or not await _strike(empty_cell,0,0,0,0):
		await _finish(); return
	_check(_neighbors()==neighbors_before and main.world.data==canonical.data,"Post-load empty gesture changes no resource or canonical layout")
	_stage("removed_continued_empty_gesture")
	await _small_after_large_reload()
	await _finish()

func _create_main() -> bool:
	main=load("res://scenes/main.tscn").instantiate()
	main.set_script(load("res://tests/main_mining_combined10.gd"))
	root.add_child(main);main.set_process(false)
	driver=Driver.new(main,1.0/60.0)
	if main.music!=null:main.music.set_volume(0)
	await driver.settle()
	if not _check(not main.mineral_profile_fixture,"Normal Main installs actual production mineral kit, never legacy fixture"):
		return false
	var publication: Dictionary=main.mining_family_production_snapshot()
	if not _check(publication.get("enabled",false)==true and publication.get("valid",false)==true and publication.get("family_id","")==PUBLISHED_FAMILY and publication.get("profile_path","")==PUBLISHED_PROFILE and publication.get("profile_sha256","")==PUBLISHED_SHA and FileAccess.get_sha256(PUBLISHED_PROFILE)==PUBLISHED_SHA,"Each normal Main loads exact enabled valid approved mining publication"):
		return false
	if not _configure_signed_profile(): return false
	var snapshot: Dictionary=main._mining_production_variants
	if not _check(snapshot.size()==2 and snapshot.has("copper/1x1") and snapshot.has("copper/2x2"),
		"Candidate covers both generated copper footprints"): return false
	if review_pack.is_empty():review_pack=snapshot.duplicate(true)
	elif not _check(snapshot==review_pack,"Each fresh scene reinstalls the exact same explicit review pack"):return false
	review_installs.append({"scene":review_installs.size()+1,"variants":snapshot,"published_mining":main.mining_family_production_snapshot().duplicate(true),"mining_review_empty":main.mining_family_review_snapshot().is_empty(),"mineral_profile_fixture":main.mineral_profile_fixture})
	return true

func _check_review_coverage() -> bool:
	var initial_failures:=failures.size()
	for resource: Dictionary in main.world.resources:
		if str(resource.kind)!="copper":continue
		var pose: Dictionary=main.tile_resource_pose(resource)
		_check(bool(pose.get("enabled",false)) and bool(pose.get("valid",false)),"Every live generated copper resolves its actual art:"+str(resource.id))
		if not pose.get("valid",false):continue
		var expected: String=LARGE_SOURCE if Grid.footprint(resource).size==Vector2i(2,2) else SMALL_SOURCE
		_check(pose.source==expected and pose.fixture,"Actual footprint selects original native source without fixture or small enlargement:"+str(resource.id))
		pose_rows.append({"scene":review_installs.size(),"id":resource.id,"pose":pose})
	_check(main._mining_production_variants==review_pack and main.tile_resource_last_error.is_empty(),"Review pack stays exact without missing-variant errors")
	return failures.size()==initial_failures

func _destroy_main() -> void:
	if driver!=null:
		driver.release_all()
		for message: String in driver.failures:_check(false,"Input driver:"+message)
		driver_sessions.append({"trace":driver.trace.duplicate(true),"events":driver.event_count,"frames":driver.frame_count,"simulated_seconds":driver.simulated_seconds})
		driver.main=null;driver.tree=null;driver=null
	if is_instance_valid(main):
		var result: Dictionary=await Shutdown.shutdown(self,main)
		teardown_rows.append(result)
		_check(bool(result.get("released",false)),"Normal Main/audio releases during scene destruction")
		main=null

func _in_floor() -> bool:
	return is_instance_valid(main) and main.started and str(main.world.region)=="mine" and int(main.world.floor_index)==1 and not main.world.endless and game.day==1

func _resource(id: String) -> Dictionary:
	for item: Dictionary in main.world.resources:
		if str(item.id)==id:return item
	return {}

func _number_maps_equal(left: Dictionary,right: Dictionary) -> bool:
	if left.size()!=right.size(): return false
	for key: Variant in left:
		if not right.has(key): return false
		if typeof(left[key]) not in [TYPE_INT,TYPE_FLOAT] or typeof(right[key]) not in [TYPE_INT,TYPE_FLOAT]: return false
		if not is_finite(float(left[key])) or not is_finite(float(right[key])): return false
		if float(left[key])!=floorf(float(left[key])) or float(right[key])!=floorf(float(right[key])): return false
		if float(left[key])!=float(right[key]): return false
	return true

func _choose_copper(size: Vector2i) -> Dictionary:
	var candidates: Array[Dictionary]=[]
	for item: Dictionary in main.world.resources:
		if str(item.get("kind",""))=="copper" and Grid.footprint(item).size==size:
			var approaches: Array[Dictionary]=_approaches(item.tile_origin,Grid.INVALID_CELL,size)
			if not approaches.is_empty(): candidates.append({"resource":item,"distance":float(approaches[0].distance)})
	candidates.sort_custom(func(a: Dictionary,b: Dictionary) -> bool:return float(a.distance)<float(b.distance))
	return candidates[0].resource if not candidates.is_empty() else {}

func _approaches(origin: Vector2i,exclude: Vector2i,size: Vector2i=Vector2i(2,2)) -> Array[Dictionary]:
	var area:=Rect2i(origin,size)
	var result: Array[Dictionary]=[]
	var actor_cell:=Grid.cell_at(main.hero)
	for y: int in range(origin.y,origin.y+size.y):
		for x: int in range(origin.x,origin.x+size.x):
			var cell:=Vector2i(x,y)
			if cell==exclude:continue
			for step: Vector2i in STEPS:
				var outside:=cell-step
				if area.has_point(outside) or not main.world.walkable(Grid.center(outside)):continue
				if not main.world.navigation.is_in_boundsv(actor_cell) or not main.world.navigation.is_in_boundsv(outside):continue
				var path: PackedVector2Array=main.world.navigation.get_point_path(actor_cell,outside)
				if path.is_empty():continue
				result.append({"cell":cell,"outside":outside,"step":step,"distance":path.size()})
	result.sort_custom(func(a: Dictionary,b: Dictionary) -> bool:return int(a.distance)<int(b.distance))
	return result

func _approach(choice: Dictionary) -> bool:
	if not _check(await driver.walk_to(Grid.center(choice.outside),2.0),"Natural Driver path reaches a generated exterior access cell"):
		return false
	if not _check(_in_floor() and not main.ui.modal,"Ambient enemies/portals do not interrupt actual approach"):
		return false
	var heading:=Vector2(choice.step)
	driver.steer(heading);driver.step();driver.release_all();driver.step()
	var selected: Dictionary=main.work_intent("pickaxe")
	return _check(main._frame_cell(selected).get("reached")==choice.cell and Intent.heading(main.facing)==heading,"One normal facing input selects the intended adjacent occupied cell without fitting or repositioning")

func _expected_energy_after_tick(dt: float) -> float:
	var next_rest: float=maxf(0,float(game.action_rest)-dt)
	var next_hunger: float=maxf(0,float(game.hunger)-dt*0.035)
	var next_buff: float=maxf(0,float(game.food_buff)-dt)
	var limit: float=100+int(game.house_level)*15+(20 if next_buff>0 else 0)
	return minf(limit,float(game.energy)+dt*(6.0 if next_hunger>=15 else 2.5)) if next_rest<=0 else float(game.energy)

func _strike(cell: Vector2i,hp_before: int,hp_after: int,expected_copper: int,expected_xp: int) -> bool:
	var initial_failures:=failures.size()
	await driver.tap_key(KEY_4)
	_check(main.tool==3 and game.equipment==0,"Real hotbar selects unchanged starter pickaxe")
	var copper_before: int=game.count("copper")
	var xp_before: int=int(game.skills.get("mining",0))
	var recorded_before: int=game.get_resource_hp(ore_id,2)
	_check(recorded_before==hp_before,"Shared HP before real Space is expected")
	await driver.tap_key(KEY_SPACE)
	var captured: Dictionary=main.active_work_intent.duplicate(true)
	_check(main._frame_cell(captured).get("reached")==cell and float(main.tool_action_timer)>0,"Space starts one real free gesture on the captured cell")
	if not _check(main.active_mining_family!=null,"Space captures published mining family as the actual active renderer/timeline"):
		return false
	var family: Dictionary=main.active_mining_family.snapshot()
	var direction: String=main.actor_direction(captured.heading)
	var contact: float=0.190 if direction in ["down_right","down","down_left"] else 0.140
	_check(family.get("family_id","")==ACTIVE_FRAME_FAMILY and family.get("direction","")==direction and family.get("intent",{})==captured and int(captured.get("tier",-1))==0,"Active family binds exact published identity, actual heading, starter tier and committed intent")
	_check(absf(main.active_mining_family.duration_seconds()-0.475)<0.000000001 and absf(main.tool_timeline_duration()-0.475)<0.000000001 and absf(main.active_mining_family.contact_seconds()-contact)<0.000000001 and absf(main.tool_timeline_contact()-contact)<0.000000001,"Active family and Main timeline use published475ms duration and directional140/190ms contact")
	var observed := Vector2.INF
	if hp_before>0:
		observed=main._frame_contact_point(_resource(ore_id))
	var marks: Array[Vector2]=[]
	var charge_count:=0
	var charged:=0.0
	var transitions:=0
	var previous_hp:=recorded_before
	var rows: Array[Dictionary]=[]
	for tick: int in range(60):
		var energy_expected:=_expected_energy_after_tick(float(driver.dt))
		var pending: bool=not main.pending_tool_action.is_empty()
		var prior_marks: int=main.contact_marks.size()
		driver.step()
		if pending and main.pending_tool_action.is_empty() and main.contact_marks.size()>prior_marks:
			for index: int in range(prior_marks,main.contact_marks.size()):
				if main.contact_marks[index].kind=="mineral": marks.append(main.contact_marks[index].position)
		if not _check(_in_floor() and not main.ui.modal,"Ambient combat remains active without death/region interruption during gesture"):
			break
		var cost: float=energy_expected-float(game.energy)
		if absf(cost)>0.0001:
			charge_count+=1;charged+=cost
			_check(absf(cost-4.0)<0.0001,"Every actual energy debit equals exactly4 after normal regeneration")
		var current_hp: int=game.get_resource_hp(ore_id,2)
		if current_hp!=previous_hp:transitions+=1
		rows.append({"tick":tick,"hp":current_hp,"pending_before":pending,"pending_after":not main.pending_tool_action.is_empty(),"energy_expected_without_debit":energy_expected,"energy_actual":game.energy,"debit":cost,"player_hp":game.hp,"enemies":main.enemies.size()})
		previous_hp=current_hp
		if float(main.tool_action_timer)<=0:break
	_check(main.pending_tool_action.is_empty() and float(main.tool_action_timer)<=0,"Gesture returns to idle and cannot retain pending effect")
	_check(game.get_resource_hp(ore_id,2)==hp_after,"Exactly expected shared HP remains after gesture")
	_check(charge_count==(1 if hp_before>0 else 0) and absf(charged-(4.0 if hp_before>0 else 0.0))<0.0001,"Gesture debits4 once; empty repeat debits0")
	_check(transitions==(1 if hp_before>0 else 0),"One HP transition per actual hit and none on empty cell")
	_check(game.count("copper")-copper_before==expected_copper and int(game.skills.get("mining",0))-xp_before==expected_xp,"Copper/mining XP delivered exactly once at depletion, never partial/empty")
	_check(marks==([observed] if observed.is_finite() else []),"Actual effect matches the witnessed steel contact")
	_check(observed.is_finite()==(hp_before>0),"Every actual hit has a steel witness and every empty swing is free")
	strike_rows.append({"marks":marks,"witnessed":observed.is_finite(),"cell":[cell.x,cell.y],"id":ore_id,"hp_before":hp_before,"hp_after":game.get_resource_hp(ore_id,2),"copper_delta":game.count("copper")-copper_before,"mining_xp_delta":int(game.skills.get("mining",0))-xp_before,"debit_count":charge_count,"charged":charged,"captured_intent":captured,"active_family_capture":family,"ticks":rows})
	return failures.size()==initial_failures

func _save_via_pause(label: String) -> bool:
	if not _check(game.player_pos==main.hero,"Normal processing already synchronizes save position"):
		return false
	await driver.tap_key(KEY_ESCAPE)
	if not _check(main.ui.screen_id=="pause","Escape opens actual pause UI") or not await driver.activate_button("Salvar"):
		return false
	if not _check(bool(game.last_save_result.get("success",false)),"Pause Save reports successful validated atomic transaction"):
		return false
	var saved: Variant=JSON.parse_string(FileAccess.get_file_as_string(game.save_override))
	if not _check(saved is Dictionary and int(saved.get("version",-1))==5,"Real pause Save writes explicit Save5 JSON"):
		return false
	var position_valid: bool=saved.get("player_pos") is Array and saved.player_pos.size()==2
	if position_valid:
		position_valid=Vector2(float(saved.player_pos[0]),float(saved.player_pos[1])).distance_to(main.hero)<0.001
	_check(saved.region=="mine" and position_valid,"Saved file stores actual naturally reached position and mine region within JSON numeric precision")
	var bytes:=FileAccess.get_file_as_bytes(game.save_override)
	var snapshot_path:=output_root+"/save_"+label+".json"
	var output:=FileAccess.open(snapshot_path,FileAccess.WRITE)
	if not _check(output!=null,"Preserve exact saved bytes as evidence:"+label):return false
	output.store_buffer(bytes);output.close()
	_check(FileAccess.get_sha256(snapshot_path)==FileAccess.get_sha256(game.save_override),"Evidence snapshot equals actual isolated save bytes:"+label)
	return true

func _neighbors() -> Dictionary:
	var result: Dictionary={}
	for item: Dictionary in main.world.resources:
		if str(item.id)==ore_id:continue
		result[str(item.id)]={"hp":game.get_resource_hp(str(item.id),int(item.get("hp",1))),"removed":bool(game.removed.get(item.id,false)),"origin":item.get("tile_origin",Vector2i.ZERO),"size":item.get("tile_size",Vector2i.ONE),"position":item.pos}
	return result

func _cells() -> Array[Vector2i]:
	return [ore_origin,ore_origin+Vector2i.RIGHT,ore_origin+Vector2i.DOWN,ore_origin+Vector2i.ONE]

func _footprint_count(id: String) -> int:
	var count:=0
	for cell: Vector2i in _cells():
		var found: Dictionary=Grid.resource_at(main.world.resources,cell,game.removed)
		if found.valid and found.status=="found" and str(found.resource.id)==id:count+=1
	return count

func _stage(label: String) -> void:
	stages.append({"label":label,"namespace":game.current_dungeon_namespace(),"layout_digest":Dispatch.layout_digest(2,main.world.data),"ore_id":ore_id,"resource_hp":game.get_resource_hp(ore_id,2),"removed":bool(game.removed.get(ore_id,false)),"player_position":[main.hero.x,main.hero.y],"player_hp":game.hp,"player_energy":game.energy,"inventory":game.inventory.duplicate(true),"skills":game.skills.duplicate(true),"enemy_roster_size":main.enemies.size(),"canonical_enemy_count":main.world.data.enemies.size(),"dungeon_state":game.dungeon_state.duplicate(true)})

func _hashes() -> Dictionary:
	var result: Dictionary={}
	result[PUBLISHED_PROFILE]=FileAccess.get_sha256(PUBLISHED_PROFILE)
	for path: String in FROZEN: result[path]=FileAccess.get_sha256(path)
	for path: String in [SMALL_VARIANT,LARGE_VARIANT,SMALL_SOURCE,LARGE_SOURCE,"res://tests/test_copper_large_main_flow.gd","res://tests/test_copper_large_geometry.gd","res://scripts/tile_resource_geometry.gd","res://scripts/resource_cell_feedback.gd","res://docs/evidence/e1_copper2x2_20261029/source_art_QA01/review02.json","res://docs/evidence/e1_copper2x2_20261029/runtime_QA01/compiled_geometry_gate02.json"]:
		result[path]=FileAccess.get_sha256(path)
	for path: String in ["res://tests/test_dungeon_save5_main_flow.gd","res://tests/real_input_driver.gd","res://tests/scene_shutdown.gd","res://scripts/main.gd","res://scripts/world.gd","res://scripts/game_state.gd","res://scripts/dungeon_persistence.gd","res://scripts/generation/dungeon_generator_dispatch.gd","res://scripts/generation/dungeon_layout_codec.gd","res://scripts/generation/dungeon_floor_view.gd","res://scripts/generation/dungeon_generator_v1.gd","res://scripts/generation/dungeon_generator_v2.gd","res://scripts/resource_geometry.gd","res://scripts/world_grid.gd","res://scripts/work_intent.gd","res://scripts/tool_action_rules.gd","res://assets/art/action_v6/mining_publication.json","res://assets/art/kit_v1/manifest.json","res://project.godot"]:
		result[path]=FileAccess.get_sha256(path)
	return result

func _finish() -> void:
	await _destroy_main()
	if owns_override:
		game.save_override=old_override
		_check(str(game.save_override)==old_override,"Restore exclusively owned progress override")
	var after: Dictionary=_hashes()
	if not source_before.is_empty():_check(after==source_before,"All source/catalog/project bytes remain stable through test")
	var owned_files: Array[Dictionary]=[]
	if not owned_root.is_empty() and DirAccess.dir_exists_absolute(owned_root):
		for name: String in DirAccess.get_files_at(owned_root):
			var path:=owned_root+"/"+name
			owned_files.append({"path":path,"sha256":FileAccess.get_sha256(path),"bytes":FileAccess.get_file_as_bytes(path).size()})
	var report: Dictionary={
		"schema":"lv_mining_mixed_floor_save_candidate01","checks":checks,"passed":failures.is_empty(),"failures":failures,
		"stages":stages,"strikes":strike_rows,"art_review_installs":review_installs,"live_resource_poses":pose_rows,
		"driver_sessions":driver_sessions,"teardowns":teardown_rows,"owned_root":owned_root,"retained_owned_files":owned_files,
		"save_override_restored":not owns_override or str(game.save_override)==old_override,"sources_before":source_before,"sources_after":after,
		"fixtures":["fresh owned save/preferences namespace","960x540 and manually stepped normal Main at60updates/s; actual production mineral kit, fixture flag false","pending candidate bundle and both authored copper surfaces reinstalled on all four scenes","public Main.set_region mine1 with ZERO to use actual generated spawn; no portal/discovery/unlock claim","explicit Game.select_dungeon_generation2 with capacities copper/1x1,copper/2x2 and sizes1x1/2x2 before first floor"],
		"enemy_policy":"All generated/live enemies remain active under unchanged Main.update_enemies/hurt. No entity clearing, freezing, HP/energy fixture, combat override or god mode.",
		"limitations":["Private candidate Main and headless steel-contact observer. No viewport captures or artistic, human or platform acceptance.","Real viewport InputEvents through normal Main. No resource/actor reposition, injected damage, cleared roster or synthetic ore.","Tile support is authored visual support; World collision reserves all four logical cells. Resolved poses establish source selection only, not visible impact.","Pending reward capacity/failure migration matrix has separate tests. This opt-in scene configuration does not publish normal mineral art or change generation defaults.","Four scenes in one process. Continue reads the actual Save5 file."],
		"normal_generation_default_changed":false,"normal_art_publication":false
	}
	var output:=FileAccess.open(output_root+"/report01.json",FileAccess.WRITE)
	if output!=null:output.store_string(JSON.stringify(report,"\t",true,true));output.close()
	else:failures.append("Cannot write report")
	print("COPPER LARGE MAIN V2 FLOW | checks="+str(checks)+" | strikes="+str(strike_rows.size())+" | failures="+str(failures.size()))
	quit(0 if failures.is_empty() else 1)

func _configure_signed_profile() -> bool:
	var raw: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(BUNDLE_FIXTURE))
	var installed: Dictionary = main.mining_family_production_snapshot()
	var pointer_before := FileAccess.get_sha256(main.MiningFamilyCatalogScript.PATH)
	var load_fixture: Dictionary = FrameBundle.load_fixture(raw,main.art.motion_texture)
	if not _check(load_fixture.valid and load_fixture.family != null and load_fixture.variants.size() == 2,
		"The signed fixture assembles all poses, surfaces and the contact observer"):
		return false
	var not_approved := FrameBundle.load_manifest(raw,main.art.motion_texture)
	if not _check(not not_approved.valid and not_approved.family == null and not_approved.variants.is_empty(),
		"The same pending source is rejected by the production reader"):
		return false
	var metadata := {"valid":true,"enabled":true,"reason_code":"","profile_path":BUNDLE_FIXTURE,
		"profile_sha256":FileAccess.get_sha256(BUNDLE_FIXTURE),"family_id":load_fixture.family_id,
		"family":load_fixture.family}
	var incomplete := metadata.duplicate()
	incomplete.frame_bundle = {"variants":load_fixture.variants,"contact":null}
	if not _check(not main._install_mining_publication(incomplete) and main._mining_family_production == null
		and main._mining_production_variants.is_empty()
		and main.mining_family_production_snapshot().reason_code == "publication_frame_bundle_missing",
		"Incomplete payload exposes neither the family nor mineral variants"):
		return false
	var legacy: Dictionary = main.MiningFamilyCatalogScript.load_production(main.art.motion_texture)
	if not _check(main._install_mining_publication(legacy) and main.mining_family_production_snapshot() == installed
		and main._mining_production_variants.is_empty(), "Installed v3 reload preserves its public status"):
		return false
	metadata.frame_bundle = {"variants":load_fixture.variants,"contact":load_fixture.contact}
	if not _check(main._install_mining_publication(metadata) and main._mining_family_production == load_fixture.family
		and main._mining_frame_contact == load_fixture.contact and main._mining_production_variants == load_fixture.variants
		and main.tile_resource_review_snapshot().is_empty(), "Ordinary install path owns the full fixture result"):
		return false
	var cuff: Dictionary = load_fixture.family.configure_south_cuff(main.art.motion_texture)
	if not _check(cuff.get("valid",false),"Candidate south cuff matches the signed source: "+str(cuff)):
		return false
	var southeast: Dictionary = load_fixture.family.configure_southeast_cuffs(main.art.motion_texture)
	if not _check(southeast.get("valid",false),"Candidate southeast cuffs match the signed sources: "+str(southeast)):
		return false
	var north: Dictionary = load_fixture.family.configure_north_follow(main.art.motion_texture)
	if not _check(north.get("valid",false),"Candidate north reach matches the signed sources: "+str(north)):
		return false
	var edge: Dictionary = load_fixture.family.configure_northwest_w03(main.art.motion_texture,true)
	if not _check(edge.get("valid",false),"Candidate northwest edge matches the signed sources: "+str(edge)):
		return false
	var northeast: Dictionary = load_fixture.family.configure_northeast_reach(main.art.motion_texture,true)
	if not _check(northeast.get("valid",false),"Candidate northeast reach and recovery match the signed sources: "+str(northeast)):
		return false
	var west_reach: Dictionary = load_fixture.family.configure_west_reach(main.art.motion_texture)
	if not _check(west_reach.get("valid",false),"Candidate west reach and recovery match the signed sources: "+str(west_reach)):
		return false
	var front: Dictionary = load_fixture.family.configure_northwest_front(main.art.motion_texture)
	if not _check(front.get("valid",false),"Candidate northwest front matches the signed atlas: "+str(front)):
		return false
	var wrist: Dictionary = load_fixture.family.configure_northeast_windup(main.art.motion_texture)
	if not _check(wrist.get("valid",false),"Joined northeast atlas is signed in every continued scene"):
		return false
	var impact: Dictionary = load_fixture.family.configure_northeast_small_impact(main.art.motion_texture)
	if not _check(impact.get("valid",false),"Joined northeast impact atlas is signed in every continued scene"):
		return false
	var snapshot: Dictionary = main.mining_family_production_snapshot()
	return _check(not snapshot.has("family") and not snapshot.has("frame_bundle")
		and snapshot.profile_sha256 == metadata.profile_sha256
		and FileAccess.get_sha256(main.MiningFamilyCatalogScript.PATH) == pointer_before,
		"Status contains only metadata and the installed pointer stays literal")


func _small_after_large_reload() -> void:
	var removed_large := ore_id
	var small := _choose_copper(Vector2i.ONE)
	if not _check(not small.is_empty(),"Same generated floor has accessible authored copper 1x1"):
		return
	ore_id = small.id
	ore_origin = small.tile_origin
	if not _check(_footprint_count(ore_id)==1,"Small copper has one occupied tile"):
		return
	var options := _approaches(ore_origin,Grid.INVALID_CELL,Vector2i.ONE)
	if not await _approach(options[0]) or not await _strike(options[0].cell,2,1,0,0):
		return
	_stage("small_partial_after_large_removal")
	if not await _save_via_pause("mixed"):
		return
	var file_sha := FileAccess.get_sha256(game.save_override)
	var counts: Dictionary = game.inventory.duplicate(true)
	var skills: Dictionary = game.skills.duplicate(true)
	await _destroy_main()
	if not await _create_main() or not _check(await driver.activate_button("Continuar"),"Fourth scene loads the mixed save"):
		return
	var small_after := _resource(ore_id)
	var persisted: bool = _in_floor() and main.world.data==canonical.data and str(game.current_dungeon_namespace())==namespace_id
	persisted = persisted and FileAccess.get_sha256(game.save_override)==file_sha and _resource(removed_large).is_empty()
	persisted = persisted and game.get_resource_hp(removed_large,2)==0 and _footprint_count(removed_large)==0
	persisted = persisted and game.get_resource_hp(ore_id,2)==1 and int(small_after.get("hp",-1))==1 and _footprint_count(ore_id)==1
	persisted = persisted and _number_maps_equal(game.inventory,counts) and _number_maps_equal(game.skills,skills)
	if not _check(persisted,"One Continue preserves HP1 for small copper and HP0/removed for large copper"):
		return
	if _check_review_coverage():
		_stage("small_hp1_and_large_removed_continued")
