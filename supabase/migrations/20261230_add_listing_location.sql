-- Add opt-in property coordinates. Existing listings remain private/unlocated by default.
alter table public.listings
  add column if not exists location_enabled boolean not null default false,
  add column if not exists latitude double precision,
  add column if not exists longitude double precision;

alter table public.listings
  drop constraint if exists listings_location_coordinates_check;

alter table public.listings
  add constraint listings_location_coordinates_check
  check (
    (latitude is null and longitude is null)
    or
    (latitude is not null and longitude is not null
      and latitude between -90 and 90
      and longitude between -180 and 180)
  );

comment on column public.listings.location_enabled is
  'Owner opt-in: whether the exact property coordinates may be shown to visitors.';
comment on column public.listings.latitude is
  'Latitude of the property, stored only when the owner shares its location.';
comment on column public.listings.longitude is
  'Longitude of the property, stored only when the owner shares its location.';

-- Deliberately do not change RLS policies. Existing listing access rules still apply.
