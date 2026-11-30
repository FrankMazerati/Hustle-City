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
- [AI master context — required shared briefing for every model/agent](AI/KNOWLEDGE/HUSTLE_CITY_MASTER_CONTEXT.md)
- [SAM local runtime foundation](docs/implementation/SAM_RUNTIME_LOCAL_QUEUE_README.md)
- [SAM three-agent autonomous pipeline](docs/implementation/SAM_THREE_AGENT_AUTONOMOUS_PIPELINE.md)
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
The approved operating direction is one Hustle City Super Agent system with three coordinated roles: Builder, QA & Repair, and Supervisor & Integration. The Builder creates real game-code packages; QA inspects, repairs and retests them; the Supervisor independently checks evidence and integrates approved packages. The role contracts, pipeline specification and GitHub validation workflow are committed. The executable multi-hour orchestrator, safe patch/worktree engine, restart recovery, stop/status controls and chat-to-start bridge are not yet implemented or activated. The earlier 17-agent workforce and Gemini/OpenRouter Worker A/B relay are retired as the active operating model; historical files remain for reference and must not be activated.

Unreal Engine 5 is the primary production target. The repository currently contains an Unreal target README but no `.uproject` file, so a real Unreal project and matching toolchain still need to be created on the development workstation. No continuous city build is currently running. Do not claim an agent, engine build, or unattended session is active until an end-to-end device test succeeds.

The SAM test cases are committed, but their execution has not yet been verified. The new GitHub Actions workflow is intended to run repository validation; its successful run must be checked before reporting a pass.

## Story and administration specifications
- [Master Hustle City story bible](docs/story/HUSTLE_CITY_STORY_BIBLE.md)
- [Twelve district storyline framework](docs/story/DISTRICT_STORYLINE_FRAMEWORK.md)
- [NPC ambient intelligence and narrative discovery](docs/story/NARRATIVE_DISCOVERY_AND_AMBIENT_INTELLIGENCE.md)
- [Creative production mandate for the existing agent workforce](agents/CREATIVE_PRODUCTION_MANDATE.md)
- [Administration dashboard functional specification](docs/admin/ADMINISTRATION_DASHBOARD_SPEC.md)

The mission/business layer and hidden underworld-discovery layer are separate but connected. See the story bible for the creator-approved distinction and the separate six-card story / five-card venue-collection systems.
