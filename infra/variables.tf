variable "project_id" {
  description = "Google Cloud project that holds the site bucket."
  type        = string
  default     = "silent-bird-337"
}

variable "domain" {
  description = "Apex domain. The site is served from www.<domain>; the apex redirects there."
  type        = string
  default     = "idontfixcomputers.com"
}

variable "cloudflare_zone_id" {
  description = "Cloudflare zone ID for var.domain."
  type        = string
  default     = "bef5fc850bc1e9239523e597e1e1d51b"
}

variable "github_repository" {
  description = "GitHub repository (owner/name) allowed to publish the site."
  type        = string
  default     = "cfunkhouser/idontfixcomputers"
}

variable "github_repository_id" {
  description = "Numeric ID of var.github_repository. Pinning the ID stops a deleted and re-created repository with the same name from inheriting access."
  type        = string
  default     = "194322856"
}

variable "cloudflare_cutover" {
  description = <<-EOT
    When false, Cloudflare DNS is left as it was (DNS-only, both names pointing
    at Cloud Storage) and no redirect or SSL rules exist. Set to true once the
    bucket holds the new site to proxy both names through Cloudflare, redirect
    the apex to www, and force HTTPS.
  EOT
  type        = bool
  default     = false
}
