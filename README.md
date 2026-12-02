# Hustle City

Hustle City is a cinematic, realistic 3D social-world/city-life game built primarily with **Unreal Engine 5**, with **Unity 6** as a secondary compatibility target. This repository is the durable source of truth for project vision, approved decisions, agent roles, architecture, workflows, assets and implementation.

## Start here
- [Project vision and game scope](docs/PROJECT_VISION.md)
- [World identity bible — original Chicago/Florida-inspired scenery](world/WORLD_IDENTITY_BIBLE.md)
- [Master geography blueprint](world/MASTER_GEOGRAPHY_BLUEPRINT.md)
- [Transportation network specification — HIM and HCTA](world/TRANSPORTATION_NETWORK_SPEC.md)
- [World foundation workplan](planning/WORLD_FOUNDATION_WORKPLAN.md)
- [Portable engine architecture](architecture/PORTABILITY_CONTRACT.md)
- [Decision log and unresolved items](docs/DECISION_LOG.md)
- [AI master context — required shared briefing for every model/agent](AI/KNOWLEDGE/HUSTLE_CITY_MASTER_CONTEXT.md)\n- [SAM Knowledge Agent system design](AI/KNOWLEDGE/KNOWLEDGE_AGENT_SYSTEM.md)\n- [SAM Knowledge Agent role contract](agents/runtime/hustle-city/KNOWLEDGE_AGENT.md)\n- [Historical conversation source register](AI/KNOWLEDGE/HISTORICAL_CONVERSATION_REGISTER.json)\n- [Initial recovered knowledge seed](AI/KNOWLEDGE/KNOWLEDGE_SEED.md)\n- [SAM Knowledge Agent executable service](scripts/sam_knowledge_agent.py)
- [SAM local runtime foundation](docs/implementation/SAM_RUNTIME_LOCAL_QUEUE_README.md)
- [SAM three-agent autonomous pipeline](docs/implementation/SAM_THREE_AGENT_AUTONOMOUS_PIPELINE.md)
- [SAM Super Agent runner](scripts/sam_super_agent.py)
- [Start SAM from GitHub Actions](.github/workflows/sam-super-agent.yml)
- [Workstation activation guide](docs/implementation/SAM_WORKSTATION_ACTIVATION.md)
- [Builder Agent](agents/runtime/hustle-city/BUILDER_AGENT.md) · [QA & Repair Agent](agents/runtime/hustle-city/QA_REPAIR_AGENT.md) · [Supervisor & Integration Agent](agents/runtime/hustle-city/SUPERVISOR_INTEGRATION_AGENT.md)
- [Database foundation and deployment status](database/README.md)
- [Core data model](database/DATA_MODEL.md)
- [Database questions and deferred design](database/SCHEMA_GAPS.md)
- [Initial SQL schema draft — review only](database/schema/001_core_schema_draft.sql)
- [AI agent studio catalog](agents/AGENT_CATALOG.md)
- [Agent prompts](agents/AGENT_PROMPTS.md)
- [Machine-readable agent registry](agents/agent-registry.json)
- [Dedicated Hustle City cohort](agents/cohorts/hustle-city-core/README.md)
- [SAM three-role runtime coordination](agents/runtime/hustle-city/SUPER_AGENT_COORDINATOR.md)
- [Complete project scope and 17-package roadmap](docs/PROJECT_SCOPE_MASTER.md)
- [Machine-readable Gemini/OpenRouter package queue](automation/HUSTLE_CITY_PACKAGE_PIPELINE.json)
- [Manual Gemini/OpenRouter package relay workflow](.github/workflows/hustle-city-package-relay.yml)
- [Super Agent, Worker A and Worker B operating instructions](agents/runtime/hustle-city/)
- [IntelliSync package-relay and local Ollama worker runtime](intellisync/README.md)
- [Approved overlapping workforce and 20/5/5 operating specification](intellisync/OVERLAPPING_WORKFORCE_SPEC.md)
- [Database deployment readiness and security guardrails](database/DEPLOYMENT_READINESS.md)
- [17-agent Ollama model assignment registry](intellisync/config/model_assignments.json)
- [On-demand local Ollama worker](intellisync/worker.py)
- [17-agent local workforce and coordinator structure](intellisync/config/coordination.json)
- [Opening-sequence dependency-aware work-package graph](intellisync/config/opening_sequence_work_packages.json)
- [Opening-sequence graph validation tests](intellisync/tests/test_opening_sequence_config.py)
- [Library workstation and portable project handoff](planning/LIBRARY_WORKSTATION_QUICKSTART.md)
- [Opening cinematic and Bella Rose introduction brief](planning/OPENING_SEQUENCE_PRODUCTION_BRIEF.md)
- [Opening sequence 17-agent assignment matrix](planning/OPENING_SEQUENCE_AGENT_ASSIGNMENTS.md)
- [Asset import manifest](ASSET_IMPORT/IMPORT_MANIFEST.md)
- [Asset download and import register template](ASSET_IMPORT/ASSET_REGISTER_TEMPLATE.csv)
- [Rolling assembly-line production standard](agents/INTELLISYNC_ASSEMBLY_LINE.md)
- [Agent communication protocol](agents/COMMUNICATION_PROTOCOL.md)
- [Cross-system integration contracts](architecture/INTEGRATION_CONTRACTS.md)
- [QA and glitch prevention](quality/QUALITY_SYSTEM.md)
- [AI runtime and workflow plan](automation/AI_RUNTIME_PLAN.md)
- [Roadmap](planning/ROADMAP.md)
- [HC-P00 shared-core implementation slice](docs/implementation/HC-P00_SHARED_CORE_FOUNDATION.md)
- [Shared-core validation tool](tools/shared_core/validate.py)

