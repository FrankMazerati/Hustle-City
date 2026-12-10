import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]

class AssetLibraryContracts(unittest.TestCase):
    def read(self, relative_path):
        return (ROOT / relative_path).read_text(encoding="utf-8")

    def test_asset_sources_are_candidates_until_evidence_exists(self):
        doc = self.read("AI/ASSET_LIBRARY/OPEN_WORLD_ASSET_LIBRARY_STARTER.md")
        self.assertIn("no external pack is yet imported into the Unreal project", doc)
        self.assertIn("Commercial-use permission must be checked per asset/pack before use", doc)
        self.assertIn("Do not mark anything Downloaded, Inspected, Imported or Playable without actual evidence", doc)
        self.assertIn("License status", doc)

    def test_free_asset_and_brand_rights_guardrails(self):
        doc = self.read("AI/ASSET_LIBRARY/OPEN_WORLD_ASSET_LIBRARY_STARTER.md")
        signage = self.read("AI/ASSET_LIBRARY/STREET_IDENTITY_SIGNAGE_ADVERTISING.md")
        self.assertIn("No paid packs, subscriptions, trials", doc)
        self.assertIn("verified free commercial-use rights only", signage)
        self.assertIn("Do not reproduce real-world brand marks without permission", signage)

    def test_current_district_wayfinding_names_are_canonical(self):
        doc = self.read("AI/ASSET_LIBRARY/STREET_IDENTITY_SIGNAGE_ADVERTISING.md")
        self.assertIn("INFORMATION DISTRICT", doc)
        self.assertIn("POLICE DISTRICT TWELVE", doc)

    def test_rooftop_and_transit_safety_are_explicit_acceptance_requirements(self):
        doc = self.read("AI/GAMEPLAY/ROOFTOP_VENUES_AND_PLAYER_SAFETY.md")
        self.assertIn("does not claim that rooftop venues, collision systems, train safety or hospital respawn are implemented", doc)
        self.assertIn("No ordinary player/NPC path can accidentally route beyond a protected rooftop or platform boundary", doc)
        self.assertIn("Respawn always places the character at a validated safe location", doc)

    def test_estate_spec_does_not_claim_unbuilt_assets(self):
        doc = self.read("AI/WORLD/PROPERTIES/HOLLYWOOD_HILLS_LUXURY_RESIDENTIAL_ESTATE.md")
        self.assertIn("No Unreal level, building mesh, garage, pool, helipad, or interactive systems are claimed as implemented", doc)
        self.assertIn("30-car garage", doc)
        self.assertIn("guest-list permissions", doc)

    def test_upper_level_heights_remains_a_neighborhood_not_a_district(self):
        doc = self.read("AI/WORLD/UPPER_LEVEL_HEIGHTS.md")
        self.assertIn("It is not a separate district", doc)
        self.assertIn("Maserati Drive", doc)
        self.assertIn("Millionaire's Parkway", doc)
        self.assertIn("No coordinates or existing district geometry are changed", doc)

if __name__ == "__main__":
    unittest.main()
