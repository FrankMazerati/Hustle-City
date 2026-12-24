# Hustle City — Master AI Context

**Purpose:** This is the shared project briefing for every AI model and agent assigned to Hustle City. The coordinator/runtime should load this document into each task's context. Ollama models do not automatically retain this information across independent sessions; the runtime must inject it when creating a task.

**Authority:** The creator is the Visual Director and Game Architect and retains final approval over creative direction, canon, scope and major architectural decisions. Treat proposals as proposals until approved.

## 1. Project identity

Hustle City is a cinematic, realistic 3D open-world social/city-life game. The long-term target includes an explorable city with districts, streets, transit, trains, vehicles, pedestrians, characters, businesses, interiors, social interactions and activities.

Target experiences:
- A packaged Windows desktop game built with Unreal Engine 5.
- An optimized browser-playable experience, including tablet touch controls.
- Unreal Pixel Streaming may be evaluated for streaming the full Unreal experience to browsers. A Windows executable does not run natively inside a browser.

## 2. Creative direction and world identity

The creator directs visual identity, aesthetics, city layout, neighborhood identities, gameplay vision and overall architecture. AI agents perform scoped research, implementation, integration, documentation, testing and coordination.

Preserve the distinction between the two established districts:

### Hustle District
- More upscale, polished and attractive in appearance.
- Higher-end businesses and clientele.
- Developed urban environments and premium destinations.
- Street-level hustling still exists; the district is not crime-free.

### Trapper District
- Distressed, lower-income, gritty urban environment.
- Includes liquor stores, churches, convenience stores, residential houses, trap houses, weed spots, dope spots and neighborhood businesses.
- Portray people facing addiction and economic hardship as part of the world's social reality, not as a caricature.
- Street-level trapping and hustling are part of the district's identity.

Do not flatten these districts into one generic city aesthetic.

## 3. Engine and platform direction

- **Primary production engine:** Unreal Engine 5.
- **Secondary compatibility/migration target:** Unity 6.
- **Godot:** retired as an active production target; preserve historical work but do not silently restart it.
- Use modular, maintainable systems and shared data contracts where practical.
- Keep the browser target in view without replacing Unreal as the primary production engine.
- Do not claim a Windows build, browser build, Pixel Streaming deployment or playable feature exists until it has been built and tested.

## 4. Tablet and keyboard controls

The intended browser controller supports touchscreens and physical keyboards.

### Movement
- Up arrow: move forward.
- Down arrow: move backward.
- Left arrow: move/turn left, according to the active camera/control scheme.
- Right arrow: move/turn right, according to the active camera/control scheme.

### Action buttons
- **A:** jump; contextual climb or vault where supported.
- **B:** run/sprint; support hold or toggle behavior as designed.
- **C:** interact, talk, open doors, enter/exit vehicles and activate nearby objects.
- **G:** contextual gestures such as greetings, waves, high-fives and other approved social animations.

Actions should be context-sensitive and eventually remappable. A proposed action is not an implemented feature until tested.

## 5. Assets and provenance

The creator has claimed a collection of free packages through the Epic Games/Fab ecosystem. Previously discussed categories include:
- City Sample / city-building environment assets.
- Train and railway assets.
- People / character creation assets.
- Character animation.
- Vehicles, props and environment assets.

Fab is the account/library source for claimed packages. The exact package list and local download/import state must be verified against the creator's Fab library and project asset register. Never state that an asset is downloaded, imported, licensed for a particular use or tested unless verified. Do not buy duplicate assets.

Large binary asset packages and packaged builds belong on the external SSD or another approved asset store, not in ordinary Git commits. Keep source code, manifests, metadata, import instructions and documentation in GitHub.

## 6. Workforce and authority

### One central Hustle City Super Agent — SAM
The approved production architecture is **one central Super Agent named SAM**, not a collection of independent agents and not a return to the retired 17-agent workforce.

SAM uses one authoritative project memory and one task queue. Knowledge retrieval, planning, building, testing/repair, and release review are internal stages or operating modes of the same SAM system. They are not separate autonomous project owners. A stage may use a specialized prompt, but all stages share the same project authority, task history, and memory.

- **Knowledge and planning:** retrieve approved project facts, identify conflicts and dependencies, and prepare bounded implementation tasks.
- **Build:** implement scoped code/data changes in an isolated branch or worktree.
- **QA and repair:** run automated checks, inspect evidence, and make bounded repairs.
- **Release review:** inspect the complete change and publish a reviewable branch.
- **Memory and reporting:** record source provenance, decisions, blockers, test evidence, and artifact links.

