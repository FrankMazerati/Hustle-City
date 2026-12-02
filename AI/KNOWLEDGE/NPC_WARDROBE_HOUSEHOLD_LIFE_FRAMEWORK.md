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
