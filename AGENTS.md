# AGENTS.md

Source of the personal website **https://ctreffs.de** (`url` in `_config.yml`).
A Jekyll 4 static site: one landing page with profile, bio and social links. No blog in use yet.

## Setup (macOS)

- Ruby version is pinned in `.ruby-version` (rbenv). Gems install to `vendor/bundle` (`.bundle/config`).
- First time: `make setup-env` (Homebrew: rbenv, ruby-build, git-lfs; then bundler + gems).
- Afterwards: `make install`.

## Commands

| Task | Command |
|------|---------|
| Dev server (http://localhost:4000) | `make serve` |
| Build to `_site/` | `make build` |
| Config sanity check | `make doctor` |
| Link/HTML check (needs a build first) | `make build && make check` |
| Update gems | `make update` |

Restart `make serve` after editing `_config.yml`; it is not reloaded.

## Layout

- `index.md` → `_layouts/home.html` → `_layouts/base.html`. The landing page content lives in `home.html`.
- `_data/accounts.csv`: social links (`name,icon,link`). `icon` is a Font Awesome brand name without the `fa-` prefix.
- `assets/css/style.scss` imports `_sass/_base.scss`, `_sass/_animations.scss` and Bootstrap from `_sass/bootstrap/`.
- Bootstrap SCSS/JS and Popper are **vendored copies** from the `bootstrap` gem (`make setup-bootstrap`). Do not edit them by hand; re-run the target after a gem update.
- Font Awesome Free: `assets/css/fa-free.min.css` + `assets/webfonts/`.
- `.htaccess`: HTTPS/non-www redirects, caching, security headers for the Apache host.
- `_posts/`, `_drafts/`: Jekyll defaults; CI deletes `_site/posts` before deploy.

## CI / Deploy

`.github/workflows/ci.yml`: build (`make doctor`, `make build`) → test (`make check`) → publish.
Publish runs only on a published GitHub release or a PR labeled `release`, and rsyncs `_site/` with `--delete` to the host over SSH (`DEPLOY_*` secrets). Treat both triggers as production deploys.

## Notes

- `_layouts/home.html` uses `site.author.name`, which `_config.yml` does not define yet (renders empty).
- The live site is an older build (`/assets/main.css`, `lang="en"`) than this source; deploying changes the page.
- `Gemfile.lock` is tracked even though `.gitignore` lists it; keep it committed.
- Keep changes small; verify with `make build && make check` before proposing a deploy.
