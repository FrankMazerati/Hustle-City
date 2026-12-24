#include "HCGameApiSubsystem.h"

#include "HttpModule.h"
#include "Interfaces/IHttpRequest.h"
#include "Interfaces/IHttpResponse.h"

void UHCGameApiSubsystem::SetAccessToken(const FString& InAccessToken)
{
    AccessToken = InAccessToken;
}

void UHCGameApiSubsystem::ClearSession()
{
    AccessToken.Reset();
}

FString UHCGameApiSubsystem::EscapeJson(const FString& Value)
{
    FString Out = Value;
    Out.ReplaceInline(TEXT("\\"), TEXT("\\\\"));
    Out.ReplaceInline(TEXT("\""), TEXT("\\\""));
    Out.ReplaceInline(TEXT("\n"), TEXT("\\n"));
    Out.ReplaceInline(TEXT("\r"), TEXT("\\r"));
    return Out;
}

void UHCGameApiSubsystem::Get(const FString& Route, FHCGameApiCallback Callback)
{
    if (AccessToken.IsEmpty() || PublishableKey.IsEmpty())
    {
        Callback.ExecuteIfBound(false, TEXT("{\"error\":\"Missing player session or publishable key\"}"));
        return;
    }

    TSharedRef<IHttpRequest, ESPMode::ThreadSafe> Request = FHttpModule::Get().CreateRequest();
    Request->SetURL(ApiBaseUrl + TEXT("/") + Route);
    Request->SetVerb(TEXT("GET"));
    Request->SetHeader(TEXT("Authorization"), TEXT("Bearer ") + AccessToken);
    Request->SetHeader(TEXT("apikey"), PublishableKey);
    Request->SetHeader(TEXT("Accept"), TEXT("application/json"));
    Request->OnProcessRequestComplete().BindLambda(
        [Callback](FHttpRequestPtr, FHttpResponsePtr Response, bool bConnected)
        {
            const bool bOk = bConnected && Response.IsValid() &&
                Response->GetResponseCode() >= 200 && Response->GetResponseCode() < 300;
            Callback.ExecuteIfBound(bOk, Response.IsValid() ? Response->GetContentAsString() : TEXT("{\"error\":\"Network request failed\"}"));
        });
    Request->ProcessRequest();
}

void UHCGameApiSubsystem::Post(const FString& Route, const FString& JsonBody, FHCGameApiCallback Callback)
{
    if (AccessToken.IsEmpty() || PublishableKey.IsEmpty())
    {
        Callback.ExecuteIfBound(false, TEXT("{\"error\":\"Missing player session or publishable key\"}"));
        return;
    }

    TSharedRef<IHttpRequest, ESPMode::ThreadSafe> Request = FHttpModule::Get().CreateRequest();
    Request->SetURL(ApiBaseUrl + TEXT("/") + Route);
    Request->SetVerb(TEXT("POST"));
    Request->SetHeader(TEXT("Authorization"), TEXT("Bearer ") + AccessToken);
    Request->SetHeader(TEXT("apikey"), PublishableKey);
    Request->SetHeader(TEXT("Content-Type"), TEXT("application/json"));
    Request->SetHeader(TEXT("Accept"), TEXT("application/json"));
    Request->SetContentAsString(JsonBody);
    Request->OnProcessRequestComplete().BindLambda(
        [Callback](FHttpRequestPtr, FHttpResponsePtr Response, bool bConnected)
        {
            const bool bOk = bConnected && Response.IsValid() &&
                Response->GetResponseCode() >= 200 && Response->GetResponseCode() < 300;
            Callback.ExecuteIfBound(bOk, Response.IsValid() ? Response->GetContentAsString() : TEXT("{\"error\":\"Network request failed\"}"));
        });
    Request->ProcessRequest();
}

void UHCGameApiSubsystem::RequestBootstrap(FHCGameApiCallback Callback)
{
    Get(TEXT("bootstrap"), Callback);
}

