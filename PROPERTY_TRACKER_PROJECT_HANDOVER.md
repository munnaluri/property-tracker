# PROPERTY TRACKER

## Project Handover, Technical Reference & Next-Session Starting Guide

**Document purpose:** This is the working handover for continuing the
Property Tracker project in a future ChatGPT session. A new session
should be able to understand the application, infrastructure, decisions
already made, verified facts, unresolved items, safety constraints, and
the recommended next actions without asking the user to repeat the
background.

**Last updated:** December 8, 2026\
**Repository:** `munnaluri/property-tracker`\
**Primary branch discussed:** `main`

------------------------------------------------------------------------

# 1. Start here --- instructions for the next session

When continuing this project, read this document first and use it as the
project context.

## 1.1 What the project is

Property Tracker is a web application used to publish and manage
property listings, collect buyer enquiries, manage reminders, and store
property photographs.

The project uses:

-   **GitHub** for source-code version control.
-   **Vercel** to host/deploy the web application.
-   **Supabase** for PostgreSQL database, authentication, and object
    storage.
-   **A Windows VPS** as a local working/development environment.

## 1.2 Current user expectations and working rules

These are important project decisions and must be followed:

1.  **Do not modify Supabase RLS policies unless the user explicitly
    approves the change.** The user previously said: "Don't modify
    policies for now."
2.  Do not run the entire Supabase setup SQL again on an
    already-configured project without first reviewing it. Its policy
    creation statements are not idempotent and may fail if policies
    already exist.
3.  Do not claim that a database migration, deployment, login, or upload
    succeeded unless there is a fresh, direct verification.
4.  Prefer making and verifying actual changes when the required tools
    are available. If an action cannot be completed, explain exactly
    what is blocked.
5.  Do not ask the user to repeat details already documented here.
6.  Never ask the user to share passwords, OTPs, recovery codes,
    Supabase service-role keys, `sb_secret_` keys, or other secrets.
7.  Never place privileged keys in browser code, `localStorage`, GitHub,
    or public documentation.
8.  Keep project documentation updated as meaningful changes are made.
    Record what changed, where it changed, how it was verified, and what
    remains pending.
9.  When editing files, inspect the current repository version first.
    Avoid overwriting newer work with an older local copy.
10. Keep instructions practical and step-by-step. The user may direct
    work from a phone, so do not unnecessarily require PC-only manual
    steps if the task can be handled remotely.

## 1.3 Immediate next actions

The next session should begin with these checks, in order:

-   [ ] Verify that `unit_number` now exists in `public.properties`. The
    user reported executing the SQL migration, but the column was not
    independently verified in the last session.
-   [ ] Inspect the current GitHub `main` branch and compare it with the
    local VPS copy before changing files.
-   [ ] Test the deployed admin login and confirm whether the admin can
    load `buyers` and `reminders`.
-   [ ] Test property creation/editing.
-   [ ] Test photo upload to Supabase Storage and verify the saved photo
    URL and displayed image.
-   [ ] Review public exposure of `owner_name` and `owner_phone`. This
    is a security review only; do not change policies without approval.

Do not treat the pending items as completed simply because they are
listed here.

------------------------------------------------------------------------

# 2. Project inventory and important locations

  Item                            Value
  ------------------------------- -----------------------------------------------
  GitHub repository               https://github.com/munnaluri/property-tracker
  GitHub repository full name     `munnaluri/property-tracker`
  Branch used in prior checks     `main`
  Deployed application            https://property-tracker-navy.vercel.app/
  Supabase project URL            `https://gonufkitrdeailzyhcgp.supabase.co`
  Supabase project reference      `gonufkitrdeailzyhcgp`
  Windows VPS working directory   `C:\PropertyTracker`
  Main application file           `C:\PropertyTracker\index.html`
  Supabase setup SQL              `C:\PropertyTracker\supabase-setup.sql`
  SQL backup file                 `C:\PropertyTracker\supabase-setup.sql.bak`

### Important repository note

