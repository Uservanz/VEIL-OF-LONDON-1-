# VEIL OF LONDON — Fixed World Layout & Scale Bible

Version: 1.0  
World type: continuous top-down 2D city  
World bounds: **12,000 × 2,600 world units**  
Character atlas cell: **96 × 96 source pixels**  
Current pixel mapping: **1 source pixel = 1 world unit**  
Placement snap grid: **24 world units**

## Non-negotiable layout rules

1. World dimensions and camera limits must read from `scripts/world_layout.gd`; do not duplicate numeric world bounds in scene logic.
2. Buildings, road corridors, trees, lamps, plazas and district labels use authored coordinates. Do not randomize their positions, dimensions, colors or identities at startup.
3. Important story characters use the stable IDs and coordinates in `WorldLayout.STORY_NPCS`. Do not create duplicates, randomly spawn them, or relocate them during ordinary NPC routines.
4. Existing named story characters (including Alistair Crowe, Lady Eleanor, The Hollow King, The Red Veil and The Pale Surgeon) remain separate identities. The six major villains are also separate canonical entries.
5. Ordinary citizens may perform small local routines around their home anchor. They must not migrate to another district or change their authored home position.
6. New buildings and landmarks must be added to the canonical layout before visual placement. Any intentional relocation must update this document and the registry in the same commit.
7. All atlas-backed characters use 96×96 source cells and nearest-neighbor texture filtering. Do not stretch individual characters or mix chibi proportions with the established mature gothic pixel-art style.
8. The world remains one continuous map. District boundaries describe planning regions, not walls. Roads and walkable corridors must connect across them.
9. Solid structures use physics collision. Tree trunks use compact collision at the trunk, not at the full canopy. Decorative shadows, fog, paving and light glow remain non-solid.
10. Keep the camera limits synchronized with the world bounds.

## District coordinate registry

Coordinates use the top-left as (0, 0). District rectangles are stored in `scripts/world_layout.gd`.

| District | X range | Y range |
|---|---:|---:|
| Old Market | 0–1,500 | 0–850 |
| East Docks | 1,500–3,300 | 0–850 |
| Blackwell Quarter | 3,300–5,200 | 0–850 |
| North Gate | 5,200–7,400 | 0–850 |
| Whitechapel | 7,400–8,900 | 0–850 |
| Ashen Gardens | 8,900–10,300 | 0–850 |
| Southwark | 10,300–12,000 | 0–850 |
| Riverside Ward | 0–3,600 | 850–1,700 |
| Fogbound Alleys | 3,600–7,400 | 850–1,700 |
| Old Cemetery | 7,400–12,000 | 850–1,700 |
| Southern Wards | 0–12,000 | 1,700–2,600 |

## Scale guide

- Character atlas cell: 96×96 units.
- Typical current building footprint: approximately 230–290 units wide and 190–210 units deep (roughly 2.4–3.0 character cells wide).
- Main boulevard: 170 units across.
- Secondary east-west lanes: 125–132 units across.
- Cross-street corridor: 120 units across.
- Tree trunk collision: 16-unit radius; canopy is visual only.
- Player collision remains a compact feet/body collider and must be checked against the visible sprite in device testing.

## Permanent story-character anchors

The complete stable registry is `WorldLayout.STORY_NPCS` in `scripts/world_layout.gd`. It includes the six major villains and the other authored named residents. Alistair Crowe remains anchored at `ALISTAIR_CROWE_HOME` and is instantiated by the interior system.

## Validation checklist for each map change

- [ ] No world object has a random startup position or size.
- [ ] Camera and collision bounds equal the canonical world dimensions.
- [ ] Cross streets and southern routes extend through the intended districts.
- [ ] Buildings have solid collision; trees block only around their trunks.
- [ ] Every important NPC has exactly one stable ID and one authored coordinate.
- [ ] Character atlas cells remain 96×96 and nearest-neighbor filtered.
- [ ] A successful Android export is followed by visual and movement testing on a real phone.


## Day and night cycle

- One complete in-game cycle lasts 20 real-time minutes.
- Daylight runs from 06:00 to 18:00 and lasts 12 minutes.
- Night runs from 18:00 to 06:00 and lasts 8 minutes.
- The game begins at 08:00.
- Dusk and dawn lighting transitions are blended over 60 seconds.
- The HUD displays the current period and in-game clock.
- World lighting gradually cools at night; street-lamp glow becomes stronger.
- The cycle is driven by gameplay time, not the device's real-world clock.
