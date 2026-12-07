# WordPress security CI

This extension builds a disposable WordPress deployment and tests a security baseline in GitHub Actions on pushes, pull requests and manual runs. It does not change the original case study or LocalWP site.

## Add to your existing repository

1. Place `.github/workflows/wordpress-security.yml` at the repository root, alongside the root README. GitHub does not discover workflows nested inside `wordpress-security/` or `wordpress-security-lab/`.
2. Place `compose.yml` and `security-checks.php` inside a root `ci/` directory. Add this guide at the root if useful.
3. Commit with `Add WordPress security CI baseline`.
4. Open Actions, select **WordPress security CI**, and inspect the run triggered by the commit. A manual **Run workflow** is available after the workflow is on the default branch.
5. Download `wordpress-security-results-<run-id>` from the run's artifacts. Capture the job result and the report for your portfolio after a successful run.

No repository secrets are needed: the workflow generates disposable credentials, masks them and destroys the containers and volumes after testing. It uses read-only repository permissions and does not deploy to a live website.

On macOS, `.github` may be hidden in Finder. Press **Command + Shift + .** to show hidden items. Drag the `.github` and `ci` directories into GitHub's upload area, preserving their structure. Alternatively, create the workflow through **Add file → Create new file**, with the full name `.github/workflows/wordpress-security.yml`, and paste the workflow contents.

## Checks and failure conditions

| Check | Failure condition |
| --- | --- |
| WordPress core integrity | WP-CLI checksum verification fails |
| Editor capability boundary | Editor can create/promote users, install/activate plugins, manage options or edit users |
| Positive permission checks | Editor cannot edit pages or Administrator lacks expected management capabilities |
| File-edit hardening | Dashboard file editing is enabled |
| Diagnostic settings | Debug mode or visitor-visible error output is enabled |
| MFA component | Two Factor plugin is inactive |
| Administrative accounts | Disposable fixture has an unexpected Administrator count |
| Availability | Login endpoint fails to respond with the expected form |
| Negative control | Deliberately granting Editor `install_plugins` fails to produce the expected test failure, or the restored baseline fails |

The negative-control step temporarily grants a forbidden capability in the disposable instance, verifies that the test rejects it, removes the capability and reruns the passing baseline. Its expected FAIL line is evidence that detection works; that controlled failure does not make the overall run fail if handled as expected.

## What a passing run establishes

A pass verifies the supplied CI configuration and capability checks against a fresh containerized deployment. This repository currently documents a manually configured LocalWP environment, so the workflow provisions its own reproducible test fixture. It does not import your database, test the actual Mac site or prove production readiness.

MFA-plugin activation is checked; end-to-end TOTP enrolment/challenge tests are not implemented. The fixture uses loopback HTTP for availability checks, so it does not validate your local Keychain certificate or production TLS. This first workflow does not include CVE scanning, malware scanning or a general-purpose secret scanner.

Official WordPress/MariaDB image tags and the plugin install track upstream updates; they are not immutable pins. The reports record image and application/plugin information. A later release workflow should pin reviewed image digests and plugin versions for reproducible promotion.

The container environment uses Apache, MariaDB and PHP 8.3. Your LocalWP project used nginx, MySQL and PHP 8.2. This extension tests the specified application controls, not parity with every component of the local deployment.

## CI versus deployment

This is **security CI**, with retained test artifacts. It is not yet CD. Deployment requires a defined staging host, deployment method, credentials, backup/rollback approach and an approval policy. Do not describe publishing test reports as deploying WordPress.

## Validation status

YAML structure, workflow shell syntax and local file references were checked during preparation. Docker and PHP were unavailable in the preparation environment, so container execution and a successful GitHub Actions run have not yet been verified. Use the first Actions run to validate the integration; do not add a passing badge before it succeeds.

## Reference documentation

- https://hub.docker.com/_/wordpress
- https://developer.wordpress.org/cli/commands/core/verify-checksums/
- https://docs.github.com/en/actions/tutorials/store-and-share-data