The SQL setup file was fetched from GitHub during the previous work. Its
latest inspected blob SHA at that time was:

`aebaf1d8127d9039f5b0e362e8bd2329ef094403`

This is a historical reference only. Always fetch the current
branch/file before editing; the SHA may have changed since this document
was written.

------------------------------------------------------------------------

# 3. System architecture --- how everything is connected

``` text
                  Developer / Project Owner
                            |
                            v
                    GitHub repository
                 munnaluri/property-tracker
                            |
                            v
                    Vercel deployment
            property-tracker-navy.vercel.app
                            |
                            v
                     User's browser
                            |
             Supabase JavaScript client
                            |
          +-----------------+------------------+
          |                 |                  |
          v                 v                  v
     Supabase Auth    Supabase Database   Supabase Storage
      Admin login       PostgreSQL         property-photos
                            |
                +-----------+-----------+
                |           |           |
                v           v           v
            properties   buyers     reminders
```

## 3.1 Responsibility of each service

### GitHub

-   Stores application source code and SQL setup scripts.
-   The repository is `munnaluri/property-tracker`.
-   The branch discussed during setup is `main`.
-   A source-code change in GitHub can trigger a Vercel deployment,
    depending on the Vercel Git integration configuration.

### Vercel

-   Hosts the deployed web application.
-   Deployment URL: https://property-tracker-navy.vercel.app/
-   Vercel hosting does not itself create or modify Supabase tables.
-   A successful Vercel deployment does not prove that database schema,
    RLS, authentication, or storage is configured correctly.

### Supabase

Supabase provides three backend capabilities used by the project:

1.  **Database:** stores property records, buyer enquiries, and
    reminders.
2.  **Authentication:** signs in the admin user.
3.  **Storage:** stores property images in the `property-photos` bucket.

### Browser application

-   Loads the Supabase JavaScript client.
-   Uses the Supabase project URL and a publishable/anonymous client
    key.
-   Sends requests directly to Supabase.
-   Supabase RLS policies determine what the browser session is allowed
    to read or change.

------------------------------------------------------------------------

# 4. Application implementation notes

The main application file is:

`C:\PropertyTracker\index.html`

The implementation inspected/discussed so far includes:

-   Supabase JavaScript client loaded in the browser.
-   Supabase URL and publishable key stored in browser `localStorage`
    using:
    -   `ptSbUrl`
    -   `ptSbKey`
-   Public property listing reads from the `properties` table.
-   Admin login uses Supabase Auth `signInWithPassword`.
-   After login, the application checks:

``` javascript
user.app_metadata.role === 'admin'
```

-   Admin functionality loads buyer enquiries and reminders.
-   Property photographs are uploaded to the `property-photos` bucket.
-   Public photo URLs are stored in the `properties.photos` array.

**Verification boundary:** These are implementation details found in the
project discussion/code inspection. They do not mean every flow has
passed an end-to-end test.

## 4.1 Client key and privileged keys

The browser should use only the Supabase publishable/anonymous key, with
RLS enabled.

Never expose any of the following in browser code or public GitHub:

-   Supabase `service_role` key.
-   Supabase `sb_secret_` key.
-   Database password.
-   Admin password.
-   Access tokens or refresh tokens copied into source code.

A publishable key is not a substitute for RLS. The database policies
must enforce access.

------------------------------------------------------------------------

# 5. Database reference

The SQL setup defines three application tables in the `public` schema.

## 5.1 `public.properties`

  Column          Intended use / known definition
  --------------- ---------------------------------------------------
  `id`            UUID primary key; generated by default
  `title`         Property title; required
  `unit_number`   Unit/flat/villa number; defaults to empty string
  `location`      Property location; required
  `type`          Property type; defaults to `Apartment`
  `status`        Listing status; defaults to `Available`
  `area`          Numeric property area; defaults to `0`
  `rate`          Numeric rate; defaults to `0`
  `description`   Property description; defaults to empty string
  `photos`        Text array of photo URLs; defaults to empty array
  `owner_name`    Owner name; defaults to empty string
  `owner_phone`   Owner phone; defaults to empty string
  `created_at`    Timestamp; defaults to `now()`

