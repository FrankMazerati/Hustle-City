# Hustle City — NPC Wardrobes, Personal Belongings & Household Life Framework

**Document ID:** HC-NPC-HOME-001  
**Status:** Planned / documented. Existing inventory, shopping, household, needs and schedule foundations are present; this complete framework is not yet implemented or integrated.

## 1. Goal

Every persistent NPC should have a believable personal and household life: clothing, a wardrobe, storage, laundry, meals, food supplies, appliances, bathroom routines and personal care products. NPCs should make decisions based on schedules, personality, needs, budget, weather, relationships, household rules and available resources.

Reuse existing item catalog, inventory, shopping, household, needs, schedule and finance systems. Do not create a table for every item type or daily activity.

## 2. Existing foundations inspected

- inventory_items: shared item catalog with item key, display name, category and metadata.
- npc_inventory_items: NPC-owned item instances with quantity, condition, carry state, container key, hand slot, acquisition source and metadata. Existing states include worn, carried, handheld, in a bag, in a vehicle, stored at home, consumed and lost.
- npc_shopping_transactions and npc_shopping_transaction_items: NPC purchases and line items.
- npc_households and npc_household_members: household membership and home property/location.
- npc_need_states: hunger, thirst, hygiene, comfort, energy and other needs.
- npc_schedule_entries, npc_activity_states, npc_personality_profiles and npc_lifestyle_preferences: routines, current activity, personality and preferences.

Important gaps:
- npc_inventory_items requires an NPC owner; it cannot truthfully represent shared household appliances, groceries or common supplies.
- The current catalog contents have not yet been verified as containing clothing, food, toiletries or appliances.
- No complete wardrobe planner, outfit-change service, laundry lifecycle, household stock manager, food spoilage or replenishment service is implemented.

## 3. Clothing catalog and asset sourcing

Keep three things separate: catalog definitions, individual owned clothing instances and visual asset files.

A clothing definition should capture category (shirt, blouse, trousers, jeans, skirt, dress, suit, jacket, coat, shoes, boots, hat, belt, bag, underwear, sleepwear, sportswear, uniform, school uniform, accessories), style/formality, size/fit compatibility, color/pattern/material, season/weather suitability, durability, care instructions, price tier, outfit slot and compatible layers.

Visual asset references should identify reusable clothing meshes/models, material/texture variants, thumbnails and provenance/license details.

Free-first sourcing pipeline:
1. Audit existing Hustle City asset folders, catalog and reference photos. Identify which are owned production assets, reference-only images, or assets with confirmed usage rights.
2. Reuse existing project clothing/character assets where their license and technical suitability are confirmed.
3. Add free/open-license modular clothing assets only after checking attribution, modification, redistribution and commercial-use permissions.
4. Create original modular clothing and material/color/pattern variants where the collection is incomplete.
5. Record creator/source, license, source reference, modifications and permitted use for every imported asset.

A reference photo is not automatically a usable 3D clothing asset. Downloadable does not mean commercially reusable. Do not introduce paid assets or APIs without creator approval. A modest library of reusable clothing meshes plus approved material variants can create variety without a unique model for every NPC.

## 4. Wardrobes and outfit selection

A practical target is roughly a month's clothing rotation, not an identical forced 30-outfit pack for every NPC. Wardrobe size depends on income, age/life stage, climate, job/uniform needs, style, social life, laundry access, closet capacity and household resources.

Outfit selection considers:
- Activity and dress code: work, school, interview, errands, home, sleep, exercise, date, party or formal event.
- Weather, season, time and venue expectations.
- Personality, fashion preferences, confidence, comfort and mood.
- Cleanliness, fit, condition, availability and compatibility.
- Whether pieces are worn, dirty, lost, stored elsewhere or reserved.

Example: an office NPC wears a coordinated suit to work, changes into casual clothes at home, changes into workout clothes before exercising and later selects evening attire for a night out. A uniformed employee wears the required uniform during the shift. NPCs may repeat favorite outfits; variety is influenced by preference and practical wardrobe limits.

Outfit changes require a suitable private place such as home, a changing room or locker room. Never force public undressing or inappropriate changing behavior. If no suitable location exists, keep the current outfit or make only an appropriate outer-layer adjustment.

Clothing can become dirty or worn through use, weather, spills, work and exercise. Items may be cleaned, repaired, donated, sold, discarded or replaced. Wear progression should be sensible, not every few minutes.

## 5. Closets, dressers and laundry

