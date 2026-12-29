alter table public.ahavia_profiles
  add column if not exists age int check (age between 18 and 99),
  add column if not exists city text,
  add column if not exists profession text,
  add column if not exists children_info text,
  add column if not exists bio text;

-- Update the safe public view used by Discover
drop view if exists public.ahavia_public_members;
create view public.ahavia_public_members as
select
  id,
  full_name,
  marital_status,
  age,
  city,
  profession,
  children_info,
  bio,
  verification_status,
  created_at
from public.ahavia_profiles
where verification_status = 'verified';

grant select on public.ahavia_public_members to authenticated;
