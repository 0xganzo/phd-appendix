# PhD thesis appendix

Computational appendix for Zhi Xin Tay's PhD thesis at Universiti Teknologi Malaysia, *A Comprehensive Framework to Design and Optimise Macro-Level Cogeneration in Malaysia* (supervisor: Assoc. Prof. Lim Jeng Shiun).

The site is static HTML, CSS and JavaScript. GitHub Pages serves it from the repository root. Links are relative, so the project path below works without a custom base URL.

## Pages

- https://0xganzo.github.io/phd-appendix/
- https://0xganzo.github.io/phd-appendix/gams-supplementary/
- https://0xganzo.github.io/phd-appendix/stableswap/

## Repository

- `index.html` — landing page for the appendix
- `gams-supplementary/` — portal for the OCM, GICM and BCF models, datasets and run instructions
- `gams-supplementary/files/` — the models and datasets (`OCM/`, `GICM/`, `BCF/`, `README.txt`, and `GAMS_Supplementary_Package.zip`)
- `stableswap/` — Stableswap simulator
- `assets/academic.css` — shared stylesheet
- `.nojekyll` — stops Jekyll from rewriting the site

MD5 and SHA-256 checksums of the model files are in `gams-supplementary/files/README.txt`.

## GitHub Pages

After this branch is on `main`:

1. Open **Settings → Pages**.
2. Under **Build and deployment**, choose **Deploy from a branch**.
3. Branch: `main`. Folder: `/ (root)`.
4. Save.

The three URLs above are the published appendix. The first request after enabling Pages can take a minute to appear.
