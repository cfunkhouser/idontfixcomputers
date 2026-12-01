# Values for the GitHub repository variables used by .github/workflows/site.yml.

output "GCP_WORKLOAD_IDENTITY_PROVIDER" {
  value = google_iam_workload_identity_pool_provider.github.name
}

output "GCP_SERVICE_ACCOUNT" {
  value = google_service_account.site_deployer.email
}
