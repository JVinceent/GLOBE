# Officer records sheet: setup

A Google Sheet of transactions, stock and stock changes, refreshed every 10 minutes. Officers
can also correct stock counts from it.
Design: [SHEETS_EXPORT_DESIGN.md](SHEETS_EXPORT_DESIGN.md).

## 1. Database (once)

```powershell
npx supabase db push --remote --dry-run   # lists the audit export and sheet stock migrations
npx supabase db push --remote
```

## 2. Make the sheet's key (once)

In Supabase → **SQL Editor**, run this and copy the key it returns. It is shown only now; the
database keeps just its hash.

```sql
with k as (
  select replace(gen_random_uuid()::text || gen_random_uuid()::text, '-', '') as key
), saved as (
  insert into public.export_keys (key_hash, label)
  select encode(sha256(convert_to(key, 'utf8')), 'hex'), 'officer sheet' from k
)
select key from k;
```

## 3. The sheet

1. In the Corner's Google Drive, create a blank sheet named `aCICStance Records`.
2. **File → Settings → Time zone:** Manila.
3. **Extensions → Apps Script**. Replace the code with
   [`scripts/sheets/audit-export.gs`](../scripts/sheets/audit-export.gs) and save.
4. **Project Settings → Script properties**, add:

   | Property | Value |
   |---|---|
   | `SUPABASE_URL` | the project URL (as in `env/prod.json`) |
   | `SUPABASE_PUBLISHABLE_KEY` | the publishable key (as in `env/prod.json`) |
   | `EXPORT_KEY` | the key from step 2 |

   Never use the service-role (secret) key here.
5. Back in the editor, choose the `install` function and click **Run**. Allow the permissions.
6. The sheet now has Transactions, Inventory, Stock history and Status tabs.

## 4. Officers

**Share** → add each officer's email as **Viewer**. Keep General access on **Restricted**.
Add an officer as **Editor** only if they should correct stock. Editors can read the script's
keys, so choose them carefully.

## 5. Let the sheet change stock

Only after you are happy with the editors, run in the SQL Editor:

```sql
update public.export_keys set can_write = true where label = 'officer sheet';
```

To stop all changes from the sheet, run it again with `false`.

To correct a count: on the **Stock updates** tab pick the item, enter the new available and/or
total count, a reason and your name, then **aCICStance → Apply stock changes**. The Result
column says whether it was applied. Clear a Result cell to send that row again.

## If something goes wrong

- Old data and a **Last error** on the Status tab: read the message there.
- `Report refused (401)` or `forbidden`: check the three script properties.
- Key leaked: run `delete from public.export_keys;`, then repeat step 2 and update `EXPORT_KEY`.
