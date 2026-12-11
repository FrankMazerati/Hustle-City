import ast
import json
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
UE = ROOT / "ENGINE" / "unreal"

class UnrealProjectScaffoldTests(unittest.TestCase):
    def test_project_descriptor_and_module_paths_are_consistent(self):
        project = json.loads((UE / "HustleCity.uproject").read_text(encoding="utf-8"))
        self.assertEqual(project["FileVersion"], 3)
        self.assertEqual([m["Name"] for m in project["Modules"]], ["HustleCity"])
        self.assertTrue((UE / "Source" / "HustleCity" / "HustleCity.Build.cs").is_file())
        self.assertTrue((UE / "Source" / "HustleCity.Target.cs").is_file())
        self.assertTrue((UE / "Source" / "HustleCityEditor.Target.cs").is_file())

    def test_project_engine_version_is_explicitly_pending_not_fabricated(self):
        project = json.loads((UE / "HustleCity.uproject").read_text(encoding="utf-8"))
        self.assertEqual(project["EngineAssociation"], "")

    def test_module_declares_required_runtime_dependencies(self):
        build = (UE / "Source" / "HustleCity" / "HustleCity.Build.cs").read_text(encoding="utf-8")
        for dependency in ("Core", "CoreUObject", "Engine", "InputCore"):
            self.assertIn(f'"{dependency}"', build)

    def test_game_mode_and_player_class_are_wired(self):
        game_mode = (UE / "Source" / "HustleCity" / "Private" / "HustleCityGameMode.cpp").read_text(encoding="utf-8")
        header = (UE / "Source" / "HustleCity" / "Public" / "HCPlayerCharacter.h").read_text(encoding="utf-8")
        self.assertIn("DefaultPawnClass = AHCPlayerCharacter::StaticClass()", game_mode)
        self.assertIn("class HUSTLECITY_API AHCPlayerCharacter : public ACharacter", header)

    def test_configured_input_names_match_player_bindings(self):
        config = (UE / "Config" / "DefaultInput.ini").read_text(encoding="utf-8")
        source = (UE / "Source" / "HustleCity" / "Private" / "HCPlayerCharacter.cpp").read_text(encoding="utf-8")
        for mapping in ("MoveForward", "MoveRight", "Turn", "LookUp", "Jump"):
            self.assertIn(mapping, config)
            self.assertIn(mapping, source)

    def test_blockout_generator_has_valid_python_syntax(self):
        source = (UE / "Tools" / "BuildHustleCityBlockout.py").read_text(encoding="utf-8")
        ast.parse(source)

if __name__ == "__main__":
    unittest.main()
