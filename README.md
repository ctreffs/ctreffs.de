# ctreffs.de

[![CI](https://github.com/ctreffs/ctreffs.de/actions/workflows/ci.yml/badge.svg)](https://github.com/ctreffs/ctreffs.de/actions/workflows/ci.yml)

Personal website of Christian Treffs: [https://ctreffs.de](https://ctreffs.de)

## Tech stack

- [Jekyll](https://jekyllrb.com/) 4.4 static site, Ruby version in `.ruby-version`
- [Bootstrap](https://getbootstrap.com/) 5.3 (Sass) and Font Awesome Free
- [HTMLProofer](https://github.com/gjtorikian/html-proofer) for link and HTML checks
- GitHub Actions for CI, `rsync` over SSH for deployment
- [Renovate](https://docs.renovatebot.com/) for dependency updates

## Development

```bash
make setup-env   # first time: rbenv, Ruby, bundler, gems
make install     # install gems into vendor/bundle
make serve       # dev server at http://localhost:4000
make build       # generate the site into _site/
make check       # validate HTML and internal links (after build)
make check-links # also check external links
```

Social links live in `_data/accounts.csv`, the landing page in `_layouts/home.html`.
After a Bootstrap gem update, run `make setup-bootstrap` to refresh the vendored Sass.

## Deployment

CI builds and checks every push and pull request to `main`.
Publishing a GitHub release deploys `_site/` to the web host.
Each page ends with an HTML comment showing when it was generated and from which release/commit.

## License

See [LICENSE](LICENSE).