The exact setup SQL definition inspected previously was:

``` sql
create table if not exists public.properties (
 id uuid primary key default gen_random_uuid(),
 title text not null,
 unit_number text not null default '',
 location text not null,
 type text default 'Apartment',
 status text default 'Available',
 area numeric default 0,
 rate numeric default 0,
 description text default '',
 photos text[] default '{}',
 owner_name text default '',
 owner_phone text default '',
 created_at timestamptz default now()
);
```

## 5.2 `public.buyers`

Stores buyer enquiries. The setup SQL defines:

-   `id` --- UUID primary key.
-   `property_id` --- optional reference to `properties`; uses
    `ON DELETE SET NULL`.
-   `property_title` --- property title captured with the enquiry.
-   `name` --- buyer name; required.
-   `phone` --- buyer phone; required.
-   `email` --- optional email.
-   `message` --- optional enquiry message.
-   `status` --- defaults to `New`.
-   `created_at` --- timestamp.

## 5.3 `public.reminders`

Stores reminders. The setup SQL defines:

-   `id` --- UUID primary key.
-   `title` --- required reminder title.
-   `due_at` --- required timestamp.
-   `notes` --- optional notes.
-   `property_id` --- optional reference to `properties`; uses
    `ON DELETE SET NULL`.
-   `done` --- completion flag; defaults to `false`.
-   `created_at` --- timestamp.

------------------------------------------------------------------------

# 6. Database migration already discussed: `unit_number`

## 6.1 Why this migration was needed

The `unit_number` field was added to the setup SQL so that a property
can store a flat, villa, or unit number.

There are two different situations:

-   **New database:** the `CREATE TABLE` statement includes
    `unit_number`.
-   **Existing database:** the table may already exist without that
    column. `CREATE TABLE IF NOT EXISTS` does not add a missing column
    to an existing table, so a separate `ALTER TABLE` migration is
    required.

## 6.2 Migration SQL

The migration included in the GitHub setup SQL is:

``` sql
ALTER TABLE public.properties
ADD COLUMN IF NOT EXISTS unit_number text NOT NULL DEFAULT '';
```

The user reported executing this query in the Supabase SQL Editor on
December 8, 2026.

### Status

**User-reported:** SQL query executed.\
**Not independently verified in the previous session:** the actual
`unit_number` column was not yet confirmed in the live database.

## 6.3 How to verify

In Supabase:

1.  Open the project.
2.  Open **Table Editor**.
3.  Select the `properties` table.
4.  Inspect the columns.
5.  Confirm `unit_number` exists and has the expected text/default
    definition.

Alternatively, run a read-only schema query in SQL Editor:

``` sql
select
  column_name,
  data_type,
  is_nullable,
  column_default
from information_schema.columns
where table_schema = 'public'
  and table_name = 'properties'
  and column_name = 'unit_number';
```

A returned row confirms the column exists. The expected type is `text`,
and the expected default is an empty string.

## 6.4 Important warning about rerunning setup SQL

The setup file contains `CREATE POLICY` statements without existence
guards. Re-running the complete setup file against an already-configured
database may fail with an error such as "policy already exists."

For the `unit_number` migration, run only the
`ALTER TABLE ... ADD COLUMN IF NOT EXISTS` statement if it is needed. Do
not rerun the full setup SQL just to add this column.

------------------------------------------------------------------------

# 7. Supabase Storage --- property photos

The setup SQL creates a Storage bucket:

  Setting       Value
  ------------- -------------------------
  Bucket ID     `property-photos`
  Bucket name   `property-photos`
  Public        `true` in the setup SQL

Expected application flow:

1.  Admin selects a property photo in the app.
2.  Browser uploads the file to the `property-photos` bucket.
3.  Supabase returns the stored object path.
4.  The app obtains/stores the public photo URL.
5.  The URL is saved in the matching row's `properties.photos` array.
6.  The public property listing renders the image using that URL.

