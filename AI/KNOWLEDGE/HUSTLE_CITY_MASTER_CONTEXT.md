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

### Active design: Hustle City four-agent Super Agent
The creator has directed the workforce to become one coordinated system with four roles:
1. **Knowledge Agent:** owns project-wide knowledge retrieval, decision provenance, canon reconciliation, dependency analysis, and implementation-ready package specifications. It must account for the original Hustle City conversation history without requiring manual exports; it must never claim access to transcripts that have not been retrieved.
2. **Builder Agent:** writes actual game source code and supporting text-based project files in isolated task worktrees.
3. **Quality Assurance & Repair Agent:** independently inspects packages, runs tests, repairs scoped defects, and reruns checks.
4. **Supervisor & Integration Agent:** coordinates readiness handshakes, assignments, pipeline, QA evidence, integration and pushes.

This is one coordinated four-agent system, not four unrelated products and not a return to the retired 17-agent workforce. The Knowledge Agent role contract, local knowledge service, historical conversation source register and initial knowledge seed are committed. The existing executable runner still has three worker loops; the fourth worker and persistent message-bus integration are not yet complete or active. The previous 17-role roster, six-role pilot, Worker A/Worker B Gemini/OpenRouter relay, and old 20/5/5 workforce instructions are historical references only and must not be activated as the current Hustle City operating model.

### External coordinator and creator authority
ChatGPT is the external coordinator and can submit creator assignments through the owner-authorized GitHub start-issue bridge. The creator is the Visual Director / Game Architect and retains final authority over canon, major architecture, product direction, destructive changes, releases and deployments.

### Runtime and provider rules
- Local Ollama is the default and only currently authorized model provider.
- Do not call Gemini or OpenRouter, send project context to cloud providers, or use paid fallback without explicit creator authorization.
- Agent roles are not considered active merely because prompts, code, GitHub workflows or model names exist. Require a fresh runtime heartbeat and real task evidence.
- The role contracts and executable runner are documented in agents/runtime/hustle-city/ and scripts/sam_super_agent.py.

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

## 8. Production workflow — active three-role pipeline

The active production sequence is Builder → QA & Repair → Supervisor & Integration:
- The Supervisor decomposes a creator's major assignment into small, prioritized implementation packages.
- The Builder claims packages and writes actual game code in separate Git worktrees. It can start another independent package while earlier packages are in QA or integration.
- QA checks each package, runs the portable test suite and shared-core validator, repairs scoped defects, and reruns all relevant checks. QA does not pass a package with missing or failing test evidence.
- The Supervisor independently reviews the patch and QA report. Low-risk work is merged to main only after post-merge integration tests pass. High-risk or held work is pushed to a review branch and awaits creator review.
- Every package, status transition, repair and integration result is recorded in the local SQLite pipeline database and logs. GitHub commits and branches provide the visible source history.
- Each task has a bounded execution window; an unattended session can run for up to six hours. Use the status and graceful-stop commands in the three-agent pipeline specification.

The local runner is scripts/sam_super_agent.py. The GitHub Actions entry point is .github/workflows/sam-super-agent.yml; the owner-authorized issue trigger allows ChatGPT to start a session from a conversation when the self-hosted ZBook runner is online.

Do not use the historical 17-agent coordination registry, old package relay, or shared-main editing instructions as the active pipeline. Do not claim unattended work is active until the self-hosted runner, local Ollama model and end-to-end package flow are verified.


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
## 13. Personal finance, business accounting and city economy — Dec 2, 2026
The creator directed that Hustle City support complete personal finances for NPCs and a connected citywide economy: checking/savings/cash, income, bills, budgets, savings, business revenue/expenses, payroll, employee/payroll history, business documents, ownership changes, banks and branches in multiple districts, currency exchanges, physical cash pickups/deposits and district-level money circulation. A large Downtown central-reserve institution analogous in function to a Federal Reserve-level institution is desired; its fictional name and exact powers remain open for creator approval.

Architecture decision: do not create a table for every activity. Reuse the existing wallet account/transaction/entry ledger as the shared financial foundation, extending it carefully for NPC, household, business, district and financial-institution account owners. Use a small number of specialized supporting records only where needed. NPCs may autonomously evaluate and acquire businesses while the player is absent, but trusted services must validate eligibility, funds, due diligence, seller acceptance, escrow, obligations and ownership transfer before settlement.

Existing finance-related foundations confirmed in Supabase: `wallet_accounts`, `wallet_transactions`, `wallet_entries`, `businesses`, `business_ownership`, `npc_profiles`, `npc_employment_assignments`, `npc_shopping_transactions`, `cities` and `districts`. Current wallet accounts are limited to player/crew ownership; the deployed currency check supports HUSTLE_MONEY, POKER_CHIPS, WINGS and DIAMONDS. Current business ownership requires a player owner. Banking, recurring bills, budgets, payroll, NPC ownership, financial institutions/branches and cash custody are not implemented.

