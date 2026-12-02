# Hustle City — NPC Population & Life Simulation Framework
**Document ID:** HC-NPC-LIFE-001  
**Status:** Foundation implemented in Supabase; behavior rules are the canonical design baseline.  
**Authority:** Creator is Visual Director / Game Architect and retains final approval.

## Purpose
Every persistent NPC has a coherent life: household context, daily and weekly commitments, work or education, travel preferences, routes, current activity, exceptions, and simulation state. NPCs must not appear at arbitrary locations without a schedule, route, valid activity, or explicit exception.

This framework extends the existing `npc_profiles`, `npc_memory_records`, `npc_relationships`, city geography, businesses, properties, venues, vehicles, and world runtime systems. It does not replace identity or memory.

## Core invariants
1. One NPC identity is represented by one `npc_profiles` row and is reused across all simulation tiers.
2. An NPC may belong to at most one active household membership record at a time. Household membership is not property ownership.
3. A schedule is a plan, not proof of physical presence. `npc_activity_states` is the current authoritative activity/location state.
4. Every scheduled off-home activity must have a destination key. A route is generated from the NPC's current location to that destination.
5. Arrival is confirmed before changing the activity state to the destination activity.
6. Employees can also be residents, parents, students, customers, and commuters. Never count their multiple roles as multiple people.
7. Primary transport preference is not a hard lock. Fallback modes may be used when a vehicle, service, route, or stop is unavailable.
8. School and youth routines must be age-appropriate. Younger children require guardian, school transport, or supervised-care arrangements where applicable.
9. Work and school schedules support different days, shifts, holidays, breaks, overnight work, part-time work, seasonal work, and days off.
10. Schedule exceptions override routine entries only for their active time window and must have a recovery outcome.
11. Location validation detects impossible or stale states and sends the NPC to a recovery workflow instead of silently teleporting them.
12. Simulation detail changes by distance/importance, never by changing the NPC's identity or deleting their routine.

## Profile sections and records
| Record | Responsibility |
|---|---|
| `npc_profiles` | Permanent identity, canonical facts, public profile |
| `npc_households` / `npc_household_members` | Home, family/roommate grouping, guardian/dependent links |
| `npc_schedule_templates` | Weekly, school-term, holiday, seasonal, or temporary routine versions |
| `npc_schedule_entries` | Recurring activities, days, times, destinations, priorities |
| `npc_employment_assignments` | Employer, workplace, job, department, shift and work days |
| `npc_education_enrollments` | School/program, grade, school days, hours and after-school plan |
| `npc_mobility_profiles` | Primary/fallback mode, driving eligibility, vehicle and transit access |
| `npc_route_plans` / `npc_route_stops` | Individual trips, transport mode, transfer and stop sequence |
| `npc_activity_states` | Current activity, current location, active schedule/route |
| `npc_schedule_exceptions` | Closures, holidays, illness, emergencies, delays and overrides |
| `npc_simulation_profiles` | Full, scheduled, or background simulation tier |

## Routine generation
- Resolve the NPC's local timezone from their schedule template (Hustle City default: `America/Chicago`).
- Select the active template by effective date and template priority; use the default template if no specialized template applies.
- Expand recurring entries for the current local date using ISO weekday mapping: Sunday=0, Monday=1 through Saturday=6 (PostgreSQL day-of-week numbering).
- Resolve conflicts by explicit priority, then fixed commitments (school/work/appointments), then optional activities.
- Calculate departure time from route estimate plus the entry's travel buffer. Do not schedule arrival after the commitment start.
- Generate a route plan and ordered stops for walking, bicycle, personal vehicle, HCTA bus, HIM Rail, taxi/rideshare, passenger ride, or watercraft.
- Use transit timetable and route data when those systems are available. Until then, transit legs remain planned data and must not invent exact service times.
- Mark an NPC traveling while in transit. Only mark working, at school, shopping, recreation, etc. after arrival validation.
- When a plan cannot be completed, record an exception and choose a valid fallback: alternate mode, later activity, safe waiting location, or return home.
- At end of an activity, transition to the next eligible schedule entry. Days off are real schedule states, not missing data.

## Typical life patterns (illustrative, not locked timetables)
- Young child: home → school/daycare → supervised after-school program or club → family/park activity → home.
- Teenager: home → school → club/sports/music/community activity → home; independent travel depends on age and permissions.
- Adult worker: home → commute → workplace → meal/break → workplace → errands/social/family activity → home.
- Shift worker: schedule may begin/end overnight and may include weekends.
- Senior/retired adult: appointments, shopping, social visits, recreation, volunteering and rest.
- Swag Kids is a youth culture/style/social identity, not a separate age bracket or a reason to stereotype behavior.

## Transportation rules
- Walking: short local trips, pedestrian-safe paths and first/last-mile connections.
- HCTA: inner-city bus routes and stops.
- HIM Rail: inter-district rail corridors and station transfers.
- Personal vehicle: requires a usable vehicle and driving eligibility; include parking/vehicle availability.
- Passenger ride: guardian, family, friend, taxi or rideshare pickup/dropoff.
- Bicycle/watercraft: only where the world route and NPC capability support it.
- Every trip stores origin, destination, mode, status, planned/actual timestamps and route stops.
- NPCs may change modes when disrupted, but the reason is recorded in route/exception metadata.

## Simulation tiers
- **Full:** nearby, important, or actively interacting NPCs; real movement, route execution, and interactions.
- **Scheduled:** city-region NPCs; schedule, trip and activity-state updates without full per-frame movement.
- **Background:** distant NPCs; time-based state progression and aggregated population activity.
All tiers preserve the same profile, schedule, relationships and memory. Tier transitions must not reset routine state.

## Location integrity and recovery
A validator compares current location, activity state, active schedule entry, and route status. Flag:
- active work/school activity without arrival at its assigned destination;
- traveling state without an active route;
- completed route without arrival state reconciliation;
- overlapping high-priority commitments;
- expired or missing schedule templates;
- child/youth travel without required supervision plan;
- route with inaccessible or unknown origin/destination.

Recovery must select a legal destination and mode, record the exception, and update the state only after route completion. Avoid arbitrary teleporting as a normal fix.

## Population census boundaries
Maintain separate counts for unique residents, employees, students, visitors/commuters, passengers, and currently simulated crowds. One person may appear in multiple activity counts but is counted once in unique population. Do not seed thousands of NPCs until building inventory, household capacity, staffing, and schedules are reconciled.

## Security and data governance
All 12 new tables have RLS enabled. No anon/authenticated policies are created; ordinary client access is denied. Trusted server-side services use the service role. Never expose service-role credentials in Unreal, browser, or mobile clients. NPC schedules and household details are server-authoritative.

## Implementation status
- **Completed and verified:** additive schema applied to the Hustle City Supabase project; identity/memory tables retained.
- **Repository package:** schema and framework documentation committed on a feature branch.
- **Not implemented yet:** schedule expansion worker, route planner, transit timetable integration, location validator, recovery worker, and NPC seed population.
- **Next build sequence:** schedule resolver → route planner → activity state machine → exception/recovery handler → simulation-tier scheduler → census/QA tooling.


## Integrity refinements
- A person can move between households over time; only one active/temporarily-away household membership is permitted at once.
- Only one active schedule template may be marked default per NPC.
- Only one active employment assignment may be marked primary per NPC; additional jobs remain supported.
- Foreign-key lookup indexes are included for household locations, school/workplace locations, vehicles, routes and schedule destinations.