### Creator authority
The creator is the Visual Director / Game Architect and retains final authority over canon, major names, architecture and product direction, destructive changes, merges to `main`, releases, and deployments. SAM may prepare and test changes, but **must not merge or push changes to `main`**. Every source change is presented on a review branch for creator approval.

ChatGPT is the external project coordinator and may prepare assignments and independently review outputs. It does not replace the creator's approval authority.

### Runtime and provider rules
- Local Ollama is the default and currently authorized model provider.
- Run one model request at a time until workstation measurements justify and the creator approves greater concurrency.
- Do not call Gemini, Claude, OpenRouter, or another cloud provider; do not send project context to cloud services; and do not use paid fallback without explicit creator authorization.
- A model, prompt, workflow, or configured role is not proof of a running agent. Require a fresh heartbeat and successful task evidence.
- The current executable implementation and operating instructions are documented in `scripts/sam_super_agent.py` and `docs/implementation/SAM_THREE_AGENT_AUTONOMOUS_PIPELINE.md`. Legacy role contracts are implementation-stage references, not separate agent identities.

## 7. Verified local Ollama inventory (2026-11-23)

Historical device inventory (Termux, 2026-11-23): the creator ran `ollama list` while the external SSD was connected. The following six models were visible in that old Termux instance; this does not prove they are installed on the ZBook or the current development host:

| Model | Ollama-reported size |
|---|---:|
| `deepseek-r1:1.5b` | 1.1 GB |
| `gemma3:1b` | 806 MB |
| `qwen3:1.7b` | 1.4 GB |
| `llama3.2:3b` | 2.0 GB |
| `gemma2:2b` | 1.6 GB |
| `qwen2.5:1.5b` | 986 MB |

Earlier discussions mentioned 14 models, but only these six were visible in the current verified `ollama list`. Do not claim the other eight are installed or available until a later inventory confirms them.

The configured model directory is:
`/data/data/com.termux/files/home/ssd/ollama_models`

The external SSD was confirmed mounted at:
`/mnt/media_rw/34EE-8169`

The model directory reported 8.8 GB and the SSD reported 869 GB available at the time of the check. The six displayed model sizes total approximately 7.9 GB; directory size can differ because of shared layers, metadata and filesystem allocation.

## 8. SAM production workflow

The single SAM process follows a staged, serialized workflow:

1. Read the master context and retrieve relevant source documents.
2. Decompose the creator's assignment into small, independently testable packages.
3. Build each package in an isolated Git worktree and branch.
4. Run the repository test suite and applicable validators.
5. Repair only scoped defects, then rerun checks.
6. Perform an independent release-review pass using the same SAM identity and shared memory.
7. Push the completed branch for creator review. Never merge or push to `main` automatically.
8. Record the task status, branch, changed files, test evidence, model/provider, blockers, and final creator decision.

The local runner is `scripts/sam_super_agent.py`; the GitHub Actions entry point is `.github/workflows/sam-super-agent.yml`. The hosted workflow requires a registered self-hosted workstation runner labelled `hustle-city`, a reachable local Ollama service, and a configured `SAM_OLLAMA_MODEL`.

Internal stages may coordinate through durable task states, but model requests are serialized to one at a time. The runner is task-driven and bounded; do not claim continuous operation until the self-hosted runner, model, heartbeat, and end-to-end build/review workflow have been verified.

## 9. Current project status and honesty requirements

Known project direction includes an Unreal Engine 5 foundation. The first visual milestone is the train-arrival opening and Bella Rose guided introduction. Existing repository documentation describes project configuration and a greybox-building script.

Do not claim:
- The Unreal project has successfully built unless a build was run and verified.
- The greybox is a finished level or game.
- Fab packages have been downloaded/imported unless verified.
- The browser game or tablet controls are playable until tested in a browser/device.
- All three SAM roles are running unless live runtime evidence confirms it.
- The three-role Super Agent pipeline is active unless its process, heartbeat and job execution are verified.

For every task, report separately: **completed and verified**, **implemented but not tested**, **proposed**, and **blocked**.

## 10. Termux operator visibility

The creator wants to inspect the local model/runtime state from the Termux command prompt. Useful current checks are:

```bash
ollama list
ollama ps
echo "$OLLAMA_MODELS"
df -h ~/ssd
```

These commands report installed models, currently loaded Ollama models, the configured model path and SSD capacity. They do **not** prove that an AI agent is active. Agent status requires the agent runtime/scheduler to publish truthful status or heartbeat records. Do not label a configured role as online merely because its model is installed.

## 11. Required behavior for every model/agent

