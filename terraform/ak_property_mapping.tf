resource "authentik_property_mapping_provider_saml" "saml-simple-email" {
  name       = "Simple SAML Mapping: emailAddress"
  saml_name  = "emailAddress"
  expression = "return user.email"
}

resource "authentik_property_mapping_provider_saml" "saml-simple-userName" {
  name       = "Simple SAML Mapping: userName"
  saml_name  = "userName"
  expression = "return user.username"
}

resource "authentik_property_mapping_provider_saml" "saml-simple-userType" {
  name       = "Simple SAML Mapping: userType"
  saml_name  = "userType"
  expression = "return user.type"
}

resource "authentik_property_mapping_provider_saml" "saml-simple-groups" {
  name       = "Simple SAML Mapping: groups"
  saml_name  = "groups"
  expression = <<EOF
for group in request.user.ak_groups.all():
    yield group.name
EOF
}

resource "authentik_property_mapping_source_ldap" "freeipa-name-gecos" {
  name       = "FreeIPA Style LDAP Mapping: Name"
  expression = <<EOF
return { "attributes": {"name": ldap.get('gecos') }}
EOF
}

/* 
GET the managed name at:
api/v3/propertymappings/all/?ordering=name&page=1&page_size=20&search=ldap

look for "managed" key
*/

data "authentik_property_mapping_source_ldap" "user-property-mappings" {
  managed_list = [
    "goauthentik.io/sources/ldap/default-dn-path",
    "goauthentik.io/sources/ldap/default-mail",
    "goauthentik.io/sources/ldap/openldap-uid",
    "goauthentik.io/sources/ldap/ms-sn",
    "goauthentik.io/sources/ldap/ms-givenName"
  ]
}

data "authentik_property_mapping_source_ldap" "group-property-mapping" {
  managed = "goauthentik.io/sources/ldap/openldap-cn"
}
