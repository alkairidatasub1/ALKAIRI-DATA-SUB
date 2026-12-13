import { createClient } from "https://esm.sh/@supabase/supabase-js@2";
import { corsHeaders } from "../_shared/cors.ts";
const hex=(b:ArrayBuffer)=>Array.from(new Uint8Array(b)).map(x=>x.toString(16).padStart(2,"0")).join("");
Deno.serve(async(req)=>{
 if(req.method==="OPTIONS") return new Response("ok",{headers:corsHeaders});
 if(req.method!=="POST") return new Response("Method not allowed",{status:405});
 const secret=Deno.env.get("PAYSTACK_SECRET_KEY"); if(!secret) return new Response("Not configured",{status:503});
 const raw=await req.text(); const signature=req.headers.get("x-paystack-signature")||"";
 const key=await crypto.subtle.importKey("raw",new TextEncoder().encode(secret),{name:"HMAC",hash:"SHA-512"},false,["sign"]);
 const expected=hex(await crypto.subtle.sign("HMAC",key,new TextEncoder().encode(raw)));
 if(!signature||signature.length!==expected.length||![...signature].every((c,i)=>c===expected[i])) return new Response("Invalid signature",{status:401});
 const event=JSON.parse(raw); if(event.event!=="charge.success") return new Response("Ignored",{status:200});
 const data=event.data; const ref=data.reference;
 const admin=createClient(Deno.env.get("SUPABASE_URL")!,Deno.env.get("SUPABASE_SERVICE_ROLE_KEY")!);
 const {data:payment}=await admin.from("payment_records").select("*,transactions(*)").eq("provider_reference",ref).single();
 if(!payment) return new Response("Unknown reference",{status:404});
 if(payment.status==="verified") return new Response("Already processed",{status:200});
 // Independently verify with Paystack API before changing order state.
 const verify=await fetch(`https://api.paystack.co/transaction/verify/${encodeURIComponent(ref)}`,{headers:{Authorization:`Bearer ${secret}`}});
 const verified=await verify.json();
 if(!verify.ok||!verified.status||verified.data.status!=="success"||Number(verified.data.amount)!==Math.round(Number(payment.amount)*100)||verified.data.currency!=="NGN") return new Response("Payment not verified",{status:400});
 await admin.from("payment_records").update({status:"verified",verified_at:new Date().toISOString(),raw_response:{gateway_status:verified.data.status}}).eq("id",payment.id);
 // Paid order is not yet fulfilled. A separately configured provider worker must claim it idempotently.
 await admin.from("transactions").update({status:"paid"}).eq("id",payment.transaction_id).in("status",["awaiting_payment","pending"]);
 return new Response("OK",{status:200});
});