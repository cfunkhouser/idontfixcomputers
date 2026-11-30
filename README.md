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

`mise.toml` sets `HUGO_MODULE_REPLACEMENTS` so the site builds against a theme
checkout at `../idontthemewebsites`. Clear it to build against the published
theme module (`mise run update-theme` updates that).
