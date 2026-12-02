#pragma once

#include "CoreMinimal.h"
#include "Subsystems/GameInstanceSubsystem.h"
#include "HCGameApiSubsystem.generated.h"

DECLARE_DELEGATE_TwoParams(FHCGameApiCallback, bool, const FString&);

/**
 * Thin Unreal client adapter. It carries a player's short-lived Supabase
 * access token and the public/publishable API key only. Never add service_role.
 */
UCLASS(Config=Game)
class HUSTLECITYBACKEND_API UHCGameApiSubsystem : public UGameInstanceSubsystem
{
    GENERATED_BODY()

public:
    UPROPERTY(Config, EditDefaultsOnly, Category="Hustle City|Backend")
    FString ApiBaseUrl = TEXT("https://jtkbtogtxfbtammdlewv.supabase.co/functions/v1/game-api");

    UPROPERTY(Config, EditDefaultsOnly, Category="Hustle City|Backend")
    FString PublishableKey;

    void SetAccessToken(const FString& InAccessToken);
    void ClearSession();

    void RequestBootstrap(FHCGameApiCallback Callback);
    void GetAvailableStoryNodes(FHCGameApiCallback Callback);
    void SpendWallet(const FString& CurrencyCode, int64 Amount, const FString& IdempotencyKey, FHCGameApiCallback Callback);
    void OpenCardPack(const FString& PackId, const FString& IdempotencyKey, FHCGameApiCallback Callback);
    void ClaimCollection(const FString& RuleId, const FString& IdempotencyKey, FHCGameApiCallback Callback);
    void StartMission(const FString& MissionKey, const FString& IdempotencyKey, FHCGameApiCallback Callback);
    void ChooseMissionOption(const FString& InstanceId, int32 CardNumber, int32 ChoiceSequence, const FString& OptionKey, const FString& IdempotencyKey, FHCGameApiCallback Callback);
    void RecordDiscovery(const FString& ClaimId, const FString& ContextJson, FHCGameApiCallback Callback);
    void RecordDecision(const FString& DecisionKey, const FString& ChoiceKey, const FString& IdempotencyKey, FHCGameApiCallback Callback);
    void GetNpcKnowledge(const FString& NpcId, FHCGameApiCallback Callback);

private:
    FString AccessToken;

    void Get(const FString& Route, FHCGameApiCallback Callback);
    void Post(const FString& Route, const FString& JsonBody, FHCGameApiCallback Callback);
    static FString EscapeJson(const FString& Value);
};