### Upload verification is still pending

A headless browser upload test was discussed and a Puppeteer script was
prepared earlier, but the script's execution and result were not
confirmed. Do not say the upload flow works until it has been tested.

Suggested test:

-   [ ] Sign in as admin.
-   [ ] Open the property create/edit form.
-   [ ] Select a small test image.
-   [ ] Upload the image.
-   [ ] Confirm the object appears in Supabase Storage under
    `property-photos`.
-   [ ] Confirm the matching `properties.photos` value contains the
    expected URL.
-   [ ] Confirm the image renders on the deployed app.
-   [ ] Remove the test image/property if it is no longer required.

------------------------------------------------------------------------

# 8. Row Level Security (RLS) and current policy decisions

RLS is enabled on all three application tables in the setup SQL.

## 8.1 Policy intentions in the SQL file

  -----------------------------------------------------------------------
  Resource                            Policy name / intention
  ----------------------------------- -----------------------------------
  `properties`                        `Public can view properties` ---
                                      public read access

  `properties`                        `Admins manage properties` ---
                                      authenticated admin management

  `buyers`                            `Anyone can submit buyer enquiry`
                                      --- public insert

  `buyers`                            `Admins read and manage buyers` ---
                                      authenticated admin access

  `reminders`                         `Admins manage reminders` ---
                                      authenticated admin management

  `storage.objects`                   `Public can view property photos`
                                      --- public read access to the photo
                                      bucket

  `storage.objects`                   `Admins upload property photos` ---
                                      admin upload

  `storage.objects`                   `Admins update property photos` ---
                                      admin update

  `storage.objects`                   `Admins delete property photos` ---
                                      admin delete
  -----------------------------------------------------------------------

The admin policies use this condition:

``` sql
(auth.jwt()->'app_metadata'->>'role') = 'admin'
```

## 8.2 Explicit instruction: do not change policies now

The user previously explicitly requested:

> Don't modify policies for now.

Therefore:

-   Do not drop existing policies.
-   Do not recreate or replace policies.
-   Do not broaden public access.
-   Do not change bucket visibility or permissions.
-   Do not execute a policy cleanup script.
-   Do not make a security-policy change merely because a possible
    improvement has been identified.

If a policy change appears necessary, explain the reason and proposed
exact change, then wait for explicit approval.

## 8.3 Security review item: owner contact fields

The public property read policy allows reading property rows. The
`properties` table also contains `owner_name` and `owner_phone`.

This raises a possible privacy concern: public access to a row can
expose those columns when the client selects all columns (the
application has used `properties.select('*')`).

This issue has been identified for review only. **No policy or schema
change has been made to address it.**

A future solution may involve a public view or a separate public-facing
data model that excludes private owner contact fields. Any
implementation must be reviewed and approved before changing the
existing access model.

------------------------------------------------------------------------

# 9. Admin authentication and account setup

The application uses Supabase Auth `signInWithPassword` and checks the
signed-in user's `app_metadata.role`.

The setup SQL comments instruct the project owner to create an admin
user in:

**Supabase Dashboard → Authentication → Users**

The admin role must be assigned in `app_metadata` through a trusted
server-side/admin process. The intended metadata value is:

``` json
{
  "role": "admin"
}
```

Important:

-   Use `app_metadata`, not user-editable `user_metadata`, for
    authorization.
-   Do not put a service-role key in the website.
-   Do not send passwords, OTPs, recovery codes, or privileged keys in
    chat or documentation.

Admin login and data access have not yet been independently confirmed
end-to-end.

------------------------------------------------------------------------

# 10. Checks performed and their meaning

The following read-only REST checks were previously performed using the
publishable key.

  ------------------------------------------------------------------------
  REST resource                      Observed result What it tells us
  --------------------- ---------------------------- ---------------------
  `properties`                              HTTP 200 The endpoint was
                                                     reachable and the
                                                     request was permitted

  `buyers`                                  HTTP 401 The unauthenticated
                                                     request was not
                                                     authorized

  `reminders`                               HTTP 401 The unauthenticated
                                                     request was not
                                                     authorized
  ------------------------------------------------------------------------

