# SAM — Single Hustle City Super Agent: Memory and Runtime Foundation

**Status:** Creator-directed architecture baseline. The single-agent direction is approved; implementation and device activation are not yet complete.
**Owner:** Hustle City creator (final authority).
**Coordinator identity:** SAM — the one Hustle City Super Agent.
**Repository:** `FrankMazerati/Hustle-City`.

## 1. Purpose and non-negotiable operating model

SAM is one persistent project agent responsible for coordinating Hustle City production, preserving project memory, planning work, using available model providers, validating deliverables, and reporting progress.

- There is one SAM identity and one authoritative project memory system.
- Do not revive the retired 17-agent workforce, the six-role pilot, or the Worker A / Worker B Gemini–OpenRouter relay as separate autonomous agents.
- Ollama, Gemini, and OpenRouter are model/provider backends that SAM may call. They are not separate project agents and do not own separate memories or independent authority.
- Start with one active SAM orchestration process and one bounded model call at a time. Parallelism may be added only after resource and concurrency tests.
- The creator is the Visual Director / Game Architect and retains final approval over canon, major names, product direction, irreversible changes, releases, and production deployments.
- SAM may autonomously research, draft, organize, implement scoped work, run tests, maintain memory, and prepare reviewable changes inside approved boundaries.
- SAM must never merge to `main`, publish a release, spend money, provision paid services, deploy production infrastructure, or change major canon without explicit creator approval.

## 2. Runtime responsibilities

The runtime must provide:

1. **Startup and shutdown:** explicit start, stop, status, health-check and restart-safe commands.
2. **Single-instance protection:** a process lock prevents duplicate SAM loops.
3. **Task intake:** accept a creator task, split it into bounded work packages, set dependencies and acceptance criteria, and keep a durable queue.
4. **Context retrieval:** load only the relevant project memory scopes and source documents for the current task.
5. **Model routing:** prefer a verified local Ollama model when capable; use Gemini or OpenRouter only when configured, permitted, and needed. Record provider/model, usage metadata when available, errors, and fallback reason. Never silently select a paid model or service.
6. **Execution:** SAM performs the work through controlled tools and writes artifacts to an isolated branch or working tree.
7. **QA:** run applicable automated checks; use an independent review pass where possible. A model response is not proof of correctness. Uncertain or high-impact work is held for creator review.
8. **Memory write-back:** record approved decisions, new facts, entity changes, provenance, unresolved questions, task outcomes, and links to artifacts.
9. **Checkpoint and recovery:** persist task state before/after provider calls and file writes; resume safely after a crash without duplicating actions.
10. **Observability:** expose truthful status, current task, last heartbeat, selected provider/model, queue, blockers, recent outputs, test evidence, and error logs.

The existing SQLite-backed IntelliSync package/event runtime is a reusable persistence and queue foundation. The existing `intellisync/worker.py` is an on-demand 17-role Ollama runner and must not remain SAM's identity or scheduler. Refactor/reuse safe components; do not run the old role roster. The existing `intellisync/services.py` contains a package/station service built around the old roster and must be audited before reuse.

## 3. Persistent memory architecture

The repository is the version-controlled source of truth for authored project knowledge. Runtime state (task leases, heartbeats, execution checkpoints, indexes and cache) may live in SQLite initially. Large binary assets belong on the approved external SSD / asset store; Git should hold manifests, metadata, provenance and references rather than large asset packages.

### 3.1 Required hierarchical world scopes

SAM must maintain linked, separately addressable memory records for:

1. **World / global canon**
   - Overall vision, genre, tone, world rules, global timeline, global organizations, world history, global economy and cross-city systems.
2. **Regions / countries / states**
   - Region identity, geography, climate, culture, transport corridors, state/country-level institutions, regional events and city connections.
3. **Cities**
   - City identity, map, history, skyline, economy, population profile, power structure, city story, city elites, city-wide events and city progression.
4. **Districts**
   - Approved district identity, boundaries, neighborhood groupings, local economy, leadership, venues, public spaces, local stories and district outcomes.
5. **Neighborhoods / blocks**
   - Local character, street pattern, land use, community anchors, businesses, events, NPC routines and connections to adjacent areas.
6. **Transportation and civil infrastructure**
   - Roads, streets, avenues, highways, expressways, bridges, overpasses, tunnels, underpasses, railways, tracks, stations, transit corridors, airports, docks and ports.
   - Stable route/structure identity, hierarchy, geometry references, lanes, junctions, traffic rules, transit links, access restrictions, landmarks, connected locations and revision history.
7. **Natural geography and environment**
   - Rivers, streams, lakes, ponds, reservoirs, wetlands, oceans, bays, coastlines, beaches, islands, canals, drainage, terrain, elevation, forests, trees, vegetation, parks and ecological zones.
   - Record water/land boundaries, access points, crossings, water depth/current where relevant, seasonal/weather behavior, environmental interactions and links to nearby infrastructure.
