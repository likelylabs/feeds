# feeds.likelylabs.com

Station backup feeds for the radio apps — the **Firebase-outage / Mainland-
China fallback**. When a Remote Config fetch fails, the apps fetch these
files and serve them until RC succeeds again (iOS: `StationBackup.swift`;
Android spec: `radioapp-android/station-backup-feed.md`).

## Why a dedicated subdomain

The URL `https://feeds.likelylabs.com/...` is **baked into shipped app
binaries** as the Remote Config default — and the users who need it most
(Mainland China) can never receive an RC override, because RC is exactly
what's unreachable for them. A subdomain we control means the backing host
can be changed with one DNS record — GitHub Pages today, a China-reachable
mirror or CDN tomorrow — without shipping new binaries.

## Files

| file | market / app |
|------|--------------|
| `stations-hk.json` | HK (iOS app + Android `hk` flavor) |
| `stations-hktw.json` | Android `hktw` |
| `stations-hksamsung.json` | Android `hksamsung` (deprecated flavor; byte copy of `stations-hk.json`) |
| `stations-my.json` | Android `my` |
| `stations-sg.json` | Android `sg` |

> `hksamsung` shares `hk`'s RC project (`ios-hk-radio`) — there is no
> separate Samsung RC value, so its feed carries the shared `stations`
> value, exactly what RC serves those installs today. The flavor is
> deprecated (2026-08-02) and is not an `rc.py` market, so `refresh.sh`
> writes `stations-hksamsung.json` as a byte copy of the freshly synced
> `stations-hk.json`. See `radioapp-firebase-rest/CLAUDE.md`.

## Rules

- Each file must contain **exactly the current Remote Config `stations`
  value** for that market's Firebase project (hk, hktw, sg, my; hksamsung
  is the hk copy). The files are refreshed from live Remote Config by
  `refresh.sh` after every station change: clients prefer a freshly-fetched
  backup over their cached RC data, so a stale file here can downgrade
  users' station lists during any RC hiccup.
- Update these files **every time** a `stations` RC value changes — run
  `./refresh.sh` (delegates to `radioapp-firebase-rest/rc.py`), one step
  in the station-update routine, so they can't drift.
- Clients validate before applying (must parse to ≥ 1 station), fetch at
  most once per 6 hours, and switch back to RC automatically on its next
  success. HTTPS is required by the clients.

## One-time setup (DNS + GitHub)

1. Create a GitHub repo for this directory (e.g. `likelylabs/feeds`) and
   push.
2. Repo Settings → Pages → deploy from the default branch; set custom
   domain `feeds.likelylabs.com` (the `CNAME` file here keeps it pinned).
3. At the DNS registrar: add a CNAME record
   `feeds.likelylabs.com → likelylabs.github.io`.
4. Wait for the certificate to provision, then enable "Enforce HTTPS".
5. Verify `https://feeds.likelylabs.com/stations-hk.json` returns the JSON.
6. Check reachability from a Mainland China vantage point. If blocked,
   host a mirror there and re-point the DNS record — no app change needed.

## Mainland China reachability

**2026-07-05:** GitHub Pages confirmed working from mainland China
(Kevin's on-the-ground check). DNS testing agrees: Chinese public
resolvers (AliDNS, 114DNS, DNSPod) return the legitimate GitHub Pages
IPs for `*.github.io` — no poisoning observed. Deployed on GitHub Pages
on this basis; if that ever changes, re-point the `feeds` DNS record at
a mirror (step 6 above).
