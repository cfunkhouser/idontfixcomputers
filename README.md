# `idontfixcomputers.com` Website

This repository contains the content of
[www.idontfixcomputers.com](https://www.idontfixcomputers.com/). This is a
[Hugo](https://gohugo.io/) project using the
[idontthemewebsites](https://github.com/cfunkhouser/idontthemewebsites) theme
as a Hugo module.

## Development

Tools are pinned with [mise](https://mise.jdx.dev):

```sh
mise install
mise run serve   # dev server with drafts
mise run build   # production build into public/
```

The theme is pinned in `go.mod`. To work on the theme and site together, point
the site at a theme checkout next to this repo with a git-ignored
`mise.local.toml`:

```toml
[env]
HUGO_MODULE_REPLACEMENTS = "github.com/cfunkhouser/idontthemewebsites -> {{config_root}}/../idontthemewebsites"
```

`mise run update-theme` moves the pin to the latest published theme.

## Publishing

`.github/workflows/site.yml` builds every pull request and push to `main`.
Pushes to `main` are also published to the `www.idontfixcomputers.com` Google
Cloud Storage bucket, and Cloudflare's cache is purged. It needs:

- Variables: `GCP_WORKLOAD_IDENTITY_PROVIDER`, `GCP_SERVICE_ACCOUNT`
- Secrets: `CLOUDFLARE_ZONE_ID`, `CLOUDFLARE_PURGE_TOKEN`
- A `production` environment
