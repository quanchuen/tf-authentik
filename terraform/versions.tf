terraform {
  required_providers {
    authentik = {
      source = "goauthentik/authentik"
      version = "~> 2024.10.2"
    }
    cloudflare = {
      source  = "cloudflare/cloudflare"
      version = "~> 4.39.0"
    }
  }
}
