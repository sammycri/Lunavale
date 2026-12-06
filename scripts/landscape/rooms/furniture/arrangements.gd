extends RefCounted
## Per household additions. An entry stores a piece, center of its foot, collision size, and optional source set.
const SETS:={
	"amelia_archive":[
		["index",358,290,72,20],
		["scrolls",431,266,35,15],
		["press",339,363,48,13],
		["bench",423,498,63,13],
		["runner",476,410,0,0],
		["satchel",675,502,35,14],
		["catalog",663,464,59,20,"archive_case"],
		["rug",631,406,0,0,"archive_case"],
	],
	"amelia_home":[
		["chest",675,320,64,19],
		["rug",501,384,0,0],
		["stand",593,393,29,14],
		["stitch",344,390,31,19],
		["lamp",414,384,36,20,"archive_case"],
		["umbrella",422,493,34,19,"archive_case"],
		["atlas",351,348,61,18,"archive_case"],
	],
	"bento_workshop":[
		["water_trough",284,332,40,22],
		["charcoal",286,388,42,18],
		["apron",738,399,37,17],
		["mat",413,415,0,0],
		["bells",313,497,80,19,"north_workshops"],
		["tub",292,425,40,18,"north_workshops"],
		["meal",711,507,52,15,"north_workshops"],
	],
	"celia_house":[
		["cabinet",695,267,55,18],
		["seat",549,388,34,12],
		["plant",314,289,25,14],
		["desk",334,488,55,17],
		["round",606,420,51,14,"public_halls"],
		["cupboard",563,273,64,20,"public_halls"],
		["braid",357,422,0,0,"public_halls"],
	],
	"clovis_workshop":[
		["parts",348,269,76,19],
		["seat",485,391,34,17],
		["pendulum",713,309,40,21],
		["mat",451,403,0,0],
		["trolley",326,370,42,19],
		["basin",325,423,38,18],
		["gallery",353,502,74,12],
		["winder",671,497,75,20,"north_workshops"],
		["seedling",426,265,34,16,"north_workshops"],
		["meter",585,420,44,20,"north_workshops"],
	],
	"community_school":[
		["pupils",379,469,73,22],
		["second",607,469,73,21],
		["bench",379,497,66,13],
		["bench",607,497,62,12],
		["library",338,278,71,21],
		["sample",691,331,41,18],
		["satchels",699,498,43,18],
		["plants",693,276,55,20,"public_halls"],
		["globe",313,340,43,19,"public_halls"],
		["mat",435,384,0,0,"public_halls"],
	],
	"davi_workshop":[
		["stock",350,490,81,19],
		["tool_chest",347,268,65,17],
		["stool",560,378,23,18],
		["mat",388,391,0,0],
		["pegs",692,290,41,18],
		["plane",665,471,74,18,"marsh_workshops"],
		["tape",696,515,43,17,"marsh_workshops"],
		["wood",323,384,36,20,"marsh_workshops"],
	],
	"dora_kitchen":[
		["bench",369,529,82,16],
		["sink",505,293,75,19,"dora_serve"],
		["barrow",309,387,45,20,"dora_serve"],
		["board",590,303,49,20,"dora_serve"],
		["chair",439,485,29,13,"dora_serve"],
		["runner",524,439,0,0,"dora_serve"],
		["coffee",699,474,53,20,"dora_serve"],
		["drawing",949,627,49,14,"dora_serve"],
		["rag",849,647,0,0,"dora_serve"],
		["basket",732,340,32,11,"dora_serve"],
	],
	"ema_home":[
		["screen",561,281,77,20],
		["pillow",326,412,31,18],
		["runner",404,432,0,0],
		["bobbin",454,272,51,16],
		["footstool",655,410,48,14,"marsh_workshops"],
		["spindle",351,504,59,20,"marsh_workshops"],
		["sedge",702,270,39,18,"marsh_workshops"],
	],
	"farm_house":[
		["nightstand",297,284,31,14],
		["boot_bench",310,556,59,14],
		["pantry",600,272,42,15,"farm_house_east"],
		["runner",246,535,0,0,"farm_house_east"],
		["workseat",211,532,24,16,"farm_house_east"],
		["coffee",415,395,72,16,"farm_house_parlor"],
		["chair",473,416,35,15,"farm_house_parlor"],
		["citrus",215,407,39,20,"farm_house_parlor"],
		["tools",614,490,42,13,"farm_house_parlor"],
		["yarn",296,329,30,11,"farm_house_parlor"],
	],
	"farm_house_1":[
		["books",671,277,57,20,"farm_house_parlor"],
		["loom",789,568,65,20,"farm_house_parlor"],
		["reading",739,445,0,0,"farm_house_parlor"],
		["desk",709,507,41,15,"farm_house_parlor"],
	],
	"farm_house_2":[
		["books",671,277,57,20,"farm_house_parlor"],
		["loom",789,568,65,20,"farm_house_parlor"],
		["reading",739,445,0,0,"farm_house_parlor"],
		["desk",709,507,41,15,"farm_house_parlor"],
	],
	"flora_conservatory":[
		["pots",334,291,43,17],
		["cloche",681,265,63,20],
		["mat",432,394,0,0],
		["barrow",703,347,34,17],
		["blooms",363,499,84,19,"grove_houses"],
		["tree",707,511,40,20,"grove_houses"],
		["trays",615,458,55,20,"grove_houses"],
	],
	"iara_shop":[
		["counter",367,262,73,18],
		["net",478,282,33,14],
		["waders",684,476,35,16],
		["mat",541,401,0,0],
		["crate",352,418,47,16],
		["floats",372,486,70,19,"market_row"],
		["reels",580,261,44,20,"market_row"],
		["fern",348,313,37,17,"market_row"],
	],
	"ines_home":[
		["stand",665,287,58,25],
		["case",456,260,48,15],
		["books",332,461,45,22],
		["mat",603,395,0,0],
		["packs",681,430,31,17],
		["meadow",642,511,72,19,"grove_houses"],
		["moire",329,296,37,16,"grove_houses"],
		["guest",402,463,38,16,"grove_houses"],
	],
	"joana_post":[
		["cabinet",352,281,72,18],
		["sink",431,266,44,16],
		["mat",626,375,0,0],
		["stool",544,352,20,17],
		["herbs",701,402,35,14],
		["bedside",222,455,50,19,"public_halls"],
		["plant",317,503,43,20,"public_halls"],
		["towels",658,487,65,20,"public_halls"],
	],
	"lake_boat_workshop":[
		["oars",311,298,37,17],
		["coil",717,398,41,17],
		["bench",395,254,74,16],
		["bucket",303,384,31,13],
		["mat",393,362,0,0],
		["floats",688,287,58,18],
		["mast",657,490,81,18,"lake_workshops"],
		["rudder",717,457,46,20,"lake_workshops"],
		["keel",306,505,36,14,"lake_workshops"],
	],
	"lake_sisters_home":[
		["tackle",313,346,59,20,"lake_sisters_parlor"],
		["bank",685,345,91,20,"lake_sisters_parlor"],
		["keel",713,413,53,16,"lake_sisters_parlor"],
		["chart",715,482,52,17,"lake_sisters_parlor"],
		["reed",298,437,37,20,"lake_sisters_parlor"],
		["mat",505,411,0,0,"lake_sisters_parlor"],
		["string",378,358,36,12,"lake_sisters_parlor"],
		["chair",656,468,37,17,"lake_sisters_parlor"],
		["shelf",438,308,59,20,"lake_sisters_parlor"],
	],
	"lake_tavern":[
		["second",348,365,69,16],
		["bench",343,408,70,14],
		["mat",500,405,0,0],
		["hutch",568,297,59,16],
		["sweets",695,447,72,20,"lake_workshops"],
		["pegs",308,493,42,20,"lake_workshops"],
		["tea_rose",721,512,39,20,"lake_workshops"],
	],
	"lia_field_room":[
		["frame",351,263,71,21],
		["stool",342,397,23,14],
		["net",683,419,27,18],
		["mat",438,395,0,0],
		["sprig",697,321,29,14],
		["moths",651,498,72,20,"grove_houses"],
		["host",335,507,40,19,"grove_houses"],
		["hatch",625,412,50,16,"grove_houses"],
	],
	"lunavale_post":[
		["parcels",340,308,52,19],
		["scale",326,359,32,22],
		["bench",363,494,72,17],
		["mat",433,399,0,0],
		["basket",687,371,31,16],
		["writing",646,476,78,20,"market_row"],
		["sack",702,501,42,19,"market_row"],
		["flower",321,411,36,15,"market_row"],
	],
	"mara_workshop":[
		["bowl",336,332,42,22],
		["stool",347,368,26,11],
		["stone",678,446,42,17],
		["mat",428,374,0,0],
		["polish",354,470,73,20,"north_workshops"],
		["cores",362,514,46,14,"north_workshops"],
		["violets",703,304,31,15,"north_workshops"],
	],
	"marsh_house":[
		["mat",361,390,0,0],
		["stand",437,290,34,18],
		["low",392,508,60,15,"forest_lodgings"],
		["food",718,512,36,11,"forest_lodgings"],
		["reed",300,293,36,20,"forest_lodgings"],
	],
	"nilo_shop":[
		["scale",414,350,45,19],
		["sacks",663,326,58,21],
		["mat",509,396,0,0],
		["bulbs",366,473,79,19,"market_row"],
		["starter",423,496,39,16,"market_row"],
		["basket",686,494,39,14,"market_row"],
	],
	"otavio_station":[
		["tripod",571,333,31,15],
		["core",659,431,61,19],
		["lamp",419,280,40,17],
		["seat",350,402,20,19],
		["mat",450,415,0,0],
		["boots",691,485,29,13],
		["relief",365,504,70,18,"quarry_houses"],
		["cones",691,372,39,20,"quarry_houses"],
		["plant",420,308,35,16,"quarry_houses"],
	],
	"quarry_boarding_house":[
		["wash",696,453,60,22],
		["locker",455,269,63,20],
		["bench",531,451,65,15],
		["stool",599,407,26,17],
		["mat",514,419,0,0],
		["stove",716,373,52,20,"quarry_houses"],
		["rail",689,516,65,20,"quarry_houses"],
		["cloak",298,333,41,20,"quarry_houses"],
	],
	"rony_shelter":[
		["trail_box",381,436,71,20],
		["sink",649,477,54,18],
		["mat",562,383,0,0],
		["stool",638,377,28,13],
		["basket",358,486,32,16],
		["peg",439,262,41,17],
		["signals",385,378,59,19,"marsh_workshops"],
		["pail",597,484,33,15,"marsh_workshops"],
		["rushes",666,338,34,20,"marsh_workshops"],
	],
	"rui_depot":[
		["rack",346,269,82,22],
		["dolly",701,459,41,20],
		["scale",324,358,44,16],
		["sacks",678,283,59,21],
		["stool",347,404,31,15],
		["mat",420,387,0,0],
		["ledger",339,489,51,18],
		["cart",637,508,77,20,"quarry_houses"],
		["twine",628,414,39,16,"quarry_houses"],
		["paper",443,255,57,15,"quarry_houses"],
	],
	"sol_shelter":[
		["tube",332,299,38,18],
		["boot",680,458,52,18],
		["stool",341,381,26,14],
		["mat",428,394,0,0],
		["compass",559,305,37,19],
		["survey",679,395,71,18,"forest_lodgings"],
		["frond",324,500,36,20,"forest_lodgings"],
		["roll",663,511,42,14,"forest_lodgings"],
	],
	"sora_observatory":[
		["globe",681,398,42,18],
		["seat",558,351,29,15],
		["mat",425,393,0,0],
		["tea",803,456,40,15],
		["clock",343,473,63,20,"lake_workshops"],
		["tubes",683,501,43,20,"lake_workshops"],
		["fern",698,282,34,17,"lake_workshops"],
	],
	"verdelume_apiary":[
		["wax",342,275,65,17],
		["veil",708,383,28,17],
		["jars",677,286,55,16],
		["mat",407,372,0,0],
		["smoker",309,390,30,13],
		["honey",345,492,73,20,"forest_lodgings"],
		["beeplant",713,437,39,20,"forest_lodgings"],
		["frame",658,473,43,16,"forest_lodgings"],
	],
}
const MOVES:={
	"farm_house": {
		"bed": [
			242,
			321
		],
		"kitchen": [
			501,
			275
		],
		"storage": [
			390,
			275
		],
		"computer": [
			243,
			499
		],
		"living_rug": [
			425,
			441
		],
		"house_upgrade": [
			556,
			517
		],
		"dining_table": [
			722,
			442
		]
	},
	"celia_house": {
		"tea_rug": [
			600,
			457
		]
	},
	"amelia_archive": {
		"amelia_reading_desk": [
			447,
			367
		]
	},
	"lunavale_post": {
		"baltazar_post_counter": [
			424,
			374
		]
	},
	"verdelume_apiary": {
		"caio_honeycomb_bench": [
			403,
			359
		],
		"ines_seed_sorter": [
			629,
			366
		]
	},
	"davi_workshop": {
		"davi_joinery_bench": [
			405,
			354
		]
	},
	"dora_kitchen": {
		"dora_prep_island": [
			526,
			412
		]
	},
	"marsh_house": {
		"ema_linen_cabinet": [
			602,
			403
		],
		"tidal_boot_bench": [
			585,
			528
		],
		"reading_chair": [
			342,
			528
		]
	},
	"flora_conservatory": {
		"flora_potting_bench": [
			428,
			376
		]
	},
	"lake_boat_workshop": {
		"gaspar_net_frame": [
			637,
			394
		],
		"nara_boat_cradle": [
			415,
			357
		]
	},
	"iara_shop": {
		"iara_workbench": [
			552,
			364
		]
	},
	"joana_post": {
		"joana_herb_station": [
			417,
			363
		]
	},
	"lia_field_room": {
		"lia_observation_desk": [
			446,
			366
		]
	},
	"mara_workshop": {
		"mara_lapidary_bench": [
			437,
			344
		]
	},
	"nilo_shop": {
		"nilo_counter": [
			528,
			362
		]
	},
	"otavio_station": {
		"otavio_survey_desk": [
			461,
			383
		]
	},
	"rui_depot": {
		"rui_dispatch_table": [
			414,
			356
		]
	},
	"sol_shelter": {
		"sol_cartography_desk": [
			418,
			370
		]
	},
	"sora_observatory": {
		"sora_shore_desk": [
			433,
			366
		],
		"sora_lake_telescope": [
			638,
			378
		]
	},
	"community_school": {
		"teo_drawing_table": [
			427,
			371
		]
	}
}
