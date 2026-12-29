# VEIL OF LONDON — Master Development Roadmap

This roadmap is the source of truth for implementation order. Complete and verify each stage before moving to the next. The main narrative, dialogue campaign, quests, lore reveals, plot twists, and endings remain the final stage.

## Current baseline

- Godot 4.4.1 Android project and APK export pipeline: implemented.
- Headless scene startup smoke test: implemented and passed in build #144.
- Continuous 12,000 × 2,600 world layout and eleven authored district regions: implemented foundation.
- Deterministic named-character and six-villain spawn registry: implemented foundation.
- Character atlas validation and visual continuity bible: implemented foundation; final in-game art review remains open.
- Player locomotion and temporary jump/attack animation clips: implemented foundation; dedicated action artwork and eight-direction animation remain open.
- Day/night cycle, weather states, city events, occupation schedules, and weather-aware NPC routines: implemented foundation; simulation depth and Android performance review remain open.
- Save/load, backup recovery, NPC relationship memory, crime-report timers, prison state, and interior session persistence: implemented foundation; broader save compatibility and gameplay testing remain open.
- Mobile HUD, virtual joystick, and action buttons: implemented foundation; device-size, safe-area, usability, and visual polish remain open.

A successful CI run confirms project import, headless startup, and APK export. It does not certify full gameplay or visual quality on Android.

## Stage 1 — Android foundation and stability
Status: FOUNDATION IMPLEMENTED; DEVICE QA OPEN.

- [x] Godot Android project and export configuration.
- [x] Automated character and gameplay contract validators.
- [x] Headless scene startup smoke test.
- [x] Android APK artifact export.
- [ ] Verify install, launch, pause/resume, and relaunch on multiple Android screen sizes.
- [ ] Add runtime diagnostics for unexpected scene, resource, and save failures.
- [ ] Verify touch input, camera bounds, and performance on a physical device.

## Stage 2 — Seamless world and district expansion
Status: FOUNDATION IMPLEMENTED; WORLD QUALITY OPEN.

- [x] Continuous world bounds and eleven district regions.
- [x] Authored buildings, streets, courtyards, lamps, trees, and district markers.
- [x] Canonical placement bible and fixed named-character anchors.
- [ ] Review district connectivity and collision gaps in-game.
- [ ] Add distinct district landmarks, interiors, entrances, and traversal routes.
- [ ] Add a player map, district discovery, and clear navigation feedback.
- [ ] Optimize world drawing and collision for Android.

## Stage 3 — Dynamic time and weather
Status: FOUNDATION IMPLEMENTED; SIMULATION DEPTH OPEN.

- [x] Twenty-minute day/night cycle and lighting transitions.
- [x] Clear, fog, rain, and storm states.
- [x] Scheduled city events and reactive lantern/fog presentation.
- [x] NPC weather reactions.
- [ ] Add weather transition presentation, ambient audio hooks, and stronger visual readability.
- [ ] Verify time, lighting, and event state remain synchronized after save/load.
- [ ] Profile weather effects on lower-end Android devices.

## Stage 4 — Character and NPC systems
Status: FOUNDATION IMPLEMENTED; EXPANSION OPEN.

- [x] Stable named-character IDs and authored spawn positions.
- [x] NPC occupations, schedules, moods, relationships, and crime memory.
- [x] NPC shelter, market, and patrol routines.
- [x] Character atlas structure validation and visual bible.
- [ ] Add reliable pathfinding around buildings and obstacles.
- [ ] Improve civilian schedules, social interactions, and district-specific routines.
- [ ] Add NPC memory persistence tests and duplicate-instance runtime checks.
- [ ] Complete dedicated movement, hit, jump, attack, and transformation animations.
- [ ] Complete eight-direction movement and consistent character facing.

## Stage 5 — Hero/Villain identity paths
Status: NOT IMPLEMENTED.

- [ ] Build action-based reputation and identity progression.
- [ ] Add meaningful consequences for public behavior and witnessed actions.
- [ ] Add branching ability access and world reactions without starting the main story.
- [ ] Validate that identity changes persist and cannot be bypassed by loading saves.

## Stage 6 — Villain sandbox, kingdom, army, and lineage
Status: NOT IMPLEMENTED.

- [ ] Create faction and territory simulation foundations.
- [ ] Add abstract recruitment, loyalty, resources, and command systems.
- [ ] Add kingdom management and territory control.
- [ ] Add lineage and successor simulation.
- [ ] Keep all conflict mechanics fictional and non-graphic.

## Stage 7 — Five evolution stages and skill tree
Status: NOT IMPLEMENTED.

- [ ] Define five evolution stages and unlock conditions.
- [ ] Build skill tree data, prerequisites, and respec-safe validation.
- [ ] Add abilities and progression feedback.
- [ ] Persist evolution and skill choices across sessions.

## Stage 8 — Dynamic hero/villain generation
Status: NOT IMPLEMENTED.

- [ ] Build deterministic character archetype and role generation.
- [ ] Keep generated identities, visual constraints, and world placements consistent.
- [ ] Add faction relationships, reputation, and persistent character records.
- [ ] Add tests for uniqueness and save/load consistency.

## Stage 9 — Serial Killer System
Status: NOT IMPLEMENTED.

- [ ] Implement an abstract mystery/investigation system using clues, reports, and city alerts.
- [ ] Keep presentation non-graphic and avoid real-world procedural detail.
- [ ] Connect investigation outcomes to the wider world simulation.

## Stage 10 — Original Clan
Status: NOT IMPLEMENTED.

- [ ] Build clan identity, membership, progression, and persistent relationships.
- [ ] Add clan territory and resource systems.
- [ ] Integrate clan systems with the existing identity and faction foundations.

## Stage 11 — Living World Simulation
Status: PARTIAL FOUNDATION.

- [x] Time, weather, city events, NPC schedules, and persistent NPC memory foundations.
- [ ] Add persistent district state and changing local conditions.
- [ ] Add economy, services, faction influence, and NPC-to-NPC relationships.
- [ ] Add world events that evolve from player actions and simulation state.
- [ ] Ensure simulation remains performant and deterministic on Android.

## Stage 12 — Final polish and release readiness
Status: NOT STARTED.

- [ ] Full Android gameplay test pass and regression checklist.
- [ ] UI/UX, accessibility, safe-area, and device-resolution polish.
- [ ] Character and environment art review at normal gameplay scale.
- [ ] Performance, memory, battery, and save reliability checks.
- [ ] Store assets, privacy disclosures, age rating, and Google Play compliance.
- [ ] Release-candidate builds and final acceptance tests.

## Stage 13 — Main story (LAST)
Status: LOCKED UNTIL ALL PRIOR STAGES ARE COMPLETE.

- [ ] Main narrative and story campaign.
- [ ] Final dialogue, quests, lore reveals, plot twists, and endings.
- [ ] Narrative integration with hero/villain, clan, faction, and living-world systems.
- [ ] Full narrative regression and ending validation.

## Build discipline

1. Work in roadmap order and do not skip ahead to the main story.
2. Keep no more than two GitHub Actions builds running at once.
3. Inspect failed logs and fix the cause before starting unrelated work.
4. Never treat APK export success as proof of Android gameplay correctness.
5. Report exactly what changed, what CI verified, and what still requires physical-device testing.
