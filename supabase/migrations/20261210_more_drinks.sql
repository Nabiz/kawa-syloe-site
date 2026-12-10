-- Run after 20261021_coffee_types.sql. Safe to rerun.
-- Adds catalogue choices only; existing meeting menus and orders stay unchanged.
begin;

insert into public.coffee_types(name, detail, attendance_only, active, sort_order) values
  ('Gorąca Czekolada', '', false, true, 5),
  ('Kawa Mrożona', '', false, true, 6)
on conflict (name) do nothing;

commit;
