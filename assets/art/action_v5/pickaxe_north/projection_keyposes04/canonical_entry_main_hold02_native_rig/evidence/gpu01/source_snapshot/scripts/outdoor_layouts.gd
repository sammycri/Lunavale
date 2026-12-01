class_name OutdoorLayouts
extends RefCounted
## Authored geography. Paths describe where people go; clearings explain where
## they stay. Drawing and spawning consume the same data, never a universal cross.

static func route(points: Array, width: float = 62.0, material: String = "earth") -> Dictionary:
	return {"points": PackedVector2Array(points), "width": width, "material": material}

static func zone(points: Array, material: String) -> Dictionary:
	return {"points": PackedVector2Array(points), "material": material}

static func for_region(id: String) -> Dictionary:
	var result := {"ground": "70874a", "texture": "grass", "texture_alpha": 0.19,
		"paths": [], "zones": [], "trees": [], "shrubs": [], "flowers": [], "water": PackedVector2Array(),
		"forage": [Rect2(220,700,180,220),Rect2(1020,800,280,180)]}
	match id:
		"farm":
			result.ground = "81904d"
			result.paths = [route([Vector2(1600,544),Vector2(1410,544),Vector2(1240,524),Vector2(1050,520),Vector2(870,490),Vector2(800,460)],66),
				route([Vector2(985,514),Vector2(938,594),Vector2(928,670)],44),route([Vector2(1130,525),Vector2(1130,640)],38),
				route([Vector2(1150,520),Vector2(1150,446)],42),route([Vector2(800,476),Vector2(680,495),Vector2(648,556)],42)]
			result.zones = [zone([Vector2(646,441),Vector2(676,419),Vector2(744,408),Vector2(847,414),Vector2(891,439),Vector2(907,475),Vector2(883,505),Vector2(831,517),Vector2(712,516),Vector2(660,489)],"yard"),
				zone([Vector2(1020,372),Vector2(1220,358),Vector2(1270,415),Vector2(1248,493),Vector2(1038,498)],"yard")]
			result.trees = [Vector2(340,332),Vector2(454,318),Vector2(352,480),Vector2(462,472),Vector2(300,910),Vector2(425,982),Vector2(1400,882),Vector2(1510,965),Vector2(1274,980),Vector2(120,262),Vector2(201,179),Vector2(1298,165),Vector2(1432,218)]
			result.shrubs = [Vector2(580,418),Vector2(950,410),Vector2(1002,367),Vector2(1270,408),Vector2(480,858),Vector2(842,846)]
			result.flowers = [Vector2(575,465),Vector2(912,431),Vector2(1018,425),Vector2(400,837)]
			result.forage = [Rect2(1180,790,250,150),Rect2(940,855,180,140)]
		"town":
			result.ground = "7a8b4c"
			result.paths = [route([Vector2(0,544),Vector2(256,545),Vector2(465,568),Vector2(714,568),Vector2(982,552),Vector2(1240,532),Vector2(1600,544)],76,"stone"),
				route([Vector2(800,0),Vector2(681,152),Vector2(623,311),Vector2(712,530)],66,"stone"),
				route([Vector2(786,625),Vector2(756,788),Vector2(800,965),Vector2(800,1088)],68,"stone"),
				route([Vector2(384,385),Vector2(384,455),Vector2(421,559)],48),route([Vector2(800,324),Vector2(878,395),Vector2(870,491)],46),
				route([Vector2(1216,385),Vector2(1216,457),Vector2(1192,536)],48),
				route([Vector2(552,664),Vector2(598,590)],44),route([Vector2(960,634),Vector2(1096,701)],44)]
			result.zones = [zone([Vector2(620,524),Vector2(648,492),Vector2(711,477),Vector2(793,470),Vector2(873,480),Vector2(946,506),Vector2(978,548),Vector2(969,593),Vector2(931,629),Vector2(859,650),Vector2(760,654),Vector2(681,639),Vector2(629,607),Vector2(608,565)],"plaza"),
				zone([Vector2(303,343),Vector2(469,347),Vector2(493,425),Vector2(463,466),Vector2(299,450)],"yard"),
				zone([Vector2(1115,349),Vector2(1304,355),Vector2(1308,450),Vector2(1139,467)],"yard")]
			result.trees = [Vector2(121,255),Vector2(222,207),Vector2(1415,250),Vector2(1510,349),Vector2(223,785),Vector2(331,907),Vector2(178,963),Vector2(1376,826),Vector2(1485,963),Vector2(1025,209)]
			result.shrubs = [Vector2(282,401),Vector2(490,383),Vector2(1097,399),Vector2(1323,415),Vector2(620,724),Vector2(1010,724)]
			result.flowers = [Vector2(519,476),Vector2(1100,480),Vector2(609,712),Vector2(996,737)]
			result.forage = [Rect2(220,744,240,140),Rect2(1180,790,230,180)]
		"forest":
			result.ground = "526e47"
			result.texture = "forest_floor"
			result.texture_alpha = 0.15
			result.paths = [route([Vector2(0,544),Vector2(208,546),Vector2(403,589),Vector2(635,569),Vector2(812,548),Vector2(999,559),Vector2(1223,522),Vector2(1410,544),Vector2(1600,544)],56),
				route([Vector2(800,0),Vector2(800,198),Vector2(800,331),Vector2(727,439),Vector2(741,552)],52),
				route([Vector2(594,574),Vector2(560,511),Vector2(576,475)],38),route([Vector2(995,559),Vector2(1090,638),Vector2(1056,728)],36)]
			result.zones = [zone([Vector2(463,405),Vector2(603,392),Vector2(672,469),Vector2(646,553),Vector2(510,554),Vector2(435,486)],"clearing"),
				zone([Vector2(969,635),Vector2(1080,616),Vector2(1189,694),Vector2(1143,800),Vector2(1000,811),Vector2(943,738)],"clearing")]
			result.trees = [Vector2(177,225),Vector2(282,277),Vector2(386,232),Vector2(493,294),Vector2(145,402),Vector2(347,411),Vector2(620,288),Vector2(973,269),Vector2(1097,310),Vector2(1250,243),Vector2(1348,378),Vector2(1490,301),Vector2(210,752),Vector2(320,856),Vector2(156,968),Vector2(486,955),Vector2(605,824),Vector2(739,976),Vector2(1322,795),Vector2(1433,856),Vector2(1225,964),Vector2(970,998)]
			result.shrubs = [Vector2(237,661),Vector2(435,705),Vector2(580,369),Vector2(906,364),Vector2(1278,639),Vector2(949,850)]
			result.flowers = [Vector2(473,457),Vector2(638,502),Vector2(1134,735)]
			result.forage = [Rect2(300,690,250,160),Rect2(1000,735,160,150),Rect2(920,350,230,100)]
		"lake":
			result.ground = "7b9356"
			result.paths = [route([Vector2(0,544),Vector2(260,550),Vector2(465,541),Vector2(666,591),Vector2(859,643),Vector2(1072,668),Vector2(1138,668)],64),
				route([Vector2(480,541),Vector2(532,452),Vector2(520,389)],46),route([Vector2(862,641),Vector2(969,544),Vector2(1070,459),Vector2(1100,390)],42),
				route([Vector2(1060,485),Vector2(1168,493),Vector2(1280,480)],40,"stone")]
			result.zones = [zone([Vector2(672,575),Vector2(792,577),Vector2(895,633),Vector2(853,713),Vector2(707,724),Vector2(648,659)],"sand"),
				zone([Vector2(1190,432),Vector2(1323,423),Vector2(1377,484),Vector2(1321,533),Vector2(1201,523)],"shrine")]
			result.trees = [Vector2(190,238),Vector2(323,227),Vector2(173,385),Vector2(775,249),Vector2(864,353),Vector2(1418,243),Vector2(1520,403),Vector2(225,775),Vector2(362,893),Vector2(187,970),Vector2(583,936),Vector2(883,935)]
			result.shrubs = [Vector2(428,389),Vector2(621,411),Vector2(1003,381),Vector2(904,791),Vector2(1022,945)]
			result.flowers = [Vector2(611,748),Vector2(977,379),Vector2(1018,854)]
			result.water = PackedVector2Array([Vector2(1200,580),Vector2(1372,565),Vector2(1600,581),Vector2(1600,1088),Vector2(1416,1088),Vector2(1301,1034),Vector2(1196,952),Vector2(1155,864),Vector2(1140,754),Vector2(1140,640),Vector2(1161,606)])
			result.forage = [Rect2(270,710,260,160),Rect2(713,816,240,160)]
		"marsh":
			result.ground = "617b54"
			result.texture = "forest_floor"
			result.texture_alpha = 0.15
			result.paths = [route([Vector2(0,544),Vector2(240,545),Vector2(421,550),Vector2(606,510),Vector2(803,520),Vector2(990,513),Vector2(1126,485),Vector2(1216,448)],60,"boardwalk"),
				route([Vector2(449,542),Vector2(449,397)],42),route([Vector2(742,517),Vector2(736,443)],36),route([Vector2(1216,448),Vector2(1216,409)],32,"boardwalk"),
				route([Vector2(862,522),Vector2(879,632),Vector2(960,716),Vector2(1117,704)],48,"boardwalk")]
			result.zones = [zone([Vector2(645,385),Vector2(786,377),Vector2(842,442),Vector2(819,504),Vector2(651,507),Vector2(609,455)],"clearing"),
				zone([Vector2(832,636),Vector2(969,638),Vector2(1058,715),Vector2(1006,790),Vector2(861,776),Vector2(817,721)],"clearing")]
			result.trees = [Vector2(196,235),Vector2(291,319),Vector2(570,262),Vector2(813,259),Vector2(1006,313),Vector2(1400,218),Vector2(1488,367),Vector2(217,788),Vector2(355,898),Vector2(568,832),Vector2(718,969),Vector2(988,966)]
			result.shrubs = [Vector2(347,430),Vector2(546,432),Vector2(637,564),Vector2(1064,550),Vector2(799,851)]
			result.flowers = [Vector2(348,680),Vector2(586,677),Vector2(1021,883)]
			result.water = PackedVector2Array([Vector2(1210,580),Vector2(1338,555),Vector2(1490,590),Vector2(1600,573),Vector2(1600,1088),Vector2(1359,1088),Vector2(1203,1000),Vector2(1151,882),Vector2(1140,750),Vector2(1140,660),Vector2(1172,609)])
			result.forage = [Rect2(300,686,260,220),Rect2(698,795,280,140)]
		"stone":
			result.ground = "929079"
			result.texture = "dirt"
			result.texture_alpha = 0.13
			result.paths = [route([Vector2(800,1088),Vector2(800,947),Vector2(747,811),Vector2(721,670),Vector2(800,540),Vector2(968,462),Vector2(1170,380),Vector2(1184,256)],68,"stone"),
				route([Vector2(1072,385),Vector2(1234,364),Vector2(1408,320),Vector2(1408,256)],54,"stone"),
				route([Vector2(800,540),Vector2(667,500),Vector2(544,448),Vector2(501,393)],46,"stone"),
				route([Vector2(725,675),Vector2(568,741),Vector2(384,768)],44,"stone")]
			result.zones = [zone([Vector2(997,166),Vector2(1154,110),Vector2(1399,123),Vector2(1530,200),Vector2(1512,330),Vector2(1370,398),Vector2(1158,392),Vector2(977,293)],"rock"),
				zone([Vector2(451,368),Vector2(650,391),Vector2(732,459),Vector2(935,402),Vector2(1118,402),Vector2(1140,487),Vector2(947,534),Vector2(706,548),Vector2(447,479)],"plaza"),
				zone([Vector2(285,701),Vector2(417,678),Vector2(492,746),Vector2(445,824),Vector2(313,838),Vector2(254,768)],"shrine")]
			result.trees = [Vector2(157,249),Vector2(323,228),Vector2(727,262),Vector2(166,765),Vector2(315,967),Vector2(1214,857),Vector2(1439,772),Vector2(1349,978)]
			result.shrubs = [Vector2(399,418),Vector2(1188,455),Vector2(253,827),Vector2(934,742)]
			result.flowers = [Vector2(478,866),Vector2(1049,826)]
			result.forage = [Rect2(290,560,230,100),Rect2(1050,720,300,180)]
		"grove":
			result.ground = "69864f"
			result.texture = "forest_floor"
			result.texture_alpha = 0.13
			result.paths = [route([Vector2(1600,544),Vector2(1384,544),Vector2(1240,628),Vector2(1158,650),Vector2(984,610),Vector2(801,548),Vector2(617,610),Vector2(468,715),Vector2(384,736)],54),
				route([Vector2(807,550),Vector2(764,470),Vector2(736,405)],42),route([Vector2(1003,581),Vector2(1088,672)],42),
				route([Vector2(601,618),Vector2(489,620),Vector2(481,553)],38)]
			result.zones = [zone([Vector2(646,386),Vector2(802,367),Vector2(881,443),Vector2(849,518),Vector2(687,537),Vector2(621,463)],"clearing"),
				zone([Vector2(340,577),Vector2(464,540),Vector2(575,574),Vector2(578,679),Vector2(493,710),Vector2(355,666)],"clearing"),
				zone([Vector2(962,652),Vector2(1087,610),Vector2(1190,663),Vector2(1173,741),Vector2(1055,780),Vector2(959,747)],"clearing"),
				zone([Vector2(287,652),Vector2(396,618),Vector2(471,671),Vector2(475,778),Vector2(365,814),Vector2(274,748)],"shrine")]
			result.trees = [Vector2(154,213),Vector2(269,269),Vector2(461,274),Vector2(636,237),Vector2(941,264),Vector2(1116,283),Vector2(1292,242),Vector2(1429,363),Vector2(214,471),Vector2(166,717),Vector2(229,944),Vector2(480,959),Vector2(684,824),Vector2(868,986),Vector2(1258,857),Vector2(1412,970),Vector2(1521,756)]
			result.shrubs = [Vector2(567,430),Vector2(895,455),Vector2(1230,684),Vector2(303,594),Vector2(499,816)]
			result.flowers = [Vector2(623,473),Vector2(906,732),Vector2(1212,771),Vector2(564,713),Vector2(321,810)]
			result.forage = [Rect2(704,719,230,180),Rect2(1200,725,170,160)]
	result["gardens"] = []
	match id:
		"town":
			for path: Dictionary in result.paths: path.width=float(path.width)*0.78
			result.gardens=[{"pos":Vector2(1309,428),"size":Vector2(100,60),"style":0},{"pos":Vector2(908,335),"size":Vector2(96,50),"style":1}]
			result.flowers.append_array([Vector2(308,437),Vector2(1131,437),Vector2(1296,408),Vector2(681,314)])
		"lake":
			result.gardens=[{"pos":Vector2(641,392),"size":Vector2(103,46),"style":1}]
			result.flowers.append_array([Vector2(415,439),Vector2(623,396)])
		"farm":
			result.gardens=[{"pos":Vector2(957,425),"size":Vector2(70,33),"style":1}]
	return result
