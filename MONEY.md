# Airwell Money

How Airwell makes money. The company plan is `REVENUE.md` in the Code root; the ledger is `GTM.md`.

## Price and rail

Free to download (ASC 6810806058), iPhone and Mac. From 1.7, Airwell Pro is $1.99 a month or $14.99 a year after 3 free days, sold through the App Store. Apple keeps 15%. The web app at airwell.jaybulb.com stays free and has no Pro.

## What is actually sold

Any number of your own patterns (the first is free) and a theme you design. Every built-in pattern, the ready-made themes, history, streaks, the widget, reminders, sound and Apple Health stay free. Anyone who had Airwell before 1.7 keeps everything (`ProPlan.hadItBefore`).

## Who pays and why

Someone who breathes with it most days and wants it to be their own.

## Cost to serve

No paid API, no accounts, no server code. Hosting is Cloudflare's free tier, static assets on one Worker.

## Where we are

- 2026-09-10: renamed to Airwell everywhere except the bundle ID.
- 2026-09-20: price set to $0.99.
- 2026-10-03: the native rewrite was resubmitted. The earlier web view build was rejected under 4.3(a).
- Revenue: no verified number (the App Store Connect key cannot read sales yet).

## Change it

Plan prices live in App Store Connect and in `ios/UITests/Airwell.storekit`. Only with Joshua's yes in chat.
