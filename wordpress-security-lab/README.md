# WordPress Security Hardening and Recovery Validation

**Afolashade Bademosi**  
**Status:** Completed · **Environment:** LocalWP / macOS · **Next phase:** Security CI/CD

Implemented and validated role-based access restrictions, administrator multi-factor authentication, HTTPS and backup restoration for a local WordPress deployment. The project includes recovery from an availability interruption during security-plugin setup and verification of authentication controls in the restored environment.

## Security objectives and outcomes

| Objective | Implementation | Validation result |
| --- | --- | --- |
| Restrict administrative access | Separate Administrator and Editor accounts | Editor login successful; direct access to user creation and plugin installation denied |
| Strengthen administrator authentication | Authenticator-based MFA using the Two Factor plugin | Invalid verification code rejected; valid-code authentication successful |
| Secure browser connections | HTTPS site URLs and local certificate trust configured through macOS Keychain Access | Secure browser access verified after certificate-trust remediation |
| Maintain recoverability | LocalWP export restored into a separate instance | Restored instance operational; MFA challenge and authenticated dashboard verified |
| Recover availability after a disruptive change | Wordfence disabled through plugin-directory renaming | Site access restored; dedicated MFA implementation completed |

## Deployment scope

| Component | Configuration |
| --- | --- |
| Platform | LocalWP on macOS |
| Application | WordPress 7.1.5, Sydney theme |
| Web server | nginx |
| Database | MySQL 8.4.0 |
| PHP | Original site later captured on 8.2.36; restored instance on 8.2.29 |
| Primary instance | `wordpress-security.local` |
| Recovery instance | `wordpress-security-restore.local` |
| Authentication | Two Factor plugin with authenticator app |
| Transport security | HTTPS with a locally trusted development certificate |

Version values reflect the captured deployment. Testing was confined to an owned local environment.

![LocalWP deployment configuration and trusted certificate](evidence/01-localwp-environment.webp)

## Access control validation

Configured separate administrative and editorial identities to restrict content-management activity to the required role. Validation included editor authentication, draft creation and direct requests to privileged administration endpoints.

WordPress denied the editor's request to create users:

> You need a higher level of permission. Sorry, you are not allowed to create users.

Plugin-installation access was also denied. These checks validated the permission boundary beyond the visibility of administration menus.

![Authenticated Editor session with content-management permissions](evidence/12-editor-dashboard.webp)

Account-list and original denial captures containing personal details are retained privately.

## Administrator authentication

Configured authenticator-based MFA through the Two Factor plugin. Authentication testing covered both rejection of an invalid code and successful access using a valid code.

![Invalid MFA verification code rejected](evidence/05-mfa-invalid-code.webp)

The restored deployment retained the MFA configuration. Requests to its administration area reached an authenticator challenge, and successful verification led to the administrator dashboard.

![MFA challenge on the restored instance](evidence/14-restored-mfa-challenge.webp)

## HTTPS and certificate-trust remediation

Resolved the browser's local certificate-trust warning by configuring the matching certificate in macOS Keychain Access. Updated the WordPress Address and Site Address to use HTTPS, then verified secure browser access.

![Certificate-trust warning before remediation](evidence/11-https-before-trust.webp)

![HTTPS URL configuration captured during implementation](evidence/07-https-addresses.webp)

The URL-settings capture is an intermediate state and retains the earlier Not Secure label. Certificate trust was subsequently resolved; the later browser captures show access without that warning. LocalWP also records the certificate as Trusted.

The implementation establishes HTTPS within the local development environment. Public deployment would require certificate issuance and trust appropriate to the production domain.

## Availability recovery during plugin setup

Wordfence installation and activation completed, but the subsequent licence-installation workflow stalled and the site returned a LocalWP 502 Request Error.

![Wordfence activation with licence registration incomplete](evidence/02-wordfence-setup.webp)

![502 error during the licence-installation workflow](evidence/03-localwp-502.webp)

Restored access by renaming the plugin directory to `wordfence-disable`. Wordfence remained disabled, and the authentication requirement was delivered using the Two Factor plugin.

![Plugin-directory rename used to disable Wordfence](evidence/04-wordfence-disabled.webp)

The available PHP logs contained Sydney warnings and an older database-shutdown error. They did not establish the cause of the 502. The documented outcome is successful service recovery; a specific Wordfence defect is not asserted.

## Backup restoration and application validation

Exported the primary instance and restored the archive into a separate LocalWP deployment. Resolved the import domain conflict by assigning `wordpress-security-restore.local`, preserving the original instance.

![LocalWP export configuration](evidence/08-backup-export.webp)

![Backup archive supplied to the import workflow](evidence/09-backup-import.webp)

Validated the restored deployment by starting both instances, accessing the restored administration endpoint, completing its MFA challenge and opening the administrator dashboard.

![Original and restored instances running independently](evidence/13-restored-site-running.webp)

![Authenticated administrator dashboard on the restored domain](evidence/15-restored-admin-dashboard.webp)

The backup archive and database contents are excluded from this repository.

## Project outcome

Completed the defined access-control, authentication, HTTPS and recovery objectives. Validation demonstrated restricted editor privileges, invalid-code rejection, successful administrator authentication and operational recovery into a separate instance.

**Security CI/CD is the next project phase and has not been implemented.** It will extend this deployment with automated checks in an isolated test environment.

The completed scope is control implementation and recovery validation. Broader vulnerability assessment, production readiness and additional observations are distinguished in the [technical notes](docs/verification-notes.md).

## Repository contents

| Path | Purpose |
| --- | --- |
| `README.md` | Scope, implementation and validated outcomes |
| `evidence/` | Configuration, access-control, authentication and recovery screenshots |
| `docs/verification-notes.md` | Technical observations and validation context |
| `docs/publishing-guide.md` | Publication instructions and portfolio description |
| `.gitignore` | Exclusions for credentials, databases and backup archives |

## References

- [WordPress security hardening](https://developer.wordpress.org/advanced-administration/security/hardening/)
- [Two Factor plugin](https://wordpress.org/plugins/two-factor/)
- [Wordfence licence installation](https://www.wordfence.com/help/api-key/)
