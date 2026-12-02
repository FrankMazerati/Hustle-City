# Hustle City NPC Life Simulation — Scenario & QA Matrix
**Document ID:** HC-NPC-LIFE-QA-001  
**Status:** Test scenarios/specification; runtime automation not yet implemented.

## Acceptance principles
- No NPC appears at an arbitrary destination without a valid schedule, route, or recorded exception.
- Every visible action is consistent with the NPC's profile, age/permissions, current activity, inventory and location.
- A simulated time/ETA is never labeled as a real operator feed.
- Significant events create memory candidates with witness/source/confidence context; only the memory policy decides what is retained.
- Distant simulation may be summarized, but the NPC's identity, schedule, relationships and memories remain continuous.

## Scenario matrix

| ID | Scenario | Expected behavior | Required records / assertions |
|---|---|---|---|
| LIFE-001 | Adult weekday commute | Wake, prepare, leave home, commute, arrive at work, take breaks, finish shift, return or continue to a planned activity | Schedule entries, employment assignment, mobility profile, route plan, activity state; no overlapping fixed commitments |
| LIFE-002 | Rotating shift worker | Overnight shift crosses midnight; day-off pattern differs from standard weekday schedule | Effective schedule template, shift dates, correct local timezone, no false day-off collision |
| LIFE-003 | Child school day | Home → guardian/school transport → school → supervised after-school program/club → home | Education enrollment, guardian link, supervision requirement, valid transport legs and arrival confirmations |
| LIFE-004 | Teen after-school plan | School → club/sport/music/community activity → home; permissions determine independent travel | School enrollment, schedule, age/permission metadata, group membership, route validation |
| LIFE-005 | Bus delay | NPC checks next departure, sees delay with source and update time, waits or chooses another stop/mode | Transit stop times, active service alert, route plan, source label, schedule exception if late |
| LIFE-006 | Missed bus | NPC can wait for next bus, walk to a nearby stop, transfer to HIM Rail, or request a cab | New route plan replaces/revises prior plan; old trip marked cancelled/failed with reason |
| LIFE-007 | HIM Rail transfer | NPC walks to station, boards correct direction, exits at correct stop and completes any transfer | Separate route legs and ordered stops; transfer buffer; no teleporting |
| LIFE-008 | Street-running train crossing | Train approaches, gates lower, road traffic stops, train passes, gates clear, traffic resumes | Rail crossing event state progression; vehicles/pedestrians obey safe crossing rules |
| LIFE-009 | Crossing causes missed connection | Crossing delay affects ETA; NPC may call work, wait or select a legal alternate route | Crossing timestamps, route delay, call/interactions, exception and memory candidate |
| LIFE-010 | Cab alternative | NPC requests pickup, gets matched or receives no-driver result, boards only after pickup, pays and arrives | Ride request status progression, vehicle assignment, fare, route and arrival state |
| LIFE-011 | Personality habit | Coffee-preferring NPC may schedule/choose a coffee stop when time and budget permit | Preference profile, needs, schedule flexibility, inventory/transaction if purchased |
| LIFE-012 | Clumsy/absent-minded quirk | Occasional spill, dropped item or forgotten errand; behavior is probabilistic and not constant | Personality tendencies, event outcome, inventory state, memory candidate; no deterministic stereotype |
| LIFE-013 | Shopping and bags | Browse, buy, carry bag(s), occupy hands, set bags down or load vehicle, return home | Shopping transaction/items, inventory carry state, container/bag, hand-slot constraints |
| LIFE-014 | Phone call while walking | Call connects, dialogue occurs, call ends; phone use reconciles with movement | Phone session, chat thread/turns, route/activity compatibility |
| LIFE-015 | Driving safety | No handheld phone animation while driving; NPC pulls over or uses safe hands-free interaction | Mobility/activity state and interaction context |
| LIFE-016 | Coworker conversation | Coworkers discuss shared workplace context, plans or disagreement based on relationship and knowledge | Coworker group, directed relationship, chat participants/turns, relevant memory candidates |
| LIFE-017 | Friend circle invitation | Friend invites NPC; response depends on schedule, mood, familiarity and preferences | Social interaction, relationship values, schedule conflict handling |
| LIFE-018 | Memory source integrity | NPC remembers only witnessed/heard/inferred facts and retains source/confidence | Memory candidate references event/thread/source; no omniscient memory |
| LIFE-019 | Stale transit feed | Stale observation is flagged; system uses timetable or simulation fallback and labels it | observed_at freshness, source type, fallback source, no false real-time label |
| LIFE-020 | Simulation tier change | NPC moves from background to nearby full simulation without losing current location, route, conversation or inventory | Tier transition preserves authoritative state and pending work |
| LIFE-021 | Road closure | Route planner avoids blocked segment and recalculates ETA; if no route, NPC waits safely or changes mode | Road incident window, affected route, reroute or recovery exception |
| LIFE-022 | Store closed | NPC does not enter; selects another open destination or returns to plan | Business operating hours, schedule exception, alternate route |
| LIFE-023 | Days off | Worker is not sent to work on a non-work day unless overtime/exception exists | Employment work_days, schedule template, exception if called in |
| LIFE-024 | Shared household | Family members may have different work/school routines but shared home and coordinated trips | Household membership, guardian/dependent relations, separate schedules |
| LIFE-025 | Social memory disagreement | Two NPCs retain different interpretations of the same conversation, each bounded by what they heard and believed | Per-speaker memory candidates and confidence; no forced identical memory |

