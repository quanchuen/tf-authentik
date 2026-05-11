variable "ipa_base_dn" {
  type = string
}

variable "authentik_ipa_password" {
  type = string
}

resource "authentik_source_ldap" "freeipa" {
  name = "ipa"
  slug = "ipa"


  server_uri = "ldaps://${var.ipa_host_name}"
  start_tls  = false

  bind_cn       = "uid=svc_authentik,cn=users,cn=accounts,${var.ipa_base_dn}"
  bind_password = var.authentik_ipa_password
  base_dn       = var.ipa_base_dn

  additional_user_dn  = "cn=users,cn=accounts"
  additional_group_dn = "cn=groups,cn=accounts"

  property_mappings = concat(
    data.authentik_property_mapping_source_ldap.user-property-mappings.ids,
    [
      authentik_property_mapping_source_ldap.freeipa-name-gecos.id,
  ])

  property_mappings_group = [data.authentik_property_mapping_source_ldap.group-property-mapping.id]

  user_object_filter     = "(objectClass=person)"
  group_object_filter    = "(objectClass=ipausergroup)"
  group_membership_field = "member"

  object_uniqueness_field = "ipaUniqueID"
}
