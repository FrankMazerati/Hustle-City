# Hustle City Backend — Unreal Engine 5 Plugin

This is the Unreal client adapter for the deployed Supabase `game-api` Edge Function.

## Install
1. Copy `HustleCityBackend` into the UE project's `Plugins/` directory.
2. Enable the plugin in the editor and regenerate project files if prompted.
3. Add `HustleCityBackend` to the game's module dependencies if using it from a C++ module.
4. Set `ApiBaseUrl` and the Supabase **publishable** key in project config.
5. Pass the signed-in player's short-lived access token from the project's Auth flow to `UHCGameApiSubsystem::SetAccessToken`.
6. Clear the token on sign-out.

## API adapter
The subsystem exposes bootstrap, wallet spend, pack opening, collection claim, mission start/choice, player discovery/decision, and NPC knowledge calls. It uses HTTP requests and returns raw JSON responses through `FHCGameApiCallback`.

## Security
- Never ship the Supabase `service_role` or secret key in Unreal, config assets, Blueprints, or client builds.
- Client wallet API supports spending only; credits and grants are server-side operations.
- The backend validates each JWT and derives the player ID from the verified session. The client cannot choose another player's ID.
- Do not put canonical secrets or private NPC memories in client content. The API only returns public/shareable NPC memories.

## Configuration example
Set the plugin config values in a protected project configuration source:
```ini
[/Script/HustleCityBackend.HCGameApiSubsystem]
ApiBaseUrl="https://jtkbtogtxfbtammdlewv.supabase.co/functions/v1/game-api"
PublishableKey="YOUR_SUPABASE_PUBLISHABLE_KEY"
```
The publishable key is designed for client use; the player JWT is supplied at runtime. Do not commit real environment credentials.

## Verification status
The plugin source is scaffolded against UE5 HTTP/JSON APIs. It has not been compiled in Unreal Editor or connected to a packaged game because no Unreal project/editor build environment is attached to this repository session. Treat it as integration source awaiting editor compile and device testing.
