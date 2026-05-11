variable "authentik_token" {
  type    = string
  default = ""
}

variable "authentik_host" {
  type    = string
  default = ""
}
provider "authentik" {
  url   = var.authentik_host
  token = var.authentik_token
  # headers {
  #   X-my-header = "foo"
  # }
}
