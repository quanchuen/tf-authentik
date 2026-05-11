variable "k8s_oidc_client_secret" {
  type      = string
  sensitive = true
}

resource "authentik_provider_oauth2" "k8s_oidc" {
  name               = "Homelab"
  authorization_flow = data.authentik_flow.default-authorization-flow.id
  invalidation_flow  = data.authentik_flow.default-invalidation-flow.id

  client_id     = "Homelab"
  client_secret = var.k8s_oidc_client_secret
  client_type   = "confidential"

  allowed_redirect_uris = [
    {
      matching_mode = "strict"
      url           = "http://localhost:8000"
    },
    {
      matching_mode = "strict"
      url           = "http://localhost:18000"
    },
  ]

  signing_key = data.authentik_certificate_key_pair.default.id
  sub_mode    = "user_email"

  access_token_validity  = "hours=24"
  refresh_token_validity = "days=30"

  include_claims_in_id_token = true
}

data "authentik_flow" "default-authorization-flow" {
  slug = "default-provider-authorization-implicit-consent"
}

data "authentik_flow" "default-invalidation-flow" {
  slug = "default-invalidation-flow"
}

data "authentik_certificate_key_pair" "default" {
  name = "authentik Self-signed Signed Certificate"
}

resource "authentik_application" "Homelab" {
  name              = "Homelab"
  slug              = "Homelab"
  protocol_provider = authentik_provider_oauth2.k8s_oidc.id

  open_in_new_tab = true
}

resource "authentik_property_mapping_provider_scope" "k8s-groups" {
  name       = "Homelab OAuth Mapping: groups"
  scope_name = "groups"
  expression = <<EOF
return {
  "groups": [group.name for group in user.ak_groups.all()]
}
EOF
}

resource "authentik_property_mapping_provider_scope" "k8s-username" {
  name       = "Homelab OAuth Mapping: preferred_username"
  scope_name = "preferred_username"
  expression = "return { 'preferred_username': user.username }"
}