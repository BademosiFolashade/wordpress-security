# WordPress Security Lab

## Access control, administrator MFA, HTTPS and recovery

**By Afolashade Bademosi** · Personal lab · LocalWP on macOS

I built a local WordPress website to test how access controls, stronger authentication, encrypted connections and backup recovery work together. I created separate administrator and editor accounts, tested access to privileged functions, configured authenticator-based MFA, changed the site addresses to HTTPS, and practised exporting and importing the website.

The project also included troubleshooting a site outage during Wordfence setup. I restored access by disabling the plugin and continued with a dedicated Two Factor plugin. The exact cause of the outage remains unconfirmed.

This repository documents the work and its evidence. It contains no website backup, database, credentials or production customer data.

## The problem I set out to address

A content editor should be able to work on pages without receiving administrator privileges. An administrator should need more than a password to sign in. Login traffic should use HTTPS, and a website should have a recovery path when a change causes a problem.

I used a site I controlled to implement these controls and test their behaviour. This was a focused configuration and recovery lab; a full penetration test and automated vulnerability assessment were outside the completed scope.

## Lab environment

| Component | Recorded configuration |
| --- | --- |
| Platform | LocalWP on macOS |
| Domain | `wordpress-security.local` |
| WordPress | 7.1.5 in the environment screenshot |
| Web server | nginx |
| PHP | Earlier capture: 8.2.29; later capture: 8.2.36 |
| Database | MySQL 8.4.0 |
| Theme | Sydney |
| MFA | Two Factor plugin; authenticator app |
| TLS | Local development certificate |

These versions describe the captured environment; they are not a current minimum-version standard.

![LocalWP environment showing the site configuration and certificate marked Trusted](evidence/01-localwp-environment.webp)

The environment screenshot shows LocalWP's **one-click admin enabled**. For authentication verification I used the standard login form. One-click admin should be disabled when repeating those tests so it does not provide an alternative entry path.

## 1. Separate content editing from administration

I created an Editor account alongside the Administrator account. I used the editor session to work on a draft page, then attempted direct access to privileged administration URLs, including user creation and plugin installation.

The captured user-creation test returned:

> You need a higher level of permission. Sorry, you are not allowed to create users.

This demonstrated that directly entering the URL did not grant the editor permission to create users. The account-list and denial screenshots were reviewed but are excluded from this public package because they expose email addresses or a personal filesystem path. Plugin-install denial and draft creation were recorded during the exercise; dedicated public screenshots for those steps remain to be added.

**What I learned:** assigning a role is only the setup step. Testing a privileged action from the lower-privilege session demonstrates the boundary.

## 2. Recover from a problem during security-plugin setup

I installed and activated Wordfence. During the licence-installation workflow, the dashboard stalled and a LocalWP 502 Request Error appeared. Renaming the plugin folder to `wordfence-disable` restored access, as recorded during the exercise.

![Wordfence activated with licence setup still incomplete](evidence/02-wordfence-setup.webp)

![LocalWP 502 Request Error captured during troubleshooting](evidence/03-localwp-502.webp)

![Wordfence plugin directory renamed to disable it](evidence/04-wordfence-disabled.webp)

The supplied PHP logs contained Sydney theme warnings and an older database-shutdown error. They did not establish the cause of the 502. Disabling Wordfence was a successful recovery action, not proof of a particular Wordfence defect or vulnerability.

I left Wordfence disabled and used the Two Factor plugin to complete the authentication work. I do not claim a completed Wordfence firewall deployment or malware scan.

## 3. Add and test administrator MFA

I configured an authenticator app for the administrator account using the Two Factor plugin. At the login challenge I submitted an invalid verification code and confirmed that it was rejected. I subsequently reported completing the login test with a valid code; a separate screenshot proving that full successful sequence is not included here.

![Authenticator challenge rejecting an invalid verification code](evidence/05-mfa-invalid-code.webp)

![Available MFA providers in Two Factor settings](evidence/06-mfa-providers.webp)