Storage is location-aware:
- Closets/wardrobes: hanging garments, suits, coats and dresses.
- Dressers: folded clothes, socks, underwear and sleepwear.
- Shoe racks: footwear.
- Hampers: dirty laundry.
- Laundry rooms, machines, laundromats and services: washing/drying.
- Work/gym lockers and vehicle storage: separate locations.

Laundry lifecycle: clean → worn/dirty → hamper → queued → washing → drying → clean/stored. Washing consumes detergent and uses an available machine, water/electricity or a paid service. NPCs decide when to wash based on clean clothing remaining, schedule, cost, machine availability and habits. If there is no detergent, no money, a broken machine or no open laundromat, the NPC delays, buys supplies, uses a spare outfit or chooses another valid option. Suits/delicate garments may require dry cleaning.

## 6. Household contents and shared supplies

Shared household items must be distinct from personal possessions.

Household contents include:
- Appliances: refrigerator/freezer, stove/oven, microwave, dishwasher, washer, dryer and small appliances.
- Furniture/storage: beds, closets, dressers, cabinets, pantry, shelves, hampers, dining table and storage containers.
- Food: refrigerated/frozen food, pantry goods, drinks, snacks, ingredients, leftovers and prepared meals.
- Bathroom/personal care stock: soap, shampoo, conditioner, toothpaste, toothbrushes, deodorant, lotion, toilet paper, shaving supplies, menstrual products and other age/individual-appropriate items.
- Cleaning/laundry stock: detergent, fabric softener, dish soap, surface cleaner, trash bags, sponges and paper goods.
- Household basics: light bulbs, batteries and maintenance supplies.

Common groceries and household supplies may be shared according to household access rules. Personal items such as clothing, toothbrushes and cosmetics remain individually owned. Roommates may share agreed common stock while keeping private belongings. Children/dependents can have guardian-managed supplies.

## 7. Food, refrigerator and meals

Food stock tracks item, quantity, storage location, purchase/source, acquired date, expiration/best-before date where relevant, opened/prepared state and spoilage. Fridges, freezers and pantries have finite capacity.

Meal choices consider hunger/thirst, preferences and dietary needs, age, available ingredients, leftovers/expiry, cooking ability, equipment, time, budget, work/school schedules and nearby open businesses.

NPCs can plan grocery lists, shop, carry bags home, unload groceries, put food away, cook, serve meals, eat, store leftovers and discard spoiled food. Food cannot be consumed when spoiled or inaccessible. Meals should vary by person and circumstances.

## 8. Hygiene and bathroom routines

NPCs may shower/bathe, brush teeth, wash hands, groom hair, shave where applicable, use deodorant/skincare, change underwear and replenish personal care items. Decisions consider hygiene need, time, privacy, schedule, working fixtures, water and available supplies. Age-appropriate autonomy and guardian arrangements apply.

If supplies run out or utilities fail, NPCs use a valid alternative, buy replacements, visit an appropriate facility or adjust plans. Do not write a permanent database event for every toothbrush use; summarize ordinary routine consumption and record meaningful shortages, purchases or exceptions.

## 9. Replenishment and household coordination

NPCs/households maintain replenishment thresholds and shopping lists for food, hygiene, cleaning/laundry supplies and clothing. Purchases use existing shopping and finance systems: check store hours/stock, compare price/quality, validate payment, transport goods, put them away and update stock. No money or inventory appears before the transaction succeeds.

Household members coordinate grocery shopping, cooking, dishes, laundry, cleaning, bathroom and machine availability, school preparation and shared meals. Chores may be assigned, negotiated or chosen based on age, ability, time and household agreements. Do not assume one person always performs domestic labor. Freestyle days off can include laundry, shopping, cooking, recreation, visiting friends or rest.

## 10. Data architecture: reuse first

Reuse inventory_items, npc_inventory_items, NPC shopping transactions, household membership, npc_need_states, schedules/activity states and the shared finance ledger.

The current NPC inventory is NPC-owned. Before implementing shared appliances, groceries and supplies, choose one clean owner model:
- Preferred: generalize inventory ownership/holding to support both NPC and household owners while preserving current NPC behavior; or
- Add one household inventory instance structure for shared appliances, furniture, food and consumables.

Do not add separate tables for shirts, pants, food, soap, refrigerators, toothbrushes or chores. Outfit presets or routine summaries should only become separate structures if real query/testing needs justify them. First audit current catalog metadata and item contents; do not migrate blindly.

## 11. Simulation efficiency

Nearby NPCs resolve outfit changes, meals, hygiene and object interactions in detail when relevant. Scheduled NPCs update at meaningful transitions (before/after work, meal times, laundry cycles). Background NPCs summarize daily consumption and changes while preserving continuity. Avoid per-frame database writes and records for every meal bite, clothing movement or hygiene action. Retain detailed history for meaningful purchases, losses, shortages, damage, outfit milestones and household events.

