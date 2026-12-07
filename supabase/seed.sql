-- ============================================================================
-- The Wild Oasis - demo seed data
-- ============================================================================
-- Everything below is fictional sample data for the public demo dashboard.
-- All dates are relative to the day you run this file, so the charts, the
-- "last 7 / 30 / 90 days" filters and Today's Activity keep working months
-- from now.
--
-- Safe to run more than once:
--   * settings are only inserted when the table is empty
--   * cabins are matched by name and only the missing demo cabins are added
--   * guests are matched by email
--   * each booking carries a "Demo seed" marker in observations and is skipped
--     when it is already there
--
-- Nothing here deletes or truncates existing rows, and no existing cabin is
-- modified. Row Level Security stays on: run this in the Supabase SQL Editor
-- (or psql with the database password), not from the browser app.
--
--   Supabase dashboard -> SQL Editor -> New query -> paste -> Run
-- ============================================================================

begin;

-- ---------------------------------------------------------------------------
-- 1. Hotel settings
-- ---------------------------------------------------------------------------
insert into public.settings
    (minBookingLength, maxBookingLength, maxGuestsPerBooking, breakfastPrice)
select 3, 90, 8, 15
where not exists (select 1 from public.settings);

-- ---------------------------------------------------------------------------
-- 2. Cabins
-- ---------------------------------------------------------------------------
-- The four cabins already in the project are left exactly as they are. These
-- are the four that bring the hotel up to eight.
insert into public.cabins
    (name, maxCapacity, regularPrice, discount, description, image)
select
    v.name,
    v.max_capacity,
    v.regular_price,
    v.discount,
    v.description,
    v.image
from (values
    ('005', 2, 250,   0, 'Compact timber cabin for two, with a wide window facing the treeline and a small wood stove.',
     'https://the-wild-oasis-seven-taupe.vercel.app/images/cabin-005.jpg'),
    ('006', 3, 320,   0, 'One-bedroom cabin with a sleeping loft, a covered porch and an outdoor shower.',
     'https://the-wild-oasis-seven-taupe.vercel.app/images/cabin-006.jpg'),
    ('007', 4, 420,  50, 'Family cabin with two bedrooms, a full kitchen and a deck built around an old oak.',
     'https://the-wild-oasis-seven-taupe.vercel.app/images/cabin-007.jpg'),
    ('008', 6, 520, 100, 'The largest cabin on the property: open living room, three bedrooms and a private sauna.',
     'https://the-wild-oasis-seven-taupe.vercel.app/images/cabin-008.jpg')
) as v(name, max_capacity, regular_price, discount, description, image)
where not exists (
    select 1 from public.cabins c where c.name = v.name
);

-- ---------------------------------------------------------------------------
-- 3. Guests
-- ---------------------------------------------------------------------------
insert into public.guests
    (fullName, email, nationality, countryFlag, nationalID)
select
    v.full_name,
    v.email,
    v.nationality,
    v.country_flag,
    v.national_id
