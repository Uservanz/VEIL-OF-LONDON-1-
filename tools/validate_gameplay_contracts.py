#!/usr/bin/env python3
"""Static contract checks for core VEIL OF LONDON world and progression data."""

from pathlib import Path
import re
import sys

ROOT = Path(__file__).resolve().parents[1]
WORLD_PATH = ROOT / "scripts" / "world_layout.gd"
MAIN_PATH = ROOT / "scripts" / "main.gd"
NPC_PATH = ROOT / "scripts" / "npc.gd"

world = WORLD_PATH.read_text(encoding="utf-8")
main = MAIN_PATH.read_text(encoding="utf-8")
npc = NPC_PATH.read_text(encoding="utf-8")


def require(condition: bool, message: str) -> None:
    if not condition:
        print(f"ERROR: {message}")
        sys.exit(1)


width_match = re.search(r"WORLD_WIDTH\s*:=\s*([0-9.]+)", world)
height_match = re.search(r"WORLD_HEIGHT\s*:=\s*([0-9.]+)", world)
require(width_match is not None and height_match is not None, "World dimensions are missing.")
world_width = float(width_match.group(1))
world_height = float(height_match.group(1))

districts_block = re.search(r"const DISTRICTS\s*:=\s*\[(.*?)\n\]", world, re.S)
require(districts_block is not None, "Canonical district registry is missing.")
district_ids = re.findall(r'"id":\s*"([^"]+)"', districts_block.group(1))
require(len(district_ids) >= 10, "Expected at least ten authored districts.")
require(len(district_ids) == len(set(district_ids)), "District IDs must be unique.")

story_block = re.search(r"const STORY_NPCS\s*:=\s*\[(.*?)\n\]", world, re.S)
require(story_block is not None, "Canonical story NPC registry is missing.")
entries = re.findall(
    r'\{"id":\s*"([^"]+)",\s*"name":\s*"([^"]+)",.*?'
    r'"position":\s*Vector2\(([-0-9.]+),\s*([-0-9.]+)\)\}',
    story_block.group(1),
)
require(len(entries) >= 20, "Expected the authored story cast and six main villains.")
ids = [entry[0] for entry in entries]
names = [entry[1] for entry in entries]
require(len(ids) == len(set(ids)), "Story character IDs must be unique.")
require(len(names) == len(set(names)), "Story character names must be unique.")

for character_id, name, raw_x, raw_y in entries:
    x, y = float(raw_x), float(raw_y)
    require(
        24.0 <= x <= world_width - 24.0 and 24.0 <= y <= world_height - 24.0,
        f"{name} ({character_id}) is outside the world bounds.",
    )

expected_villains = {
    "villain_crimson_oath",
    "villain_fallen_noble",
    "villain_white_reaper",
    "villain_masked",
    "villain_mechanist",
    "villain_fallen_angel",
}
require(expected_villains.issubset(set(ids)), "One or more of the six main villain anchors are missing.")

for marker, description in [
    ("func _occupation_work_offset() -> Vector2:", "occupation-specific workplace offset"),
    ('position = position.move_toward(work_position, movement_speed * delta)', "working NPCs move to their workplace"),
    ('position = position.move_toward(home_position, movement_speed * delta)', "resting NPCs return home"),
    ("func set_city_time(hour: float, is_day: bool) -> void:", "occupation-based NPC day/night schedule"),
    ('next_routine = "WORKING" if is_day else "ALERT_PATROL"', "night guard patrol schedule"),
    ("func set_city_activity(is_raining: bool, event_state: String) -> void:", "NPC city activity handler"),
    ("routine = scheduled_routine", "return to occupation schedule after city events"),
    ("if is_fixed_story_anchor:", "fixed story anchor protection in city activity"),
    ('"ALERT_PATROL" if occupation == "GUARD" else scheduled_routine', "occupation-aware guard patrol activity"),
    ('if routine == "SEEKING_SHELTER":', "shelter routine behavior"),
    ('if routine == "MARKET_GATHERING" or routine == "ALERT_PATROL":', "city event movement behavior"),
]:
    require(marker in npc, f"Core NPC activity contract is missing: {description}.")

