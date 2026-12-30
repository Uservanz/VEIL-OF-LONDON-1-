# VEIL OF LONDON — Character & Creature Visual Bible
Version: 2.0

This is the canonical visual continuity contract for every visible actor and animated supernatural asset.

## Shared art direction
- 2D top-down gothic Victorian London, 1888.
- Mature semi-realistic pixel-art proportions; no chibi or unrelated art styles.
- Crisp pixel edges, restrained charcoal/blue-grey/burgundy palette, aged brass highlights.
- 96×96 cells, nearest-neighbour sampling, fixed ground/foot anchor and consistent lighting direction.
- A character's face, hair, body proportions, costume, palette, accessories and identifying marks are immutable across every frame and scene.

## Named human characters — special_atlas.svg
Rows 0–20, six 96×96 cells per row:
0 Alistair Crowe; 1 Lady Eleanor; 2 The Hollow King; 3 The Red Veil; 4 The Pale Surgeon; 5 The Crimson Oath; 6 The Fallen Noble; 7 The White Reaper; 8 The Masked; 9 The Mechanist; 10 The Fallen Angel; 11 Arthur Whitmore; 12 Edmund Graves; 13 Isabel Moore; 14 Henry Doyle; 15 William Ashford; 16 Martha Bell; 17 Clara Whitlock; 18 Thomas Blackwood; 19 Samuel Finch; 20 Jonas Reed.
The six villains remain distinct from the other story anchors. Never reuse or recolour another named character as a substitute.

## Player character — player_gothic_atlas.svg
- Runtime player currently loads this 6×6 atlas, using row 0 for the active movement/action clips.
- The legacy `player_outcast.svg` is retained for compatibility/inspection but is no longer the runtime player source.
- Dedicated animation rows and Android visual approval remain outstanding.

## Ordinary human NPC archetypes — npc_gothic_atlas.svg
Rows are stable occupation archetypes: 0 worker/citizen, 1 merchant/noble, 2 guard, 3 doctor. Future variants must retain mature proportions, Victorian clothing logic and palette discipline. Named story NPCs must never be replaced by random citizens.

## Full character roster coverage
- Named story NPCs: Alistair Crowe, Lady Eleanor, The Hollow King, The Red Veil, The Pale Surgeon.
- Main villains: The Crimson Oath, The Fallen Noble, The White Reaper, The Masked, The Mechanist, The Fallen Angel.
- Other named human NPCs now have dedicated authored rows 11–20 in the special atlas, with unique clothing/headwear palettes and stable row mapping.
- Ambient citizens: worker, merchant, guard, doctor and noble silhouettes; future variants need stable IDs.
- Creature/effect atlas rows: 0 Sewer Crawler; 1 Hollow Hound; 2 Drowned Revenant; 3 Thorn Wraith; 4 Abyssal Tentacle; 5 Shadow Tendril; 6 Crimson Sigil; 7 Void Orb.
- Tentacles are separate articulated supernatural assets. Skill VFX need fixed origin, palette, shape language and a documented four-frame loop.

## Creature/effect atlas contract
File: assets/characters/creature_effect_atlas.svg
Grid: 4 columns × 8 rows; each cell 96×96. Columns are animation frames; each row is one immutable identity/effect. scripts/creature_effect_sprite.gd is the reusable deterministic frame player. New species or skills must receive a documented row or a separately versioned atlas, not borrow an unrelated row.

## Animation continuity rules
- Only pose, limb articulation, cloth movement, glow intensity and particles may change frame-to-frame.
- Keep face position, torso mass, costume seams, accessories, palette and foot anchor fixed.
- No frame bleed, clipping, detached limbs, accidental mirrored identity, palette drift or inconsistent anatomy.
- No random per-frame geometry or random colour changes.
- Named characters use stable IDs and one authored world instance.
- Review all frames individually and at playback speed; automated checks do not prove visual quality.

## Approval checklist
1. Verify atlas dimensions and every 96×96 frame boundary.
2. Compare frames side by side: identity and costume must remain unchanged.
3. Check silhouette and ground anchor at 1× nearest-neighbour scale.
4. Check no geometry crosses into adjacent cells.
5. Confirm each asset ID maps to exactly one row.
6. Review in Godot and on Android before final approval.

## Honest status
The named-character and civilian atlases are foundations, not a finished art pack. The new creature/effect atlas is a first library for monsters and supernatural effects, not the complete final roster. Other named human NPCs still need dedicated authored rows. The current sheets need in-game visual review. Do not call the entire character art set complete until implemented and reviewed.


## Pixel-art replacement batch
- Generic NPC atlas: 4 occupation silhouettes, 6 frame cells each, 96x96 per frame.
- Special character atlas: 21 named identities, 6 frame cells each, 96x96 per frame.
- All characters use crisp-edged limited palettes, dark silhouette outlines, Victorian clothing layers, restrained brass highlights, and consistent adult proportions.
- This is a first unified replacement pass; verify every character in Godot and continue refining individual faces, accessories, and animation poses after in-game screenshots.
