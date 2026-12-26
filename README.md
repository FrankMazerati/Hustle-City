# Hustle City

Hustle City is a cinematic, realistic 3D social-world/city-life game built primarily with **Unreal Engine 5**, with **Unity 6** as a secondary compatibility target. This repository is the durable source of truth for project vision, approved decisions, agent roles, architecture, workflows, assets and implementation.

## Start here
- [Active Maximus production contract](production/PRODUCTION_CONTRACT_V2.md)
- [Machine-readable production pipeline](production/production_pipeline_v2.json)
- [Active 17-agent registry](agents/agent-registry.json)
- [Maximus coordination structure](intellisync/config/coordination.json)
- [Verified model assignment gate](intellisync/config/model_assignments.json)
- [Project vision and game scope](docs/PROJECT_VISION.md)
- [World identity bible — original Chicago/Florida-inspired scenery](world/WORLD_IDENTITY_BIBLE.md)
- [Master geography blueprint](world/MASTER_GEOGRAPHY_BLUEPRINT.md)
- [Transportation network specification — HIM and HCTA](world/TRANSPORTATION_NETWORK_SPEC.md)
- [World foundation workplan](planning/WORLD_FOUNDATION_WORKPLAN.md)
- [Portable engine architecture](architecture/PORTABILITY_CONTRACT.md)
- [Decision log and unresolved items](docs/DECISION_LOG.md)
- [AI master context — required shared briefing for every model/agent](AI/KNOWLEDGE/HUSTLE_CITY_MASTER_CONTEXT.md)\n- [Knowledge architecture reference](AI/KNOWLEDGE/KNOWLEDGE_AGENT_SYSTEM.md)\n- [SAM Knowledge Agent role contract](agents/runtime/hustle-city/KNOWLEDGE_AGENT.md)\n- [Historical conversation source register](AI/KNOWLEDGE/HISTORICAL_CONVERSATION_REGISTER.json)\n- [Initial recovered knowledge seed](AI/KNOWLEDGE/KNOWLEDGE_SEED.md)\n- [SAM Knowledge Agent executable service](scripts/sam_knowledge_agent.py)
- [Database foundation and deployment status](database/README.md)
- [Core data model](database/DATA_MODEL.md)
- [Database questions and deferred design](database/SCHEMA_GAPS.md)
- [Initial SQL schema draft — review only](database/schema/001_core_schema_draft.sql)
- [AI agent studio catalog](agents/AGENT_CATALOG.md)
- [Agent prompts](agents/AGENT_PROMPTS.md)
- [Machine-readable agent registry](agents/agent-registry.json)
- [Dedicated Hustle City cohort](agents/cohorts/hustle-city-core/README.md)
- [Complete project scope and 17-package roadmap](docs/PROJECT_SCOPE_MASTER.md)
- [IntelliSync package-relay and local Ollama worker runtime](intellisync/README.md)
- [Approved overlapping workforce and 20/5/5 operating specification](intellisync/OVERLAPPING_WORKFORCE_SPEC.md)
- [Database deployment readiness and security guardrails](database/DEPLOYMENT_READINESS.md)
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
The active production design is Maximus coordinating 17 local agents: 12 specialists in Alpha, Beta, Charlie and Delta; SCRIBE and LENS as cross-cutting creative leads; and QA-1, QA-2 and QA-3 as shared reviewers. All three QA agents independently review every package at every pass. Each level has Build 1, Build 2 and Build 3, with progression gated by QA, GitHub feature-branch publication/read-back and actual Unreal 5.9 validation.

The canonical contract and machine-readable pipeline are in `production/`. The registry and role assignments are aligned to that model. **Agent dispatch remains blocked** until every role has a verified model route and smoke test. Model inference remains serialized at one request at a time. The external Unreal drive is currently unavailable, so the Unreal validation gate must remain pending until the engine can be reached. No real 17-agent production build is claimed active. The former Trinity/SAM three-role workflow is retired and its automatic GitHub Actions entry point has been removed.

The repository's Unreal target/toolchain status must be verified separately; repository documentation or a GitHub commit is not proof of an engine build or scene integration.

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