for marker, description in [
    ('const SAVE_PATH := "user://veil_of_london_save.cfg"', "save path"),
    ("func _load_game() -> void:", "load routine"),
    ("func _save_game() -> void:", "save routine"),
    ("NOTIFICATION_APPLICATION_PAUSED", "Android pause save hook"),
    ("const SAVE_INTERVAL_SECONDS := 20.0", "autosave interval"),
    ('config.set_value("progress", "npc_memory", npc_memory)', "NPC relationship persistence"),
    ('config.get_value("progress", "npc_memory", {})', "NPC relationship restore"),
    ('"report_timer": maxf(0.0, float(npc.get("report_timer")))', "pending NPC crime report persistence"),
    ('npc.set("report_timer", clampf(float(memory.get("report_timer", 0.0)), 0.0, report_delay))', "pending NPC crime report restore"),
    ("func _update_day_night() -> void:", "day/night system"),
    ("const WEATHER_CYCLE_SECONDS := 900.0", "dynamic weather cycle"),
    ('npc.call("set_world_weather", weather_state)', "NPC weather propagation"),
    ('_update_city_activity()', "city activity update"),
    ('func _update_city_activity() -> void:', "weather-aware city activity"),
    ("func _update_weather() -> void:", "weather state updates"),
    ("const WORLD_EVENT_CYCLE_SECONDS := 960.0", "dynamic world event cycle"),
    ("const WORLD_EVENT_PHASE_SECONDS := 240.0", "world event phase duration"),
    ("func _update_world_event() -> void:", "world event state transitions"),
    ('world_event_label.text = "CITY EVENT • " + event_title', "world event HUD display"),
    ('var active_guard_radius := GUARD_RADIUS * (1.35 if world_event_state == "GUARD_PATROL" else 1.0)', "guard patrol event radius"),
    ('var active_witness_radius := WITNESS_RADIUS * (1.3 if world_event_state == "MARKET_GATHERING" else 1.0)', "market gathering witness radius"),
    ('if world_event_state == "FOG_SURGE":', "fog surge atmosphere"),
    ('var lantern_event_boost := 1.45 if world_event_state == "LANTERN_VIGIL" else 1.0', "lantern vigil lighting"),
    ('day_label.text = "%s • %s • %s" % [period, clock_text, weather_state]', "weather HUD display"),
    ('if weather_state == "STORM":', "storm rain intensity"),
    ("const DAY_CYCLE_SECONDS := DAY_DURATION_SECONDS + NIGHT_DURATION_SECONDS", "day/night cycle"),
    ('arrest_timer = clampf(float(config.get_value("session", "arrest_timer", JAIL_SENTENCE)), 0.1, JAIL_SENTENCE * 8.0)', "extended prison sentence restore range"),
    ('const SAVE_VERSION := 2', "save schema version 2"),
    ('config.set_value("session", "is_arrested", is_arrested)', "prison state persistence"),
    ('config.set_value("session", "arrest_timer", maxf(0.0, arrest_timer))', "prison timer persistence"),
    ('config.set_value("session", "saved_city_position", saved_city_position)', "prison return position persistence"),
    ('config.set_value("session", "escape_progress", escape_progress)', "prison escape progress persistence"),
    ('config.set_value("session", "is_inside_interior", is_inside_interior)', "building interior state persistence"),
    ('config.set_value("session", "saved_exterior_position", saved_exterior_position)', "building return position persistence"),
    ('is_arrested = bool(config.get_value("session", "is_arrested", false))', "prison state restore"),
    ('arrest_timer = clampf(float(config.get_value("session", "arrest_timer", JAIL_SENTENCE)), 0.1, JAIL_SENTENCE * 8.0)', "prison timer restore range"),
    ('escape_progress = clampi(int(config.get_value("session", "escape_progress", 0)), 0, 3)', "prison escape progress restore"),
    ('is_inside_interior = bool(config.get_value("session", "is_inside_interior", false))', "building interior state restore"),
    ('player.set_physics_process(false)', "player pause while restoring prison state"),
    ('"unique_story_character"', "unique story-character registry"),
    ("func _update_district_location() -> void:", "live district tracking"),
    ("class WorldMapPanel extends Control:", "interactive district map panel"),
    ('world_map.district_data = WorldLayout.DISTRICTS', "map uses canonical district registry"),
    ('world_map.close_requested.connect(_toggle_world_map)', "touch-to-close map overlay"),
    ('world_map.set_player_position(player.global_position)', "live player position on city map"),
    ('map_button.pressed.connect(_toggle_world_map)', "map HUD toggle"),
    ('"LONDON 1888  /  CITY MAP"', "city map title and orientation"),

    ('district_label.text = "DISTRICT • " + current_district_name', "district HUD location display"),
    ("_update_district_location()", "district tracking update loop"),
]:
    require(marker in main, f"Core gameplay contract is missing: {description}.")

print(
    f"Gameplay contracts OK: {len(district_ids)} districts, "
    f"{len(entries)} unique story characters, six villain anchors, save/load and day/night."
)
