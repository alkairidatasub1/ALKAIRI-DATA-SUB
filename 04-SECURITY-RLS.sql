-- 04: RLS. Admin status is stored only in user_roles and cannot be self-assigned through client policies.
create or replace function public.is_admin()
returns boolean language sql stable security definer set search_path=public
as $$ select exists(select 1 from public.user_roles where user_id=auth.uid() and role='admin'); $$;
revoke all on function public.is_admin() from public;
grant execute on function public.is_admin() to authenticated;
alter table public.profiles enable row level security;
alter table public.user_roles enable row level security;
alter table public.transactions enable row level security;
alter table public.payment_records enable row level security;
alter table public.airtime_transactions enable row level security;
alter table public.data_transactions enable row level security;
alter table public.electricity_transactions enable row level security;
alter table public.cable_transactions enable row level security;
alter table public.nin_requests enable row level security;
alter table public.bvn_requests enable row level security;
alter table public.airtime_swap_requests enable row level security;
alter table public.agent_accounts enable row level security;
alter table public.vendor_accounts enable row level security;
alter table public.transaction_receipts enable row level security;
alter table public.support_tickets enable row level security;
alter table public.website_settings enable row level security;

create policy "profiles read own or admin" on public.profiles for select to authenticated using(id=auth.uid() or public.is_admin());
create policy "profiles update own or admin" on public.profiles for update to authenticated using(id=auth.uid() or public.is_admin()) with check(id=auth.uid() or public.is_admin());
create policy "roles read own or admin" on public.user_roles for select to authenticated using(user_id=auth.uid() or public.is_admin());
create policy "transactions read own or admin" on public.transactions for select to authenticated using(user_id=auth.uid() or public.is_admin());
create policy "customers create own pending orders" on public.transactions for insert to authenticated with check(user_id=auth.uid() and status='pending');
create policy "admin update transactions" on public.transactions for update to authenticated using(public.is_admin()) with check(public.is_admin());
create policy "payments read through owned transaction or admin" on public.payment_records for select to authenticated using(public.is_admin() or exists(select 1 from public.transactions t where t.id=transaction_id and t.user_id=auth.uid()));
create policy "admin manage payments" on public.payment_records for all to authenticated using(public.is_admin()) with check(public.is_admin());

do $$ declare t text; begin
 foreach t in array array['airtime_transactions','data_transactions','electricity_transactions','cable_transactions','nin_requests','bvn_requests','airtime_swap_requests'] loop
  execute format('create policy %I on public.%I for select to authenticated using(public.is_admin() or exists(select 1 from public.transactions x where x.id=transaction_id and x.user_id=auth.uid()))', t||'_read_owner_admin', t);
  execute format('create policy %I on public.%I for all to authenticated using(public.is_admin()) with check(public.is_admin())', t||'_admin_write', t);
 end loop;
end $$;
create policy "agents own or admin" on public.agent_accounts for select to authenticated using(user_id=auth.uid() or public.is_admin());
create policy "agents apply own" on public.agent_accounts for insert to authenticated with check(user_id=auth.uid() and status='pending');
create policy "agents admin update" on public.agent_accounts for update to authenticated using(public.is_admin()) with check(public.is_admin());
create policy "vendors own or admin" on public.vendor_accounts for select to authenticated using(user_id=auth.uid() or public.is_admin());
create policy "vendors apply own" on public.vendor_accounts for insert to authenticated with check(user_id=auth.uid() and status='pending');
create policy "vendors admin update" on public.vendor_accounts for update to authenticated using(public.is_admin()) with check(public.is_admin());
create policy "receipts owner or admin" on public.transaction_receipts for select to authenticated using(public.is_admin() or exists(select 1 from public.transactions x where x.id=transaction_id and x.user_id=auth.uid()));
create policy "receipts admin manage" on public.transaction_receipts for all to authenticated using(public.is_admin()) with check(public.is_admin());
create policy "tickets owner or admin" on public.support_tickets for select to authenticated using(user_id=auth.uid() or public.is_admin());
create policy "customers create tickets" on public.support_tickets for insert to authenticated with check(user_id=auth.uid());
create policy "admin manage tickets" on public.support_tickets for update to authenticated using(public.is_admin()) with check(public.is_admin());
create policy "settings public read" on public.website_settings for select to anon,authenticated using(key in ('public_contact','public_branding'));
create policy "admin manage settings" on public.website_settings for all to authenticated using(public.is_admin()) with check(public.is_admin());

-- Do not grant clients write access to payment records or admin role rows.
revoke insert, update, delete on public.user_roles from anon, authenticated;
revoke insert, update, delete on public.payment_records from anon, authenticated;
