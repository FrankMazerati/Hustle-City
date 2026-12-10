import { createClient } from "npm:@supabase/supabase-js@2.120.0";
const cors={"Access-Control-Allow-Origin":"*","Access-Control-Allow-Headers":"authorization, x-client-info, apikey, content-type","Access-Control-Allow-Methods":"GET, POST, OPTIONS","Content-Type":"application/json"};
const reply=(body:unknown,status=200)=>new Response(JSON.stringify(body),{status,headers:cors});
const fail=(error:string,status=400)=>reply({error},status);
Deno.serve(async(req:Request)=>{
 if(req.method==="OPTIONS") return new Response("ok",{headers:cors});
 const url=Deno.env.get("SUPABASE_URL"), anon=Deno.env.get("SUPABASE_ANON_KEY")??Deno.env.get("SUPABASE_PUBLISHABLE_KEY"), secret=Deno.env.get("SUPABASE_SERVICE_ROLE_KEY");
 if(!url||!anon||!secret) return fail("Backend configuration unavailable",503);
 const auth=req.headers.get("Authorization")??"", token=auth.startsWith("Bearer ")?auth.slice(7):"";
 if(!token) return fail("Authentication required",401);
 const authClient=createClient(url,anon,{auth:{persistSession:false,autoRefreshToken:false}});
 const {data:ad,error:ae}=await authClient.auth.getUser(token);
 if(ae||!ad.user) return fail("Invalid or expired session",401);
 const player=ad.user.id, admin=createClient(url,secret,{auth:{persistSession:false,autoRefreshToken:false}});
 try{
  const pathname=new URL(req.url).pathname, marker="/game-api/";
  const path=pathname.includes(marker)?pathname.split(marker)[1].replace(/\\/+$/,""):"";
  if(req.method==="GET"&&path==="health") return reply({ok:true,service:"hustle-city-game-api",contract_version:"1.0.0"});
  if(req.method==="GET"&&path==="bootstrap"){
   const [profile,characters,wallets,city]=await Promise.all([
    admin.from("profiles").select("id,username,display_name,avatar_asset_id,bio").eq("id",player).maybeSingle(),
    admin.from("player_characters").select("id,city_id,character_name,appearance,is_active").eq("player_id",player),
    admin.from("wallet_accounts").select("id,currency_code,wallet_entries(amount_delta)").eq("player_id",player),
    admin.from("cities").select("id,slug,name,theme_key,description").eq("slug","hustle-city").maybeSingle()
   ]);
   if([profile,characters,wallets,city].some(x=>x.error)) return fail("Unable to load player bootstrap",500);
   const [districts,venues]=city.data?await Promise.all([
    admin.from("districts").select("id,slug,name,district_order").eq("city_id",city.data.id).order("district_order"),
    admin.from("venues").select("id,venue_key,name,venue_type,venue_status,city_id").eq("city_id",city.data.id).eq("venue_status","active")
   ]):[{data:[],error:null},{data:[],error:null}];
   if(districts.error||venues.error) return fail("Unable to load city catalog",500);
   return reply({profile:profile.data,characters:characters.data??[],wallets:(wallets.data??[]).map((w:any)=>({currency:w.currency_code,balance:(w.wallet_entries??[]).reduce((n:number,e:any)=>n+Number(e.amount_delta),0)})),world:{city:city.data,districts:districts.data??[],venues:venues.data??[]},contract_version:"1.0.0"});
  }
  if(req.method==="GET"&&path==="discoveries/library"){
   const {data,error}=await admin.from("player_discoveries").select("id,discovery_status,player_confidence,discovery_context,first_discovered_at,last_updated_at,knowledge_claims(claim_key,subject_type,subject_key,claim_text,claim_status,scope_id)").eq("player_id",player).order("first_discovered_at",{ascending:false});
   if(error) return fail("Discovery library unavailable",500);
   return reply({discoveries:data??[]});
  }
  if(req.method==="GET"&&path.startsWith("missions/")){
   const missionKey=decodeURIComponent(path.slice("missions/".length));
   if(!missionKey||missionKey.includes("/")) return fail("Mission key required");
   const [mission,options]=await Promise.all([
    admin.from("mission_definitions").select("mission_key,title,city_id,district_id").eq("mission_key",missionKey).eq("is_available",true).maybeSingle(),
    admin.from("mission_card_options").select("card_number,option_key,option_payload").eq("mission_key",missionKey).eq("is_enabled",true).order("card_number")
   ]);
   if(mission.error||options.error||!mission.data) return fail("Mission content unavailable",404);
   // Result bands and score values stay server-side; only authored player-facing option text is returned.
   return reply({mission:mission.data,options:options.data??[]});
  }
  if(req.method==="GET"&&path.startsWith("npcs/")&&path.endsWith("/knowledge")){
   const npcId=path.split("/")[1]; if(!npcId) return fail("NPC id required");
   const [npc,memories,relationship]=await Promise.all([
    admin.from("npc_profiles").select("id,npc_key,display_name,public_profile").eq("id",npcId).maybeSingle(),
    admin.from("npc_memory_records").select("id,memory_type,memory_content,source_evidence_id,confidence,learned_at").eq("npc_id",npcId).eq("memory_visibility","public").order("learned_at",{ascending:false}).limit(30),
    admin.from("npc_relationships").select("trust_score,respect_score,familiarity_score,relationship_status").eq("source_npc_id",npcId).eq("target_player_id",player).maybeSingle()
   ]);
   if(npc.error||memories.error||relationship.error||!npc.data) return fail("NPC context unavailable",404);
   return reply({npc:npc.data,disclosed_memories:memories.data??[],relationship:relationship.data??null});
  }
  if(req.method==="GET"&&path==="story/available"){
   const {data,error}=await admin.rpc("hustle_get_available_story_nodes",{p_player:player});
   if(error) return fail("Story access could not be evaluated",500);
   return reply({nodes:data??[]});
  }
  if(req.method!=="POST") return fail("Method not allowed",405);
  const b=await req.json().catch(()=>null); if(!b||typeof b!=="object") return fail("JSON body required");
  if(path==="wallet/spend"){
   const {currency_code,amount,idempotency_key,source_reference}=b as any;
   if(!["HUSTLE_MONEY","POKER_CHIPS","WINGS","DIAMONDS"].includes(currency_code)||!Number.isSafeInteger(amount)||amount<=0||amount>1000000000000||typeof idempotency_key!=="string"||idempotency_key.length<8) return fail("Invalid spend request");
   const {data,error}=await admin.rpc("hustle_wallet_apply_delta",{p_player_id:player,p_currency_code:currency_code,p_amount_delta:-amount,p_transaction_type:"player_spend",p_idempotency_key:idempotency_key,p_source_reference:typeof source_reference==="string"?source_reference.slice(0,160):null,p_metadata:{channel:"game-api"}});
   if(error) return fail(error.message.includes("insufficient_funds")?"Insufficient funds":"Wallet operation rejected",error.message.includes("insufficient_funds")?409:400);
   return reply(data);
  }
  if(path==="cards/open"){
   if(typeof b.pack_id!=="string"||typeof b.idempotency_key!=="string") return fail("pack_id and idempotency_key required");
   const {data,error}=await admin.rpc("hustle_open_card_pack",{p_player_id:player,p_pack_id:b.pack_id,p_key:b.idempotency_key});
   if(error) return fail("Pack opening rejected: "+error.message,409); return reply(data);
  }
  if(path==="collections/claim"){
   if(typeof b.rule_id!=="string"||typeof b.idempotency_key!=="string") return fail("rule_id and idempotency_key required");
   const {data,error}=await admin.rpc("hustle_claim_collection_asset",{p_player_id:player,p_rule_id:b.rule_id,p_key:b.idempotency_key});
   if(error) return fail("Collection claim rejected: "+error.message,409); return reply(data);
  }
  if(path==="missions/start"){
   if(typeof b.mission_key!=="string"||typeof b.idempotency_key!=="string") return fail("mission_key and idempotency_key required");
   const {data,error}=await admin.rpc("hustle_start_mission",{p_player_id:player,p_mission_key:b.mission_key,p_key:b.idempotency_key});
   if(error) return fail("Mission not configured or unavailable",409); return reply(data);
  }
  if(path==="missions/choose"){
   if(typeof b.mission_instance_id!=="string"||!Number.isInteger(b.card_number)||!Number.isInteger(b.choice_sequence)||typeof b.option_key!=="string"||typeof b.idempotency_key!=="string") return fail("Invalid mission choice");
   const {data,error}=await admin.rpc("hustle_choose_mission_option",{p_player_id:player,p_instance:b.mission_instance_id,p_card:b.card_number,p_sequence:b.choice_sequence,p_option:b.option_key,p_key:b.idempotency_key});
   if(error) return fail("Mission choice rejected: "+error.message,409); return reply(data);
  }
  if(path==="discoveries/record"){
   if(typeof b.claim_id!=="string"||(b.confidence!=null&&(typeof b.confidence!=="number"||b.confidence<0||b.confidence>1))) return fail("Invalid discovery");
   const {data,error}=await admin.rpc("hustle_record_discovery",{p_player:player,p_claim:b.claim_id,p_context:b.context??{},p_confidence:b.confidence??null});
   if(error) return fail("Discovery could not be recorded",409); return reply(data);
  }
  if(path==="decisions/record"){
   if(typeof b.decision_key!=="string"||typeof b.choice_key!=="string"||typeof b.idempotency_key!=="string") return fail("Invalid decision");
   const {data,error}=await admin.rpc("hustle_record_decision",{p_player:player,p_scope:b.scope_id??null,p_decision:b.decision_key,p_choice:b.choice_key,p_key:b.idempotency_key,p_context:b.context??{}});
   if(error) return fail("Decision could not be recorded",409); return reply(data);
  }
  return fail("Unknown game API route",404);
 }catch(_){return fail("Unexpected backend error",500);}
});
