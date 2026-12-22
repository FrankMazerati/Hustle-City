# Agent Platform Architecture

## Logical components
1. **Sam Master Agent** — translates owner goals into plans, selects specialists, resolves dependencies, monitors work, and authorizes stage transitions.
2. **Agent Server** — independent local orchestration service. It hosts the registry, provider adapters, scheduler, task/message persistence, policy enforcement, and execution workers.
3. **Specialist agents** — role definitions executed by the server. An agent is a prompt + model profile + scoped tools + ownership + contracts, not a separate copy of Sam.
4. **Independent QA** — validates deliverables and returns actionable defects to the owning specialist.
5. **GitHub** — source/version control and reviewed delivery channel.
6. **Unreal Engine** — target game runtime/editor; integration should be explicit and tested.

## Runtime topology
Owner -> Sam -> Agent Server API -> Scheduler/Task Store -> Agent Worker -> Model Provider Adapter -> configured model endpoint.

Workers emit durable events and artifacts. Sam consumes task status and QA outcomes. The server should initially run on the Windows development PC and bind to 127.0.0.1. Remote access is out of scope until authentication and network security are designed.

## Model strategy
Model profiles are named configurations, not baked into agent prompts. Support multiple agents sharing one model and one agent changing models by task. Prefer local endpoints when configured. Validate provider compatibility, model availability, context limits, and health before dispatch. Never assume a model name from historical notes is currently installed.

## State and communication
SQLite stores tasks, attempts, leases, messages, events, and run metadata. Git stores stable agent definitions, specifications, interface contracts, and reviewed code. Large transient outputs can live in a configured local artifact directory with metadata/checksums in SQLite.

## Ownership and interfaces
Each specialist owns defined components. Shared contracts specify coordinate systems, units, naming, folder conventions, Unreal asset interfaces, data schemas, and dependency versions. Agents must consume upstream accepted artifacts rather than recreate upstream decisions.

## Execution policies
- Idempotency keys prevent duplicate task execution.
- Leases and heartbeats recover abandoned work.
- Concurrency and per-model limits prevent resource exhaustion.
- Retries are bounded and classified.
- Cancellation is propagated.
- Every write is attributed to an agent and task.
- Destructive actions, secrets access, main-branch merges, and permission changes require explicit approval.
