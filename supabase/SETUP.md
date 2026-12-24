# Setting up Supabase, step by step

Written 23 Dec 2026 from Supabase's current guides. Do the steps in order. Each ends with **Check**, so you know it worked before moving on.
If a check fails, stop there and sort it out first. Never share a key or password when asking for help.

**What exists today:** the database files are ready. The server functions ("Edge Functions") are **not written yet**, and the app still runs on
sample data. Parts 1 to 4 can be done now. Parts 5 to 7 show how functions are added, changed and scheduled as they get written.

## Rules

- This is a **test project**. No real customers and no live Razorpay keys.
- Never paste these into chat, code or GitHub: the database password, keys starting `sb_secret_`, any Razorpay secret.
- Fine to share or put in the app: the project ID, the project URL and the key starting `sb_publishable_`.
- Don't change tables in the Supabase website. Every change goes in a new file in `supabase/migrations`, or the project and the files drift apart.

---

## Part 1. Create the project (website)

1. Sign in at <https://supabase.com/dashboard> and choose **New project**.
2. Name: `elsewhrr-test`. Region: **South Asia (Mumbai), ap-south-1**. The region can't be changed later.
3. Create a strong database password and save it in your password manager.
4. If you see **Automatically expose new tables**, leave it **on**. Our files set their own access rules, and all 523 checks pass with it on.
   With it off, the server functions can't read any table.
5. Create the project and wait until it's ready.
6. Open **Integrations > Cron** and enable `pg_cron`. **Do this before Part 3**, or the hourly and nightly jobs won't be set up.
7. Note the **project ID**: the letters in the address, `supabase.com/dashboard/project/<project ID>`.

**Check:** the project opens, and Cron shows as enabled.

> Free projects pause after about a week with little activity. Nothing is lost: open the dashboard and restore it.

## Part 2. Connect this Mac (Terminal)

```bash
brew install supabase/tap/supabase
cd ~/elsewhrr
git checkout backend-schema
supabase init                               # makes supabase/config.toml, keeps our files
supabase login                              # opens the browser
supabase link --project-ref YOUR_PROJECT_ID # asks for the database password
```

If `init` offers editor settings, answer no. `supabase/config.toml` holds no secrets and should be committed.
You don't need Docker for anything in this guide.

**Check:** `supabase projects list` shows `elsewhrr-test` as the linked project.

## Part 3. Load the database

1. See what will run, without changing anything:

   ```bash
   supabase db push --dry-run --remote
   ```

   It should list 18 files, from `0001_0002_schema.sql` to `0020_host_links.sql`. There's no `0002` or `0012`; that's on purpose.
2. Load them:

   ```bash
   supabase db push --remote
   ```

   If your version doesn't know `--remote`, leave it off; the linked project is used.
3. In the website open **SQL Editor**, run this, and compare:

   ```sql
   select 'tables' as what, count(*) as found, 94 as expected from pg_tables where schemaname = 'public'
   union all select 'tables without access rules', count(*), 0 from pg_tables where schemaname = 'public' and not rowsecurity
   union all select 'tables the server can use', count(*), 94 from pg_class
     where relnamespace = 'public'::regnamespace and relkind = 'r' and has_table_privilege('service_role', oid, 'select')
     and has_table_privilege('service_role', oid, 'insert') and has_table_privilege('service_role', oid, 'update')
   union all select 'payments readable when signed out', has_table_privilege('anon', 'public.payments', 'select')::int, 0
   union all select 'file folders', count(*), 11 from storage.buckets;
   ```

4. Then run this. It should show 3 jobs: `refresh-experience-scores`, `refresh-user-affinity`, `trim-user-events`.

   ```sql
   select jobname, schedule from cron.job order by jobname;
   ```

**Check:** every `found` equals `expected`, and there are 3 jobs.

| Problem | What to do |
| --- | --- |
| "tables the server can use" is 0 | Automatic access was off in Part 1. Add a new numbered migration that grants the service role access |
| `relation "cron.job" does not exist`, or no jobs | `pg_cron` wasn't on in time. Turn it on, then run the `cron.schedule` lines from `0006` again |
| `db push` stops with an error | Note the file name and the message. Don't edit the database by hand |