## 12. Acceptance tests

- Multiple clothing styles, seasons, sizes, fits and conditions are supported.
- Office NPC changes from suit to casual clothes at a private location.
- Uniform-required employee wears the right uniform during work and changes afterward.
- Dirty, damaged, missing, wrong-size or unavailable items cannot be selected.
- Outfit slots and layers do not conflict.
- Wardrobe shortage triggers laundry, purchase, reuse or a valid alternative.
- Closet/dresser/hamper storage and laundry states remain consistent.
- Shared household food and supplies are accessible only to authorized members.
- Grocery purchase reconciles shopping, financial settlement and household stock.
- Food expiry, spoilage and refrigerator capacity are enforced.
- Meals vary by preferences, needs, schedule, budget and ingredients.
- Hygiene routines consume supplies sensibly; shortages trigger replenishment/fallback.
- Roommates/family coordinate shared chores without overriding private possessions.
- Day-off freestyle choices respect needs, resources and preferences.
- Clothing visual assets have verified provenance and licenses.
- Background simulation preserves continuity without excessive database writes.

## 13. Completion status

This document is a design contract only. Existing catalog, NPC inventory, shopping, household, needs and schedule foundations were inspected. No wardrobe planner, household inventory ownership model, laundry service, food stock manager, hygiene routine engine or clothing visual asset pipeline has been implemented or deployed.


## 14. Luxury, street style and Hustle City street-economy wardrobes

The wardrobe system must represent far more than office suits. Clothing, jewelry, footwear, grooming and presentation communicate personal taste, profession, resources, aspiration, affiliations and social context. Wealth is not synonymous with formalwear.

### Style families (mixable, not rigid classes)
- **Executive / tailored luxury:** bespoke suits, custom shirts, premium coats, silk/cashmere, leather shoes, designer belts, luxury watches and discreet jewelry.
- **Luxury streetwear / player style:** designer denim, premium fitted tees, hoodies, tracksuits, leather jackets, statement sneakers, rare footwear, oversized outerwear, high-end bags and coordinated accessories.
- **Jewelry-forward / flashy luxury:** substantial gold or platinum chains, pendants, Cuban links, tennis chains, platinum or gold bracelets, rings, diamond earrings/studs, luxury watches and custom pieces. Pieces have material, karat/purity where applicable, stone, weight/value tier, provenance and authenticity status.
- **Nightlife / performance / glamour:** bold dresses and coordinated sets, statement outerwear, heels or designer boots, elaborate hair/makeup, fragrance, jewelry, stage/club looks and event-specific outfits.
- **Independent hustler / street entrepreneur:** practical but expressive streetwear, carefully chosen statement pieces, clean footwear, functional bags, weather layers and work-appropriate alternatives.
- **Working / everyday / budget style:** workwear, uniforms, practical shoes, affordable casual clothing, second-hand pieces, repaired garments and personal touches.
- **Housing-insecure / survival wardrobes:** weather-appropriate layers, durable footwear, practical bags and limited storage; individual circumstances vary. Do not reduce people experiencing homelessness to a single ragged appearance.

These style families are not mutually exclusive and do not automatically follow economic class. An affluent NPC may prefer simple streetwear; a lower-income NPC may save for one prized watch or chain; an independent hustler may dress sharply without being wealthy. Appearance must not reveal a person's exact account balance.

### Jewelry and luxury possessions
Jewelry is a real inventory asset, not just a texture. Track owner, item definition, material, authenticity, condition, estimated value band, acquisition source, storage/wear state, insurance or appraisal where relevant, and loss/theft/resale history. High-value items can be kept in a home safe, bank safe-deposit service or secure storage and worn selectively. Do not create a unique jewelry table for every kind of chain, bracelet, earring or watch; use catalog definitions and owned item instances with validated typed metadata.

### Grooming, fragrance and presentation
NPC presentation may include haircut/style, facial hair, nails, skincare, makeup, shaving, dental care, fragrance and clothing care. Preferences vary by person, culture, occupation, event and budget. Premium grooming services and products are available to those who choose and can afford them; basic hygiene remains important across all economic circumstances. Fragrance is a preference and grooming detail, not a substitute for hygiene.

### Fictional street-economy roles and daily life
Support varied adult NPC roles and identities such as pimps, sex workers, hustlers, players, independent street hustlers, panhandlers, beggars, street vendors, informal workers and people experiencing homelessness. These are role/context tags, not fixed personality templates. The system should model agency, relationships, personal goals, safety, boundaries, income variability, expenses, housing situation, work hours, rest days, mobility and personal style. Sex-work-related content stays non-explicit and adult-only; do not sexualize minors or depict coercion as consent.

