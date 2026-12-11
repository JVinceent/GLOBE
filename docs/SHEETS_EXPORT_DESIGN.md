# Officer records in Google Sheets: design

## Why

Officers keep their audit and record files in Google Sheets. They need to see the app's
transactions and inventory there, including why a stock count changed.

**Goals:** a view-only copy of transactions, current stock and stock changes, kept up to
date without anyone doing it by hand.

**Not included:** editing anything but stock counts from the sheet, history from before this is
installed, points and rewards records.

**Must not happen:** the sheet or its key lets anyone change anything but stock counts, or people who are not
officers can read student records.

## Approaches

| Approach | Trade-off |
|---|---|
| **The sheet fetches (chosen)** | A script in the sheet reads one report function every 10 minutes. Simple and free, slightly delayed |
| Supabase sends | Near instant, but needs a Google service account and a server function |
| Manual CSV export | Nothing to build, but depends on someone remembering |

## What officers see

| Tab | Columns |
|---|---|
| Transactions | Ref, Date, Student, SR Code, Email, Service, Items, Amount, Status, Handled by, Last updated |
| Inventory | Category, Item, Available, Total, Last updated |
| Stock history | Date, Item, Available before, Available after, Change, Total after, By, Ref |
| Status | Last successful refresh, last error |

- Dates use Philippine time. Newest rows come first.
- **Items** lists names and quantities; for print jobs, the copies, paper and color.
- **Amount** is the print total. Item requests have no price.
- **Handled by** is the latest officer who changed the request's status.
- **By** is the signed-in person who caused the stock change, or "Dashboard" for direct database edits.
- **Ref** is filled when a request caused the change. It is blank for manual edits.
- **Email** is the student's school address, so officers can contact them.
- Uploaded file names are not exported.

## Correcting stock from the sheet

Added after the first version: officers may correct available and total counts.

- Rows on a **Stock updates** tab are sent only when an editor chooses **Apply stock changes**.
- `sheet_set_stock` accepts only a key marked `can_write`, needs a name and a reason, and
  refuses negative counts, available above total, and changes based on an outdated count.
- The history shows the typed name with "(sheet)" and the reason. A typed name is weaker
  evidence than the signed-in account the app records.
- Officers who correct stock need Editor access, and editors can read the sheet's keys.
- Request statuses are still changed only in the app.

## How it works

### Database (one new migration, additive only)

- **`stock_log` table.** A trigger on `inventory_items` adds a row whenever available or total
  stock changes, or an item is added. It stores the item and category names, so history
  survives a deleted item. App users cannot read or write it directly.
- **Finding the Ref.** The request tables and the log are stamped with the same transaction
  time, so the report matches them on it. Existing request functions stay as they are.
- **`export_keys` table.** Holds only a hash of the sheet's key. App users cannot read it.
- **`audit_export(p_key)` function.** Checks the key and returns the three reports. It only
  reads. A wrong or revoked key gets an error and no data.

### Sheet script

- Stored in the repo as `scripts/sheets/audit-export.gs` and pasted into the sheet's
  Apps Script editor.
- The Supabase address, publishable key and export key live in Script Properties, never in
  the code or a cell. The service-role key is not used.
- A time trigger runs every 10 minutes and rewrites the tabs.
- If the fetch fails, the old data stays and the Status tab shows the error.
- Text starting with `=`, `+`, `-` or `@` is written as plain text, so a name or item typed
  by a user cannot run as a formula.

### Access

- The sheet is owned by the Corner's Gmail.
- Officers are added as **Viewer** by email. Link sharing stays off.
- Viewers cannot run the script or see its keys. Only the owner can force a refresh.
- To cut off a leaked key, delete its row in `export_keys` and add a new one.

## Privacy and records

- The sheet holds student names, SR Codes and school emails. Check that the Privacy Notice says
  officers keep records of requests and may email students about them; update the web page, and the in-app text at the next release.
- The sheet mirrors the database. Data deleted there disappears from the sheet, so officers
  make a dated copy of the file at the end of each semester if they need a permanent record.

## Testing

- Database tests: a stock change is logged with the right person; a request-driven change
  shows its Ref; a wrong key returns nothing; students and guests cannot read the new tables.
- By hand: run the script on a test sheet and compare it with the Officer console.

## Release

No new APK is needed. The migration is applied to hosted Supabase after a backup, and only
with your approval. Stock history starts on that day.