These requests did not modify database records or policies.

The `401` results for `buyers` and `reminders` are consistent with those
tables being restricted to authenticated admins. They do not prove that
admin login or admin access works. The admin flow must be tested using a
real authenticated admin session.

Earlier, the local `index.html` was compared with the GitHub version. At
that time, the only observed difference was a trailing newline; no
functional difference was identified in that comparison. This is
historical information only. Re-fetch both copies before making future
changes.

------------------------------------------------------------------------

# 11. Current project status --- single source of truth

The following table distinguishes facts confirmed from files or requests
from items reported by the user or still awaiting verification.

  ------------------------------------------------------------------------------
  Work item               Current status          Evidence / note
  ----------------------- ----------------------- ------------------------------
  GitHub repository       Identified              `munnaluri/property-tracker`

  `main` branch           Used in prior checks    Recheck latest branch state
                                                  before editing

  Vercel app URL          Identified              Deployment URL recorded above

  Supabase project        Identified              Project URL and reference
                                                  recorded above

  Local VPS working       Identified              `C:\PropertyTracker`
  folder                                          

  Main app file           Identified              `index.html`

  Setup SQL file          Inspected               GitHub setup SQL fetched in
                                                  prior session

  `properties`, `buyers`, Present in setup SQL    Schema details documented
  `reminders` definitions                         above

  `property-photos`       Present in setup SQL    Public bucket in setup script
  bucket definition                               

  `unit_number` in GitHub Confirmed in fetched    Included in table definition
  setup SQL               file                    and migration

  `unit_number` migration User-reported complete  Live column not independently
  run in Supabase                                 verified yet

  `properties`            HTTP 200 observed       Read-only request
  unauthenticated REST                            
  request                                         

  `buyers`                HTTP 401 observed       Read-only request
  unauthenticated REST                            
  request                                         

  `reminders`             HTTP 401 observed       Read-only request
  unauthenticated REST                            
  request                                         

  Admin sign-in           Pending                 Must test in deployed app
  end-to-end                                      

  Admin access to         Pending                 Must test with authenticated
  buyers/reminders                                admin

  Property create/edit    Pending end-to-end      Do not assume success
  flow                    verification            

  Photo upload and        Pending                 Earlier Puppeteer test
  display                                         execution was not confirmed

  Owner contact field     Pending                 No policy changes made
  privacy review                                  

  RLS policy changes      Not made                Preserve current policies
                                                  unless explicitly approved
  ------------------------------------------------------------------------------

------------------------------------------------------------------------

# 12. Recommended next-session work plan

Follow this order to avoid mixing unrelated issues.

## Phase A --- Confirm database schema

1.  Inspect `public.properties` in Supabase.
2.  Verify that `unit_number` exists.
3.  If it does not exist, run only:

``` sql
ALTER TABLE public.properties
ADD COLUMN IF NOT EXISTS unit_number text NOT NULL DEFAULT '';
```

4.  Verify again.
5.  Do not rerun the full setup SQL.

## Phase B --- Confirm source and deployment alignment

1.  Fetch the current `main` branch `index.html` and
    `supabase-setup.sql`.
2.  Inspect the local VPS copies.
3.  Compare them before editing.
4.  Identify which source is authoritative for the next change.
5.  If a code change is made, verify the GitHub commit and Vercel
    deployment separately.

## Phase C --- Test admin functionality

1.  Open the deployed application.
2.  Configure the Supabase URL and publishable key if required.
3.  Sign in using the admin account.
4.  Confirm the app recognizes the admin role.
5.  Confirm buyer enquiries load.
6.  Confirm reminders load.
7.  Test one safe create/update action only after confirming the
    intended test data.
8.  Do not change RLS policies during testing.

## Phase D --- Test property and photo functionality