1. Read this master context and relevant linked project specifications before acting.
2. Respect creator-approved decisions and identify proposals clearly.
3. Inspect existing files and current branch state before editing.
4. Follow the canonical roster, role boundaries and QA ownership.
5. Do not duplicate completed work or overwrite unrelated changes.
6. Never expose credentials, API keys or private data.
7. Report blockers and assumptions.
8. Provide concrete deliverables, changed paths, commit IDs and test evidence.
9. Distinguish configured roles from instantiated, running and healthy agents.
10. Never claim unverified work is complete.


## 12. Narrative architecture and creator approval boundary (authoritative update)

The creator has clarified that ordinary character and story details are delegated to the creative team. Agents may create character names, ages, nicknames, biographies, personalities, alignments (helpful, harmful, compromised, mistaken, deceptive), supporting cast, dialogue, rumors, ordinary businesses, mission details and consequences without asking for individual approval.

Creator approval is required for major organization names, district names, building names/major landmarks, and changes to the overall game strategy or central product direction. If one of these is unresolved, use a descriptive placeholder and continue unrelated work. Never overwrite an established name.

### Two separate narrative channels
The playable mission/business layer and the ambient underworld-discovery layer are connected but distinct.

- Missions concern practical business/district problems, investigation of operational facts, business decisions, district-specific funds, execution, recovery/loss, financial outcomes, relationships and district standing.
- The deeper Ghost Freight / Inner Circle / Ghost Network story is discovered through NPCs: overheard conversations, phone calls, rumors, people approaching the player, repeat encounters, invitations, private meetings, social events, news and fragments of evidence. The Twelve is not active canon.
- Completing a mission does not reveal who stole the Ghost Freight and does not automatically reveal the global conspiracy. Mission outcomes can change which NPCs talk, what they say, trust and access, but the hidden story is not a mission-completion reward.
- NPCs have bounded knowledge. Rumors, first-hand accounts, evidence, misinformation, player theories and canonical truth must remain distinct.
- Preserve the Afterplay Library as the player's record of discovered information, sources, confidence, contradictions and unresolved theories.

### Canon anchors
The Inner Circle and Ghost Network are the two active global organizations. The Twelve is removed from active canon; cities still have twelve districts, but there is no third organization named The Twelve. Every city has one City Elite / City Boss affiliated with either organization, with district bosses and local operators beneath the citywide structure. The current planning model is 30 major cities, potentially split 15/15 between the organizations; this is a planning target, not a locked roster. By arrival in Chicago, the Hustle City train robbery mystery is resolved and its organizational affiliation/main contact are revealed; by arrival in Texas, Chicago's mystery and affiliation/contact are revealed, while the current city mystery begins. This backwards city-to-city revelation continues. Frank Maserati is the creator-designated global leader behind the overall structure, but this remains author-level truth hidden from the player until the long-term reveal. Information records are separate from collectible cards; information-record trading mechanics remain unresolved and must not be implemented or schema-locked.

### Canonical district correction
The approved spelling is **Trappa District** (T-R-A-P-P-A), not “Trapper District.” The approved twelve districts are Entertainment, Downtown, Hustle, Trappa, Transportation, Swagger, Diamond, Medical, After Hours, Financial, Industrial and Police. Police District is District 12, not a thirteenth district. This creator clarification supersedes older inconsistent wording elsewhere in the repository; update dependent references when safely editing them.

### Six-card story progression versus five-card collections
The six-card sequence is a character handoff story arc: discover, investigate, choose an approach, execute with district funds, resolve the business outcome, resolve the district outcome. It is separate from the existing five-card building/venue collections that grant configured ownership/access rewards. Do not merge or replace these systems.

See docs/story/HUSTLE_CITY_STORY_BIBLE.md, docs/story/NARRATIVE_DISCOVERY_AND_AMBIENT_INTELLIGENCE.md and docs/story/DISTRICT_STORYLINE_FRAMEWORK.md.

## 13. Administration dashboard

The Administration Dashboard is a first-class operational system. Its specification is docs/admin/ADMINISTRATION_DASHBOARD_SPEC.md. Required capabilities include global online-player counts and breakdowns, player directory/detail, live sessions, rewards and economy ledger, mission/story progression, city/district/business operations, live events, NPC/world operations, support/moderation, analytics, role-based permissions and audit logs.

Keep the four player currencies (Hustle Money, Poker Chips, Wings, Diamonds) distinct from district mission funds and business accounts. Reward grants must be server-authoritative, permissioned, idempotent and auditable. Online counts must come from presence/session heartbeats and show freshness. A written specification is not proof of a live dashboard or connected data source.

