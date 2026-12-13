-- 05: Transaction helper. Backend service role only; never expose service role key in frontend.
create or replace function public.admin_set_transaction_status(p_transaction_id uuid, p_status text, p_provider_reference text default null, p_failure_reason text default null)
returns void language plpgsql security definer set search_path=public
as $$
begin
 if p_status not in ('pending','awaiting_payment','paid','processing','successful','failed','refunded','reversal_pending') then
   raise exception 'Invalid transaction status';
 end if;
 update public.transactions set status=p_status, provider_reference=coalesce(p_provider_reference,provider_reference), failure_reason=p_failure_reason
 where id=p_transaction_id;
 if not found then raise exception 'Transaction not found'; end if;
end; $$;
revoke all on function public.admin_set_transaction_status(uuid,text,text,text) from public, anon, authenticated;
