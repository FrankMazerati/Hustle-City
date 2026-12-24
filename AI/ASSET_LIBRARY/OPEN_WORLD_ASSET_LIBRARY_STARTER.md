# Hustle City Open-World Asset Library — Starter Register

**Status:** sourcing started; no external pack is yet imported into the Unreal project.  
**Policy:** free assets only. No paid packs, subscriptions, trials, or assets that require payment to unlock. Prefer CC0/public-domain assets. Commercial-use permission must be checked per asset/pack before use. Keep a local copy of the license text and a source record with every download.

## 1. World-building scope

The collection is intended for a persistent, explorable open-world city. Locations should eventually support entry, navigation, NPC schedules, services, jobs, shopping, transport, missions, and player interaction—not just serve as distant scenery.

### Transportation and infrastructure
- Passenger rail stations: exterior, concourse, ticketing, gates, platforms, stairs, elevators, footbridges, shelters, clocks, signage, benches, vending, luggage.
- Underground rail/subway: train cars, doors, interiors, seats, handrails, route maps, platform edges, tunnels, track, switches, signals, ventilation, maintenance rooms.
- Bus stations and stops: terminal buildings, bays, shelters, benches, route displays, ticket kiosks, bus lanes, depots, buses, bus interiors.
- Roads: local streets, avenues, boulevards, one-way streets, intersections, alleys, bridges, overpasses, underpasses, ramps, highway/expressway segments, medians, barriers, toll plazas, signs, lights, lane markings, guardrails.
- Airport: terminal exterior/interior, ticket counters, security, gates, jet bridges, baggage claim, luggage carts, apron, runway/taxiway markings, hangars, control tower, service vehicles, aircraft.
- Street furniture and navigation: street-name blades, traffic lights, crosswalks, bus-stop signs, parking meters, hydrants, bins, utility poles, streetlights, wayfinding, district signs.

### Everyday businesses and services
- Grocery stores and supermarkets: exterior shells, aisles, shelves, coolers, freezers, checkout, baskets, carts, stockroom, loading bay, produce, bakery, deli.
- Gas stations: canopy, pumps, price pylons, convenience store, forecourt, air/water station, car wash, service bay, underground tanks/utility props.
- Barber shops: chairs, mirrors, stations, clippers, dryers, waiting area, reception, retail shelves.
- Beauty/hair shops: salon stations, wash basins, dryers, styling chairs, mirrors, product displays, waiting area.
- Nail shops: manicure tables, pedicure chairs, polish walls, reception, sterilization/storage.
- Other useful places to source in the same pass: convenience stores, laundromats, pharmacies, banks, restaurants, clothing stores, auto repair, car dealerships, clinics, schools, police/fire stations, offices, apartments, houses, hotels, gyms, entertainment venues.

## 2. Initial source candidates

These are researched candidates, not downloaded/imported assets. Recheck the live asset page and save its license file/text on the day of download.