A pimp or player may present as flashy, understated, polished or ordinary. A sex worker may have workwear, off-duty clothing and event looks, with privacy and safety considerations. An independent hustler may invest in footwear, a coat, a watch or a chain as a personal priority. A panhandler or person sleeping outdoors may still have pride, preferences, clean favorite clothing and valued possessions. Never infer criminality, exploitation, intelligence, hygiene or personality from class, job label or clothing.

### Social class and economic circumstance
Model financial condition separately from style and personality. A practical class/economic profile can summarize housing security, income stability, disposable income, assets/liabilities, access to services and financial resilience. Use the existing financial framework and personal/household accounts rather than duplicating balances. Suggested circumstance bands are ultra-wealthy, affluent, financially comfortable, working/middle income, low income, precarious/housing-insecure and unhoused. These bands are descriptive and can change over time; do not make them permanent NPC identity labels.

### Aspirational and background NPCs
Some NPCs exist primarily to make the city feel upscale, active and aspirational: luxury shoppers, hotel guests, airport travelers, business visitors, wealthy residents, vacationers, event attendees and people arriving with luggage. They still need coherent schedules, travel purpose, budgets or employer-paid expenses, hotel/home destinations, baggage, shopping and departure plans. They need not all be mission characters or have deep bespoke story arcs, but their activities should be internally consistent and persist at the appropriate simulation tier.



## 15. Urban culture, hood swagger and streetwear design

Hustle City is an urban-based city-life game. Urban fashion and neighborhood style are core visual identity—not a minor subcategory beneath formal luxury. Build a broad, mixable urban wardrobe library for men, women and gender-diverse adult NPCs, with age-appropriate everyday clothing for younger characters.

### Urban clothing and silhouette library
- Jackets and outerwear: puffer/bubble, varsity/letterman, leather, denim, bomber, track, windbreaker, parka, trench, luxury statement coats and weather layers.
- Hoodies and tops: pullover, zip, oversized and fitted hoodies; crewnecks; original graphic T-shirts; plain premium tees; longline/fitted tees; polos; sports jerseys; flannels and layered shirts.
- Pants and shorts: baggy/relaxed denim, slim/straight jeans, cargo pants, track pants, joggers, work pants, designer denim, shorts and tailored streetwear trousers. Optional low-slung/sagging silhouettes have adjustable rise and fit; personal style choice, never a universal default.
- Belts: leather, canvas/web, statement buckles, chain belts and practical work belts.
- Headwear: fitted caps, snapbacks, adjustable caps, beanies, bucket hats, brimmed hats, durags, headwraps and seasonal headwear.
- Footwear: basketball/retro sneakers, high/low tops, designer sneakers, skate shoes, boots, work boots, slides, sandals and dress shoes.
- Jewelry/accessories: layered chains, Cuban links, pendants, medallions, nameplates, watches, bracelets, rings, diamond studs/hoops, sunglasses, glasses, crossbody bags and backpacks.
- Bags: luxury handbags, shoulder bags, totes, crossbody bags, clutches, backpacks, duffels, weekender bags, luggage and work bags. Suitable bags function as inventory containers with capacity and contents.

### Original apparel design
Create original Hustle City apparel collections: district-inspired graphics, fictional labels, city typography, original emblems, fictional sports/team motifs, luxury minimal marks, statement typography and street-art-inspired patterns. Avoid copying protected logos or signature brand designs. Each design supports approved colorways, print placement, cut, fabric, fit and rarity. Reuse garment meshes with multiple original graphic/material variants.

### Swagger and presentation
Swagger is individual expression through posture, gait, gestures, confidence and social context—not simply expensive clothes. NPCs can be relaxed, confident, flashy, reserved, athletic, playful, tough, elegant or understated. Strong swagger can exist in affordable clothing; luxury does not automatically confer confidence or respect. Support diverse bodies and mobility needs.

### Bougie women and companion dogs
Include affluent and fashion-forward women with varied coordinated outfits, dresses, premium denim, leggings, statement coats, heels or luxury sneakers, handbags, sunglasses, jewelry, hair styling, nails and grooming. Some own or care for dogs. Dogs are living companions, not fashion props: pet identity, temperament, household, feeding, water, walks, bathroom breaks, grooming, vet visits, safe transport, pet supplies and pet-friendly venue rules matter. Optional pet accessories/clothing must be comfort- and safety-appropriate. Current schema audit found no dedicated pet/animal tables; this remains planned, not implemented.

