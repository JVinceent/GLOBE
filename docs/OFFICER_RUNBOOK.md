# aCICStance Officer Guide

How to run the aCICStance Corner desk with the app. Everything here happens in
**Profile → Officer console**, on a phone or the desk PC. You never need
Supabase Studio for daily work.

Pickup and returns happen at the **CICSSC Office, Ground Floor, Left Wing**.

---

## 1. Getting access

1. Sign in to the app with your **school Google account** (`…@g.batstate-u.edu.ph`)
   using **Continue with Google**. The first time, fill in your section and program.
2. Ask an **admin** to open **Officer console → Members & roles**, search your name
   or SR Code, and set you to **Officer**.
3. Sign out and back in. **Officer console** now appears in Profile.

Personal Gmail accounts can't sign in — only school accounts.

---

## 2. Start of the day

1. Open **Officer console**.
2. Check **Print queue** and **Item requests** for anything waiting from overnight.
3. Check **Slots**: are today's printing, binding and tutoring slots there? If not, add them
   (see §6). Without slots, students see those services as **FULL**.

Queues update live — leave the screen open and new requests appear by themselves.

---

## 3. Print queue

Each job shows the student, the file and the settings (paper, copies, color).

| Button | When |
|---|---|
| **Open** (next to the file) | Opens the student's file to print (the link works for 10 minutes) |
| **Start printing** | You've started the job |
| **Mark ready for pickup** | Printed and waiting at the office — the student sees "Ready" |
| **Picked up — complete** | The student collected it. They get their points automatically |

---

## 4. Item requests

Requests are grouped:

- **New**: **Mark ready for pickup** once you've set the items aside, or **Reject** if you
  can't fill it. Rejecting puts the items back in stock.
- **Ready for pickup**: when the student arrives, tap **Picked up — complete**. For
  borrowed items, tap **Picked up — on loan** instead.
- **On loan**: when they bring it back, tap **Returned**. The stock count goes back up.
- **Reservations** (printing, binding, tutoring slots):
  - **Attended — complete** when the student comes. They get their points.
  - **Cancel** if the slot can't run. Their place is freed for someone else.

Only tap **complete** or **Returned** when the student is actually there.

---

## 5. Stock

**Officer console → Stock.** Tap an item to set:

- **Available now**: what's on the shelf right now.
- **Total owned**: everything you own, including items out on loan. Leave it empty if
  you don't count a total.

Do this after a restock or a shelf count. Students see the new number right away.
An item at **0** shows students a **Notify Me** button.

---

## 6. Slots

**Officer console → Slots → Add slot.** Choose:

- **For**: Printing, Binding, or a tutoring subject
- **Day and time**
- **Length**: 30, 60, 90 or 120 minutes
- **Students per slot**

Students reserving get the earliest slot with room. You can only **remove** a slot nobody
has booked yet. If a booked slot can't run, cancel each reservation in **Item requests**
first.

---

## 7. Events and FAQs

**Officer console → Events** or **FAQs**.

- **Add**: fill in the form. Leave **Show to students** on to publish now.
- **Edit**: tap the row.
- **Hide**: turn off **Show to students**. The item stays in the list for later.
- **Delete**: removes it for good. Hide it instead if you might need it again.

Write dates the way students should read them ("August 20, 2026", "Time TBA").

---

## 8. Members and roles (admins only)

**Officer console → Members & roles.** Search a name or SR Code and set
**Student / Officer / Admin**.

- At the start of a term, make the new officers **Officer**.
- When officers leave, set them back to **Student**.
- Keep **at least two admins**. An admin can't remove their own admin role, so
  another admin has to do it.

The council's admin emails can also be pre-approved so they're admin the moment they first
sign in. The project owner adds them in Supabase (see `docs/HANDOVER.md` once written, or
ask the developer).

---

## 9. When something goes wrong

| Problem | What to do |
|---|---|
| A student says the app says **FULL** for printing/binding/tutoring | Add slots (§6) |
| A student can't sign in with Google | Make sure they use their **school** account. If it still fails, they can use **SR Code + password** on the Log In tab |
| An item shows the wrong count | Fix it in **Stock** (§5) |
| You pressed the wrong button on a request | Requests can't be moved backwards. Tell the student, and note it for the developer |
| The console doesn't appear in Profile | You're not an officer yet: ask an admin (§1) |
| "Can't reach the server" | Check the Wi-Fi. Nothing is lost; try again |
| The pickup place changes | An admin updates it once in Supabase (`app_config.pickup_location`). New requests show the new place |

---

## 10. End of term

- Make sure every **Ready** and **On loan** request is closed (picked up or returned).
- Hand over admin to the next council (§8). Owner-level accounts (Supabase, Google Cloud,
  GitHub, the app signing key) are listed in `docs/HANDOVER.md`.
