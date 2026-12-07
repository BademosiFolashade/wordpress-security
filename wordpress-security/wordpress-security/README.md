# WordPress Security Lab

## Access control, administrator MFA, HTTPS and backup recovery

**Afolashade Bademosi** · LocalWP on macOS · **Status: completed lab; CI/CD planned**

I built and secured a local WordPress website, separated content editing from administration, tested access restrictions, added authenticator-based MFA, resolved a certificate-trust issue and restored the website from backup into a separate working environment.

The project also tested my troubleshooting process. During Wordfence licence setup, the site became unavailable with a 502 error. I restored access by disabling the plugin and completed MFA using the Two Factor plugin.

This repository contains the case study and selected screenshots. Website backups, database exports, passwords, licence keys and authentication secrets stay private.

## Why I built this

I wanted to demonstrate practical controls for three website administration concerns: preventing unnecessary administrator access, protecting sign-in and recovering from a disruptive change. I implemented and tested these controls on a local site I owned.

## Environment

| Component | Lab configuration |
| --- | --- |
| Platform | LocalWP on macOS |
| Original site | `wordpress-security.local` |
| Restored site | `wordpress-security-restore.local` |
| WordPress | 7.1.5 in the captured environment |
| Web server / database | nginx / MySQL 8.4.0 |
| PHP | Original site later captured on 8.2.36; restored copy captured on 8.2.29 |
| Theme | Sydney |
| Authentication | Two Factor plugin with an authenticator app |
| HTTPS | Local certificate trusted through macOS Keychain Access |

![LocalWP environment showing the local certificate marked Trusted](evidence/01-localwp-environment.webp)

Versions above describe the captured lab rather than a recommended production baseline.

## 1. Separate content editing from administration

I created separate Administrator and Editor accounts. I signed in as the editor, created a draft page and tested direct access to user creation and plugin installation. The privileged actions were denied.

The user-creation request returned:

> You need a higher level of permission. Sorry, you are not allowed to create users.

![Editor session with content-management menus and no Users or Plugins administration menu](evidence/12-editor-dashboard.webp)

The dashboard shows the editor workspace. Testing direct URLs confirmed the restriction went beyond hiding menu items. The account list and original denial images were reviewed but omitted from this public package because of personal details.

**Result:** content editing and privileged administration were separated and tested.

## 2. Recover from a security-plugin setup problem

Wordfence installed and activated successfully. When I used the email link to install its licence, requests stalled and LocalWP displayed a 502 Request Error.

![Wordfence activated with licence setup incomplete](evidence/02-wordfence-setup.webp)

![502 error encountered during setup](evidence/03-localwp-502.webp)

I renamed its plugin folder to `wordfence-disable`. Site access returned, and I continued the authentication work using the dedicated Two Factor plugin.

![Renamed Wordfence directory used to disable the plugin](evidence/04-wordfence-disabled.webp)

The PHP logs contained Sydney warnings and an older database-shutdown error; they did not establish the exact cause of the 502. Disabling Wordfence resolved the interruption, but did not prove a specific Wordfence defect.

**Result:** availability recovered and security configuration continued with an alternative plugin.

## 3. Configure and test administrator MFA

I configured an authenticator app for the administrator account. I submitted an invalid verification code, confirmed rejection, then completed authentication with a valid code.

![Invalid verification code rejected](evidence/05-mfa-invalid-code.webp)

![Authentication providers in the Two Factor plugin](evidence/06-mfa-providers.webp)

The restored site retained MFA: opening its administration area led to the authenticator challenge, followed by successful dashboard access.

![Authenticator challenge on the restored domain](evidence/14-restored-mfa-challenge.webp)

**Result:** administrator MFA was configured and tested, including invalid-code rejection and authentication on the restored copy.

## 4. Resolve HTTPS certificate trust

The local domain initially produced a certificate warning. I opened the matching certificate in **macOS Keychain Access** and configured trust for the local site. I also changed both the WordPress Address and Site Address to `https://wordpress-security.local`.

![Earlier certificate warning before the trust fix](evidence/11-https-before-trust.webp)

![HTTPS addresses during configuration, before final trust verification](evidence/07-https-addresses.webp)

The settings image is an intermediate capture; it still says Not Secure. After applying the Keychain trust change, secure site access and login worked. LocalWP shows the certificate as Trusted, and the later editor and restored-site browser captures no longer show the earlier warning label.

**Result:** HTTPS and certificate trust were configured for the local development environment. This local trust configuration is distinct from obtaining a publicly trusted certificate for a production domain.

## 5. Back up and verify restoration

I exported the website through LocalWP and imported the ZIP as a separate site. When the original domain was already taken, I used a different name and domain: `wordpress-security-restore.local`.

![Exporting the website](evidence/08-backup-export.webp)

![Supplying the ZIP to the import workflow](evidence/09-backup-import.webp)

I started the restored copy while preserving the original. The screenshot below shows both sites running, the restore selected and its own certificate marked Trusted.

![Separate restored site running alongside the original](evidence/13-restored-site-running.webp)

I accessed the restored site, completed its authenticator challenge and reached the administrator dashboard.

![Authenticated dashboard on wordpress-security-restore.local](evidence/15-restored-admin-dashboard.webp)

**Result:** the website was restored into a separate working instance with administrator access and MFA retained. The real backup archive remains private.

## Completed results

| Area | Completed outcome |
| --- | --- |
| Roles | Separate Administrator and Editor accounts; editor login tested; privileged user creation and plugin installation denied |
| MFA | Authenticator configured; invalid code rejected; successful authentication completed; MFA retained after restore |
| Availability | Access restored after disabling Wordfence following the 502 error |
| HTTPS | Local certificate trusted through Keychain Access; HTTPS addresses configured and secure access confirmed |
| Recovery | Website exported and restored separately; restored instance started and authenticated dashboard accessed |

## What I learned

Security settings need functional checks. I tested privileged actions from the editor session, rejection at the MFA challenge and access to the restored website. I also learned to isolate a disruptive change and distinguish a successful recovery action from a proven root cause.

The certificate issue showed why changing a URL to HTTPS and establishing browser trust are separate steps. The recovery exercise demonstrated why exporting a ZIP should be followed by importing it and accessing the restored application.

## Scope and next extension

The access-control, authentication, HTTPS and backup-recovery lab is complete. **CI/CD is the planned next extension:** a separate test environment and a GitHub Actions workflow for automated security checks.

This is a focused local security project, not a claim of a complete penetration test or production-readiness assessment. Technical observations visible in the captures are documented in [technical notes](docs/verification-notes.md).

## Repository contents

| Path | Contents |
| --- | --- |
| `README.md` | Case study, implementation and results |
| `evidence/` | Selected screenshots, including intermediate troubleshooting and final restore evidence |
| `docs/verification-notes.md` | Technical context and observations |
| `docs/publishing-guide.md` | GitHub publication and portfolio text |
| `.gitignore` | Common credential, database and backup exclusions |

## References

- [WordPress security hardening](https://developer.wordpress.org/advanced-administration/security/hardening/)
- [Two Factor plugin](https://wordpress.org/plugins/two-factor/)
- [Wordfence licence setup](https://www.wordfence.com/help/api-key/)

All activity was performed in my own local lab.
