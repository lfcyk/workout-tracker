# Workout tracker

A single-page workout tracker: a big clock (to the millisecond), a rest timer between sets, a stopwatch, splits such as Push, Pull and Legs, and a set log that records reps, weight and the rest before each set.

Live site (once GitHub Pages is on): https://lfcyk.github.io/workout-tracker/

## Auto-finish

A workout left open (tab closed, forgotten) is finished automatically the next time the app is open, once nothing has been logged for 5 hours, or once the day has changed and nothing was logged in the last hour. It ends at the last logged set, so its duration stays right. With sync on, the app first checks the server so a workout still being logged on another device is not cut short.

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

## Install as an app

On iPhone, open the site in Safari, tap Share, then **Add to Home Screen**. On Android or desktop Chrome, use **Install app** in the browser menu. The installed app opens without the browser bar and works offline (`sw.js`). Online, it always loads the newest version first, so updates aren't held back.

## Progress, suggestions and body weight

- **Progress** (in History): pick an exercise to chart its top weight or estimated 1 rep max (Epley) per workout, or best hold for timed exercises. Tap the chart for exact values, or open "Show numbers".
- **Suggested next** (on each exercise card, tap to open): based on last time. If you hit the target reps on every set, it adds 2.5 kg (5 lb); otherwise it keeps the weight. Timed exercises add 5 seconds.
- **Suggested weight** (for exercises you haven't logged yet): a rough starting weight from strength standards, your latest body weight and your experience level (in Settings at the bottom of the page).
- **Body weight**: log it once a day; it syncs with everything else and has its own chart.
- **Back up**: download workouts or body weight as CSV.

## Program templates

In Splits, tap **Use a template** to pick a ready-made plan: full body (3 days), upper/lower (4 days), push/pull/legs (3 or 6 days) or a 5/3/1-style strength plan (4 days), plus full body and upper/lower plans for dumbbells only or dumbbells with a bench. Filter them by equipment at the top. Each one can be added next to your splits or replace them (with undo). Templates that suit your experience level are marked.

## Rest alerts

Turn on **Notify me when rest ends** to get a notification when rest is over while the app is in the background (Android and desktop). iPhones pause web apps when the screen locks, so a web app can't alert you then; **Keep screen on during a workout** (on by default) stops the phone from locking while a workout is open.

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
- `manifest.webmanifest`, `sw.js`, `icon-192.png`, `icon-512.png` – install as an app and offline support
- `supabase/schema.sql` – database tables and access rules
