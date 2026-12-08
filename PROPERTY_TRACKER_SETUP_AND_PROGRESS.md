# Property Tracker --- Setup & Progress Notes

*Last updated: December 8, 2026*

This document records the application setup, Supabase configuration,
database work, checks performed, and remaining verification items.

## 1. Project locations

  Component                    Location
  ---------------------------- -----------------------------------------------
  GitHub repository            https://github.com/munnaluri/property-tracker
  Branch used during checks    `main`
  Deployed application         https://property-tracker-navy.vercel.app/
  Supabase URL                 `https://gonufkitrdeailzyhcgp.supabase.co`
  Supabase project reference   `gonufkitrdeailzyhcgp`
  Windows VPS working folder   `C:\PropertyTracker`
  Main application             `C:\PropertyTracker\index.html`
  Supabase SQL setup           `C:\PropertyTracker\supabase-setup.sql`
  SQL backup                   `C:\PropertyTracker\supabase-setup.sql.bak`

Never commit passwords, tokens, API secrets, Supabase service-role keys,
or `sb_secret_` keys.

## 2. Architecture and how the services connect

``` text
GitHub (source code)
       |
       v
Vercel (hosts deployed web app)
       |
       v
Browser application
       |
       +---- Supabase Auth (admin sign-in)
       |
       +---- Supabase Database
       |       +---- properties
       |       +---- buyers
       |       +---- reminders
       |
       +---- Supabase Storage
               +---- property-photos
```

-   GitHub stores the application source and SQL setup script.
-   Vercel deploys the web application.
-   Supabase provides the database, authentication, and photo storage.
-   The browser uses the Supabase JavaScript client with the project URL
    and a publishable/anonymous client key.
-   Supabase Row Level Security (RLS) policies control which rows can be
    accessed.
-   The application checks `user.app_metadata.role === 'admin'` after
    Supabase Auth sign-in.

## 3. Application implementation notes

The main application file is `index.html`. The implementation discussed
includes:

-   Supabase JavaScript client loaded in the browser.
-   Browser `localStorage` keys `ptSbUrl` and `ptSbKey` for Supabase
    URL/key configuration.
-   Property listing reads from `properties`.
-   Admin login uses Supabase Auth `signInWithPassword`.
-   Admin access is checked using `user.app_metadata.role === 'admin'`.
-   Admin functionality accesses buyer enquiries and reminders.
-   Property photos are uploaded to the `property-photos` Storage
    bucket.
-   Public photo URLs are stored in the `properties.photos` array.

The publishable key is intended for browser use with RLS enabled. Never
put a service-role key or `sb_secret_` key in browser code, local
storage, or this repository.

## 4. Database schema

The SQL setup defines three public tables.

### `properties`

  Column          Purpose
  --------------- --------------------------------------------------
  `id`            UUID primary key
  `title`         Property title
  `unit_number`   Unit/flat/villa number; defaults to empty string
  `location`      Property location
  `type`          Property type; defaults to `Apartment`
  `status`        Listing status; defaults to `Available`
  `area`          Property area
  `rate`          Property rate
  `description`   Property description
  `photos`        Array of photo URLs
  `owner_name`    Owner name
  `owner_phone`   Owner phone number
  `created_at`    Creation timestamp

### `buyers`

Stores buyer enquiries, including property reference/title, buyer name,
phone, email, message, status, and creation timestamp.

### `reminders`

Stores reminders, including title, due date/time, notes, optional
property reference, completion flag, and creation timestamp.

## 5. Supabase Storage

The setup SQL creates a Storage bucket named `property-photos`.

-   Bucket ID/name: `property-photos`
-   The setup script makes the bucket public.
-   The application uploads property images to this bucket.
-   Public photo URLs are saved in `properties.photos`.
-   The setup SQL defines public photo-read access and admin-only
    upload, update, and delete policies.

## 6. RLS policies in the setup SQL

RLS is enabled on all three application tables. The SQL contains these
policy intentions:

  -----------------------------------------------------------------------
  Resource                            Policy intention
  ----------------------------------- -----------------------------------
  `properties`                        Public users can read property rows

  `properties`                        Authenticated admins can manage
                                      property rows

  `buyers`                            Anyone can submit a buyer enquiry

  `buyers`                            Authenticated admins can
                                      read/manage enquiries

  `reminders`                         Authenticated admins can manage
                                      reminders

  `storage.objects`                   Public users can read objects in
                                      `property-photos`

  `storage.objects`                   Authenticated admins can
                                      upload/update/delete objects in
                                      `property-photos`
  -----------------------------------------------------------------------

Admin policies check this JWT claim:

``` sql
(auth.jwt()->'app_metadata'->>'role') = 'admin'
```

### Policy and privacy caution

The existing policies have deliberately **not been changed** during this
work. Do not drop, replace, or broaden policies without explicit review
and approval.

The public property read policy permits reading property rows. The same
table contains `owner_name` and `owner_phone`, so review whether these
fields should be publicly exposed before entering real owner contact
details. RLS policies control rows, not individual columns; protecting
selected fields generally requires a public view or a separate
data-access design. This is a review item only; no policy changes were
made.

