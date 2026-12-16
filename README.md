# Workout tracker

A single-page workout tracker: a big clock (to the millisecond), a rest timer between sets, a stopwatch, splits such as Push, Pull and Legs, and a set log that records reps, weight and the rest before each set.

Live site (once GitHub Pages is on): https://lfcyk.github.io/workout-tracker/

## Auto-finish

A workout left open (tab closed, forgotten) is finished automatically the next time the app is open, once nothing has been logged for the time set under **Auto-finish after** (3 hours by default, or Never), or once the day has changed and nothing was logged in the last hour. It ends at the last logged set, so its duration stays right. With sync on, the app first checks the server so a workout still being logged on another device is not cut short.

## Timed exercises

Exercises like planks, carries and hangs are counted in seconds instead of reps. Common ones are detected by name, and every exercise card and split row has a Reps/Time switch. Timed cards have a Start timer button that fills in the seconds for you.

## Sharing to Instagram

Finish a workout and tap **Share** (or open a workout in History and tap **Share**). You get a 1080×1920 story image showing duration, volume and personal records (heavier weight, or more reps at your best weight, than any earlier workout), plus the app's link, in one of three styles:

- **Overlay (transparent)** – a see-through sticker. In Instagram Stories, open your photo, tap the sticker button, choose the photo sticker and pick the image.
- **On my photo** – your results drawn over a photo you choose.
- **Solid** – a finished dark card.

On a phone, **Share** opens the share menu so you can pick Instagram. **Save image** downloads the PNG.

## Calendar

History has a month calendar: workout days are red with the split's name, missed days since your first workout are marked as skipped, and your current streak is shown under it. Tap a red day to jump to that workout.

## Getting the latest version

GitHub Pages lets browsers keep a copy of the page for about 10 minutes. When a newer version is published, the app shows "A new version of the app is available" with a **Reload** button that downloads the fresh copy in any browser, no keyboard shortcut needed. To force it by hand:

- Safari (Mac): Cmd+Option+R
- Chrome, Edge, Firefox: Cmd+Shift+R on Mac, Ctrl+Shift+R on Windows
- Phones: close the tab and open the site again

When you change `index.html`, bump the `wt-build` meta tag so open copies are offered the update.

## How data is stored

- Without a backend, everything is saved in the browser's local storage.
- With Supabase set up (below), a "Sign in to sync" button appears. Sign in with an emailed link and your splits, the workout in progress and your history sync across devices. Local data is uploaded the first time you sign in.

## Setting up the Supabase backend (free tier)

1. Create a project at https://supabase.com/dashboard.
2. Open **SQL Editor**, paste the contents of `supabase/schema.sql` and run it. This creates two tables and row level security so each person can only read and write their own rows.
3. Open **Authentication > URL Configuration**. Set **Site URL** to `https://lfcyk.github.io/workout-tracker/` and add the same address under **Redirect URLs**.
4. Open **Project Settings > API** (or **Data API**). Copy the **Project URL** and the **anon public** key into `config.js`.
5. Commit and push. GitHub Pages redeploys in about a minute.

### Sign-up approval (optional, temporary)

Run `supabase/approval.sql` after `schema.sql`. New accounts then wait for approval: set `approved` to true for them in **Table Editor > wt_members**. Accounts that exist when you run it are approved. The bottom of that file shows how to turn approval off.

To approve people inside the app, also run `supabase/admin.sql`, then make yourself admin with the `update ... set is_admin = true` line at its end (with your email). A **Members** button with a badge then appears for you: it opens a page where you approve or decline sign-ups, you get a popup when someone is waiting, and you can turn on browser alerts while the app is open.

The anon key is designed to be public. Row level security in `supabase/schema.sql` is what keeps the data private, so never put the `service_role` key in `config.js`.

## Files

- `index.html` – the whole app (HTML, CSS and JavaScript)
- `config.js` – Supabase URL and anon key (empty means local only)
- `supabase/schema.sql` – database tables and access rules
