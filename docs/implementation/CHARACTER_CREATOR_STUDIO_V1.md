# Hustle City Character & Swagger Studio — Version 1.0

**Status:** Approved specification; first implementation package created.  
**Branch:** `feature/character-creator-studio-v1`  
**Authority:** Creator-approved visual direction is the source of truth.

## 1. Visual contract

Reproduce the exact previously approved character creator concept, including its original male and female starter avatars. These are the default showcase presets and must remain editable. Do not replace them with generic avatars or reinterpret their silhouettes.

- **Men's studio:** dark navy and black, electric/sky blue highlights, silver/white details.
- **Women's studio:** deep purple and black, violet/lavender highlights, metallic details.
- Both use the same premium dimensional neon UI language and the same layout hierarchy.
- Controls must look like designed game controls: dimensional, beveled, glowing, animated selection states. No default flat web buttons.
- The interface theme does not dictate character skin tone, heritage or wardrobe colors.

The two approved concept avatars are visual references only until matching licensed/owned 3D meshes, textures, skeletons and animation assets are imported and verified. The configuration deliberately leaves mesh and rig asset IDs null rather than pretending those assets exist.

## 2. Player flow

1. Select male or female presentation.
2. Search and optionally multi-select heritage/background descriptors, or choose custom/no descriptor.
3. Select age (14+).
4. Load the matching approved starter preset or generate a new base.
5. Customize body proportions, face and skin appearance.
6. Select hairstyle and optional facial hair.
7. Customize clothing, footwear, jewelry and carried accessories.
8. Select a Swagger movement profile and adjust creator-preview confidence and movement intensity.
9. Inspect the character in the 3D viewer and save.

## 3. Heritage and appearance policy

The heritage selector is searchable and supports combinations such as Black + Dominican, Black + Puerto Rican, Black + Asian and user-defined combinations. Heritage is an optional starting-point hint only. It must not be used as a deterministic racial appearance generator, and it must never lock skin tones, facial features, hair textures, hairstyles, clothing, behavior or animation styles. Every appearance property remains independently editable.

Suggested broad search categories include African and African diaspora, African American, European, East Asian, South Asian, Southeast Asian, Central Asian, Middle Eastern and North African, Hispanic, Latino, Caribbean, Indigenous peoples, Native American, Pacific Islander, mixed/multiracial and self-described.

## 4. Age policy

Minimum playable character age is 14. Characters aged 14–17 use an age-appropriate, nonsexualized content profile. Adult-only fashion/content and sexualized styling are unavailable to these characters. Age is an appearance and content-eligibility input; it must not be used to infer occupation, finances, memories or personality.

## 5. Appearance systems

### Body and face
Support adjustable height, overall build, shoulder/torso/waist/arm/leg proportions, face shape, eyes, nose, mouth, skin tone and undertone. Use ranges and presets that can be combined. Body shape must not be inferred from heritage.

### Hair
Provide a broad shared collection: locs, dreadlocks, box braids, cornrows, twists, short afro, natural curls, waves, fades, tapers, buzz cuts, shaved styles, straight styles, layers, bobs, ponytails, buns, protective styles and custom entries. Hair options are not race-locked; compatible hair geometry and texture variants should be offered.

### Wardrobe
Use reusable garment meshes with separate material/colorway definitions where possible. Include the creator-approved women's fitted cropped fashion top and matching bottoms as a coordinated set; preserve the original bra-top-inspired fashion silhouette and do not substitute a jacket. Initial colorways include deep purple, pink and baby blue, with additional black, ivory and lavender options. Include men's Hustle City jackets, tops, pants, everyday shoes and sneakers; women's coordinated outfits, tops, bottoms, dresses, skirts and footwear; and branded duffel bags, backpacks, purses, crossbody bags, hats, jewelry and glasses. Bags must support appropriate hand, shoulder or back attachment points. Record provenance and commercial-use rights for every imported asset. Free-first and commercial-use-cleared asset policy applies.

## 6. Swagger, confidence and animation

Swagger style is an animation/personality preset, not a gameplay score. The creator-preview confidence control (0–100) changes body-language presentation such as posture, gaze, gestures and idle presence. Movement intensity (0–100) controls how pronounced an animation profile is. The game's persistent Swagger score remains separate.

Initial profiles: Street Swagger, High Stepper, Low Stepper, Cool Player, Aggressive Gangster, Chill Vibes, Boss Swagger, Cool Crowd, In Crowd, Skateboard, Athletic, Alternative, Classic, Nightlife, Hip-Hop Crowd, Anime Crowd and Working Crowd.

The runtime preview should support idle, walk, run, swagger walk, pose and dance. Actual movement requires compatible skeletal rigs, animation clips, retargeting and blending; UI toggles alone are not proof of animation implementation.

## 7. 3D viewer contract

The eventual viewport supports 360-degree orbit, zoom, pan, front/side/back view, and live preview of appearance, garments and accessories. It must use the actual character mesh and rig. Clothing fitting must be checked across supported body proportions, including clipping, deformation, attachment points and animation movement.

## 8. Character save data

Persist stable character ID, identity, age, selected preset, heritage descriptors, independently editable appearance values, garment/accessory IDs and colorways, Swagger profile, preview confidence, movement intensity, and schema version. Do not persist secrets. Save/load must reproduce the same appearance and equipped items.

## 9. Integrated test requirements

- Validate creator configuration against the JSON schema.
- Confirm both default starter presets exist and are editable.
- Confirm minimum age 14 and minor content profile.
- Search and combine heritage descriptors; verify no appearance field is locked or auto-forced.
- Verify all hair categories can be browsed regardless of heritage selection.
- Verify colorway swaps reuse garment model IDs.
- Verify clothing and bags attach to correct sockets and fit across body presets.
- Verify confidence and movement intensity are independent controls.
- Verify gameplay Swagger score is not overwritten by creator-preview confidence.
- Verify 360 orbit, zoom and camera presets with an actual 3D model.
- Verify idle/walk/run/swagger/pose/dance clips play and blend on the selected rig.
- Save, reload and compare all appearance and wardrobe values.

## 10. Honest implementation boundary

This package adds engine-neutral data contracts and an implementation specification. It does not yet provide production 3D meshes, a live skeletal viewport, actual animation clips, wardrobe assets, or a running game UI. Those require engine-side implementation and asset import. Each must be reported as implemented only after its own tests pass.
