# Hustle City agent runtime and production pipelines

This is the separate Hustle City execution team. It reuses the relay pattern from the Command Center repository, but has its own prompts, task queue, log and manual-only workflow.

## Pilot team

| Runtime role | Cohort identity | Purpose |
|---|---|---|
| Game Orchestrator | SAM | Assign, coordinate and audit |
| Systems Architect | ATLAS | Define shared interfaces and dependencies |
| Game Backend | NEXUS | Backend/multiplayer blueprint |
| Game Developer | VECTOR | Unreal Engine 5 gameplay/client foundations |
| World Designer | URBAN | City/world blockout |
| Independent QA | SENTINEL | Review and reject incomplete work |

The broader ten-person named cohort remains defined in agents/cohorts/hustle-city-core/. This six-role pilot activates the minimum leadership, architecture, backend, gameplay, world and QA functions. Other specialists remain available for later expansion.

## Current production direction

The creator-directed production model is one Hustle City Super Agent coordinating two dedicated cloud worker lanes: Worker A uses Gemini for upstream package preparation; Worker B uses OpenRouter for downstream implementation. The complete scope and 17-package relay are documented in [the package pipeline guide](PACKAGE_PIPELINE_README.md), [the master project scope](../../../docs/PROJECT_SCOPE_MASTER.md), and [the machine-readable queue](../../../automation/HUSTLE_CITY_PACKAGE_PIPELINE.json). This package relay is configured in documentation but is not yet a live, verified workflow. The old six-role pilot below is a separate earlier prototype and must not be mistaken for the new A/B pipeline.

## Relay

The 14-slot free-first relay is adapted from FrankMazerati/Maximus-Optimus-Global-Command-Center-. Gemini keys, Groq, Cerebras, SambaNova and OpenRouter are attempted when corresponding repository secrets exist. Slots 9–13 are disabled unless the repository variable ALLOW_PAID_AI=true. GitHub Models slots 4–5 are skipped because that service was retired. The relay is fallback infrastructure, not guaranteed free capacity or guaranteed availability.

## Safety and activation

- Workflow is manual dispatch only; no timer or automatic schedule is enabled.
- To run, open Actions → Hustle City — supervised agent pilot → Run workflow and enter RUN.
- The workflow runs agents sequentially on an isolated branch and opens a pull request for human review; it does not write agent outputs directly to main.
- It installs Gemini CLI and Aider and grants those tools write access to the checked-out repository during the run. Run only after reviewing prompts and adding provider secrets.
- No provider key is committed to Git.
- Initial tasks are documentation/specification only; no database deployment or production code is authorized.
- A successful relay means a provider call returned successfully, not that a deliverable passed QA.
- Do not dispatch the earlier fallback workflow as though it were the dedicated Worker A / Worker B package pipeline.

## Required repository secrets

At least one working provider credential is required:
- GEMINI_API_KEY (optional GEMINI_API_KEY_2, GEMINI_API_KEY_3)
- GROQ_API_KEY
- CEREBRAS_API_KEY
- SAMBANOVA_API_KEY
- OPENROUTER_API_KEY

Optional paid providers (Mistral, Cloudflare, Hugging Face, Cohere, NVIDIA) remain disabled unless ALLOW_PAID_AI=true.

## Backend separation

The Command Center Supabase project is not reused. Supabase management access was unavailable during setup, so no database project was created or modified. NEXUS first prepares a backend blueprint. Provisioning a dedicated Hustle City Supabase project requires selecting an organization and reviewing any quoted cost.