## 7. Database change: `unit_number`

The GitHub setup SQL was updated to include `unit_number` in the
`properties` table definition for new installations:

``` sql
unit_number text not null default ''
```

It also includes this migration for existing databases:

``` sql
alter table public.properties
 add column if not exists unit_number text not null default '';
```

The user has reported executing the `ALTER TABLE` query in the Supabase
SQL Editor. The database column still needs independent verification in
Table Editor or through a schema query.

The migration is safe to run more than once because it uses
`ADD COLUMN IF NOT EXISTS`.

**Do not rerun the entire setup SQL casually.** Its `CREATE POLICY`
statements do not have existence guards. If the policies already exist,
rerunning the full script may fail with a "policy already exists" error.
To add this column, only the `ALTER TABLE ... ADD COLUMN IF NOT EXISTS`
migration is needed.

To verify, open **Supabase → Table Editor → properties** and confirm
`unit_number` is listed.

## 8. Checks performed

Read-only REST checks were performed using the publishable key:

  Resource         Observed result Meaning
  -------------- ----------------- --------------------------------------------
  `properties`            HTTP 200 Endpoint reachable and request permitted
  `buyers`                HTTP 401 Unauthenticated request was not authorized
  `reminders`             HTTP 401 Unauthenticated request was not authorized

These requests did not modify database records or policies. The 401
results for `buyers` and `reminders` are consistent with access being
restricted to authenticated admins, but the admin workflow still needs
an end-to-end test.

The local `index.html` was compared with the GitHub version during
earlier troubleshooting. At that time, the only observed difference was
a trailing newline; no functional difference was identified in that
comparison. Recheck the current branch before relying on that historical
comparison.

## 9. Admin account setup

The SQL comments describe creating the admin in **Supabase
Authentication → Users**, then assigning `app_metadata` with:

``` json
{
  "role": "admin"
}
```

This must be done using a trusted server-side/admin process.

-   The application checks `user.app_metadata.role`.
-   Do not use user-editable `user_metadata` for admin authorization.
-   Never expose the service-role key in the browser.
-   Never put passwords, OTPs, recovery codes, or secret keys in project
    documentation or GitHub.

## 10. Photo upload test status

A headless browser upload test was discussed and a Puppeteer test script
was prepared earlier, but execution and results were not confirmed.
**Photo upload is therefore not yet end-to-end verified.**

Suggested test:

1.  Sign in using the admin account.
2.  Open the property create/edit form.
3.  Select a small test image.
4.  Upload it to `property-photos`.
5.  Confirm the upload appears in Supabase Storage.
6.  Confirm its public URL is saved in the matching `properties.photos`
    array.
7.  Confirm the image renders in the deployed application.
8.  Remove the test property/image if no longer needed.

## 11. Current status and next checks

  -----------------------------------------------------------------------
  Area                                Status
  ----------------------------------- -----------------------------------
  GitHub repository identified        Confirmed

  Vercel deployment URL identified    Confirmed

  Supabase project identified         Confirmed

  Main application and SQL paths      Confirmed
  identified on VPS                   

  Three database tables defined in    Confirmed from SQL file
  setup SQL                           

  `property-photos` bucket defined in Confirmed from SQL file
  setup SQL                           

  `unit_number` migration present in  Confirmed from GitHub file
  GitHub setup SQL                    previously inspected

  `unit_number` SQL executed          Reported completed by user; column
                                      not independently verified

  Public `properties` REST request    HTTP 200 observed

  Unauthenticated                     HTTP 401 observed
  `buyers`/`reminders` requests       

  Admin login and restricted data     Not yet verified
  access end-to-end                   

  Photo upload end-to-end             Not yet verified

  Public owner contact-data exposure  Pending; policies unchanged
  review                              
  -----------------------------------------------------------------------

Recommended sequence:

1.  Verify `unit_number` exists in `public.properties`.
2.  Test admin login in the deployed app.
3.  Confirm admin can load buyer enquiries and reminders.
4.  Test creating/updating a property.
5.  Test uploading and displaying a property photo.
6.  Review public exposure of owner contact fields before adding real
    data.
7.  Keep existing RLS policies unchanged unless a separate policy review
    is explicitly approved.

## 12. Security and maintenance reminders

-   Never commit Supabase service-role or secret keys.
-   Keep RLS enabled on application tables.
-   Keep admin authorization in `app_metadata`, controlled by a trusted
    process.
-   Do not make buyer or reminder data public.
-   Review public access to owner contact fields before using real data.
-   Avoid rerunning non-idempotent policy creation statements on an
    already-configured project.
-   Keep backups before schema or policy changes.
-   Verify changes in Supabase and the deployed app; a GitHub commit
    alone does not change the database.

------------------------------------------------------------------------

**Document purpose:** Project handover and progress record. It
distinguishes confirmed configuration, observed checks, user-reported
completion, and remaining unverified work. It does not claim that
untested admin or photo-upload flows have passed.
