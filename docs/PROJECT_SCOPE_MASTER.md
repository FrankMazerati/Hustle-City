# Hustle City — Master Project Scope

**Status:** Creator-directed working scope for the two-worker production pipeline. Approved canon remains governed by `docs/DECISION_LOG.md`, the story bible, world identity bible and linked specifications. This scope organizes work; it does not silently approve unresolved details.

## 1. Product definition

Hustle City is an original cinematic, realistic 3D social-world / open-world city-life game. **Unreal Engine 5 is the primary production engine. Unity 6 is a secondary compatibility/migration target. Godot is retired as an active engine target.** The flagship fictional city blends selected Chicago-inspired urban character with Florida-inspired tropical/coastal atmosphere without recreating either real city. The world architecture must support additional distinct regional scenery archetypes.

The project includes a persistent player shell, a connected multi-district city, NPCs with routines and persistent knowledge, player appearance and clothing customization, vehicles and automated destination travel, rail/transit, venues and activities, missions and narrative, businesses and property, player economy, crews/social systems, persistent world memory, multiplayer/network authority, UI/accessibility, live operations/admin tools, and release/build systems.

## 2. Authority and source of truth

1. The creator has final authority over product vision, canon, major scope, visual direction, named entities, unresolved decisions, irreversible actions and release approval.
2. The **Hustle City Super Agent** is the master coordinator. It owns project memory stewardship, task decomposition, dependency management, package routing, integration planning, conflict resolution, status reporting and QA coordination. It does not overrule creator decisions.
3. Worker A and Worker B are production workers, not independent product owners. They may propose changes but cannot silently change canon, scope, engine direction, currency rules, district identities, character identities, or named landmarks.
4. Repository files are the durable source of truth. Conversation memory is useful context, but an approved decision must be reflected in the relevant repository artifact before workers treat it as a build contract.
5. Every worker must read `README.md`, `docs/PROJECT_VISION.md`, `docs/DECISION_LOG.md`, `AI/KNOWLEDGE/HUSTLE_CITY_MASTER_CONTEXT.md`, `agents/COMMUNICATION_PROTOCOL.md`, `architecture/INTEGRATION_CONTRACTS.md`, and relevant subsystem specifications before starting.

## 3. Three-agent operating model

### Super Agent — project brain and coordinator
- Maintains and indexes the master memory sections: project vision/canon, decisions and unresolved items, world/city geography, districts/venues, characters/NPCs, player shell/appearance/clothing, gameplay/interactions, missions/story, economy/currencies/business/property, vehicles/transit, persistence/world memory, multiplayer/social/crews, UI/accessibility, asset provenance, architecture/contracts, QA/build/release, and package/handoff history.
- Converts creator direction into bounded, testable packages.
- Assigns one package at a time to A and B, tracks prerequisites, reviews handoff manifests, and prevents conflicting file ownership.
- Ensures A and B use the same approved context and integration contracts.
- Requests independent QA; never treats a worker's self-report as acceptance.
- Escalates contradictions, missing creator decisions, security concerns, costs, and irreversible changes.

### Worker A — upstream planner / producer (Gemini lane)
- Owns upstream package definition and production preparation.
- For each package, reads the approved canon and predecessor handoff, then creates the package's design/specification, data definitions, technical requirements, asset manifest, interface needs, test plan, and explicit open questions.
- Hands a versioned, review-ready package to the Super Agent and Worker B.
- Once package N is handed off and passes the handoff gate, starts package N+1 while B implements package N, provided no unresolved dependency blocks it.
- Does not edit B-owned implementation files or mark B's work complete.

### Worker B — downstream builder / implementer (OpenRouter lane)
- Receives only a package with an accepted A handoff and complete inputs.
- Turns the package into Unreal Engine 5 implementation-ready repository artifacts: C++ source/modules, configuration, data assets in text form where appropriate, editor setup instructions, automation, import scripts, tests, and build documentation.
- Does not claim editor-created Blueprint or binary `.uasset` assets exist unless they were actually created and validated in Unreal Editor.
- Finishes and submits package N for independent QA. After QA acceptance and integration/handoff, receives package N+1.
- Does not change the package's approved design without routing a change request through the Super Agent.

**Provider assignment:** Worker A uses Gemini; Worker B uses OpenRouter. These are dedicated provider lanes, not fallback choices for each other. If a provider is unavailable, that worker becomes blocked; the other provider must not silently take over its role. Provider model names are configurable and must be checked for availability before execution. API keys remain GitHub Actions secrets and must never appear in files, logs, prompts, commits or artifacts.