New design documents added on the NPC life simulation branch:
- `AI/KNOWLEDGE/CITY_ECONOMY_FINANCE_FRAMEWORK.md`
- Finance section in `database/DATA_MODEL.md`
- FIN-001 through FIN-022 in `AI/KNOWLEDGE/NPC_LIFE_SIMULATION_SCENARIOS_AND_QA.md`

**Status:** Planned / documented. No finance schema, migration, production account, bank, payroll or NPC business acquisition runtime has been deployed. Next implementation step is to audit and safely extend the shared account/ledger contract, then implement personal finance and business accounting in isolated, tested slices. No Unreal or playable-game testing is part of this phase.


## 14. NPC wardrobes, personal belongings and household life — Dec 2, 2026
Creator expanded NPC life requirements to include realistic wardrobes and clothing changes, closets/dressers, laundry, refrigerators/freezers, food, bathroom and personal hygiene supplies, appliances and shared household routines. NPCs change attire according to work, school, home, exercise, weather and social events; for example, business attire at work and casual clothes after returning home. A practical roughly one-month clothing rotation is desired, adjusted for life stage, income, work, preferences, storage and laundry access.

Existing schema inspected: inventory_items is the item catalog; npc_inventory_items tracks NPC-owned items with worn/carried/stored/consumed/lost states; NPC shopping transactions record purchases; npc_households/memberships define household context; npc_need_states includes hunger, thirst and hygiene. Important gap: NPC inventory requires an NPC owner and cannot correctly represent shared household appliances, groceries or supplies. A deliberate shared household inventory owner model is required before implementation. Do not create one table per clothing/food/hygiene category.

New framework: AI/KNOWLEDGE/NPC_WARDROBE_HOUSEHOLD_LIFE_FRAMEWORK.md, with HOME-001 through HOME-018 QA scenarios. Asset sourcing is free-first: audit existing project folders/catalog/reference photos; verify licenses; reuse confirmed project assets; use suitable free/open-license packs with commercial-use rights; create original modular clothing and material variants as needed. Reference photos are not automatically usable 3D assets.

**Status:** Planned / documented. Existing catalog/inventory/shopping/household/needs foundations were inspected. No wardrobe, household stock, laundry, food spoilage, hygiene or clothing asset pipeline runtime has been implemented or deployed.


## 15. Luxury lifestyles, street fashion and street-economy NPCs — Dec 2, 2026
Creator clarified that Hustle City fashion must include more than business suits: expensive tailored suits, luxury shoes, designer streetwear, gold and platinum chains, platinum/gold bracelets, luxury watches, diamond earrings, rings, grooming and fragrance. Frank Maserati, his team and affiliates should have distinctive high-end wardrobes and lifestyle presentation, but wealthy NPCs can be formal, understated, flashy or streetwear-oriented.

Wardrobe/style families include executive tailoring, luxury streetwear/player looks, jewelry-forward flashy luxury, nightlife/glamour, independent street hustler, everyday/budget and housing-insecure practical wardrobes. Support varied adult fictional roles and circumstances such as pimps, sex workers, hustlers, players, independent street hustlers, panhandlers/beggars and people experiencing homelessness, with individual personalities, boundaries, schedules, relationships, finances, goals and clothing preferences. Do not force stereotypes or infer character/wealth from appearance. Adult-only and non-explicit handling for sex-work-related roles.

Some NPCs are aspirational/background city population: luxury shoppers, airport travelers with luggage, hotel guests, vacationers, business visitors and event attendees. They should have coherent travel, spending, baggage and schedule continuity without all needing mission-level story depth.

See NPC_WARDROBE_HOUSEHOLD_LIFE_FRAMEWORK.md for full style families, jewelry item attributes, grooming, class/economic circumstance separation, background travelers and QA. Status remains planned/documented; no new assets, catalog items, wardrobe runtime or financial records deployed.


## 16. Youth and young-adult hip-hop communities — Dec 2, 2026
Creator requested distinct urban youth communities: hip-hop community ages 25–35; young adults 18–25; teens 13–21; hip-hop kids, skateboard kids, bookbag crews and anime-inspired kids. Because the ranges overlap and include minors, model age bands distinctly: 13–17 minors, 18–21 young adults, 22–25 emerging adults, and 25–35 established hip-hop community (with flexible cultural overlap). These are overlapping interest communities, not rigid personality or criminal categories. Include distinct clothing, music interests, social bonds, school/work schedules, skate parks, libraries, community centers, all-ages events, creative activities and mentorship. Minors need age-appropriate autonomy, school/guardian context, safe travel and strict exclusion from adult-only venues/content. Added YOUTH-001–010 QA scenarios. Status: documented only; runtime not implemented.
