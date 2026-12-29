# VEIL OF LONDON — Character Visual Bible

This document is the canonical visual continuity standard for every character.

## Non-negotiable continuity rules

- One character keeps the same face, hair, body proportions, height, silhouette, costume, palette, accessories, and identifying marks in every scene.
- Animation frames may change pose and limb position only. They must not redesign the character, change clothing, alter anatomy, or swap identity.
- Idle, walk, talk, attack, hit, jump, and transformation frames must be checked against the same approved character reference.
- Every sprite frame uses the same 96×96 cell grid and nearest-neighbour pixel treatment. No frame may be cropped, stretched, mirrored into a different identity, or offset enough to change apparent body proportions.
- Character identity is selected by exact stable character ID/name, never by random selection.
- Named story characters have one unique world instance and authored spawn locations. Loading a district again must not create a duplicate.
- Ordinary citizens may vary by approved citizen archetype, but must use the same mature gothic pixel-art proportion language. No chibi or unrelated art styles.
- A sprite is not approved if it contains missing/extra limbs, broken outlines, inconsistent face placement, palette drift, clipping, frame bleed, or a silhouette that changes unintentionally.

## Shared art direction

- 2D top-down gothic Victorian London, 1888.
- Mature, readable proportions; consistent head-to-body ratio and feet/ground anchor.
- Crisp pixel-art edges, controlled dark palette, restrained metallic and fabric highlights.
- Character shadows and ground contact remain aligned between frames.
- Distinguish characters through silhouette, hair/headwear, costume structure, palette, and signature accessory—not just a tint.

## Canonical named-character atlas rows

Atlas: `res://assets/characters/special_atlas.svg`
Cell size: 96×96. Six columns per character row.

| Row | Character | Visual identity anchor |
|---:|---|---|
| 0 | Alistair Crowe | Dark merchant coat, warm gold details |
| 1 | Lady Eleanor | Noble dress, dark auburn hair, burgundy palette |
| 2 | The Hollow King | Crown-like silhouette, shadowed royal attire |
| 3 | The Red Veil | Crimson veil/mask, red-black silhouette |
| 4 | The Pale Surgeon | Pale medical coat, muted ivory and steel palette |
| 5 | The Crimson Oath | Crimson bloodline regalia and gold core mark |
| 6 | The Fallen Noble | Cursed crown and aristocratic dark regalia |
| 7 | The White Reaper | Pale shroud and silver-grey silhouette |
| 8 | The Masked | Distinct mask and void-purple palette |
| 9 | The Mechanist | Mechanical headgear, blue-steel and brass details |
| 10 | The Fallen Angel | Pale hair, broken celestial halo and wing silhouette |

## Six main villain story anchors

| Character | Origin / signature | Fixed district |
|---|---|---|
| The Crimson Oath | Bloodline / Crimson Core | Old Market |
| The Fallen Noble | Relic / Cursed Crown | North Gate |
| The White Reaper | Soul / Hollow Soul | Blackwell Quarter |
| The Masked | Void / Void Fragment | East Docks |
| The Mechanist | Technology / Artificial Core | East Docks |
| The Fallen Angel | Celestial / Fallen Halo | North Gate |

These are separate characters from The Hollow King, The Red Veil, and The Pale Surgeon. Do not merge their identities or reuse another character's model.

## Review checklist before accepting an art or animation change

1. Compare every frame to the canonical character reference.
2. Check silhouette, face position, height, feet anchor, costume, palette, and signature details.
3. Check frame boundaries for clipping and bleed.
4. Check the animation at normal speed and frame-by-frame.
5. Confirm the character name resolves to exactly one atlas row and one world instance.
6. Reject the change if any detail is inconsistent or visibly defective.

A successful Android build verifies project import/compilation; it does not by itself certify visual quality. Visual review in-game is still required.


## Current in-game integration status

- The player uses `player_outcast.svg`, a 6-frame horizontal 96×96 atlas. Its secondary pose overlays are kept inside their intended atlas cells; the per-frame offset correction prevents the pose details from drifting into the next cell.
- Player locomotion uses the authored horizontal frames for walk/run, with blended movement speed, a restrained body bob, and coat sway. The current jump and attack clips are temporary re-sequencings of existing atlas poses, not dedicated hand-authored jump/attack artwork.
- Ordinary NPCs use `npc_gothic_atlas.svg` (six columns, four occupation rows) so their visual treatment matches the gothic direction. Named characters continue to use their dedicated rows in `special_atlas.svg`.
- Story anchors now expose `set_story_anchor_position()`; a scripted scene must update the canonical home anchor through this method so the fixed-position guard does not snap the character back.
- This integration is a foundation pass, not final animation approval. Dedicated eight-direction movement, unique attack/hit/jump/transform poses, and frame-by-frame visual review on an Android device remain required before calling the character animation system complete.
