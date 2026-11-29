# Christian Treffs Personal Website (ctreffs.de)

A Jekyll-based static website for **https://ctreffs.de**: one landing page with profile photo, bio and social links.

## Project Overview

- **Technologies:** Jekyll 4.4.x (Ruby), Bootstrap 5.3 (Sass, CSS only), Font Awesome Free, HTMLProofer.
- **Architecture:** `index.md` uses the `home` layout, which extends `base` (`_layouts/`). No includes, no JavaScript.
- **Styling:** `assets/css/style.scss` → `_sass/_base.scss` (theme overrides and site rules) → `_sass/_bootstrap-subset.scss` (the Bootstrap parts in use). Vendored Bootstrap SCSS resides in `_sass/bootstrap/`.
- **Assets:** Font Awesome in `assets/css/fa-free.min.css` and `assets/webfonts/`. The profile photo is self-hosted at `assets/images/profile.jpg` (`profile_picture` in `_config.yml`); do not load third-party resources (privacy, and the CSP in `.htaccess` blocks them).

## Makefile Workflows

Use the `Makefile` targets for setup, dependencies, building, checking and serving. Read the relevant target and its prerequisites before running it; do not replace it with individual underlying commands. If a target fails, report the error rather than bypassing it. Ask before removing an existing dependency bundle or updating locked dependencies.

### Set up and preview the site

1. For a fresh environment, ensure Homebrew is available and run `make setup-env`. This installs the required Ruby and project dependencies. The target can remove `vendor/bundle` when the selected Ruby version differs; ask before removing an existing bundle.
2. Run `make install` to install the locked gems. This is also the setup step to use when Ruby and Bundler are already available but the gems are missing.
3. Run `make serve` and open <http://127.0.0.1:4000/>. Keep the command running while previewing the site. Restart it after editing `_config.yml`; config changes are not reloaded.
4. To validate the site, run `make build` followed by `make check`. The check needs the generated `_site/` directory.

### Targets

- `make set-local-path`: Configure Bundler to install gems in `vendor/bundle`.
- `make setup-env`: Install missing rbenv, ruby-build and Git LFS; ensure the Ruby version in `.ruby-version` is installed (removing `vendor/bundle` when it changes); install Bundler and the project gems; enable Git LFS.
- `make clean-vendor`: Remove `vendor/bundle` and `.bundle/config`.
- `make install`: Set the local Bundler path and install project gems.
- `make setup-bootstrap`: Copy Bootstrap styles from the installed gem into `_sass/bootstrap/`. Run after a Bootstrap gem update.
- `make update`: Update bundled gem dependencies, potentially changing the lockfile.
- `make clean`: Set the local Bundler path and remove generated Jekyll output.
- `make serve`: Clean generated output and start the Jekyll development server.
- `make build`: Clean generated output and build the Jekyll site.
- `make doctor`: Set the local Bundler path and run Jekyll's diagnostic checks.
- `make check`: Install project gems and run HTMLProofer against `_site/` without external links (used by CI); build the site first.
- `make check-links`: Same, plus all external links with HTTPS enforced. Run on demand; external hosts rate-limit.

## Development Conventions

- **Content:**
  - **Landing page (`_layouts/home.html`):** Bio text, Medium link and the social icon list.
  - **Social links (`_data/accounts.csv`):** `name,icon,link`. `icon` is a Font Awesome brand name without the `fa-` prefix and must exist in `assets/css/fa-free.min.css`. External links must be HTTPS.
  - **Posts (`_posts/`, `_drafts/`):** Empty. Anything added to `_posts/` is published and appears in `feed.xml` and `sitemap.xml`.
- **Styling:** Create or modify rules in `_sass/_base.scss` using `@use`. Do not directly modify `_sass/bootstrap/`, as it is populated via `make setup-bootstrap`. `_sass/_bootstrap-subset.scss` keeps the only `@import` (Bootstrap 5.3 does not support `@use`); add a Bootstrap part there only when a new class needs it.
- **Visual reference:** `_keep_local/reference/` (git-ignored) holds screenshots of the deployed site. Changes must keep the local render matching them unless a redesign is intended.
- **Configuration:** `_config.yml` contains site metadata (`title`, `author`, `description`, `lang`), the profile picture and the `exclude` list. Keep agent and tooling files (`AGENTS.md`, `PROJECT.md`, `graft/`) excluded so they are not published.
- **Build stamp:** `_layouts/base.html` ends with an HTML comment showing generation time and, in CI, the ref, commit and run from `_data/build.json` (written by CI, git-ignored).

## CI / Deployment

- `.github/workflows/ci.yml` (Ubuntu): `build` (`make doctor`, `make build`, upload `_site` including `.htaccess`) → `test` (`make check`) → `publish`.
- `publish` runs only when a GitHub release is published and rsyncs `_site/` with `--delete` to the host over SSH using the `DEPLOY_*` secrets. Publishing a release is a production deploy; ask first.
- `main` is protected: `build` and `test` must pass.
- Workflow token is read-only; actions are pinned to commit SHAs (Renovate updates the digests; `shimataro/ssh-key-action`, which receives the deploy key, is never automerged).
- Dependencies are updated by Renovate (`.github/renovate.json`, dashboard issue in GitHub).

## Key Files

- `_config.yml`: Core site settings and metadata.
- `_layouts/base.html`, `_layouts/home.html`: Page shell (head, meta, build stamp) and landing page.
- `_data/accounts.csv`: Social links.
- `_sass/_base.scss`, `_sass/_bootstrap-subset.scss`: Site styles and Bootstrap selection.
- `Makefile`: Setup, build, serve and check tasks.
- `Gemfile` / `Gemfile.lock` / `.ruby-version`: Ruby dependency definitions (lockfile platforms: `arm64-darwin`, `x86_64-linux`, `ruby`).
- `.htaccess`: HTTPS and non-www redirects, caching, security headers (CSP allows only same-origin resources) for the Apache host.
- `.github/workflows/ci.yml`, `.github/renovate.json`: CI/CD and dependency updates.
