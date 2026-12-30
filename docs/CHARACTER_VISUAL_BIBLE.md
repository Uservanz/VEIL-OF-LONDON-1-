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


## Identity-lock registry — replacement pass
Every named row has a fixed visual identity. Do not recolour, substitute, or reuse a different row for any named character. Each six-frame sequence may change limb pose and small cloth/hair motion only; face placement, hair mass, clothing silhouette, signature accessory, and palette remain fixed.

| Row | Character | Locked signature |
|---:|---|---|
| 0 | Alistair Crowe | black swept hair; high collar and long investigator coat; silver pocket-chain and notebook; palette #171b2a / #394052 / #a88a6c |
| 1 | Lady Eleanor | long pale hair; Victorian noble dress and fitted mantle; pearl brooch and lace cuffs; palette #e5d5c7 / #6a5364 / #b7a2ba |
| 2 | The Hollow King | pale crown-like hair; ragged royal mantle; broken crown and violet sigil; palette #c5c5d4 / #47445d / #9b8caa |
| 3 | The Red Veil | dark hair beneath red veil; long crimson-lined coat; red veil and rose clasp; palette #201624 / #5a233b / #a32b4b |
| 4 | The Pale Surgeon | silver slicked hair; surgeon's frock coat; medical satchel and pale gloves; palette #c9cbd0 / #535c69 / #aeb7c3 |
| 5 | The Crimson Oath | white swept-back hair; black military coat with crimson tails; crimson oath medallion; palette #d8d5e2 / #5b2538 / #c3294d |
| 6 | The Fallen Noble | wavy ash hair; ornate noble coat and cape; cursed crown and gold chain; palette #c9a9a0 / #5a4054 / #b49a63 |
| 7 | The White Reaper | white hood and pale fringe; hooded reaper mantle; soul lantern and silver clasp; palette #d9dce4 / #4c5365 / #b8c8dc |
| 8 | The Masked | face hidden by dark mask; layered hooded longcoat; smooth porcelain half-mask; palette #191923 / #3a3b4a / #71637f |
| 9 | The Mechanist | short steel hair; mechanist coat with metal shoulder; brass monocle and gear harness; palette #8d969f / #38444f / #c29b62 |
| 10 | The Fallen Angel | long silver hair; feathered fallen mantle; broken halo and pale wing motif; palette #e3e0e8 / #554b69 / #b9a9df |
| 11 | Arthur Whitmore | short dark hair; city constable coat; brass badge and peaked cap; palette #342b2b / #655044 / #b18b59 |
| 12 | Edmund Graves | grey receding hair; scholar's overcoat; round spectacles and book; palette #3b302b / #62544b / #9a8063 |
| 13 | Isabel Moore | dark curled bob; high-necked dress and shawl; cameo brooch and ribbon; palette #46313d / #7b5366 / #c9a2b5 |
| 14 | Henry Doyle | short brown hair; dock foreman's heavy coat; work gloves and tool pouch; palette #39383c / #665f57 / #b49b72 |
| 15 | William Ashford | dark hair under bowler; tailored merchant coat; watch chain and ledger; palette #292f3c / #536172 / #9bafbd |
| 16 | Martha Bell | grey hair in bun; matron's Victorian dress; shawl and key ring; palette #493b37 / #75645a / #c19a75 |
| 17 | Clara Whitlock | braided dark hair; fitted coat-dress; silver hairpin and gloves; palette #352c3a / #6d566a / #b69abb |
| 18 | Thomas Blackwood | dark hair and sideburns; long railway inspector coat; pocket watch and badge; palette #242c37 / #4a5665 / #8796aa |
| 19 | Samuel Finch | short chestnut hair; buttoned clerk waistcoat; ink pen and document case; palette #37313a / #66545c / #a68a7d |
| 20 | Jonas Reed | short grey hair; plain watchman's greatcoat; lantern hook and scarf; palette #34343c / #5c5962 / #b39b83 |

This pass replaces the previously over-reused generic human silhouette with per-row silhouettes, headwear, hair, coat shapes, and signature props. It is still a 96px gameplay sprite scale, not the large portrait scale shown in the concept sheet. Visual approval requires in-engine Android review.


## Player anatomy and action readability — December 30 review
The player atlas must contain exactly one left arm and one right arm in every frame. Avoid separate shoulder silhouettes that read as an additional pair of limbs. Action poses may rotate or extend the same two arms; they must never introduce extra hands. The runtime player sprite uses a modest 1.22 scale baseline for legibility, with action-specific scaling layered on top. NPC sprites use a restrained 1.14 scale baseline. Keep the feet grounded and ensure action effects are separate from the character silhouette.


## Canonical protagonist gameplay sprite — reference conversion
The protagonist gameplay atlas is redrawn as a consistent black-haired Victorian outcast with layered dark hair, pale face, high black collar, fitted dark coat, muted crimson lining, silver seam details, waist belt and dark boots. The six rows map to idle, walk, run, jump, attack and talk. Action poses move the existing two arms only; no duplicate hands or extra shoulder silhouettes are permitted. This is a 96×96 gameplay adaptation of the user's supplied character sheet.
