# Resources that existed before OpenTofu managed them. Once imported (after
# the first apply) these blocks are no-ops and can be deleted.

import {
  to = google_storage_bucket.site
  id = "${var.project_id}/www.${var.domain}"
}

import {
  to = google_storage_bucket_iam_member.site_public_read
  id = "b/www.${var.domain} roles/storage.objectViewer allUsers"
}

import {
  to = cloudflare_dns_record.www
  id = "${var.cloudflare_zone_id}/85e79788bece354ee65a7668cf598880"
}

import {
  to = cloudflare_dns_record.apex
  id = "${var.cloudflare_zone_id}/44deb4ecf23676ee495ac8cba61d6a7b"
}