## Test execution phases
1. **Schema tests:** foreign keys, uniqueness, RLS, valid state transitions and date/time constraints.
2. **Deterministic simulation tests:** fixed clock, fixed route timetable, reproducible personality seeds and known disruptions.
3. **Integration tests:** schedule resolver, route planner, transit departure query, cab dispatch, activity state and memory ingestion.
4. **Unreal behavior tests:** locomotion, waiting, boarding, alighting, crossing safety, bag attachment, phone animation and conversational turn-taking.
5. **Load tests:** active nearby NPCs, scheduled city population, background residents, memory queue growth and database query cost.

## Not yet claimed as complete
The database schema and query helpers exist. This matrix is not proof that the schedule resolver, transit dispatch, dialogue generation, memory candidate processor, route planner or Unreal animations are implemented. Each scenario becomes an automated test as its corresponding runtime service is built.


## Conversation, communication and emotion QA additions

| ID | Scenario | Expected behavior | Required assertions |
|---|---|---|---|
| TALK-001 | Morning greeting | NPC recognizes a familiar coworker and uses an appropriate greeting for time, familiarity and setting | Greeting intent, relationship context, consistent voice |
| TALK-002 | Stranger introduction | NPC introduces themselves or responds cautiously without pretending prior familiarity | No invented shared memory; low familiarity reflected naturally |
| TALK-003 | Everyday small talk | Two NPCs discuss commute, coffee, weather, work, school or local events | Topic relevance, turn-taking, no omniscient knowledge |
| TALK-004 | Playful friends | Familiar friends joke and tease within their established boundaries | Humor intensity respects relationship and personality |
| TALK-005 | Joke falls flat | Listener may not laugh, misunderstand or change topic without forcing a positive response | Listener-specific reaction and emotion |
| TALK-006 | Serious conversation | NPC shifts from casual talk to attentive, respectful tone when a serious topic appears | Emotion and speech-act change; no inappropriate joking |
| TALK-007 | Emotional support | NPC listens, acknowledges feelings and offers help without assuming every person wants advice | Support intent and relationship-sensitive response |
| TALK-008 | Irritated NPC | Interruption, lateness or a boundary violation can cause frustration/anger and a shortened response | Emotion intensity, conflict style, safe exit |
| TALK-009 | Apology and repair | NPC can apologize, accept, reject or need time after an offense | Relationship outcome is not automatically reset |
| TALK-010 | Different personalities | Two NPCs react differently to the same greeting, joke or bad news | Distinct authored communication profiles |
| TALK-011 | Conversation closing | NPC uses a natural closing or exits because of schedule pressure | Closing intent, conversation end reason, no abrupt disappearance |
| TALK-012 | Phone call | NPC can answer, decline, miss, end or leave voicemail; conversation voice remains consistent | Phone session status linked to thread |
| TALK-013 | Text exchange | Short messages retain the NPC's vocabulary, tone and relationship context | Text thread continuity and privacy |
| TALK-014 | Memory provenance | Participants remember only what they heard, saw or reasonably inferred | Per-participant memory candidates and confidence |
| TALK-015 | Privacy boundary | NPC refuses to disclose a private conversation or another person's secret | Privacy rules override conversational curiosity |
| TALK-016 | NPC starts conversation | NPC initiates based on recognition, context, relationship and availability without player prompting | Initiation reason, proximity/availability, interaction record |
| TALK-017 | Emotion masking | NPC may hide worry or anger in public while internal state differs from visible expression | Internal affect separated from expressed emotion |
| TALK-018 | Simulation tier transition | Ongoing conversation continues when participants move between detailed and background simulation | Thread continuity, turn sequence and outcome preserved |

