locals {
  site_host = "www.${var.domain}"
}

# APIs needed for Workload Identity Federation and service accounts.
resource "google_project_service" "apis" {
  for_each = toset([
    "cloudresourcemanager.googleapis.com",
    "iam.googleapis.com",
    "iamcredentials.googleapis.com",
    "sts.googleapis.com",
  ])

  service            = each.value
  disable_on_destroy = false
}

# ---------------------------------------------------------------------------
# The site bucket. The bucket name must equal the hostname for Cloud Storage's
# website endpoint (c.storage.googleapis.com) to serve it.
# ---------------------------------------------------------------------------

resource "google_storage_bucket" "site" {
  name                        = local.site_host
  location                    = "US"
  storage_class               = "STANDARD"
  uniform_bucket_level_access = true
  public_access_prevention    = "inherited"
  force_destroy               = false

  website {
    main_page_suffix = "index.html"
    not_found_page   = "404.html"
  }

  # Deleted objects stay recoverable for 7 days.
  soft_delete_policy {
    retention_duration_seconds = 604800
  }

  lifecycle {
    prevent_destroy = true
  }
}

resource "google_storage_bucket_iam_member" "site_public_read" {
  bucket = google_storage_bucket.site.name
  role   = "roles/storage.objectViewer"
  member = "allUsers"
}

# ---------------------------------------------------------------------------
# Keyless publishing from GitHub Actions (Workload Identity Federation).
# Only workflow runs on main in this repository can obtain credentials, and
# those credentials can only manage objects in the site bucket.
# ---------------------------------------------------------------------------

resource "google_iam_workload_identity_pool" "github" {
  workload_identity_pool_id = "github-actions"
  display_name              = "GitHub Actions"
  description               = "OIDC tokens from GitHub Actions"

  depends_on = [google_project_service.apis]
}

resource "google_iam_workload_identity_pool_provider" "github" {
  workload_identity_pool_id          = google_iam_workload_identity_pool.github.workload_identity_pool_id
  workload_identity_pool_provider_id = "github"
  display_name                       = "GitHub"

  oidc {
    issuer_uri = "https://token.actions.githubusercontent.com"
  }

  attribute_mapping = {
    "google.subject"          = "assertion.sub"
    "attribute.repository"    = "assertion.repository"
    "attribute.repository_id" = "assertion.repository_id"
    "attribute.ref"           = "assertion.ref"
  }

  attribute_condition = join(" && ", [
    "assertion.repository_id == '${var.github_repository_id}'",
    "assertion.ref == 'refs/heads/main'",
  ])
}

resource "google_service_account" "site_deployer" {
  account_id   = "site-deployer"
  display_name = "Publishes ${local.site_host} from GitHub Actions"

  depends_on = [google_project_service.apis]
}

resource "google_service_account_iam_member" "site_deployer_github" {
  service_account_id = google_service_account.site_deployer.name
  role               = "roles/iam.workloadIdentityUser"
  member             = "principalSet://iam.googleapis.com/${google_iam_workload_identity_pool.github.name}/attribute.repository_id/${var.github_repository_id}"
}

resource "google_storage_bucket_iam_member" "site_deployer_objects" {
  bucket = google_storage_bucket.site.name
  role   = "roles/storage.objectAdmin"
  member = google_service_account.site_deployer.member
}

# gcloud storage rsync reads bucket metadata, which objectAdmin doesn't cover.
resource "google_storage_bucket_iam_member" "site_deployer_bucket_read" {
  bucket = google_storage_bucket.site.name
  role   = "roles/storage.legacyBucketReader"
  member = google_service_account.site_deployer.member
}
