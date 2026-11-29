# Information Records — Architecture & Trading Options

**Status:** Design proposal only. Information trading is unresolved. No database implementation is approved by this document.

## 1. Keep three systems separate

| System | Represents | Transfer rule |
|---|---|---|
| Permanent character identity | The canonical person and their stable identity/profile | Not transferable. A player cannot trade away a person or their personal relationship. |
| Information record | One specific discovery about a person, organization, place, operation, relationship or piece of evidence | May become transferable if the creator approves the final exchange rules. |
| Collectible card | Existing card collections and collection mechanics | Governed by the existing collectible-card rules, not this proposal. |

One canonical information record may be displayed in multiple Underground branches. Navigation placement is a view, not a second record.

## 2. Conceptual record anatomy

The current narrative-intelligence schema already describes source, claim summary, knowledge state, discovery status, visibility, related characters/districts/businesses and corroborating or contradicting records. It does not define a full tradable asset or ownership-transfer contract.

A future information-record model may need these conceptual attributes:

- Stable record ID.
- Record subject and subject type.
- Origin city and relevant district/location.
- Specific claim or discovery.
- Source identity and source type.
- Provenance: first-hand, second-hand, public record, document, direct evidence, observation or rumor.
- Quality: reliable, incomplete or misleading, plus author-only rationale.
- Verification state: unheard, heard/unverified, corroborated, disputed, disproven or confirmed.
- Related canonical entities and other record IDs.
- Player acquisition history: personally discovered or trade-acquired.
- Current custody/ownership, if the final system permits exclusive transfer.
- Transfer eligibility and restrictions, if approved.

This is a conceptual checklist, not a proposed SQL table definition. Do not implement it yet.

## 3. Candidate intelligence subjects

The latest candidates are Identity; Power & Status; Secret Locations; Meeting Locations; and Contact & Access. They are not finalized mandatory fields. Vehicle information is not a required default field. Records may also describe organization affiliation, relationships, operations, evidence, finances, businesses and locations.

Contact & Access is likely to be among the most sensitive and valuable discoveries. A contact does not guarantee cooperation or personal access. Frank Maserati is an exception: the player cannot obtain his direct contact details or initiate contact with him.

## 4. Ownership and provenance principles to preserve

If trading is approved, it should exchange only a specific information record, never a character identity, entire dossier or personal relationship.

Keep separate:
- What the player personally discovered.
- What the player currently possesses.
- What the player acquired through trade.
- Which NPCs the player has personally met.
- Which relationships, introductions, missions or access permissions the player has earned.

A seller should not lose their personal encounter history or relationship merely because an eligible information record is transferred. Conversely, a buyer should not inherit the seller's relationship, source access or mission eligibility.

Trading information must not unlock a city, travel, its missions, personal introductions or character-specific access. A Hustle City record remains Hustle City-origin intelligence even when exchanged in Chicago or elsewhere.

## 5. Trading models to compare

### Model A — Direct barter
Two players offer specific records and accept an exchange.

**Advantages:** Simple mental model; no new currency creation; supports cross-city specialists; encourages negotiation.

**Risks:** Hard to value unlike records; players may struggle to find mutually desired items; unequal-information scams; collusion or alt-account transfers.

### Model B — Information for Hustle Money
A buyer pays a seller for a specific record.

**Advantages:** Clear price discovery; useful when players do not have matching records; creates a reason to earn and spend Hustle Money.

**Risks:** Price inflation; wealthy players can buy every clue; valuation abuse; may make trading feel pay-to-win if critical plot information is purchasable only.

### Model C — Mixed exchange
A player offers a record plus Hustle Money to balance an uneven barter.

**Advantages:** Flexible; supports rare records without requiring exact swaps; keeps barter relevant.

**Risks:** More complicated interface and valuation; requires pricing guidance and protections.

### Model D — Global exchange board
Players list wanted/offered records with filters for city, subject, organization, information type and quality.

**Advantages:** Large market; cross-city discovery; helps specialists find buyers; asynchronous.

**Risks:** Requires moderation, anti-spam controls, market fees/limits, privacy decisions and safeguards against spoiler dumping.

### Model E — Direct in-person exchange
Players meet at clubs, car shows, poker venues, events or other social locations to negotiate.

**Advantages:** Reinforces the living-world social layer; makes locations and events meaningful; creates roleplay opportunities.

**Risks:** Scheduling friction; location access constraints; may disadvantage players with fewer online peers or less playtime.

### Possible hybrid
A future design could combine direct barter, optional money balancing, and a global exchange board, with in-person venues offering social bonuses. This is only a candidate, not a recommendation to implement before creator review.

## 6. Safeguards and unresolved design questions

| Question | Why it matters |
|---|---|
| Is a record transferred exclusively, copied, or licensed? | Determines scarcity, resale, ownership and duplication controls. |
| Can every record be traded? | Contact/access, personal safety, spoiler and mission-gated information may need restrictions. |
| What does the buyer see before accepting? | Must disclose source/provenance and quality without necessarily exposing the entire spoiler. |
| How are incomplete/misleading records labeled? | Prevents players from mistaking rumor for verified fact. |
| Are trades reversible or escrowed? | Protects both parties from disconnects, cancellation and fraud. |
| Are there fees, limits or cooldowns? | Helps reduce spam, collusion and market manipulation. |
| How is record value determined? | Avoids making a single arbitrary price the universal truth. |
| Can players trade globally? | Supports cross-city specialists but requires clear city-origin labels. |
| Can a player buy a story-critical clue? | Trading should accelerate or supplement discovery, not become mandatory for main-story completion. |
| Are contact records transferable? | A record about how to request contact must not automatically transfer an introduction or relationship. |

## 7. Economy and story integrity

- Player-to-player payments should transfer existing Hustle Money from buyer to seller; trades should not mint new currency.
- Any fee or sink requires creator approval.
- Diamonds and Wings should not become routine trade currency by default; their role remains a separate economy decision.
- Critical main-story clues must remain discoverable through missions and personal investigation. Trading can fill gaps or accelerate understanding, not force purchases.
- Owning a large number of records must not automatically solve a city mystery or reveal Frank.
- Collection rewards, information collection, information verification and mystery completion are separate progress dimensions.
- Keep the creator-approved broad quality target of 60% reliable, 20% incomplete and 20% misleading across the authored information pool.

## 8. Recommended next design sequence

1. Approve the information-record unit: what counts as one independently tradable fact.
2. Decide whether records transfer exclusively or can be copied/licensed.
3. Decide which record types are eligible, restricted or never tradeable.
4. Choose the trade channels.
5. Decide whether Hustle Money is permitted and whether barter remains.
6. Design buyer disclosure, escrow, fees, limits and abuse protections.
7. Only then design database tables, ownership events and marketplace APIs.

## 9. Explicit non-decisions

This document does not finalize:
- The five candidate intelligence fields.
- Number of records per encounter or per character.
- Total character roster or encounter count.
- Global marketplace availability.
- Direct versus in-person exchange.
- Record exclusivity, copying, transferability or resale.
- Currency, pricing, fees, limits or cooldowns.
- Final database schema or migrations.