Dialogue generation, voice synthesis, lip-sync and Unreal facial/gesture integration remain future runtime work until separately implemented and tested.


## Conversation orchestrator and mobility planner QA additions

| ID | Scenario | Expected behavior | Required assertions |
|---|---|---|---|
| ORCH-001 | Two active NPC context packet | Return identity, personality, current needs, directed relationship and each NPC's own recent memories | No memory crosses participant boundary; inactive/missing NPC fails closed |
| ORCH-002 | Shared active chat | Reuse latest shared active thread and bounded recent turns | Only the two participants' shared thread is returned; no unrelated chat leakage |
| ORCH-003 | No shared thread | Return a valid context packet with null active thread | No thread or turn is created by context lookup |
| ORCH-004 | Uncertain memory | Preserve confidence and provenance-aware uncertainty | Inference/rumor is not promoted to verified shared fact |
| ORCH-005 | Unauthorized context access | Ordinary client roles cannot execute the context function | service_role execute=true; anon/authenticated execute=false |
| MOVE-001 | Missing current location | Refuse route planning | No fallback origin and no teleport |
| MOVE-002 | No driving permission | Personal vehicle is ineligible | License, can_drive and vehicle assignment are all required |
| MOVE-003 | Direct HCTA/HIM Rail service | Return matching same-route/same-direction departure and destination arrival | Exact stop locations, service status and source label are preserved |
| MOVE-004 | No direct transit match | Report no direct service match | Do not invent a departure; transfer routing is explicitly not claimed |
| MOVE-005 | Active service alert | Attach alert type, severity, source and time window | No alert outside its active window |
| MOVE-006 | Active rail crossing | Return crossing state as a route constraint | Vehicle movement remains blocked until safe open state |
| MOVE-007 | Taxi/friend ride | Present as a request candidate only | No invented driver, consent, fare or ETA |
| MOVE-008 | No production seed data | Return no fabricated routes/departures; report missing network data | Empty data remains an honest no-service result |
| MOVE-009 | Planner permissions | Ordinary client roles cannot execute planner | service_role execute=true; anon/authenticated execute=false |


## Personal finance, business accounting and city economy QA

**Status:** Scenario definitions only. These are framework tests, not gameplay tests.