1.  Create or edit a test property.
2.  Confirm `unit_number` is saved and read back.
3.  Upload a small test photo.
4.  Verify the Storage object.
5.  Verify the URL is saved in `properties.photos`.
6.  Verify the public listing renders the image.
7.  Clean up test data if appropriate.

## Phase E --- Review privacy

1.  Inspect exactly which columns the public listing requests.
2.  Confirm whether `owner_name` and `owner_phone` are intended to be
    public.
3.  Explain the risk and possible design alternatives.
4.  Wait for the user's approval before changing policies or data-access
    architecture.

------------------------------------------------------------------------

# 13. Working with the Windows VPS and repository

The VPS is a Windows Server 2022 machine. Its device reference in the
previous remote session was:

`7d344bd9-ed35-4572-9424-152b861f199c`

The local project folder is `C:\PropertyTracker`.

Remote Desktop Commander was used in previous work for operations such
as:

-   Reading files.
-   Listing directories.
-   Running PowerShell commands.
-   Inspecting command output.
-   Editing specific file sections.

The Git executable was not found in the usual PowerShell PATH/locations
during an earlier check. Do not assume Git CLI is installed or
available. GitHub API tools were used to fetch files.

GitHub write operations were blocked in earlier attempts:

-   File update returned HTTP 403.
-   Blob creation also returned HTTP 403 with
    `Resource not accessible by integration`.

This means a future session should not assume that the connected GitHub
integration can push changes. Check current tool availability and
permissions. If writes are still blocked, prepare the file for the user
to add manually rather than claiming it was committed.

------------------------------------------------------------------------

# 14. Documentation maintenance rules

Update this document whenever a meaningful project change is completed.

For every change, record:

1.  **Date**
2.  **What changed**
3.  **Exact file/table/bucket affected**
4.  **Why the change was needed**
5.  **Exact command or migration used**, where applicable
6.  **How the change was verified**
7.  **Result**
8.  **Any remaining risk or follow-up**

Keep the status labels precise:

-   **Confirmed** --- directly inspected or tested in the current work.
-   **User-reported** --- the user says it was completed, but it has not
    been independently checked.
-   **Pending** --- not yet done or not yet verified.
-   **Blocked** --- attempted but prevented by a specific
    permission/tool/error.
-   **Not changed** --- deliberately left untouched.

Do not silently turn a user-reported or pending item into a confirmed
item.

------------------------------------------------------------------------

# 15. Quick reference --- safe SQL snippets

## Verify the `unit_number` column

Read-only:

``` sql
select
  column_name,
  data_type,
  is_nullable,
  column_default
from information_schema.columns
where table_schema = 'public'
  and table_name = 'properties'
  and column_name = 'unit_number';
```

## Add `unit_number` if missing

Schema change:

``` sql
ALTER TABLE public.properties
ADD COLUMN IF NOT EXISTS unit_number text NOT NULL DEFAULT '';
```

This is the only migration currently documented as having been requested
for execution. Do not append unrelated policy changes to it.

------------------------------------------------------------------------

# 16. Final handover summary

Property Tracker is a browser-based property management/listing
application with GitHub as its source repository, Vercel as its hosting
platform, and Supabase as its backend for database, authentication, and
image storage.

The project has three defined database tables (`properties`, `buyers`,
and `reminders`) and a Storage bucket (`property-photos`). Admin
authorization is intended to use Supabase Auth plus the
`app_metadata.role = admin` claim. The `unit_number` field was added to
the setup SQL, and the user reported executing the corresponding
migration in Supabase.

The most important unfinished work is to independently verify the
`unit_number` column, test admin access, and complete an end-to-end
property/photo workflow. A privacy review is also needed because the
public property read path may expose owner contact columns.

**Most important instruction for the next session: preserve the existing
RLS policies. Do not modify them unless the user explicitly approves a
specific change.**

This document is the starting context, not proof that every listed
feature has passed testing. Always re-check the live GitHub repository,
Supabase schema, and deployed application before making or claiming
further changes.