### Asset creation and selection
Use modular clothing meshes and variants: jacket base + materials; cap + patch variants; sneaker base + colorways; pants cuts + waist/rise variations; tee + original graphics; belts + buckle combinations; jewelry and bags. Record provenance and licenses. Outfit generation uses preference, age, owned inventory, budget, weather, neighborhood, activity, group, event and condition. Neighborhood culture informs available style and stores but never forces every resident into one look.


## 16. Youth, teen and young-adult urban culture

Hustle City has visible youth communities and intergenerational hip-hop culture. Build distinct age-aware communities whose members have their own fashion, music interests, friendships, hangouts, schedules and aspirations. Age is a hard simulation constraint, not just a label.

### Age bands and autonomy
- **13–17: teens/minors.** School attendance, guardians/household rules, age-appropriate part-time or community activities where permitted, homework, sports, skate parks, youth centers, supervised events, public hangouts and safe travel arrangements. No adult nightlife, adult work roles, sexualized styling or adult relationship systems.
- **18–21: young adults.** College/training/work, independent or family living, part-time/full-time jobs, music and creative scenes, skateboarding, shopping, social events and nightlife only where legally permitted.
- **22–25: emerging adults.** Careers, creative projects, businesses, relationships, independent households, nightlife and community leadership.
- **25–35: established hip-hop generation.** Artists, producers, DJs, dancers, promoters, designers, entrepreneurs, neighborhood mentors, venue owners, parents and community figures. Culture includes studio sessions, events, fashion drops, business ventures, mentoring and social networks.

The requested age ranges overlap; use these explicit bands so a 13-year-old and a 21-year-old are not treated as the same life stage. A 25-year-old may be in the emerging-adult band while participating in the broader 25–35 hip-hop community. Community affiliation never overrides age-based access rules.

### Youth subcultures and style identities
- **Hip-hop kids:** oversized/fitted graphic tees, hoodies, varsity jackets, puffer coats, tracksuits, baggy jeans, cargo pants, sneakers, caps, beanies, backpacks and age-appropriate accessories. No single uniform.
- **Skateboard kids:** skate shoes, durable relaxed pants, shorts, graphic tees, hoodies, flannels, beanies, caps, protective gear and boards with individual deck art.
- **Bookbag crews:** backpacks, messenger bags, notebooks, headphones, books and suitable devices, sneakers, hoodies, layered casual clothing, pins/patches; interests can include study, music, art, gaming, comics or technology.
- **Anime-inspired kids and young adults:** original anime-inspired graphic tees, hoodies, jackets, backpacks, pins, patches, character-color palettes, collectibles and convention outfits. Use original or properly licensed designs.
- **Creative hybrids:** dancers, beatmakers, aspiring rappers, DJs, graffiti/street artists, photographers, gamers, fashion designers, sneaker collectors and sports fans can cross subculture boundaries.

These are interest/style communities, not personality stereotypes. NPCs may belong to multiple groups, change interests or avoid labels.

### Activities and places
Provide age-appropriate gathering places: skate parks, basketball courts, recreation centers, school grounds during permitted hours, libraries, community centers, all-ages music events, youth dance programs, art spaces, record/music shops, sneaker and clothing stores, comic/anime shops, gaming spaces and family-friendly restaurants. Adult-only venues/events enforce age restrictions. Teens have plausible school schedules, guardian expectations and safe travel choices.

### Social bonds and safeguarding
Track friendships, classmates, teammates, creative collaborators, rivalries, mentors, siblings and neighborhood connections. Group identity can influence music, clothing and hangouts but never makes all members identical. Model inclusion, peer pressure, loyalty, conflict resolution, positive mentorship and changing friendships with appropriate boundaries. Do not equate youth crews or fashion with criminality.

Minor NPCs cannot be assigned adult-only jobs/venues, sexual content, adult dating/sexual relationships or exploitative interactions. Do not expose minors to predatory recruitment systems. Keep youth activities non-explicit and age-appropriate. Criminal involvement, if present in story, must never be inferred solely from race, clothing, music taste, neighborhood or group membership. Provide safe routes, guardian context and help-seeking options.

### Wardrobe and budget realism
Teen wardrobes may be guardian-funded, gift-funded, allowance-funded or based on permitted earnings; young adults may have mixed income and household support. Clothing is owned inventory acquired through purchases, gifts, hand-me-downs, repairs and laundry. Do not generate unlimited designer goods. A teen may prize one pair of sneakers or a favorite hoodie; another may prefer thrifted clothes or school/team apparel. Fit, growth, dress codes, weather and activity affect selection.