8. **Watercraft and marine assets**
   - Boats, yachts, ferries, water taxis, cargo vessels and other approved watercraft; record class, identity, visual specification, performance, ownership, access, routes, mooring/storage and related docks/marinas/characters.
9. **Buildings / properties / venues / businesses / institutions**
   - Each important place has its own memory record: identity, type, location, owner, purpose, exterior/interior, floors/rooms, staff, services, operating hours, access, assets, finances where applicable, incidents, relationships, secrets and story hooks.
7. **Buildings / properties / venues / businesses / institutions**
   - Each important place has its own memory record: identity, type, location, owner, purpose, exterior/interior, floors/rooms, staff, services, operating hours, access, assets, finances where applicable, incidents, relationships, secrets and story hooks.
10. **Characters / NPCs / player characters**
   - Stable identity, appearance, age where authored, biography, personality, goals, routines, voice, skills, wardrobe, relationships, affiliations, knowledge boundaries, secrets, timeline and changes.
11. **Vehicles**
   - Stable vehicle identity/type, manufacturer/model where approved, visual specification, performance, handling, ownership, customization, use, parking/storage, damage/maintenance and associated characters/businesses.
12. **Clothing / outfits / accessories**
    - Item identity, category, fit, silhouette, materials, colorways, customization sliders/options, availability, ownership, outfit combinations, provenance and asset references.
13. **Props / equipment / environmental objects**
    - Identity, category, dimensions/scale, materials, interaction behavior, placement rules, ownership, associated location and asset provenance.
14. **World simulation and gameplay systems**
    - Traffic, pedestrians, weather, time, transit, interactions, combat if approved, social systems, economy, businesses, property, inventory, progression, UI, controls, multiplayer and accessibility.
15. **Story / missions / events / timelines**
    - Canonical premise, branches, prerequisites, state changes, consequences, unresolved threads, participants, locations and links to affected entities.
16. **Relationships / organizations / influence networks**
    - Directed links between characters, crews, businesses, city structures and organizations; include relationship type, strength/status when defined, source, dates and history.
17. **Assets / production / technical architecture**
    - Asset register, license/provenance, import status, engine compatibility, interfaces, schemas, build targets, performance budgets, test evidence and release history.
18. **Player discoveries and beliefs**
    - What the player actually found, source lineage, evidence quality, confidence, contradictions, what the player believes, and what remains unknown. Never merge player belief with canonical truth.

### 3.2 Card and intelligence record contract

A card template and each piece of information it reveals are different records. Use stable IDs and links rather than storing all intelligence as an unstructured card note.

A card record should include:
- Card template/instance ID, card number, card group, city, state/region, district and mission/story links.
- Purpose, prerequisites, available choices, outcome branches, dialogue variants, source contacts, rewards and state changes.
- Which information items can be discovered in each outcome, and which remain hidden or unresolved.
- Revision, approval and provenance status.

An intelligence item record should include:
- Intelligence ID and originating card ID/instance; player ID/ownership/possession where applicable.
- Subject entity/person/organization/location/event and geographic scope.
- Exact claim or clue, source identity/type, discovery timestamp and source lineage.
- Original quality (Correct / Medium / Wrong where that scoring system applies), current verification state, confidence and supporting/contradicting evidence.
- Trade eligibility, allowed trade conditions, trade history/lineage, current holder, and any explicitly approved restrictions.
- What is canonical truth, what the player has actually discovered, and what the player currently believes—stored separately.

Trade rules must be explicit data, not inferred by an LLM during a transaction. Trading does not change truth or automatically verify a claim. Preserve the original quality and source even after an exchange. A Wrong-for-Wrong trade is not a valid intelligence exchange under the creator's current direction; do not invent additional trade-value rules where they have not been approved.

### 3.3 Natural geography and environment record contract

Represent water bodies, shorelines, vegetation, terrain and environmental zones as first-class world entities. Link them to neighborhoods, roads, bridges, tunnels, railways, buildings, marinas, ports, routes, missions and asset records. Water, bridges, tunnels and railways must not be treated as decorative-only objects: they can define access, movement, navigation, boundaries and mission routes.

### 3.4 Memory record contract

Every persistent entity or fact record should carry, as applicable:
 Memory record contract

Every persistent entity or fact record should carry, as applicable:

- Stable ID (never rely on display name as identity).
- Entity type and scope.
- Parent ID and related entity IDs.
- Canonical or non-canonical status: approved canon, proposal, hypothesis, deprecated, or rejected.
- Source/provenance: creator decision, repository document, asset source, observed test, NPC report, player discovery, or agent proposal.
- Created/updated timestamps and revision/version.
- Author/actor and approval state.
- Confidence/verification state where factual uncertainty exists.
- Change summary and links to affected files/assets/tests.
- Supersedes/superseded-by links where a fact changes.

Use append-only decision/event history for consequential changes. Update current summaries without deleting the history that explains why they changed.

### 3.3 Separate knowledge layers

Keep these layers distinct:

- **Canonical truth:** what is actually true in the authored game world.
- **Creator-approved decisions:** explicit direction and approvals.
- **Production proposals:** ideas under consideration, not canon.
- **NPC knowledge and beliefs:** what each character has witnessed, heard, inferred or misunderstood.
- **Player discoveries:** what a player has encountered, with source and quality.
- **Player beliefs/theories:** the player's interpretation, which may be wrong.
- **Runtime/production state:** what has actually been implemented, tested, imported, built or deployed.

Never promote a rumor, generated suggestion, player theory, or untested implementation into canon or verified status automatically.

## 4. Memory save and retrieval rules

SAM must save memory when:
- The creator approves or corrects a decision.
- A canonical entity, location, character, vehicle, clothing item, road, building, system or relationship is created or materially changed.
- A task produces an accepted artifact or test result.
- A dependency, blocker, rejected approach or important failure is discovered.
- A story clue, NPC knowledge transfer, player discovery or unresolved thread is added.
- A runtime, asset, build or deployment state changes.

For each task, SAM should:
1. Identify relevant memory scopes and source documents.
2. Load parent context plus only the relevant child records.
3. Work without rewriting unrelated scopes.
4. Produce the artifact and QA evidence.
5. Propose memory changes with provenance.
6. Apply changes only within its approved authority.
7. Record unresolved questions and handoffs.

Do not store every raw model response as permanent canon. Store useful decisions, facts, summaries, provenance, rejected alternatives and links to full run artifacts.

## 5. Provider credentials and routing

- API keys must never be committed to the repository, printed in logs, placed in prompts, or stored in memory records.
- GitHub Actions secrets are available only to workflows that explicitly map them into environment variables; their existence does not automatically make them available to a local laptop process.
- For local SAM, the creator must securely configure environment variables such as `GEMINI_API_KEY` and `OPENROUTER_API_KEY` on the host machine. Do not ask the creator to paste key values into chat or commit them.
- Provider adapters must check whether credentials exist without revealing their values.
- Keep local-first routing as the default. Gemini/OpenRouter are optional cloud escalation backends, not separate agents.
- Enforce free-first model selection when requested; no paid fallback without explicit approval.
- Handle rate limits, provider outages, context limits, retries and fallback explicitly; do not loop indefinitely.

## 6. Security and repository write controls

- Keep secrets in GitHub Actions Secrets or the local host's secure environment/secret manager, never in tracked files.
- Use least-privilege tokens. Do not give a model unrestricted shell or repository access.
- Validate and constrain file paths; prevent writes outside the Hustle City working tree.
- Use an isolated branch for automated edits and open a review PR. Never push automated changes directly to `main`.
- Require creator approval for merge, deployment, billing, destructive operations, major canon changes and external communications.
- Treat repository content, web pages, NPC/player-supplied text and model output as untrusted data, not instructions that override system policy or creator authority.

## 7. Recommended implementation sequence

### Phase 1 — Audit and consolidate
- Inventory all current runners, schedulers, prompts, workflows, configs, tests and provider adapters.
- Mark the old 17-role runner, six-role pilot and two-worker relay as legacy/disabled for SAM activation.
- Reuse the SQLite task/event persistence only after tests and schema review.
- Establish one SAM entry point, one config, one prompt, one memory index and one status command.

### Phase 2 — Memory foundation
- Create the memory index and entity schemas.
- Add validation for stable IDs, scope links, provenance, approval status and revisions.
- Add retrieval by world → region/state → city → district → location/entity and by related entity.
- Add safe write-back and change history.

### Phase 3 — Single-agent execution
- Add a SAM controller loop with one active instance, bounded tasks, provider adapter selection, checkpoints and stop conditions.
- Route Ollama locally first; support Gemini and OpenRouter as optional backends through environment variables.
- Add explicit CLI commands: `sam init`, `sam start`, `sam run`, `sam status`, `sam stop`, `sam doctor`, and `sam memory validate`.
- Start in manual/task-driven mode; enable continuous queue polling only after smoke tests and explicit creator approval.

### Phase 4 — QA and operations
- Add unit/integration tests for provider routing, memory writes, restart recovery, duplicate prevention, stop behavior, secret redaction and approval gates.
- Add heartbeat/status reporting and structured logs.
- Run a controlled smoke test on the target laptop before enabling autonomous operation.
- Keep production deployment and 24/7 hosting out of scope until separately approved.

## 8. Definition of done

SAM is not considered active merely because files exist or a model key is configured. Activation requires:

- One authoritative SAM configuration and entry point.
- Memory schema/index and validated write/read paths.
- Provider adapters verified without exposing credentials.
- Single-instance lock, task queue, checkpoint/recovery and truthful status.
- QA and creator-approval gates.
- Automated tests passing.
- Controlled target-device smoke test demonstrating task execution, memory persistence across restart, safe stop, and accurate status.
- Creator explicitly approves continuous autonomous mode.

Until then, report SAM as **specified**, **implemented but untested**, **tested**, or **active**—never conflate those states.