from (values
    ('Amira Hassan',      'amira.hassan@example.com',      'Egypt',         'https://flagcdn.com/eg.svg', '2901147325'),
    ('Daniel Whitfield',  'daniel.whitfield@example.com',  'United Kingdom','https://flagcdn.com/gb.svg', '3810927456'),
    ('Sofia Marchetti',   'sofia.marchetti@example.com',   'Italy',         'https://flagcdn.com/it.svg', '4738291056'),
    ('Lucas Meyer',       'lucas.meyer@example.com',       'Germany',       'https://flagcdn.com/de.svg', '5620139847'),
    ('Nour El-Sayed',     'nour.elsayed@example.com',      'Egypt',         'https://flagcdn.com/eg.svg', '2987654321'),
    ('Emily Carter',      'emily.carter@example.com',      'United States', 'https://flagcdn.com/us.svg', '6512093847'),
    ('Tomas Ferreira',    'tomas.ferreira@example.com',    'Portugal',      'https://flagcdn.com/pt.svg', '7456123098'),
    ('Yuki Tanaka',       'yuki.tanaka@example.com',       'Japan',         'https://flagcdn.com/jp.svg', '8321904756'),
    ('Isabelle Laurent',  'isabelle.laurent@example.com',  'France',        'https://flagcdn.com/fr.svg', '9264738105'),
    ('Omar Farouk',       'omar.farouk@example.com',       'Egypt',         'https://flagcdn.com/eg.svg', '3105849276'),
    ('Hannah Berg',       'hannah.berg@example.com',       'Sweden',        'https://flagcdn.com/se.svg', '4087162935'),
    ('Miguel Santos',     'miguel.santos@example.com',     'Brazil',        'https://flagcdn.com/br.svg', '5973018462'),
    ('Priya Nair',        'priya.nair@example.com',        'India',         'https://flagcdn.com/in.svg', '6849203175'),
    ('Karel Novak',       'karel.novak@example.com',       'Czechia',       'https://flagcdn.com/cz.svg', '7721584930'),
    ('Sarah O''Connor',   'sarah.oconnor@example.com',     'Ireland',       'https://flagcdn.com/ie.svg', '8690472513'),
    ('Adam Kowalski',     'adam.kowalski@example.com',     'Poland',        'https://flagcdn.com/pl.svg', '9514720386')
) as v(full_name, email, nationality, country_flag, national_id)
where not exists (
    select 1 from public.guests g where g.email = v.email
);

-- ---------------------------------------------------------------------------
-- 4. Bookings
-- ---------------------------------------------------------------------------
-- 24 reservations: 15 checked-out (spread over the last three months, the most
-- recent ending five days ago), 3 checked-in and spanning today (one of them
-- departs today), 6 unconfirmed (one arrives today, five later this month).
-- created_at is spread over the last week (1, 2, 1, 2, 0, 3, 3 bookings for the
-- days six-to-zero days ago) so the booking-value chart has a shape, with the
-- other twelve spread further back.
with t as (
    select (now() at time zone 'Africa/Cairo')::date as today
),
rows as (
    select
        v.*,
        ((t.today + v.start_offset)::timestamp + time '12:00')
            at time zone 'Africa/Cairo' as start_at,
        ((t.today + v.start_offset + v.nights)::timestamp + time '12:00')
            at time zone 'Africa/Cairo' as end_at,
        (c.regularPrice - c.discount) * v.nights as cabin_price,
        case
            when v.breakfast then 15 * v.num_guests * v.nights
            else 0
        end as extras,
        c.id as cabin_id,
        g.id as guest_id,
        least(
            (((t.today - v.created_days_ago)::timestamp
                + make_interval(hours => v.created_hour))
                at time zone 'Africa/Cairo'),
            now() - interval '10 minutes'
        ) as created_at,
        'Demo seed data - sample booking #' || v.seed_no
            || ', generated for the public demo' as observation
    from (values
        -- seed_no, guest email, cabin, start offset (days), nights, guests,
        -- status, breakfast, paid, created days ago, created hour
        ( 1, 'amira.hassan@example.com',     '001', -80, 3, 2, 'checked-out', true,  true,  70, 10),
        ( 2, 'daniel.whitfield@example.com', '002', -74, 2, 2, 'checked-out', false, true,  62, 14),
        ( 3, 'sofia.marchetti@example.com',  '003', -68, 5, 4, 'checked-out', true,  true,  55,  9),
        ( 4, 'lucas.meyer@example.com',      '004', -62, 4, 1, 'checked-out', false, true,  48, 16),
        ( 5, 'nour.elsayed@example.com',     '005', -57, 7, 2, 'checked-out', true,  true,  41, 11),
        ( 6, 'emily.carter@example.com',     '006', -50, 2, 2, 'checked-out', false, true,  35, 13),
        ( 7, 'tomas.ferreira@example.com',   '007', -44, 3, 3, 'checked-out', true,  true,  30, 15),
        ( 8, 'yuki.tanaka@example.com',      '008', -38, 6, 5, 'checked-out', true,  true,  26, 10),
        ( 9, 'isabelle.laurent@example.com', '001', -31, 4, 3, 'checked-out', false, true,  21, 12),
        (10, 'omar.farouk@example.com',      '002', -26, 1, 2, 'checked-out', false, true,  16, 17),
        (11, 'hannah.berg@example.com',      '003', -21, 8, 6, 'checked-out', true,  true,  12,  9),
        (12, 'miguel.santos@example.com',    '004', -16, 5, 2, 'checked-out', true,  true,   8, 14),
        (13, 'priya.nair@example.com',       '005', -13, 2, 2, 'checked-out', false, true,   5, 11),
        (14, 'karel.novak@example.com',      '006', -10, 3, 3, 'checked-out', true,  true,   5, 16),
        (15, 'sarah.oconnor@example.com',    '007',  -8, 3, 2, 'checked-out', false, true,   6, 10),
        (16, 'adam.kowalski@example.com',    '008',  -2, 5, 4, 'checked-in',  true,  true,   3,  9),
        (17, 'amira.hassan@example.com',     '002',  -3, 3, 2, 'checked-in',  false, true,   4, 15),
        (18, 'daniel.whitfield@example.com', '005',  -1, 4, 2, 'checked-in',  true,  true,   3, 12),
        (19, 'sofia.marchetti@example.com',  '001',   0, 2, 3, 'unconfirmed', true,  false,  0,  8),
        (20, 'lucas.meyer@example.com',      '003',   3, 4, 4, 'unconfirmed', false, false,  0, 11),
        (21, 'nour.elsayed@example.com',     '006',   6, 2, 2, 'unconfirmed', true,  false,  0, 13),
        (22, 'emily.carter@example.com',     '007',   9, 5, 3, 'unconfirmed', false, false,  1,  9),
        (23, 'tomas.ferreira@example.com',   '002',  12, 3, 2, 'unconfirmed', true,  false,  1, 14),
        (24, 'yuki.tanaka@example.com',      '004',  15, 7, 2, 'unconfirmed', false, false,  1, 16)
    ) as v(seed_no, guest_email, cabin_name, start_offset, nights, num_guests,
           status, breakfast, paid, created_days_ago, created_hour)
    cross join t
    join public.guests g on g.email = v.guest_email
    join public.cabins c on c.name = v.cabin_name
)
insert into public.bookings
    (startDate, endDate, numNights, numGuests, cabinPrice, extrasPrice,
     totalPrice, status, hasBreakfast, isPaid, observations, cabinId, guestId,
     created_at)
