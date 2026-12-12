# PhD thesis appendix

Computational appendix for Zhi Xin (Alex) Tay's PhD thesis at Universiti Teknologi Malaysia, *A Comprehensive Framework to Design and Optimise Macro-Level Cogeneration in Malaysia* (supervisor: Assoc. Prof. Lim Jeng Shiun).

The site is static HTML, CSS and JavaScript. GitHub Pages serves it from the repository root. Links are relative, so the project path below works without a custom base URL.

## Pages

- https://0xganzo.github.io/phd-appendix/
- https://0xganzo.github.io/phd-appendix/gams-supplementary/
- https://0xganzo.github.io/phd-appendix/stableswap/

## Repository

- `index.html` — landing page for the appendix
- `gams-supplementary/` — portal for the OCM, GICM and BCF models, datasets and run instructions
- `gams-supplementary/files/` — verified package (`OCM/`, `GICM/`, `BCF/`, `README.txt`, and `GAMS_Clean_Package_v4.zip`)
- `stableswap/` — Stableswap simulator and 3D visualiser
- `assets/academic.css` — shared stylesheet
- `.nojekyll` — stops Jekyll from rewriting the site

The files under `gams-supplementary/files/` are the v4 package, byte for byte. MD5 and SHA-256 checksums are in `gams-supplementary/files/README.txt`.

## GitHub Pages

After this branch is on `main`:

1. Open **Settings → Pages**.
2. Under **Build and deployment**, choose **Deploy from a branch**.
3. Branch: `main`. Folder: `/ (root)`.
4. Save.

The three URLs above are the published appendix. The first request after enabling Pages can take a minute to appear.