Cities, categories and listings are empty for now. Loading test data is a later step.
**Never run `supabase/tests` on this project**; it fills the database with made-up people. Those checks are for a throwaway database on the Mac.

## Part 4. Phone sign-in with a test number

Real SMS in India needs a registered (DLT) sender, so start with a fixed code that sends no message.

1. Open **Authentication > Sign In / Providers > Phone** and turn it on.
2. Supabase asks for an SMS provider even for test numbers. Choose Twilio and type `placeholder` in its fields.
3. In **Test Phone Numbers and OTPs** enter a number you own with country code and no `+`, then a code: `91XXXXXXXXXX=123456`.
   Set **Test OTPs Valid Until** to a date a few weeks away and save.
4. Get the `sb_publishable_` key from **Settings > API Keys**, then run:

   ```bash
   URL=https://YOUR_PROJECT_ID.supabase.co
   KEY=sb_publishable_YOUR_KEY
   curl -X POST "$URL/auth/v1/otp"    -H "apikey: $KEY" -H "Content-Type: application/json" -d '{"phone":"+91XXXXXXXXXX"}'
   curl -X POST "$URL/auth/v1/verify" -H "apikey: $KEY" -H "Content-Type: application/json" -d '{"type":"sms","phone":"+91XXXXXXXXXX","token":"123456"}'
   ```

   The second prints a long sign-in token. Don't share it.

**Check:** **Table Editor > profiles** has one new row, with a username starting `user`.

Before real guests: set up the real SMS provider, delete the test number, and turn on CAPTCHA and rate limits.

---

## Part 5. Add an Edge Function

An Edge Function is a small program on Supabase's servers. It does what the app must not be trusted with, such as prices, payments and refunds.
Each one is a file: `supabase/functions/<name>/index.ts`. Start with this tiny one to prove the whole route works.

1. Create it:

   ```bash
   supabase functions new health
   ```

2. Replace everything in `supabase/functions/health/index.ts` with:

   ```ts
   import { withSupabase } from 'npm:@supabase/server@1'

   // Says only whether the server can reach the database.
   export default {
     fetch: withSupabase({ auth: 'none' }, async (_req, ctx) => {
       const { error } = await ctx.supabaseAdmin.from('cities').select('id').limit(1)
       if (error) console.error(error.message)
       return Response.json({ ok: !error }, { status: error ? 500 : 200 })
     }),
   }
   ```

3. In `supabase/config.toml`, make sure this appears **once** (`functions new` may have added the first line already):

   ```toml
   [functions.health]
   verify_jwt = false
   ```

4. Put it online, then call it:

   ```bash
   supabase functions deploy health --use-api
   curl https://YOUR_PROJECT_ID.supabase.co/functions/v1/health
   ```

**Check:** it prints `{"ok":true}`.

### Who may call a function

Every function must use exactly one of these. Getting it wrong is the easiest way to leave a door open.

| Called by | In the code | `verify_jwt` | Examples |
| --- | --- | --- | --- |
| A signed-in person in the app | `auth: 'user'` | `true` (the default) | `create-order`, `cancel-booking` |
| Our own schedule | `auth: 'secret'` | `false` | `expire-holds`, `run-settlement` |
| Razorpay | `auth: 'none'`, and the code **must** check Razorpay's signature first | `false` | `payment-webhook` |

`ctx.supabase` follows the access rules of the person calling. `ctx.supabaseAdmin` skips all rules, so code using it must check who is asking.

## Part 6. Change, undo and remove a function

**Change**

1. Edit `supabase/functions/<name>/index.ts` in the project, not in the website, or the next deploy overwrites it.
2. `supabase functions deploy <name> --use-api`. The new version replaces the old one straight away.
3. Try it, then look at **Edge Functions > (name) > Logs** for errors.
4. Commit the file to git.

**Undo:** get the older file back, then deploy again:

