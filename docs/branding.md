# Branding and assets

## Colours

| Token | Value | Use |
|---|---|---|
| `brand-dark` | `#142012` | dark sections, admin header |
| `brand-dark-edge` | `#0d301a` | hero gradient |
| `brand-accent` | `#d4a455` | headings on dark, highlights |
| `brand-light` | `#fcf9f3` | text on dark, light backgrounds |

Defined in `frontend/src/app/globals.css`.

## Typography

Nunito (300, 400, 600, 700), loaded with `next/font/google`, which downloads the
files at build time and serves them from the site itself. Nunito is under the
SIL Open Font License 1.1.

## Images

In `frontend/public/images/`. The crest (`logo-crest.svg`, `.png`), the
photographs (`hero-background.jpg`, `about-forest.jpg` cropped from it,
`fondateur-alex.jpg`, `offre-*.jpg`) and the share image `og-terra-indomita.jpg`
(built from the crest and the hero photograph) belong to Terra Indomita, all
rights reserved. They are licensed to this site and Terra Indomita's own
channels only, and are not covered by the repository's MIT or CC BY licences.

The share image is built from `ops/og-image/og-image.html`: edit the page, then
run `ops/og-image/render.sh`. When it changes, bump the `?v=` in `OG_IMAGE`
(`frontend/src/app/layout.tsx`) so Facebook fetches it again.