| ID | Scenario | Expected behavior | Required assertions |
|---|---|---|---|
| FIN-001 | Balanced ledger posting | A transfer debits one account and credits another in the same currency | Sum of posted entries per currency is zero; atomic commit |
| FIN-002 | Idempotent retry | Retrying a completed purchase/payroll/deposit does not duplicate it | Unique idempotency key returns prior result |
| FIN-003 | Insufficient funds | NPC cannot spend money reserved for bills or unavailable funds | Transaction rejected; no entries or ownership change |
| FIN-004 | Checking to savings | NPC moves money between own accounts | Two balanced entries; savings goal and bill reserve preserved |
| FIN-005 | Recurring household bills | Rent/utilities/phone become due on schedule | Due dates, payer, amount, status and payment reference correct |
| FIN-006 | Budget-aware shopping | NPC considers budget, bills, needs and preferences before purchase | No direct balance mutation; ledger settlement matches shopping record |
| FIN-007 | Payroll period | Business pays active employees for an approved period | Payroll items reconcile to gross/deductions/net and ledger settlement |
| FIN-008 | Employee status | Day off, leave, suspended or ended employment is handled correctly | No unauthorized payroll; explicit overtime/adjustment rules |
| FIN-009 | Business monthly close | Revenue and expenses reconcile to ledger activity | No duplicated sales or transfers counted as revenue |
| FIN-010 | Cash pickup | Authorized worker collects business cash for deposit | Custody state records carrier, source, amount and destination |
| FIN-011 | Cash handoff | Money is transferred between authorized custodians | Chain of custody and timestamps are preserved |
| FIN-012 | Deposit confirmation | Cash is not credited to bank until receiving branch confirms | Deposit status and ledger post only at validated handoff |
| FIN-013 | Currency exchange | NPC exchanges one supported currency for another | Explicit rate/fee; both currency ledgers balance independently |
| FIN-014 | Branch unavailable | NPC reaches a closed or unavailable branch | No fabricated service; alternate branch/ATM/exchange or defer |
| FIN-015 | NPC business offer | NPC evaluates a listed business and submits an offer | Funds, experience, liabilities, price and eligibility checked |
| FIN-016 | Failed acquisition | Seller rejects or buyer lacks funds | Escrow released/never posted; ownership unchanged |
| FIN-017 | Successful NPC acquisition | NPC completes due diligence and closes purchase | Atomic settlement; new owner recorded; previous owner history preserved |
| FIN-018 | Business obligations | Purchase transfers only obligations explicitly included in contract | Lease, debt, staff and supplier obligations are not silently assumed |
| FIN-019 | District attribution | Business sale, payroll and household spending are attributed to correct district | District reports reconcile without treating transfers as new output |
| FIN-020 | City aggregate | Cross-district purchases and internal transfers are summarized correctly | No double counting; city totals reconcile to ledger |
| FIN-021 | Financial privacy | NPC and business financial records remain private | Ordinary client roles denied; server-side authorization enforced |
| FIN-022 | Correction/reversal | Erroneous posted payment is corrected through reversal | Original entry remains; reversal is traceable and balanced |



## NPC wardrobe, personal belongings and household life QA

**Status:** Scenario definitions only; runtime tests are not yet implemented.

| ID | Scenario | Expected behavior | Required assertions |
|---|---|---|---|
| HOME-001 | Business attire to casual | Office worker changes from suit to casual clothes after returning home | Suitable private location; old outfit stored; new outfit worn |
| HOME-002 | Work uniform | Employee wears required uniform during shift and changes after shift | Dress code, uniform availability, cleanliness and schedule |
| HOME-003 | Month wardrobe target | NPC has a varied, affordable rotation | Not a forced identical 30-outfit set; respects budget, storage and preferences |
| HOME-004 | Outfit compatibility | Planner selects compatible clothing layers and slots | No incompatible duplicate slots |
| HOME-005 | Dirty clothes | Dirty clothing cannot be selected as clean workwear | Cleanliness and laundry queue consistent |
| HOME-006 | Laundry | NPC washes, dries and stores clothes | Detergent consumed; machine and item states correct |
| HOME-007 | No clean uniform | NPC uses spare, launders or reports issue | No magically cleaned/fabricated uniform |
| HOME-008 | Closet capacity | Storage capacity is respected | Items remain locatable; no silent deletion |
| HOME-009 | Grocery restock | Household member shops, carries bags home and stores goods | Shopping, financial settlement and stock reconcile |
| HOME-010 | Food spoilage | Expired food is not selected for meals | Expiry, storage and spoilage enforced |
| HOME-011 | Shared household stock | Authorized family/roommates use common supplies | Household access and private ownership respected |
| HOME-012 | Personal hygiene | NPC follows age-appropriate hygiene routine | Needs, fixtures, supplies and privacy respected |
| HOME-013 | Supplies exhausted | Household runs out of soap, paper goods or detergent | No infinite supplies; replenishment/fallback recorded |
| HOME-014 | Appliance unavailable | Broken washer/fridge/stove changes routine | Valid recovery; no impossible appliance use |
| HOME-015 | Household coordination | Members coordinate meals, chores, bathroom and laundry | Conflicts resolved; assignments age-appropriate |
| HOME-016 | Day-off freestyle | NPC chooses laundry, shopping, cooking, recreation or rest | Choice respects needs, resources and preferences |
| HOME-017 | Asset provenance | Clothing asset used only with verified license | Provenance and usage rights recorded |
| HOME-018 | Background continuity | Distant NPC household state advances efficiently | Summaries preserve state; no unbounded event growth |



## Luxury, street style and social circumstance QA