```bash
git log --oneline -- supabase/functions/<name>
git checkout <older commit> -- supabase/functions/<name>
supabase functions deploy <name> --use-api
```

**Remove:** `supabase functions delete <name>`, then delete its folder and its lines in `config.toml`. First remove any schedule or webhook that calls it.

**Change the database:** never edit a file that has already been loaded. Run `supabase migration new short_name`, rename the new file to the next number
(`0021_short_name.sql`), write the change, run `supabase/tests/run.sh`, then `supabase db push --remote`.

## Part 7. Secrets, Razorpay and schedules (when those functions exist)

### Secrets

Add them in **Edge Functions > Secrets** on the website, so they never pass through the Terminal or chat. Functions see them without a new deploy.
Supabase provides its own keys already, and names can't start with `SUPABASE_`.

| Name | Where it comes from |
| --- | --- |
| `RAZORPAY_KEY_ID`, `RAZORPAY_KEY_SECRET` | Razorpay dashboard in **Test Mode**, API keys. Test IDs start `rzp_test_` |
| `RAZORPAY_WEBHOOK_SECRET` | A long random password you make up; type the same one into Razorpay below |
| `SEND_SMS_HOOK_SECRET` and the SMS provider's key | When real SMS is set up |

**Check:** `supabase secrets list` shows the names, not the values.

### Razorpay webhook

After `payment-webhook` is deployed, add a webhook in Razorpay (Test Mode):

- URL: `https://YOUR_PROJECT_ID.supabase.co/functions/v1/payment-webhook`
- Secret: the `RAZORPAY_WEBHOOK_SECRET` value
- Events: `payment.authorized`, `payment.captured`, `payment.failed`, `order.paid`, `refund.processed`, `refund.failed`, and the dispute events

### Schedules

Some functions run by themselves, such as `expire-holds` every minute to free unpaid seats. After that function is deployed:

1. Enable `pg_net` in **Database > Extensions**.
2. Open the Vault page (under **Integrations**) and add two secrets: `project_url` (`https://YOUR_PROJECT_ID.supabase.co`) and `secret_key` (the `sb_secret_` key).
3. Run in the SQL Editor:

   ```sql
   select cron.schedule('expire-holds', '* * * * *', $$
     select net.http_post(
       url := (select decrypted_secret from vault.decrypted_secrets where name = 'project_url') || '/functions/v1/expire-holds',
       headers := jsonb_build_object('Content-Type', 'application/json',
         'apikey', (select decrypted_secret from vault.decrypted_secrets where name = 'secret_key')),
       body := '{}'::jsonb)
   $$);
   ```

**Check:** `select status, start_time from cron.job_run_details order by start_time desc limit 5;` shows `succeeded`, and the function's log shows calls.
To stop it: `select cron.unschedule('expire-holds');`. Schedules use UTC, which is 5 hours 30 minutes behind India.

---

## Which functions get written, in order

1. **Booking and payment:** `quote-price`, `validate-promo`, `create-order`, `verify-payment`, `payment-webhook`, `expire-holds`
2. **Changes and refunds:** `cancel-booking`, `change-date`, `host-cancel-session`, `create-split-links`
3. **Trip day:** `check-in-guest`, `sos-alert`, `trip-groups`
4. **Hosts and admin:** `submit-listing`, `admin-review-listing`, `create-deal`, `update-commission-rule`
5. **Money out:** `run-settlement`, `send-payouts`, `reconcile-payments`
6. **Everything else:** broadcasts, support, rewards, data export and account deletion

Mystery Saturday also needs one that shows price, dates and clues without the host or place.
The full list and rules are in `docs/05 Backend/BACKEND_RAZORPAY_BUILD_PROMPT.md`.

## Progress

- [ ] Part 1: project in Mumbai, `pg_cron` on
- [ ] Part 2: Mac connected
- [ ] Part 3: database loaded, all checks match
- [ ] Part 4: test sign-in makes a profile
- [ ] Part 5: `health` prints `{"ok":true}`

When these are ticked, start on the booking and payment functions: see [HANDOFF.md](HANDOFF.md).
