# tf-authentik

Terraform configuration for setting up an FreeIPA server on Hetzner Cloud, and
write configuration into an existing Authentik deployment.

This is a sanitized copy of a real homelab module. It originally ran on HCP
Terraform (Terraform Cloud) with Gitlab CI.

You still have to provision the FreeIPA server following their 
[official guides](https://www.freeipa.org/page/Quick_Start_Guide).

Due to prices raise on 1 April 2026 from Hetzner Cloud, I moved the FreeIPA 
server to a local deployment. This is based on a snapshot of before its decommision.

## It creates

FreeIPA server:
- A Rocky Linux 9 server (cpx21: 3 cores 4 GB @ $12.09/mo, location `hil` / US-West) 
  with delete & rebuild protection and daily backups.
- Static primary IPv4 + IPv6 addresses, reverse DNS, an internal network/subnet.
- Firewall allows SSH (22), HTTPS (443), LDAPS (636) and DNS (53) only from `home_ip_list`.
- An SSH key for the admin user.
- `cloud-init` (`terraform/cloud-init.yml`) that sets the FQDN, enables the
  `idm:DL1` module and installs `ipa-server` / `ipa-server-dns` plus a
  passwordless-sudo admin user. **`ipa-server-install` itself is not run by
  cloud-init** — you finish the FreeIPA install by hand after first boot.

DNS (Cloudflare):
- A/AAAA records for ipa and ipa-ca.
- SRV records for _ldap, _ldaps, _kerberos(-master) over TCP/UDP,
  _kpasswd, and _ntp (pointed at `time.cloudflare.com`).
- TXT record _kerberos carrying the Kerberos realm.


Authentik configus:
- `authentik_source_ldap.freeipa` — an LDAP source named `ipa` against
  `ldaps://<ipa_host_name>`, binding as
  `uid=svc_authentik,cn=users,cn=accounts,<base_dn>`, with FreeIPA variant
  object filters (`objectClass=person` / `objectClass=ipausergroup`,
  `member` membership field, `ipaUniqueID` uniqueness).
- Source property mappings: a `gecos → name` mapping plus authentik's managed
  LDAP mappings (DN path, mail, uid, sn, givenName, group cn).
- A confidential OAuth2/OIDC provider + application `skh-a` (intended for
  Kubernetes OIDC login) with `groups` and `preferred_username` scope mappings.
- A few "simple" SAML property mappings (`emailAddress`, `userName`, `userType`,
  `groups`) kept around as examples.


## Usage

Follow the Authentik's official guide for 
[FreeIPA](https://docs.goauthentik.io/users-sources/sources/directory-sync/freeipa/)
to setup the svc_authentik account in FreeIPA and configure LDAP Source in Authentik

and setup following variables in HCP terraform:

| Variable | Type | Notes |
|---|---|---|
| `hcloud_token` | string (sensitive) | Hetzner Cloud API token |
| `home_ip_list` | list(string) | CIDRs allowed through the firewall (SSH/443/636/53) |
| `ipa_host_name` | string | FQDN of the FreeIPA host (e.g. `ipa.example.com`) |
| `admin_user` | string | Admin Linux user created by cloud-init |
| `admin_key` | string | SSH public key for `admin_user` |
| `cloudflare_api_token` | string | Cloudflare API token |
| `cloudflare_zone_id` | string | Zone the DNS records are created in |
| `krb_realm` | string | Kerberos realm (used in the `_kerberos` TXT record) |
| `authentik_host` | string | authentik base URL |
| `authentik_token` | string | authentik API token |
| `ipa_base_dn` | string | LDAP base DN (e.g. `dc=example,dc=com`) |
| `authentik_ipa_password` | string | Password for the `svc_authentik` bind account |
| `k8s_oidc_client_secret` | string (sensitive) | Client secret for the `skh-a` OIDC provider |