| Candidate | Useful contents | Format / scale notes | License status | Next action |
|---|---|---|---|---|
| [Summer Engine — Train Kit](https://www.summerengine.com/asset-store/pack/train-kit) | 103 listed assets including subway/electric train variants, passenger locomotives, carriages, tracks and rail pieces | Individual assets listed; inspect formats, pivots, materials and scale | Page states CC0 for the pack; verify individual asset record at download | Download selected train/track pieces; test in Blender and Unreal |
| [reodesuxz — Low Poly Train Station Pack](https://reodesuxz.itch.io/low-poly-train-station-pack) | 28 models: station building, platforms, ticket booth, clock tower, footbridge, shelter, benches, lamps, departure board, luggage, vending, signs, track and train pieces | FBX, GLB, OBJ, BLEND; author states real-world scale and Unreal compatibility; 3,292 triangles total | Page states free for personal and commercial projects, no attribution; prohibits reselling/redistributing raw files | Candidate for fast station blockout; check visual style against Hustle City target |
| [Shuriken Studio — Shops & Restaurants](https://shuriken.studio/kits/shops-and-restaurants) | 44 GLB models including grocery props, supermarket checkout, barber-shop furniture, hair-salon furniture, nail-salon furniture, clothing boutique, bank counter, restaurants, hotel lobby and more | 2.9 MB kit; described as low-poly; individual models listed with triangle counts | Free Model License permits use in commercial games/projects and modification; prohibits standalone asset redistribution. Publisher states models are AI-made and supplied as-is | Evaluate as blockout/interior kit; inspect quality, provenance, consistency and GLB import |
| [Quaternius — asset library](https://quaternius.com/) | Downtown City MegaKit, Modular Train Pack, Buildings Pack, Public Transport Pack, Cars Pack, Ultimate House Interior Pack, furniture and animation libraries | Pack-specific formats and content vary; inspect each pack page | Quaternius says kits use CC0 or QAL; QAL permits commercial projects but prohibits standalone resale/redistribution | Select individual packs and archive their included license text |
| [Poly Haven](https://polyhaven.com/) | PBR materials, textures, HDRIs and scanned/modelled props for roads, stations, interiors and urban environments | Multiple resolutions; model formats vary | All assets stated to be CC0, including commercial use | Use for realistic materials, surface detail, lighting and selected props |
| [OpenStreetMap](https://www.openstreetmap.org/copyright) | Real road geometry, street names, railways, stations, points of interest and place data | Geospatial data; requires a conversion pipeline before Unreal use | ODbL; attribution required and share-alike obligations can apply to adapted databases | Treat as a separate legal/data decision; prefer fictional street names for the initial city unless ODbL obligations are deliberately accepted |

## 3. First acquisition batches

### Batch A — rail and transit
1. Train Kit: select subway/electric train, passenger car, track, switch/connector and platform-related items.
2. Train Station Pack: select station building, platform, ticket booth, footbridge, shelter, departure board, signs and benches.
3. Quaternius Public Transport / Modular Train packs: inspect for buses, modern trains and reusable vehicle parts.
4. Build a consistent Hustle City rail identity: HIM train system, station signage, route maps, platform safety markings, turnstiles and ticketing props.

### Batch B — neighborhood businesses
1. Evaluate Shuriken grocery, barber, hair salon and nail salon pieces as quick blockout candidates.
2. Search for a gas-station exterior kit with canopy, pumps, price sign and convenience-store shell.
3. Search for more realistic modular storefronts and interiors so businesses can share one structural kit but have distinct branding.
4. Create Hustle City-specific signs and business names as original assets; do not reproduce third-party trademarks.

### Batch C — roads, highways and airport
1. Find spline-ready modular road/highway pieces with lane markings, junctions, ramps, bridges, barriers and signs.
2. Source an airport terminal kit, runway/taxiway props, baggage equipment, jet bridges, tower and service vehicles.
3. Create a reusable street-sign system with editable street-name text, district labels and navigation arrows.
4. Use fictional street names for Hustle City by default. Real map data can be evaluated separately with its ODbL obligations.

## 4. Technical acceptance checklist

An asset is not production-ready merely because it is free or downloadable. For every candidate:
- Confirm the exact pack/asset license, commercial use, modification rights, attribution, redistribution restrictions and any AI/provenance disclosure.
- Save the source URL, creator, pack name, download date, license version/text, required attribution and a local checksum.
- Confirm file type and import path (FBX, GLB/glTF, OBJ, BLEND, textures); test import in Blender and Unreal.
- Check real-world dimensions, scale, pivot/origin, orientation, UVs, materials, texture paths, normals, collision, LODs and Nanite suitability.
- Check whether the asset is modular, reusable, instanced and performant for a large city.
- For playable interiors, verify doors, entry/exit clearance, walkable floor, stairs, collision, interaction points and navigation mesh compatibility.
- For vehicles/trains, verify wheel/door pivots, interior seating, passenger entry, animation needs and collision.
- Reject broken, suspicious, watermarked, paywalled, non-commercial, unclear-license or technically unsuitable files.

## 5. Reuse and open-world design rules

- Prefer modular building shells and reusable interior kits over one-off complete buildings.
- Separate building shell, interior modules, signage, furniture, props and interactive components.
- Use material/color variants and editable sign text to create many distinct businesses from shared geometry.
- Keep static scenery, enterable buildings and fully simulated/interactive venues explicitly classified.
- Plan city streaming and performance early: world partition/cell streaming, HLODs, instancing, LODs, collision budgets and interior loading.
- Treat train/bus stations, airport, roads and expressways as connected gameplay systems, not disconnected props.
- Create fictional Hustle City branding and signs as original work.

## 6. Asset status vocabulary

- **Found:** a candidate source/page exists.
- **License checked:** live license terms were reviewed.
- **Downloaded:** exact archive/file has been acquired and checksum recorded.
- **Inspected:** geometry, textures and file contents reviewed.
- **Imported:** verified inside the Unreal project.
- **Playable:** entry, collision, navigation and relevant interactions tested.
- **Rejected:** failed rights, quality, technical or performance checks.

Current status: initial candidates are **Found**; only the specific license pages reviewed above are **License checked**. No candidate is yet marked Downloaded, Imported or Playable.


## 7. Expanded reusable environment candidates — December 2, 2026

The following sources broaden the reusable kit pool beyond the original transit/business shortlist. They are **candidate sources** unless explicitly marked otherwise. A source listing is not proof that files have been downloaded, imported, or tested.

| Candidate source | Potential Hustle City reuse | Rights / caveats | Status |
|---|---|---|---|
| [Epic Games — City Sample](https://www.unrealengine.com/en-US/blog/city-sample-a-free-project-for-ue5) | Study city-scale road layout, building variation, traffic, pedestrians, streaming and Unreal production patterns; potentially reuse permitted sample components inside an Unreal project | Free Epic sample project; governed by Epic's applicable Unreal Engine/Epic Content License, not CC0. Review license and engine-version requirements before extracting/reusing content. | Found; license review required |
| [Epic Games — Electric Dreams Environment](https://www.unrealengine.com/en-US/electric-dreams-environment) | Landscape, procedural environment, foliage, rocks, materials, PCG and world-building reference/components | Free Epic sample environment; governed by Epic's applicable license, not CC0. Confirm permitted reuse and technical requirements. | Found; license review required |
| [Kenney — City Kit (Suburban)](https://kenney.nl/assets/city-kit-suburban) | Houses, fences, driveways and neighborhood blockout pieces; useful for parcel layout and early residential variety | Kenney asset packs are generally CC0; archive the exact pack license/readme on acquisition. Stylized/low-poly; not final photoreal luxury architecture. | Found; exact pack check required |
| [Kenney — City Kit (Roads)](https://kenney.nl/assets/city-kit-roads) | Modular roads, intersections, sidewalks, crossings, signs and traffic-light blockout | CC0 candidate; check exact pack readme. Use for prototype geometry, not automatically final spline/highway roads. | Found; exact pack check required |
| [Kenney — Modular Buildings](https://kenney.nl/assets/modular-buildings) | Reusable walls, windows, doors, roofs and building modules for shells and service buildings | CC0 candidate; check exact pack readme. | Found; exact pack check required |
| [Kenney — Nature Kit](https://kenney.nl/assets/nature-kit) | Trees, rocks, plants and terrain dressing for hillsides, slopes, road edges and private estates | CC0 candidate; check exact pack readme. | Found; exact pack check required |
| [Quaternius — Stylized Nature MegaKit](https://quaternius.com/packs/stylizednaturemegakit.html) | Reusable trees, bushes, flowers, rocks and vegetation for hillside blockouts and distant landscape variation | Pack page/license must be checked at acquisition; stylized look may be a prototype mismatch for photoreal scenes. | Found; pack-specific license check required |
| [Quaternius — Textured Tree Pack](https://quaternius.itch.io/textured-tree-pack) | Tree variety for hills, private roads, landscaped estates and skyline framing | Pack-specific license check required; verify formats and free tier contents. | Found; pack-specific license check required |
| [Quaternius — Downtown City MegaKit](https://quaternius.com/packs/downtowncitymegakit.html) | Modular skyline/building facades, city blocks, sidewalks, street props and urban context around the luxury hillside | Page identifies CC0; standard/free download may be a subset. Use for modular city blockout and facade variety; assess style consistency before final use. | Found; CC0 indicated on pack page |
| [Quaternius — Modular Streets Pack](https://quaternius.com/packs/modularstreets.html) | 25 modular street pieces for road layout prototypes and connecting roads | Pack page explicitly shows CC0 and FBX/OBJ/Blend; 25 models. | Found; CC0 checked |
| [Poly Haven — Models, Textures and HDRIs](https://polyhaven.com/) | Realistic ground, asphalt, concrete, stone, stucco, glass, wood, metal, landscaping surfaces, lighting and selected props | Poly Haven confirms all assets are CC0, including commercial use; attribution not required. Preserve optional credit/source record. | License checked |
| [ambientCG](https://ambientcg.com/) | PBR surfaces for asphalt, concrete, stone, soil, grass, plaster, roof materials, pool surrounds and roads | ambientCG states assets are CC0, including commercial use; check individual asset metadata and channels. | License checked |

### 7.1 Asset selection strategy for Upper Level Heights

Prioritize reusable categories, not one-off mansion downloads:

1. **Hillside terrain:** landscape height/rock/soil materials, cliffs, retaining walls, slope vegetation, boulders, ground cover and landscape transition materials.
2. **Private road network:** narrow two-way access road, switchbacks, steep-road transitions, driveways, gates, cul-de-sacs, guardrails, retaining walls, streetlights, drainage and road markings.
3. **Luxury residential shells:** modern flat-roof villas, glass-and-concrete homes, multi-level hillside houses, balconies, terraces, large windows, roof decks and modular facade systems.
4. **Outdoor luxury:** infinity-pool edges, pool coping, glass railings, outdoor kitchens, cabanas, sun loungers, fire features, landscape lighting and privacy landscaping.
5. **Estate infrastructure:** large garages, gates, security booths, drive courts, elevators, stairs, service access, rooftop landing-zone props and safe barriers.
6. **Interior modules:** kitchens, lounges, bedrooms, bathrooms, theater seating, recording studio acoustic treatment, DJ booth, gym and recreation rooms.
7. **City backdrop:** skyline facades, distant towers, marina/waterfront silhouettes, beach dressing and atmospheric lighting.
8. **Reusable citywide assets:** roads, street furniture, signs, fences, trees, rocks, vehicles, people, business shells and interiors should be tagged for reuse across other districts.

### 7.2 Visual-quality rule

The target is a grounded, modern, premium open-world city—not a permanently low-poly game. Low-poly CC0 packs are useful for greyboxing, scale tests, traffic routing, parcel placement and distant proxy assets. Do not mix them indiscriminately into close-up hero locations. For hero mansions, player homes, cars, characters and close-up streets, prefer realistic source assets or original custom assets with verified commercial rights. Use CC0 PBR materials and lighting to improve consistency, but do not mistake a texture swap for production-quality geometry.

### 7.3 Acquisition and evidence workflow

For each selected pack:
- Download only the free tier; never activate a trial, subscription or paid unlock.
- Save source URL, creator, pack title, exact license/readme, download date, archive checksum and included formats.
- Inspect archive contents and preview every model category before marking it inspected.
- Convert/import through Blender and Unreal; normalize scale, pivots, collision, LODs, materials and texture paths.
- Record duplicate meshes and shared material opportunities to avoid unnecessary asset bloat.
- Keep raw-source archives separate from cleaned Unreal-ready assets.
- Do not mark anything Downloaded, Inspected, Imported or Playable without actual evidence.

