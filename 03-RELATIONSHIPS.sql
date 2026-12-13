-- 03: Supporting relationships, profile creation and timestamps.
alter table public.payment_records add column if not exists transaction_id uuid references public.transactions(id) on delete restrict;
create or replace function public.handle_new_user()
returns trigger language plpgsql security definer set search_path=public
as $$
begin
  insert into public.profiles(id, full_name, email)
  values(new.id, coalesce(new.raw_user_meta_data->>'full_name',''), new.email)
  on conflict(id) do nothing;
  insert into public.user_roles(user_id, role) values(new.id,'customer')
  on conflict(user_id,role) do nothing;
  return new;
end; $$;
drop trigger if exists on_auth_user_created on auth.users;
create trigger on_auth_user_created after insert on auth.users
for each row execute procedure public.handle_new_user();
create or replace function public.touch_updated_at()
returns trigger language plpgsql as $$ begin new.updated_at=now(); return new; end; $$;
drop trigger if exists transactions_touch_updated on public.transactions;
create trigger transactions_touch_updated before update on public.transactions
for each row execute procedure public.touch_updated_at();
drop trigger if exists profiles_touch_updated on public.profiles;
create trigger profiles_touch_updated before update on public.profiles
for each row execute procedure public.touch_updated_at();