## 4. Package relay — the required cadence

The pipeline is intentionally staggered:

1. A starts Package 01.
2. A submits Package 01 with a handoff manifest.
3. Super Agent checks completeness and routes it to independent QA / integration review.
4. Once the A handoff is accepted, B receives Package 01 and starts implementation.
5. While B works Package 01, A starts Package 02 using the same shared contracts and accepted upstream dependencies.
6. A submits Package 02. It waits in the ready queue until B has completed Package 01 and the integration gate allows the next handoff.
7. B completes Package 01, submits evidence, and receives Package 02 when its A handoff is accepted.
8. A proceeds to Package 03 while B implements Package 02, and the relay repeats.

A may work at most **one package ahead** of B in this initial operating mode. No package skips the handoff/QA gate. A's handoff is not the same as B's implementation completion. A package is not complete until its implementation has passed independent QA and has been integrated. If a package is blocked, the Super Agent may route an independent, non-conflicting task to the available worker, but may not break dependency order.

## 5. Package contract and acceptance gates

Every package must have:
- stable package ID, title, owner, provider lane, predecessor/dependency IDs and exact scope;
- explicit in-scope and out-of-scope statements;
- inputs and canon references;
- file ownership / allowed output paths;
- design requirements and technical interface contracts;
- deliverables with repository paths;
- acceptance criteria and test/evidence requirements;
- risks, assumptions and unresolved creator decisions;
- handoff manifest with version, source package, changed files, dependencies, known limitations and next owner.

State transitions:
`queued → A_in_progress → A_review → A_accepted → B_ready → B_in_progress → B_review → QA_review → accepted → integrated`.
Any stage may become `blocked` or `rework_required`. Only the Super Agent can route packages; independent QA recommends pass/rework; creator approval is required for product/canon decisions and release gates. A provider response, generated file or successful commit is not proof of acceptance.

## 6. Whole-project scope and package roadmap

The initial delivery sequence is below. It is a production order, not a promise that every feature is launch-ready at once. Package boundaries may be refined by the Super Agent, but the creator must approve material scope changes.

| Package | Focus | A's upstream handoff | B's downstream build |
|---|---|---|---|
| 00 | Shared production foundation | UE5 project conventions, source layout, coordinate/scale conventions, naming, asset provenance, integration contracts, build/test plan | Repository scaffolding, validation scripts, module skeletons, CI checks, developer setup docs |
| 01 | World geography & environment foundation | Fictional world map logic, terrain/water/climate archetypes, regional environment rules, coordinate/grid proposal grounded in existing approved references | UE5 world-data structures, environment configuration, import/data validation tools, blockout-ready source and test fixtures |
| 02 | City masterplan & district connections | City footprint, six central district relationships, outer neighborhood logic, skyline, waterfront and access hierarchy | World partition/level planning, district registry/data, navigation graph scaffolding, map metadata and validation |
| 03 | Districts, neighborhoods & street network | District character, neighborhood placement, roads/blocks/intersections, public spaces, transit access and landmarks | Road/route data, district streaming boundaries, navigation hooks, traffic/transit integration contracts and test maps |
| 04 | Transportation & mobility | HCTA/HIM network, rail stations/corridors, road hierarchy, vehicle routes, automated driver/passenger travel and safe arrival flows | Transit/vehicle service interfaces, route data, travel state machines, safe recovery logic and automated tests |
| 05 | Architecture & exterior construction | Modular building families, footprint/floor/door/entrance standards, exterior landmark requirements and asset manifest | UE5 C++ building/door/streaming foundations, modular asset conventions, placement data, collision/access tests |
| 06 | Interiors, businesses & venues | Interior standards, venue/business categories, interaction anchors, furnishing/prop manifests and venue access flows | Interior/venue data structures, interaction components, asset import helpers, venue service scaffolding and tests |
| 07 | Persistent player shell & character creator | Player shell lifecycle, appearance dimensions, body/face/hair/clothing slots, slider constraints, wardrobe taxonomy, save/preview flow | Character customization data model, UI/state interfaces, modular clothing/equipment code, persistence hooks and validation; no unsupported binary asset claims |
| 08 | NPCs & living-city simulation | NPC archetypes, routines, schedules, navigation, crowd density, relationship/knowledge boundaries, ambient intelligence and street contacts | NPC state/data architecture, schedule/event simulation, navigation interfaces, knowledge access controls, deterministic test scenarios |
| 09 | Gameplay interactions & social activities | Interaction model, dialogue, emotes, venue activities, group travel, crew/social loops and accessibility fallbacks | Reusable interaction framework, dialogue/activity state machines, social event APIs and automated tests |
| 10 | Story, missions & onboarding | Approved opening sequence, six-stage intro, Hustle Towers card sequence, district orientation, mission anchors, clues and branching/outcome rules | Mission/progression data structures, dialogue integration, objective/event system, save flags and narrative regression tests |
| 11 | Economy, currencies, businesses & property | Hustle Money, Poker Chips, Wings, Diamonds; district funds; business/property lifecycle; jobs, bills, assets and transaction rules | Server-authoritative economy interfaces, ledger/inventory contracts, business/property services, validation and anti-duplication tests |
| 12 | Persistent memory & world state | Player/world/NPC memory model, evidence vs theories vs player beliefs, event history, relationships, contact archive and privacy/retention rules | Persistence schemas/interfaces, event log, save/load contracts, versioning/migrations, memory retrieval tests; backend provisioning remains a separate approval gate |
| 13 | Multiplayer, crews & online services | Session, party/crew, presence, ownership, authority, matchmaking/social boundaries and failure modes | Network/session interfaces, server-authority scaffolding, security controls, integration mocks and multiplayer test plan |
| 14 | UI, accessibility & player services | HUD/dashboard, world/district selectors, inventory, phone, messages, settings, clothing UI, map and accessibility requirements | UI architecture, screen/state contracts, input/accessibility hooks, responsive layouts and UI tests |
| 15 | Content pipeline, admin & live operations | Asset metadata/licensing, content review, admin tools, event authoring, telemetry and moderation boundaries | Import/validation pipeline, admin/API scaffolding, audit logs, telemetry schemas and operational tests |
| 16 | Integration, optimization & release | End-to-end acceptance plan, target hardware profiles, performance budgets, packaging matrix and release checklist | Integrated UE5 build pipeline, automated checks, profiling reports, packaging instructions and release candidate evidence |

