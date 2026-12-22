# Hustle City Agent Platform

This directory defines the repository-owned agent organization and the implementation contract for the local Agent Server.

## Operating model
- **Sam** is the single Master/Super Agent and project orchestrator.
- **Agent Server** is a separate local service/runtime. It executes registered agents, routes model requests, persists task state, and coordinates communication.
- **Specialist agents** are independent role definitions with explicit capabilities, model profiles, tool permissions, owned components, and acceptance criteria.
- **GitHub** is the versioned source of truth for agent definitions, project specifications, task artifacts, and reviewed code. Runtime state belongs in a local database, not commits.
- **QA** is independent of the agent that produced the work.

## Safety and delivery
Never write directly to the protected main branch from an autonomous agent. Use task branches and pull requests. Require QA evidence and Sam approval before merge. Never store API keys, tokens, local model credentials, or private user data in this repository.

## Start here
Read `SAM_BUILD_ORDER.md`, then `architecture.md`, `communication_protocol.md`, and `agent_registry.json`. Sam should inspect the existing repository before implementing, preserve existing systems, and report conflicts instead of overwriting them.
