# Both hostnames are DNS-only today. var.cloudflare_cutover switches them to
# proxied, after which Cloudflare terminates HTTPS and applies the rules below.

resource "cloudflare_dns_record" "www" {
  zone_id = var.cloudflare_zone_id
  name    = local.site_host
  type    = "CNAME"
  content = "c.storage.googleapis.com"
  proxied = var.cloudflare_cutover
  ttl     = var.cloudflare_cutover ? 1 : 300 # 1 = automatic, required when proxied
}

# The apex only ever redirects, so once proxied its target is never contacted.
# Mail records on the apex are unaffected: proxying only applies to HTTP(S).
resource "cloudflare_dns_record" "apex" {
  zone_id = var.cloudflare_zone_id
  name    = var.domain
  type    = "CNAME"
  content = var.cloudflare_cutover ? local.site_host : "c.storage.googleapis.com"
  proxied = var.cloudflare_cutover
  ttl     = var.cloudflare_cutover ? 1 : 120
}

# Redirects, scoped to these two hostnames so other proxied names in the zone
# (gw-listen-to-this) are unaffected:
#   1. Anything on the apex -> https://www, keeping the path and query string.
#   2. Plain-HTTP requests to www -> https://www.
#   3. www paths without a trailing slash or file extension -> path + "/".
#      Otherwise Cloud Storage answers /thing with a redirect to
#      http://www.../thing/index.html.
resource "cloudflare_ruleset" "redirects" {
  count = var.cloudflare_cutover ? 1 : 0

  zone_id = var.cloudflare_zone_id
  name    = "Site redirects"
  kind    = "zone"
  phase   = "http_request_dynamic_redirect"

  rules = [
    {
      ref         = "apex_to_www"
      description = "Redirect ${var.domain} to https://${local.site_host}"
      expression  = "(http.host eq \"${var.domain}\")"
      action      = "redirect"
      action_parameters = {
        from_value = {
          status_code = 301
          target_url = {
            expression = "concat(\"https://${local.site_host}\", http.request.uri.path)"
          }
          preserve_query_string = true
        }
      }
    },
    {
      ref         = "www_https"
      description = "Redirect http://${local.site_host} to HTTPS"
      expression  = "(http.host eq \"${local.site_host}\" and not ssl)"
      action      = "redirect"
      action_parameters = {
        from_value = {
          status_code = 301
          target_url = {
            expression = "concat(\"https://${local.site_host}\", http.request.uri.path)"
          }
          preserve_query_string = true
        }
      }
    },
    {
      ref         = "www_trailing_slash"
      description = "Add the trailing slash to ${local.site_host} directory paths"
      expression  = "(http.host eq \"${local.site_host}\" and not ends_with(http.request.uri.path, \"/\") and not http.request.uri.path contains \".\")"
      action      = "redirect"
      action_parameters = {
        from_value = {
          status_code = 301
          target_url = {
            expression = "concat(\"https://${local.site_host}\", http.request.uri.path, \"/\")"
          }
          preserve_query_string = true
        }
      }
    },
  ]
}

# Cloud Storage's website endpoint only speaks plain HTTP for custom
# hostnames, so Cloudflare must reach it over HTTP ("Flexible") for www only.
# The rest of the zone stays on "Full".
resource "cloudflare_ruleset" "config" {
  count = var.cloudflare_cutover ? 1 : 0

  zone_id = var.cloudflare_zone_id
  name    = "Site configuration"
  kind    = "zone"
  phase   = "http_config_settings"

  rules = [
    {
      ref         = "www_flexible_ssl"
      description = "Reach the Cloud Storage website endpoint over HTTP"
      expression  = "(http.host eq \"${local.site_host}\")"
      action      = "set_config"
      action_parameters = {
        ssl = "flexible"
      }
    },
  ]
}