The provider-settings screen shows available methods; it does not prove enrolment or enforcement for every user. The administrator profile screenshot showed an authenticator configured and email enabled. It also showed **zero unused recovery codes**, even when the recovery-code option was selected. Generation, secure storage and testing of recovery codes therefore remain an open item. Email fallback delivery was not demonstrated.

**What I learned:** enabling a setting and testing its behaviour are different pieces of evidence. An invalid-code test is useful evidence that password authentication alone did not complete this login attempt.

## 4. Configure HTTPS for the local site

I worked through a local certificate-trust issue and changed both the WordPress Address and Site Address to `https://wordpress-security.local`. Saving these changes returned me to the login page. I reported that the resulting connection was secure.

![Earlier browser certificate-trust warning](evidence/11-https-before-trust.webp)

![Both WordPress site addresses configured with HTTPS](evidence/07-https-addresses.webp)

The LocalWP environment screenshot marks the certificate **Trusted**. The settings screenshot above still shows **Not Secure** in the browser toolbar, so it records the configuration step rather than final browser validation. A final connection-details screenshot is still needed to independently demonstrate the reported result. HTTP-to-HTTPS redirects, mixed content and security headers are not claimed as tested.

This uses local development trust on my Mac. It does not demonstrate a publicly trusted production certificate.

## 5. Export and restore the site

I exported the website through LocalWP and started importing the resulting ZIP as a separate site. The initial import encountered an existing-domain conflict. The recovery workflow used a different site name and domain, `wordpress-security-restore.local`, to preserve the original site.

![LocalWP export workflow](evidence/08-backup-export.webp)

![Exported ZIP being supplied to the LocalWP import workflow](evidence/09-backup-import.webp)

![Original site and a separate restore site listed in LocalWP; PHP 8.2.36 on the selected original site](evidence/10-localwp-restore-listed.webp)

I reported completing the backup/restore exercise. The screenshots show export/import and the separately listed restore site. The restore site is stopped in the later LocalWP capture; its working homepage and authenticated dashboard are not pictured. Those final verification images remain to be added. No recovery-time or recovery-point target was measured.

The website backup stays private because it includes application configuration and database contents.

## Results and remaining evidence

| Area | Result recorded in the exercise | Evidence limit |
| --- | --- | --- |
| Roles | Separate Administrator and Editor accounts; editor user creation denied | Account and denial images reviewed but omitted for privacy |
| MFA | Authenticator configured; invalid code rejected | Negative test included; successful sequence and recovery-code test not captured here |
| Availability | Access restored after Wordfence was disabled | Root cause of the 502 unconfirmed |
| HTTPS | HTTPS addresses configured; secure connection reported | Final browser connection-details evidence missing |
| Recovery | Export/import exercise reported complete | Restored-site validation screenshots missing |

## Lessons and follow-up

The most useful part of the project was verifying specific actions rather than relying on a plugin's installation message. I also learned to preserve a working site, isolate a problematic change and distinguish a recovery action from a confirmed root cause.

Remaining work is tracked in [verification notes](docs/verification-notes.md). It includes recovery codes, disabling one-click admin for repeat authentication tests, final HTTPS and restore evidence, Sydney warning remediation, and a documented update review.

A future extension is a GitHub Actions security CI workflow using a separate test environment. **No CI/CD pipeline has been implemented in this repository.**

## Repository contents

| Path | Purpose |
| --- | --- |
| `README.md` | Case study and results |
| `evidence/` | Selected original screenshots without visible email addresses or personal filesystem paths |
| `docs/verification-notes.md` | Evidence gaps and repeat-test steps |
| `docs/publishing-guide.md` | GitHub publication and portfolio text |
| `.gitignore` | Exclusions for common secrets, databases and backups |

## Reference documentation

- [WordPress security hardening](https://developer.wordpress.org/advanced-administration/security/hardening/)
- [Two Factor plugin](https://wordpress.org/plugins/two-factor/)
- [Wordfence licence installation](https://www.wordfence.com/help/api-key/)

All activity described here relates to my own local lab.