## 14. Multi-city story requirement
Every playable city receives its own complete local story package with twelve city-specific district storylines. Hustle City's story bible is the flagship reference, not a substitute for other cities' local stories. Vary local power structures, district leaders, businesses, cast, relationships, rumors, mission decisions and consequences. Use docs/story/CITY_STORY_PACK_TEMPLATE.md. Global organizations connect city stories gradually; not every district mission is a conspiracy mission.


## 13. Persistent world memory and continuous Story Architect

The canonical specification is `docs/story/PERSISTENT_WORLD_MEMORY_AND_AUTONOMOUS_STORY_ARCHITECT.md`. Every narrative agent and coordinator responsible for story production must consult it.

The Story Architect requires distinct, linked memory scopes for world, city, district, every individual building/business/location, every significant character, relationships, events/timelines, missions/arcs, player discoveries and production history. Building-level memory is mandatory: do not store a building's full identity and evolving history only as a subsection of generic district memory. Character memory and character knowledge boundaries are mandatory.

Keep canonical truth, each NPC's knowledge/beliefs, player-discovered knowledge and production hypotheses separate. Every clue, rumor and knowledge transfer needs source/provenance. An NPC must never speak with knowledge they have not acquired.

Story production continues beyond the initial onboarding and launch content. The agent should observe state, retrieve relevant scopes, plan and generate bounded batches of new missions, follow-on stories, ambient scenes and evolving relationships, validate continuity, simulate branches, save versioned work and maintain an unresolved-thread/backlog register.

The two deep competing long-term paths are the Inner Circle and the Ghost Network. Their identities and conflict are gradually discovered through the living world and ambient NPC intelligence, not revealed by mission completion or an early binary-choice prompt. Both paths require distinct people, methods, interests, internal conflicts, recruitment and consequences. Ultimate Ghost Network controllers remain hidden through the main storyline.

This is an architecture requirement, not proof of an active independent agent. Do not claim cross-session persistence, autonomous execution or continuous content generation until the memory service, orchestration runtime, worker loop, QA/release gates and monitoring are implemented and tested.


## 12. Current global story and intelligence update (2026-11-29)

The active global organizations are the Inner Circle and the Ghost Network. The Twelve is removed from active canon; twelve districts remain part of each city's structure. Every city has one City Elite / City Boss affiliated with one of the two organizations. The 30-city / 15-and-15 split is a planning example, not a final roster.

Use the rolling city mystery handoff: Hustle City’s train robbery mystery is resolved by arrival in Chicago, when Hustle City’s organizational affiliation and main contact are revealed. Chicago’s mystery is resolved by arrival in Texas, when Chicago’s affiliation and main contact are revealed. Each new city introduces its own distinct mystery and partial intelligence. City completion does not complete every intelligence record or the global conspiracy.

Frank Maserati is the creator-designated global leader behind the overall structure. Keep this as author-level truth and do not reveal it in early player-facing content.

Information records are distinct from collectible cards and permanent character identities. The exact intelligence fields remain under design; current candidates are Identity, Power & Status, Secret Locations, Meeting Locations and Contact & Access. Vehicle is not a required default field. Information-record trading is explicitly unresolved. Do not implement trading or create Supabase tables/migrations for it before creator approval. See `docs/story/GLOBAL_ORGANIZATIONS_CITY_ELITES_AND_PROGRESSIVE_INTELLIGENCE.md`.


## World Intelligence Architecture — repository implementation contract

The reusable World Intelligence Architecture is documented in `docs/architecture/WORLD_INTELLIGENCE/README.md`. All cities and their districts, buildings, businesses, locations, NPCs, relationships, events, missions and player discoveries use the same shared contracts with city-specific content packs. The architecture defines hierarchical memory scopes, stable IDs, data structures, NPC memory, directed relationship dimensions, knowledge provenance, player-specific discovery, decision consequences, system interfaces, event continuity and acceptance tests. Machine-readable JSON Schema contracts are stored in `schemas/`.

These files are architecture specifications and schemas only. They do not establish that runtime code, a persistent memory service, Unreal integration, Supabase tables/RLS, or autonomous Story Architect execution is implemented. Before implementation, inventory the existing repository and database read-only, map existing components to these contracts, validate schemas and fixtures, then propose a non-destructive implementation plan. Do not create database migrations or implement information trading from these documents without explicit creator approval. Preserve the separation between canonical truth, NPC knowledge/beliefs, player discoveries and production hypotheses. Preserve the intentionally unknown larger purpose of Ghost Freight and do not invent or expose it.
