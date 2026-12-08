# Production cutover

One-time runbook to move `terra-indomita.ca` from the legacy setup (static
page on Cloudflare Pages + Directus on a home server) to the Worker. Once done,
production releases follow [the normal workflow](workflow.md).

**Executed on 2026-10-29.** Sections 1 to 3 are done; what differed from the
plan below:

- Removing a custom domain from the Pages project deletes its CNAME record
  itself: no DNS record had to be deleted by hand.
- The www redirect did not apply at first: production served assets before the
  Worker (`run_worker_first` limited to `/api/*` and `/admin*`), so
  `www.terra-indomita.ca/` was answered from the static export. Fixed the same
  day by running the Worker first in production, as staging already did.
- The test registration was made on a temporary event inserted in D1 and
  deleted afterwards with its registration; the notice went to the organizer's
  inbox, to be confirmed by him.
- Resolvers that had asked for the apex during the switch cached the negative
  answer for the zone's 1800 s negative TTL: the site looked down for up to
  30 minutes on those machines while the new records were already live.

Still to do: section 4, and the last items of section 5.

State prepared before cutover (2026-09-21):

- Worker `terra-indomita` exists but serves nothing publicly (`workers_dev` off, no route).
- D1 `terra-indomita-prod` is empty and migrated by the first production deploy.
- R2 bucket `terra-indomita-images-prod`, Turnstile widget `terra-indomita-prod`
  (secret already set on the Worker) and the Access application
  "Terra Indomita site admin" (`terra-indomita.ca/admin`, `/api/admin`) exist.
- Automatic deployments of the Pages project `terra-indomita-ca` are paused.
- Legacy Directus `/admin` and `/auth` on `api.terra-indomita.ca` are behind Access.

## 1. Before

- [ ] Staging validated by the organizer.
- [ ] Dependencies checked (`npm outdated`, `npm audit`) and any update released to staging first.
- [ ] GitHub Pages disabled on the repository (still configured on `main` with the
      `terra-indomita.ca` CNAME): `gh api -X DELETE repos/Alexandre-Lessard/terra-indomita.ca/pages`.
- [ ] The organizer has stopped editing events in Directus.

## 2. Release the code

1. Add the custom domains to `env.production` in `worker/wrangler.jsonc`, on `staging`:

   ```jsonc
   "routes": [
     { "pattern": "terra-indomita.ca", "custom_domain": true },
     { "pattern": "www.terra-indomita.ca", "custom_domain": true }
   ],
   ```

   The Worker redirects `www` to the apex. Push to `staging`, let CI pass.
2. Detach the domains from Pages, so the Worker can take them. In the dashboard,
   open Workers & Pages › `terra-indomita-ca` › Custom domains, and remove
   `terra-indomita.ca`, `www.terra-indomita.ca` and `test.terra-indomita.ca`.
   Then delete **only** these DNS records:

   | Delete | Keep |
   |---|---|
   | `CNAME terra-indomita.ca → terra-indomita-ca.pages.dev` | the three `MX` records (Email Routing) |
   | `CNAME www → terra-indomita-ca.pages.dev` | `TXT` SPF and the `cf2024-1._domainkey` DKIM |
   | `CNAME test → terra-indomita-ca.pages.dev` | `TXT facebook-domain-verification` (Meta) |
   | | `TXT google-site-verification` (Search Console) |

   The site is down from here until step 3 finishes (about a minute).
3. Promote: `git switch main && git merge --ff-only staging && git push`.
   `cd.yml` migrates D1, deploys and creates the domain records.
4. Import the legacy events: `node ops/import-directus.mjs --env production`.

## 3. Verify

- [ ] `https://terra-indomita.ca` shows the new site; `https://www.terra-indomita.ca` redirects to it.
- [ ] The imported events appear in the calendar.
- [ ] `/admin` asks for the Access code; the organizer can sign in.
- [ ] A test registration by Lessard on an upcoming event reaches the organizer's
      inbox; delete it afterwards from the admin.
- [ ] `/robots.txt` allows crawling and lists the sitemap; there is no `X-Robots-Tag`.
- [ ] `dig TXT terra-indomita.ca` still returns the Meta and Google verifications.
- Never open real registrations from a development machine: check counts, not contents.

**Rollback:** remove the custom domains from the Worker, re-add the three
hostnames to the Pages project (it recreates the CNAME records) and re-enable
its deployments. Events created in the new admin in the meantime are not in Directus.

## 4. After

- [ ] Submit `https://terra-indomita.ca/sitemap.xml` in Search Console; check the Google Business Profile.
- [ ] External monitoring: an HTTP monitor on `https://terra-indomita.ca`, and a
      heartbeat monitor whose URL is set with
      `npx wrangler secret put HEARTBEAT_URL --env production` (in `worker/`).

## 5. One week later: decommission

**Done on 2026-12-08, except where noted.** Directus runs in a container that
also hosts other services and that will be deleted whole later, so nothing was
removed from it. Instead, everything the site could need was checked to exist
elsewhere, and everything outside the container that pointed to it was removed:

- The three Directus events are in production D1 with the same ids;
  `global_settings` was empty; the legacy site's assets are all in this
  repository's history. The only file found nowhere else, an image attached to
  no event, was copied to the untracked `notes/`.
- The `postgres-prod` container never held any Terra Indomita database.

- [x] DNS records `api.terra-indomita.ca` and `admin.terra-indomita.ca` deleted
      (they pointed to the `cms-admin` tunnel).
- [x] Access application "Terra Indomita Admin" deleted (`admin.terra-indomita.ca`,
      `api.terra-indomita.ca/admin`, `/auth`). "Terra Indomita site admin" stays.
- [x] Cache rules for `/items/*` and the Health Check: none existed any more.
- [ ] The `cms-admin` tunnel (`0cddd6db…`) now publishes only the two deleted
      hostnames: delete it in Networking › Tunnels once its container is gone.
- [ ] Delete the Pages project `terra-indomita-ca`.
- [ ] Remove the keyring entry `service terra-indomita key directus-admin`.
