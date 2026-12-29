extends RefCounted
## Canonical world measurements and authored placements for VEIL OF LONDON.
## Keep all permanent landmarks and story characters here; do not randomize these entries.

const WORLD_WIDTH := 12000.0
const WORLD_HEIGHT := 2600.0

# Character source art is authored in 96x96 atlas cells. At the current pixel scale,
# one source pixel maps to one world unit. 24-unit grid is the placement snap grid.
const CHARACTER_CELL_SIZE := 96.0
const WORLD_UNITS_PER_SOURCE_PIXEL := 1.0
const PLACEMENT_GRID := 24.0

const DISTRICTS := [
	{"id": "old_market", "name": "OLD MARKET", "bounds": Rect2(0, 0, 1500, 850)},
	{"id": "east_docks", "name": "EAST DOCKS", "bounds": Rect2(1500, 0, 1800, 850)},
	{"id": "blackwell_quarter", "name": "BLACKWELL QUARTER", "bounds": Rect2(3300, 0, 1900, 850)},
	{"id": "north_gate", "name": "NORTH GATE", "bounds": Rect2(5200, 0, 2200, 850)},
	{"id": "whitechapel", "name": "WHITECHAPEL", "bounds": Rect2(7400, 0, 1500, 850)},
	{"id": "ashen_gardens", "name": "ASHEN GARDENS", "bounds": Rect2(8900, 0, 1400, 850)},
	{"id": "southwark", "name": "SOUTHWARK", "bounds": Rect2(10300, 0, 1700, 850)},
	{"id": "riverside_ward", "name": "RIVERSIDE WARD", "bounds": Rect2(0, 850, 3600, 850)},
	{"id": "fogbound_alleys", "name": "FOGBOUND ALLEYS", "bounds": Rect2(3600, 850, 3800, 850)},
	{"id": "old_cemetery", "name": "OLD CEMETERY", "bounds": Rect2(7400, 850, 4600, 850)},
	{"id": "southern_wards", "name": "SOUTHERN WARDS", "bounds": Rect2(0, 1700, 12000, 900)}
]

# Important characters have stable IDs, fixed occupations and authored home coordinates.
# These entries must never be passed through random spawn or random relocation systems.
const STORY_NPCS := [
	{"id": "story_thomas_blackwood", "name": "Thomas Blackwood", "occupation": "WORKER", "position": Vector2(360, 500)},
	{"id": "story_arthur_whitmore", "name": "Arthur Whitmore", "occupation": "MERCHANT", "position": Vector2(650, 600)},
	{"id": "story_edmund_graves", "name": "Edmund Graves", "occupation": "GUARD", "position": Vector2(1080, 510)},
	{"id": "story_william_ashford", "name": "William Ashford", "occupation": "DOCTOR", "position": Vector2(1510, 600)},
	{"id": "story_lady_eleanor", "name": "Lady Eleanor", "occupation": "NOBLE", "position": Vector2(5700, 600)},
	{"id": "story_hollow_king", "name": "The Hollow King", "occupation": "NOBLE", "position": Vector2(4200, 600)},
	{"id": "story_red_veil", "name": "The Red Veil", "occupation": "MERCHANT", "position": Vector2(1980, 600)},
	{"id": "story_pale_surgeon", "name": "The Pale Surgeon", "occupation": "DOCTOR", "position": Vector2(3900, 620)},
	{"id": "story_martha_bell", "name": "Martha Bell", "occupation": "WORKER", "position": Vector2(4000, 500)},
	{"id": "story_samuel_finch", "name": "Samuel Finch", "occupation": "MERCHANT", "position": Vector2(4450, 600)},
	{"id": "story_isabel_moore", "name": "Isabel Moore", "occupation": "NOBLE", "position": Vector2(4900, 500)},
	{"id": "story_henry_doyle", "name": "Henry Doyle", "occupation": "GUARD", "position": Vector2(5550, 600)},
	{"id": "story_clara_whitlock", "name": "Clara Whitlock", "occupation": "DOCTOR", "position": Vector2(6100, 500)},
	{"id": "story_jonas_reed", "name": "Jonas Reed", "occupation": "WORKER", "position": Vector2(6650, 600)},
	{"id": "villain_crimson_oath", "name": "The Crimson Oath", "occupation": "VILLAIN", "position": Vector2(700, 650)},
	{"id": "villain_fallen_noble", "name": "The Fallen Noble", "occupation": "VILLAIN", "position": Vector2(5900, 650)},
	{"id": "villain_white_reaper", "name": "The White Reaper", "occupation": "VILLAIN", "position": Vector2(4600, 650)},
	{"id": "villain_masked", "name": "The Masked", "occupation": "VILLAIN", "position": Vector2(2450, 650)},
	{"id": "villain_mechanist", "name": "The Mechanist", "occupation": "VILLAIN", "position": Vector2(3150, 650)},
	{"id": "villain_fallen_angel", "name": "The Fallen Angel", "occupation": "VILLAIN", "position": Vector2(7000, 680)}
]

# Existing interiors and named residents are separate authored anchors.
const ALISTAIR_CROWE_HOME := Vector2(6880, 454)
const PLAYER_START := Vector2(130, 454)