## Operating principles
1. Preserve creator-approved decisions; label ideas as proposed until approved.
2. Do not silently invent unresolved names, rules, dimensions, licensing or implementation status.
3. Agents work as one coordinated network through shared contracts and targeted reviews.
4. A generated image is a concept reference, not automatically a production-ready 3D asset.
5. Never commit API keys, credentials, private player data or secrets.
6. Do not claim a feature, workflow, build or agent is running unless it has actually been activated and verified.

## Engine direction
Unreal Engine 5 is the primary production engine. Unity 6 is the secondary compatibility/migration target. Godot is retired as an active target; existing work/history is preserved pending review. The flagship fictional world blends Chicago-inspired urban character with Florida-inspired tropical/coastal atmosphere while retaining original Hustle City geography, landmarks and identity. Reusable environment profiles must support other distinct U.S. scenery types.

## Current status
The three-role SAM runner is now committed: Builder, QA & Repair, and Supervisor & Integration run as separate worker loops using isolated Git worktrees. The Supervisor plans task batches; QA tests and can repair packages; the Supervisor independently reviews QA evidence, pushes review branches for held/high-risk work, and re-tests low-risk integrations before pushing them to `main`. The runner has SQLite job/event persistence, heartbeat, graceful stop, and QA/Supervisor checkpoint recovery. It is **implemented but not yet device-tested or activated**.

A local CLI and a manual GitHub Actions workflow are committed. The GitHub workflow requires a registered self-hosted workstation runner labelled `hustle-city`, a reachable local Ollama service, a configured `SAM_OLLAMA_MODEL`, and GitHub write access. The three-worker runner has a local CLI, a manual GitHub Actions start button, and an owner-authorized issue trigger that ChatGPT can use to start the workflow from a conversation. The issue trigger is committed but has not yet been end-to-end tested; it requires the ZBook to be registered as an online self-hosted runner labelled `hustle-city`, a reachable local Ollama service, and a configured `SAM_OLLAMA_MODEL`. The current GitHub connection can create owner-authored issues, which is the chat-to-start bridge. The runner must be online for that issue event to start actual work.

The repository still has no Unreal `.uproject`; the runner currently edits allowlisted text source in SHARED_CORE, validation tools, tests, and future Unreal source/config paths. It cannot create binary Unreal assets or run Unreal builds until the engine project/toolchain is installed. No unattended city build is running. The SAM runner passed GitHub-hosted Python compilation and the full repository unit-test suite on commit 22907643271eddce0c003fbd1e64fddc158493b0. The separate self-hosted Super Agent workflow and local Ollama end-to-end pipeline have not yet been run; the ZBook runner and model are still required.

## World intelligence architecture
- [World Intelligence Architecture — entry point](docs/architecture/WORLD_INTELLIGENCE/README.md)
- [System map](docs/architecture/WORLD_INTELLIGENCE/SYSTEM_MAP.md)
- [Data structures](docs/architecture/WORLD_INTELLIGENCE/DATA_STRUCTURES.md)
- [Knowledge and provenance](docs/architecture/WORLD_INTELLIGENCE/KNOWLEDGE_PROVENANCE.md)
- [NPC memory and relationships](docs/architecture/WORLD_INTELLIGENCE/NPC_MEMORY_AND_RELATIONSHIPS.md)
- [Player decisions and discovery](docs/architecture/WORLD_INTELLIGENCE/PLAYER_DECISIONS_AND_DISCOVERY.md)
- [System rules and interfaces](docs/architecture/WORLD_INTELLIGENCE/SYSTEM_RULES_AND_INTERFACES.md)
- [Events and story continuity](docs/architecture/WORLD_INTELLIGENCE/EVENTS_STORY_CONTINUITY.md)
- [Acceptance tests and implementation sequence](docs/architecture/WORLD_INTELLIGENCE/ACCEPTANCE_AND_IMPLEMENTATION.md)

## Story and administration specifications
- [Master Hustle City story bible](docs/story/HUSTLE_CITY_STORY_BIBLE.md)
- [Twelve district storyline framework](docs/story/DISTRICT_STORYLINE_FRAMEWORK.md)
- [NPC ambient intelligence and narrative discovery](docs/story/NARRATIVE_DISCOVERY_AND_AMBIENT_INTELLIGENCE.md)
- [Creative production mandate for the existing agent workforce](agents/CREATIVE_PRODUCTION_MANDATE.md)
- [Administration dashboard functional specification](docs/admin/ADMINISTRATION_DASHBOARD_SPEC.md)

The mission/business layer and hidden underworld-discovery layer are separate but connected. See the story bible for the creator-approved distinction and the separate six-card story / five-card venue-collection systems.
