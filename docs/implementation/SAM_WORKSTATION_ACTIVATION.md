# SAM Workstation Activation — First Start

The three-role pipeline is committed but is not active until a trusted workstation runner and local model are verified. This guide is for the Windows ZBook development workstation; do not attempt multi-agent Unreal production on the 4 GB tablet.

## 1. Workstation prerequisites

- Windows 11, Python 3.12, Git for Windows, and a current GitHub Actions self-hosted runner.
- Ollama installed and running locally.
- One coding-capable model installed in Ollama and confirmed by ollama list.
- A clean clone of FrankMazerati/Hustle-City, with Git authentication that can push to the repository.
- Keep the workstation on AC power, awake, online, and with the external project/model drive mounted for the full unattended session.

Do not assume a model is installed just because it appears in an old inventory. Verify it on this workstation.

## 2. Configure repository variables

In GitHub, open **Settings → Secrets and variables → Actions → Variables** and add:

- SAM_OLLAMA_MODEL: exact model name shown by ollama list.
- OLLAMA_HOST: http://127.0.0.1:11434 (or the actual local Ollama endpoint).

These are configuration values, not API keys. The pipeline uses local Ollama and has no paid-provider fallback. It does not call Gemini or OpenRouter.

## 3. Register the workstation runner

In GitHub, open **Settings → Actions → Runners → New self-hosted runner**. Choose Windows x64 and follow GitHub's current registration instructions on the ZBook.

During configuration, add the custom label:

hustle-city

Install the runner as a service under the same Windows account that can access the repository checkout, Git credentials, Ollama endpoint, and external project drive. Confirm that GitHub shows the runner as **Idle/Online** before trying to start SAM.

## 4. Start from GitHub

Open **Actions → Hustle City Super Agent → Run workflow**.

Enter a major assignment, for example:

~~~text
Build the Hustle City world foundation. Start with the connected city/neighborhood data model, then roads and transit, building/property definitions, vehicles and traffic, pedestrian/Sims and NPC simulation interfaces. Preserve approved Hustle City canon. Work in small tested packages and continue through the backlog.
~~~

Choose a session length from 1 to 6 hours and start the workflow. The runner will:
1. Ask the Supervisor to decompose the assignment into implementation packages.
2. Run the Builder, QA/Repair, and Supervisor/Integration loops.
3. Publish review branches for held/high-risk packages.
4. Push low-risk approved integrations to main only after post-merge tests pass.

## 5. Local command alternative

From the repository root in PowerShell:

~~~powershell
$env:SAM_OLLAMA_MODEL = "your-installed-model-name"
$env:OLLAMA_HOST = "http://127.0.0.1:11434"
python -m scripts.sam_super_agent start --hours 4 --title "Hustle City world foundation" --task "Build the overall city foundation in independently testable packages. Preserve approved canon. Prioritize the portable world model, geography, roads, buildings, vehicles, and pedestrian/NPC systems."
~~~

Check progress:

~~~powershell
python -m scripts.sam_super_agent status
~~~

Request a graceful stop:

~~~powershell
python -m scripts.sam_super_agent stop
~~~

The local process must remain running for the unattended session. Closing the terminal or shutting down the workstation interrupts it; QA and Supervisor checkpoints can resume, while an interrupted Builder worktree is held for manual inspection.

## 6. Activation is not the same as a finished Unreal game

The repository currently has no .uproject. The first unattended sessions can build portable text-based data models, schemas, validators and tests. They cannot compile Unreal C++, create binary .uasset meshes/materials/animations, or prove a playable city until Unreal Engine, the C++ toolchain, and the source-controlled Unreal project are installed and configured.

## 7. Start from this conversation

The GitHub workflow can be started in two ways:

- **From this ChatGPT conversation:** when the creator says to start SAM, ChatGPT creates an owner-authored GitHub issue titled with the session length, such as `[SAM START 4H] Hustle City build`. The issue body contains the assignment. The owner-only issue event starts the workflow.
- **Manually:** open **Actions → Hustle City Super Agent → Run workflow**.

Both methods require the self-hosted runner to be online. The issue trigger is restricted to issues authored by the repository owner; ordinary issue creation cannot start the runner.
