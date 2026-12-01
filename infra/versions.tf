terraform {
  required_version = ">= 1.13.0"

  # Created once by hand (see README.md): versioned, private, in the US.
  backend "gcs" {
    bucket = "silent-bird-337-tofu-state"
    prefix = "idontfixcomputers"
  }

  required_providers {
    google = {
      source  = "hashicorp/google"
      version = "~> 8.12"
    }
    cloudflare = {
      source  = "cloudflare/cloudflare"
      version = "~> 5.29"
    }
  }
}

provider "google" {
  project = var.project_id
}

# Reads CLOUDFLARE_API_TOKEN from the environment (infra/mise.local.toml).
provider "cloudflare" {}