void UHCGameApiSubsystem::GetAvailableStoryNodes(FHCGameApiCallback Callback)
{
    Get(TEXT("story/available"), Callback);
}

void UHCGameApiSubsystem::SpendWallet(const FString& CurrencyCode, int64 Amount, const FString& IdempotencyKey, FHCGameApiCallback Callback)
{
    const FString Body = FString::Printf(TEXT("{\"currency_code\":\"%s\",\"amount\":%lld,\"idempotency_key\":\"%s\"}"),
        *EscapeJson(CurrencyCode), Amount, *EscapeJson(IdempotencyKey));
    Post(TEXT("wallet/spend"), Body, Callback);
}

void UHCGameApiSubsystem::OpenCardPack(const FString& PackId, const FString& IdempotencyKey, FHCGameApiCallback Callback)
{
    const FString Body = FString::Printf(TEXT("{\"pack_id\":\"%s\",\"idempotency_key\":\"%s\"}"),
        *EscapeJson(PackId), *EscapeJson(IdempotencyKey));
    Post(TEXT("cards/open"), Body, Callback);
}

void UHCGameApiSubsystem::ClaimCollection(const FString& RuleId, const FString& IdempotencyKey, FHCGameApiCallback Callback)
{
    const FString Body = FString::Printf(TEXT("{\"rule_id\":\"%s\",\"idempotency_key\":\"%s\"}"),
        *EscapeJson(RuleId), *EscapeJson(IdempotencyKey));
    Post(TEXT("collections/claim"), Body, Callback);
}

void UHCGameApiSubsystem::StartMission(const FString& MissionKey, const FString& IdempotencyKey, FHCGameApiCallback Callback)
{
    const FString Body = FString::Printf(TEXT("{\"mission_key\":\"%s\",\"idempotency_key\":\"%s\"}"),
        *EscapeJson(MissionKey), *EscapeJson(IdempotencyKey));
    Post(TEXT("missions/start"), Body, Callback);
}

void UHCGameApiSubsystem::ChooseMissionOption(const FString& InstanceId, int32 CardNumber, int32 ChoiceSequence,
    const FString& OptionKey, const FString& IdempotencyKey, FHCGameApiCallback Callback)
{
    const FString Body = FString::Printf(TEXT("{\"mission_instance_id\":\"%s\",\"card_number\":%d,\"choice_sequence\":%d,\"option_key\":\"%s\",\"idempotency_key\":\"%s\"}"),
        *EscapeJson(InstanceId), CardNumber, ChoiceSequence, *EscapeJson(OptionKey), *EscapeJson(IdempotencyKey));
    Post(TEXT("missions/choose"), Body, Callback);
}

void UHCGameApiSubsystem::RecordDiscovery(const FString& ClaimId, const FString& ContextJson, FHCGameApiCallback Callback)
{
    const FString Body = FString::Printf(TEXT("{\"claim_id\":\"%s\",\"context\":%s}"),
        *EscapeJson(ClaimId), ContextJson.IsEmpty() ? TEXT("{}") : *ContextJson);
    Post(TEXT("discoveries/record"), Body, Callback);
}

void UHCGameApiSubsystem::RecordDecision(const FString& DecisionKey, const FString& ChoiceKey,
    const FString& IdempotencyKey, FHCGameApiCallback Callback)
{
    const FString Body = FString::Printf(TEXT("{\"decision_key\":\"%s\",\"choice_key\":\"%s\",\"idempotency_key\":\"%s\"}"),
        *EscapeJson(DecisionKey), *EscapeJson(ChoiceKey), *EscapeJson(IdempotencyKey));
    Post(TEXT("decisions/record"), Body, Callback);
}

void UHCGameApiSubsystem::GetNpcKnowledge(const FString& NpcId, FHCGameApiCallback Callback)
{
    Get(FString::Printf(TEXT("npcs/%s/knowledge"), *EscapeJson(NpcId)), Callback);
}
