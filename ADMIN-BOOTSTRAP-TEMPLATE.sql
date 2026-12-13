-- OWNER-ONLY ONE-TIME ACTION. Replace the email with the exact email you control.
-- Run in Supabase SQL Editor only after the owner has registered and verified the account.
-- Never expose this SQL in a public website or allow customers to execute it.
insert into public.user_roles(user_id, role)
select id, 'admin' from auth.users where lower(email)=lower('YOUR_OWNER_EMAIL@example.com')
on conflict(user_id,role) do nothing;
-- Confirm exactly one matching owner account before proceeding:
select u.id, u.email, r.role
from auth.users u join public.user_roles r on r.user_id=u.id
where lower(u.email)=lower('YOUR_OWNER_EMAIL@example.com') and r.role='admin';
