# Infrastructure

OpenTofu configuration for hosting `www.idontfixcomputers.com`:

- **Google Cloud** (project `silent-bird-337`): the `www.idontfixcomputers.com`
  website bucket, and Workload Identity Federation so GitHub Actions on `main`
  can publish to it without a stored key.
- **Cloudflare**: DNS for both hostnames, a redirect from the apex to `www`,
  HTTP→HTTPS for `www`, and Flexible SSL for `www` only.

CI never runs this; apply it by hand.

## Running

Tools come from mise (`infra/mise.toml` and the repo's `mise.toml`). Credentials:

- Google Cloud: `gcloud auth application-default login`
- Cloudflare: `CLOUDFLARE_API_TOKEN`, from a git-ignored `infra/mise.local.toml`.
  The token needs DNS edit, Single Redirect edit, Config Rules edit, and zone
  read on the `idontfixcomputers.com` zone.

```sh
cd infra
tofu init
tofu plan -out tfplan
tofu apply tfplan
```

State lives in `gs://silent-bird-337-tofu-state` (versioned, private), created
once with:

```sh
gcloud storage buckets create gs://silent-bird-337-tofu-state \
  --project=silent-bird-337 --location=US \
  --uniform-bucket-level-access --public-access-prevention
gcloud storage buckets update gs://silent-bird-337-tofu-state --versioning
```

## Cutover

`cloudflare_cutover` (default `false`) leaves Cloudflare as it was. Set it to
`true` once the bucket holds the new site to proxy both names, redirect the
apex to `www`, and force HTTPS:

```sh
tofu plan -var cloudflare_cutover=true -out tfplan
```

After cutover, make it the default in `variables.tf`.

## After applying

Copy the outputs into the GitHub repository variables
`GCP_WORKLOAD_IDENTITY_PROVIDER` and `GCP_SERVICE_ACCOUNT`.
