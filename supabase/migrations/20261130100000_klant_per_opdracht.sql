-- Opdrachten en patiënten per klant.
-- Een opdracht zonder klant (alles van vóór deze wijziging) hoort bij K00002.
-- info@nmept.com ziet alles; andere accounts zien alleen het werk van K00002.

-- ---------- Opdrachten ----------
drop policy if exists "Ingelogde gebruikers mogen alles" on public.tasks;
drop policy if exists "Beheerder alles, anderen eigen klant" on public.tasks;
create policy "Beheerder alles, anderen eigen klant" on public.tasks
  for all to authenticated
  using (public.is_admin() or coalesce(nullif(data->>'customer', ''), 'K00002') = 'K00002')
  with check (public.is_admin() or coalesce(nullif(data->>'customer', ''), 'K00002') = 'K00002');

-- ---------- Patiënten: hetzelfde nummer mag bij meerdere klanten voorkomen ----------
alter table public.patients add column if not exists customer text not null default 'K00002';
alter table public.patients drop constraint if exists patients_pkey;
alter table public.patients add primary key (customer, nr);

drop policy if exists "Ingelogde gebruikers mogen alles" on public.patients;
drop policy if exists "Beheerder alles, anderen eigen klant" on public.patients;
create policy "Beheerder alles, anderen eigen klant" on public.patients
  for all to authenticated
  using (public.is_admin() or customer = 'K00002')
  with check (public.is_admin() or customer = 'K00002');

-- ---------- Tweede klant met een eigen agenda ----------
update public.customers set planner = true, updated_at = now() where id = 'K00004';