select
    r.start_at,
    r.end_at,
    r.nights,
    r.num_guests,
    r.cabin_price,
    r.extras,
    r.cabin_price + r.extras,
    r.status,
    r.breakfast,
    r.paid,
    r.observation,
    r.cabin_id,
    r.guest_id,
    r.created_at
from rows r
where not exists (
    select 1 from public.bookings b where b.observations = r.observation
);

commit;

-- ---------------------------------------------------------------------------
-- What this file should leave behind
-- ---------------------------------------------------------------------------
--   8 cabins (the 4 that were already there plus 005-008)
--   16 demo guests on @example.com addresses
--   24 demo bookings: 15 checked-out, 3 checked-in, 6 unconfirmed
--   Today's Activity: one arrival (demo booking #19) and one departure (#17)
--
-- Keeping the demo current: these bookings keep the dates they were given. To
-- move the demo forward in time, remove the demo bookings and run this file
-- again, and the whole set is rebuilt around the new "today":
--
--   delete from public.bookings where observations like 'Demo seed data%';
--
-- ---------------------------------------------------------------------------
-- Cleaning up the original course sample rows
-- ---------------------------------------------------------------------------
-- Those rows (35 bookings and 16 guests from the course project) were removed
-- once, by explicit ID, on 2026-12-07. Do not put a pattern-based cleanup back
-- in this file: the same tables hold data that is not ours to delete.
--
--   * a booking whose observations do not start with "Demo seed data" is not
--     necessarily a sample. The guest site writes real bookings into these
--     tables, and some of them have no observations at all.
--   * a guest whose email is not @example.com is not necessarily a sample.
--     Real guests sign up with their own addresses, Google accounts included.
--   * never delete from the cabins table. Those rows are the live cabins.
