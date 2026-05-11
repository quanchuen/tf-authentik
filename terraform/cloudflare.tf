variable "cloudflare_api_token" {
  type = string
}

variable "cloudflare_zone_id" {
  type = string
}

variable "krb_realm" {
  type = string
}

provider "cloudflare" {
  api_token = var.cloudflare_api_token
}

resource "cloudflare_record" "ipa_a" {
  zone_id = var.cloudflare_zone_id
  name    = "ipa"
  type    = "A"
  content = hcloud_primary_ip.ipa_auth4.ip_address
}

resource "cloudflare_record" "ipa_aaaa" {
  zone_id = var.cloudflare_zone_id
  name    = "ipa"
  type    = "AAAA"
  content = hcloud_primary_ip.ipa_auth6.ip_address
}

resource "cloudflare_record" "ipa_ca_a" {
  zone_id = var.cloudflare_zone_id
  name    = "ipa-ca"
  type    = "A"
  content = hcloud_primary_ip.ipa_auth4.ip_address
}

resource "cloudflare_record" "ipa_ca_aaaa" {
  zone_id = var.cloudflare_zone_id
  name    = "ipa-ca"
  type    = "AAAA"
  content = hcloud_primary_ip.ipa_auth6.ip_address
}

resource "cloudflare_record" "_ldap_tcp" {
  zone_id = var.cloudflare_zone_id
  name    = "_ldap._tcp"
  type    = "SRV"

  data {
    priority = 0
    weight   = 100
    port     = 389
    target   = var.ipa_host_name
  }
}

resource "cloudflare_record" "_ldaps_tcp" {
  zone_id = var.cloudflare_zone_id
  name    = "_ldaps._tcp"
  type    = "SRV"

  data {
    priority = 0
    weight   = 100
    port     = 636
    target   = var.ipa_host_name
  }
}

resource "cloudflare_record" "_kerberos_txt" {
  zone_id = var.cloudflare_zone_id
  name    = "_kerberos"
  type    = "TXT"
  content = var.krb_realm
}

resource "cloudflare_record" "_kerberos_tcp" {
  zone_id = var.cloudflare_zone_id
  name    = "_kerberos._tcp"
  type    = "SRV"

  data {
    priority = 0
    weight   = 100
    port     = 88
    target   = var.ipa_host_name
  }
}

resource "cloudflare_record" "_kerberos_udp" {
  zone_id = var.cloudflare_zone_id
  name    = "_kerberos._udp"
  type    = "SRV"

  data {
    priority = 0
    weight   = 100
    port     = 88
    target   = var.ipa_host_name
  }
}

resource "cloudflare_record" "_kerberos-master_tcp" {
  zone_id = var.cloudflare_zone_id
  name    = "_kerberos-master._tcp"
  type    = "SRV"

  data {
    priority = 0
    weight   = 100
    port     = 88
    target   = var.ipa_host_name
  }
}

resource "cloudflare_record" "_kerberos-master_udp" {
  zone_id = var.cloudflare_zone_id
  name    = "_kerberos-master._udp"
  type    = "SRV"

  data {
    priority = 0
    weight   = 100
    port     = 88
    target   = var.ipa_host_name
  }
}

resource "cloudflare_record" "_ntp_udp" {
  zone_id = var.cloudflare_zone_id
  name    = "_ntp._udp"
  type    = "SRV"

  data {
    priority = 0
    weight   = 100
    port     = 123
    target   = "time.cloudflare.com"
  }
}

resource "cloudflare_record" "_kpasswd_tcp" {
  zone_id = var.cloudflare_zone_id
  name    = "_kpasswd._tcp"
  type    = "SRV"

  data {
    priority = 0
    weight   = 100
    port     = 464
    target   = var.ipa_host_name
  }
}

resource "cloudflare_record" "_kpasswd_udp" {
  zone_id = var.cloudflare_zone_id
  name    = "_kpasswd._udp"
  type    = "SRV"

  data {
    priority = 0
    weight   = 100
    port     = 464
    target   = var.ipa_host_name
  }
}