## 7. Non-negotiable game canon and technical constraints

- Player currencies are exactly **Hustle Money, Poker Chips, Wings and Diamonds**. District-specific funds and business accounts are separate.
- Primary engine is UE5; Unity 6 is secondary; Godot is not an active target.
- Do not replace approved names, districts, characters, venues or story decisions with invented alternatives.
- All 12 districts, their approved identities, city geography and story canon are sourced from the existing repository and current creator-approved context. Unresolved names remain unresolved.
- The player does not die; gameplay safety and recovery must preserve this decision.
- Basic transportation does not consume premium Diamonds.
- NPCs may only report what their knowledge/state permits. Unknown information must remain unknown; memory must distinguish verified events, unconfirmed claims, contradictions, suspects and player interpretation.
- Player Shell is separate from individual world environments.
- Automated destination-based vehicle travel is preferred; driver/passenger roles and group convoy travel must be supported.
- Concept imagery is not automatically a production-ready 3D asset. Every asset needs provenance/license metadata and validation.
- No API keys, private player information or credentials in Git.
- Do not provision paid services, alter live databases, publish assets, incur costs, or merge to main without the required creator approval.

## 8. Current constraints and honest status

- This repository contains design, architecture, agent prompts, a manual pilot workflow and provider relay code. Those files do not prove that a live Super Agent or autonomous A/B worker processes are running.
- The existing pilot workflow is sequential and its relay is fallback-oriented; it is not yet the dedicated Gemini-A / OpenRouter-B package relay described here.
- No successful live two-provider package handoff has been verified.
- The creator does not currently have the target PC. Workers should therefore prioritize source code, data/configuration, specifications, scripts, tests and import/build instructions that can be reviewed in GitHub. Unreal Editor-only assets and Windows packaging must be validated later on a suitable machine or verified cloud build host.
- Supabase/game backend provisioning is not assumed. The Command Center database must not be reused. Backend selection, organization, cost and credentials require separate review.
- Initial implementation must not be called a playable game until the UE5 project is opened, compiled, run and tested in a suitable environment.

## 9. Definition of project progress

Report progress separately as:
1. **Specified** — scope and contracts documented.
2. **Authored** — source/config/data files committed.
3. **Automated checks passed** — lint/schema/unit checks have evidence.
4. **Engine validated** — opened/compiled/tested in UE5.
5. **Playable** — verified playable flow on a stated target.
6. **Packaged** — executable/package built and smoke-tested on target platform.

Never collapse these into one vague "done" status.
