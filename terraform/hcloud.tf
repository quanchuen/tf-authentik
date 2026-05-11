variable "hcloud_token" {
  type = string
  sensitive = true
}

variable "home_ip_list" {
  type = list(string)
}

variable "ipa_host_name" {
  type = string
}

variable "admin_user" {
  type = string  
}

variable "admin_key" {
  type = string
}

provider "hcloud" {
  token = var.hcloud_token
}

resource "hcloud_ssh_key" "admin_ssh_key" {
  name = "admin sshKey"
  public_key = var.admin_key
}

resource "hcloud_network" "hcloud_westus_internal" {
  name     = "hcloud_hil_internal"
  ip_range = "10.232.1.0/24"
}

resource "hcloud_network_subnet" "hcloud_westus_internal_local" {
  network_id = hcloud_network.hcloud_westus_internal.id
  type = "cloud"
  network_zone = "us-west"
  ip_range = "10.232.1.128/25"
}

resource "hcloud_primary_ip" "ipa_auth4" {
  name = "auth_server_primary_ip4"
  type = "ipv4"
  datacenter = "hil-dc1"
  assignee_type = "server"
  labels = {
    "freeipa": true
    "authentik": true
  }
  auto_delete = false
}

resource "hcloud_primary_ip" "ipa_auth6" {
  name = "auth_server_primary_ip6"
  type = "ipv6"
  datacenter = "hil-dc1"
  assignee_type = "server"
  labels = {
    "freeipa": true
    "authentik": true
  }
  auto_delete = false
}

resource "hcloud_firewall" "acl_in_ipaauth"{
  name = "ACL-IN-IPAAUTH"
  rule {
    direction = "in"
    protocol = "icmp"
    source_ips = ["0.0.0.0/0", "::/0"]
  }
  rule {
    direction = "in"
    protocol = "tcp"
    port = "22"
    source_ips = var.home_ip_list
  }

  # freeipa and/or authentik
  rule {
    direction = "in"
    protocol = "tcp"
    port = "443"
    source_ips = var.home_ip_list
  }
  rule {
    direction = "in"
    protocol = "tcp"
    port = "636"
    source_ips = var.home_ip_list
  }

  rule {
    direction = "in"
    protocol = "udp"
    port = "53"
    source_ips = var.home_ip_list
  }
}

data "cloudinit_config" "init" {
  part {
    filename = "cloud-config.yaml"
    content_type = "text/cloud-config"
    content = templatefile(
      "${path.module}/cloud-init.yml",
      {
        hostname = var.ipa_host_name
        admin_user = var.admin_user
        admin_key = var.admin_key
      }
    )
  }
}

resource "hcloud_server_network" "hcloud_westus_internal" {
  server_id = hcloud_server.node1.id
  subnet_id = hcloud_network_subnet.hcloud_westus_internal_local.id
}

resource "hcloud_server" "node1" {
  name = "232n1"
  delete_protection = true
  rebuild_protection = true
  image = "rocky-9"
  server_type = "cpx21"
  user_data = data.cloudinit_config.init.rendered
  ssh_keys = [ hcloud_ssh_key.admin_ssh_key.id ]
  labels = {
    "freeipa": "true",
    "authentik": "true"
  }
  location = "hil"
  public_net {
    ipv4_enabled = true
    ipv4 = hcloud_primary_ip.ipa_auth4.id
    ipv6 = hcloud_primary_ip.ipa_auth6.id
  }
  firewall_ids = [hcloud_firewall.acl_in_ipaauth.id]
  backups = true
}

resource "hcloud_rdns" "ptr_primary" {
  primary_ip_id = hcloud_primary_ip.ipa_auth4.id
  ip_address = hcloud_primary_ip.ipa_auth4.ip_address
  dns_ptr    = var.ipa_host_name
}

