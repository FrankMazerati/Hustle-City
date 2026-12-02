# System Rules and Interfaces

## Purpose

This document defines how systems request and exchange information. It is a logical contract, not an implementation-specific API or a deployed service.

## Core interfaces

### 1. Context Resolver
**Input:** scene ID, world time, player ID, city/district/location IDs, present NPC IDs, active event/mission IDs.

**Output:** minimal authorized context package: applicable canon constraints, location summary, present NPC state, relevant relationship snapshots, eligible events/story hooks and player-known information relevant to the scene.

**Must not return:** unrelated secrets, all world canon, other players' private data or author-only truth to player-facing systems.

### 2. Knowledge Query
**Input:** NPC ID, claim/topic ID, scene context, requesting actor and purpose.

**Output:** claims the NPC actually knows or suspects, acquisition provenance, confidence/belief state, freshness, contradiction links and disclosure policy.

### 3. Disclosure Evaluator
**Input:** NPC ID, player ID, candidate claim, current context, relationship state and access prerequisites.

**Output:** allow / deny / allow-limited, with reason codes. A denial may produce an in-character refusal or partial answer, but must not leak the denied content.

### 4. Relationship Update
**Input:** directed pair, trigger event, dimension, delta or target, reason, source event.

**Output:** validated new dimension value plus immutable change record. Reject changes without a reason/event reference.

### 5. Memory Ingestion
**Input:** authoritative event, recipients, each recipient's observation/information channel and perspective.

**Output:** recipient-specific memory events and knowledge claims. Do not fan out to absent/uninformed NPCs.

### 6. Player Discovery
**Input:** player ID, encountered content/claim/evidence ID, encounter method, source, location and time.

**Output:** idempotent player discovery record and updated Afterplay Library links.

### 7. Decision Consequence
**Input:** committed choice ID, selected option, precondition snapshot and approved consequence definition.

**Output:** validated state-change commands and affected entity IDs. Consequences must be deterministic/idempotent where practical.

### 8. Story/Event Scheduler
**Input:** world time, location, schedules, prerequisites, active arcs and player settings.

**Output:** eligible authored event candidates, priority and expiry. It does not autonomously invent canon or bypass player consent.

## Shared envelope

All interface messages should carry:
- `message_id` (unique, idempotency key where relevant)
- `schema_version`
- `correlation_id` (trace across a scene/interaction)
- `actor_id` and `requester`
- `world_time` and `server_time`
- `scope_ids`
- `source_event_id` when event-driven
- `privacy_classification`
- `payload`

## Required rules

1. **Authorization first:** check actor, scope and privacy before retrieval.
2. **Knowledge first:** dialogue can only use claims returned by the knowledge query.
3. **Disclosure second:** possession of knowledge does not imply willingness or permission to share.
4. **Canon protection:** generated text cannot write canonical truth. Canon changes require an approved content update.
5. **Idempotency:** replaying an event/command must not duplicate memory, discoveries, rewards or relationship changes.
6. **Auditability:** consequential state changes have source events and before/after values.
7. **Fail closed:** if knowledge, access or privacy cannot be resolved, do not disclose.
8. **No implicit fan-out:** events only reach characters with a valid observation or communication path.
9. **Versioned contracts:** schema changes require versioning and compatibility checks.
10. **No hidden side effects:** a dialogue response does not mutate relationships or story state unless an explicit validated action is committed.

## Example scene request

Player asks a station worker about a changed manifest. The Context Resolver supplies the station, time, worker and relevant relationship. Knowledge Query finds that the worker witnessed a supervisor alter a document but does not know who instructed them. Disclosure Evaluator checks whether the worker trusts the player enough to discuss it. Dialogue receives only the allowed fragment. If the player actually hears it, Player Discovery writes the source-linked record. The NPC does not suddenly know who arranged the Ghost Freight operation.
