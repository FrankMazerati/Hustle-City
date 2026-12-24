using UnrealBuildTool;

public class HustleCityBackend : ModuleRules
{
    public HustleCityBackend(ReadOnlyTargetRules Target) : base(Target)
    {
        PCHUsage = PCHUsageMode.UseExplicitOrSharedPCHs;
        PublicDependencyModuleNames.AddRange(new string[]
        {
            "Core", "CoreUObject", "Engine", "HTTP", "Json", "JsonUtilities"
        });
    }
}