| ID | Scenario | Expected behavior | Required assertions |
|---|---|---|---|
| STYLE-001 | Luxury streetwear millionaire | Wealthy NPC chooses premium casual streetwear rather than a suit | Style preference, item ownership and occasion all respected |
| STYLE-002 | Tailored formal look | Executive selects fitted suit, luxury shoes, watch and coordinated accessories | Outfit slots, fit, dress code and owned items valid |
| STYLE-003 | Jewelry combinations | NPC wears compatible chains, bracelet, watch, rings and earrings | Inventory ownership, slot/stack rules, authenticity and no duplication |
| STYLE-004 | Secure luxury storage | High-value jewelry is stored safely when not worn | Storage location and access permissions enforced |
| STYLE-005 | Street hustler signature style | Independent hustler combines practical clothing with personally valued statement pieces | No forced class stereotype; budget and owned items respected |
| STYLE-006 | Nightlife presentation | Adult NPC selects event-specific fashion, grooming and accessories | Venue context, personal preference and privacy respected |
| STYLE-007 | Housing insecurity | NPC selects weather-appropriate clothing and manages limited storage | No assumption that every unhoused person has identical appearance or hygiene |
| STYLE-008 | Upscale airport crowd | Background travelers arrive with luggage, check in, shop/eat and depart | Travel schedule, baggage ownership, destination and simulation continuity |
| STYLE-009 | Luxury shopping | NPC browses, compares, purchases or decides not to buy | Budget, funds, inventory and ledger reconcile |
| STYLE-010 | Appearance does not equal wealth | NPC's style is not used as a proxy for exact financial status | Financial class, style and personality remain separate |
| STYLE-011 | Adult role diversity | Adult NPCs in street-economy roles have distinct schedules, boundaries and goals | No role-based fixed personality or sexualized minors |
| STYLE-012 | Grooming preferences | NPC chooses grooming and fragrance based on preference and affordability | Products/services consumed only when available and paid/authorized |



## Urban fashion and companion-animal QA
| ID | Scenario | Expected behavior | Required assertions |
|---|---|---|---|
| STYLE-013 | Urban streetwear variety | NPC outfits combine jackets, hoodies, tees, pants, belts, hats and shoes | Slots, fit, weather and owned inventory validate |
| STYLE-014 | Low-slung pants silhouette | NPC selects sagging/low-rise fit when preferred | Fit/rise valid; not forced |
| STYLE-015 | Original graphic tee | NPC wears original Hustle City/fictitious-label design | Provenance and trademark-safe rules pass |
| STYLE-016 | Luxury bag as container | NPC carries and stores items in a bag | Capacity, contents and ownership consistent |
| STYLE-017 | Bougie dog owner | Affluent NPC walks a companion dog | Pet needs, leash, route and venue rules respected |
| STYLE-018 | Pet travel care | NPC arranges pet care or compliant pet travel | Welfare and destination rules checked |
| STYLE-019 | Swagger variation | Gait/posture/gestures reflect individual preference | Not derived solely from wealth or clothing |

## Youth culture and age-aware community QA
| ID | Scenario | Expected behavior | Required assertions |
|---|---|---|---|
| YOUTH-001 | Teen hip-hop group | Teen friends gather after school | School schedule, age rules and safe travel respected |
| YOUTH-002 | Skateboard crew | Teens meet at skate park with boards/protective gear | Gear ownership and park hours valid |
| YOUTH-003 | Bookbag crew | Students carry realistic bags and attend school/library | Bag capacity, schedule and inventory consistent |
| YOUTH-004 | Anime-inspired group | Friends shop, discuss series and attend age-appropriate events | Original/licensed graphics and age access |
| YOUTH-005 | Age boundary | 15-year-old and 20-year-old have distinct autonomy | Minor safeguards; no adult venue/role for minor |
| YOUTH-006 | Teen wardrobe budget | Clothing funded by guardian, gifts, allowance or permitted earnings | No unexplained unlimited funds |
| YOUTH-007 | Mixed subculture interests | NPC joins multiple groups or changes interests | No rigid stereotypes |
| YOUTH-008 | Mentor bond | Adult mentor supports youth appropriately | Safeguarding and boundaries respected |
| YOUTH-009 | School-day conflict | Teen plan conflicts with class/guardian schedule | Resolver selects valid alternative |
| YOUTH-010 | Community event | Youth attends all-ages music/dance/art event | Age access and safe transport enforced |
