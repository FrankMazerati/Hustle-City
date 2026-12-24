# Hustle City runtime — SAM single-agent direction

**Current target:** one Hustle City Super Agent named **SAM**, with one authoritative memory and one durable task queue. Knowledge, planning, building, QA/repair and release review are internal stages—not separate autonomous agents.

## Authoritative documents

- [SAM single-agent runtime and memory specification](../../../docs/implementation/SAM_SINGLE_AGENT_RUNTIME_AND_MEMORY_SPEC.md)
- [SAM staged development pipeline](../../../docs/implementation/SAM_THREE_AGENT_AUTONOMOUS_PIPELINE.md)
- [SAM knowledge subsystem](../../../AI/KNOWLEDGE/KNOWLEDGE_AGENT_SYSTEM.md)
- [Hustle City master context](../../../AI/KNOWLEDGE/HUSTLE_CITY_MASTER_CONTEXT.md)

## Current implementation

- `scripts/sam_super_agent.py` is the local-first staged development runner. It plans bounded tasks, builds text-source patches in isolated worktrees, runs tests, supports scoped repair, and publishes completed branches for creator review.
- `scripts/sam_knowledge_agent.py` is SAM's local SQLite knowledge subsystem. The runner refreshes its document index and retrieves task-relevant approved context before planning/building.
- Ollama is the currently authorized model provider. Model calls are serialized to one request at a time.
- The runner must not merge or push to `main`. All completed work remains on a review branch until the creator approves integration.
- The GitHub Actions workflow `.github/workflows/sam-super-agent.yml` requires a registered self-hosted runner labelled `hustle-city`, a reachable local Ollama service, and `SAM_OLLAMA_MODEL`.
- The one-task Gemini workflow `.github/workflows/sam-manual-session.yml` is a separate historical/manual prototype. Do not treat it as the active production runner or use it without explicit creator authorization for cloud processing.
- No unattended SAM process is currently verified as running. A successful GitHub-hosted unit-test run validates code, not the creator's local Ollama runtime or self-hosted runner.

## Provider and data rules

- Do not send Hustle City project context to Gemini, Claude, OpenRouter or another cloud provider without explicit creator authorization.
- Do not use paid services or paid fallback without explicit creator approval.
- Keep API keys, credentials, tokens and private player data out of Git, prompts, logs and generated memory.
- Never infer that a model is installed or active from an old device inventory. Verify the actual target workstation.

## Legacy material

The 17-role workforce, six-role pilot, Worker A/Worker B relay and older role prompts are historical references only. Do not activate them as separate autonomous workers. Existing Builder, QA and Supervisor prompt files may be used as internal stage instructions under SAM's single authority.

## Activation prerequisites

1. Confirm the actual development workstation and install Python, Git and Ollama.
2. Verify one suitable local coding model with `ollama list` and a real `ollama run` smoke test.
3. Configure `SAM_OLLAMA_MODEL` and `OLLAMA_HOST` securely.
4. Register and verify the self-hosted GitHub runner with the `hustle-city` label.
5. Run a harmless end-to-end sample task and confirm a review branch, test evidence, heartbeat, stop/status behavior and no main-branch write.
6. Install Unreal Engine and its matching C++ toolchain before attempting Unreal compilation or binary asset production.

Until these checks pass, describe SAM as implemented in code but not activated on the production workstation.