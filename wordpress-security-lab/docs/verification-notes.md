# Technical notes

## Completed scope

The project covers administrator/editor separation, permission testing, authenticator MFA, local HTTPS trust, recovery from a plugin-related interruption and backup restoration. The project owner confirmed completion. Later screenshots show the editor session, both sites running, the restored-site MFA challenge and its authenticated dashboard. CI/CD remains planned.

## Reading the evidence

- The certificate warning and Not Secure settings screenshot show intermediate stages, before trust was resolved through Keychain Access.
- The restored MFA URL includes LocalWP's `localwp_auto_login=1`. In this captured flow it still reached an authenticator challenge. The subsequent screenshot shows dashboard access. This is not a claim that every LocalWP one-click-admin configuration enforces MFA.
- The original site later shows PHP 8.2.36; the restored copy shows 8.2.29. A successful restore does not establish that software versions are current.
- The editor dashboard displays Sydney PHP warnings. The screenshot demonstrates editor access; it does not demonstrate remediation of those warnings. A local filesystem path remains visible in that original image.
- The restored dashboard's Site Health panel reports an unspecified critical issue and five items. Their cause is outside this case study; successful restoration is not a clean Site Health assessment.

## Additional observations

An earlier profile screenshot showed zero unused recovery codes. Administrator MFA sign-in was completed; recovery-code generation, secure storage and one-time-use testing are not claimed. Email fallback delivery and MFA enforcement for every account were not demonstrated.

The 502 interruption was resolved by disabling Wordfence, but a definitive root cause was not established. No completed Wordfence firewall or malware-scanning deployment is claimed.

Broader update compliance, security headers, forced redirects, recurring backup scheduling and measured RTO/RPO are outside this lab's scope, rather than outstanding deliverables within it.

## Public evidence handling

Account/profile screenshots showing email addresses, and all website archives, databases, licence keys, private keys and authentication secrets are excluded. Selected original images retain lab domains and usernames. The editor screenshot includes a local path from its diagnostic warnings; review that detail before publishing if it should remain private.
