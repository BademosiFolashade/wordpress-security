# Verification notes

The case study distinguishes screenshots, reported outcomes and unverified items. It can be published with these limits visible; remaining items must not be described as completed until verified.

## Evidence to strengthen

1. **MFA:** turn off LocalWP one-click admin. Keep an existing admin session open and test normal password login in a private browser window. Capture the challenge, invalid-code rejection and dashboard after a correct code. Generate recovery codes, store privately, test one and verify its one-time behaviour. Never capture codes or QR secrets in public evidence.
2. **Roles:** capture the account roles with email addresses out of view, editor draft creation and direct plugin-install/user-creation denials. The supplied user-creation denial is valid access-control evidence, but it also displays Sydney warnings and a personal path.
3. **HTTPS:** capture the browser connection details for the actual HTTPS homepage and dashboard after saving settings. Do not describe the existing settings screenshot, which says Not Secure, as successful connection verification. Record redirect and mixed-content tests separately if performed.
4. **Recovery:** capture the distinct restored domain, recovered saved content and authenticated dashboard. Record actual restore date and observations; do not infer them from the export/import screens. Keep original and restored sites separate.
5. **Maintenance:** record installed core, plugin, theme and PHP versions and any actual updates. Investigate the Sydney warnings and prevent visitor-visible debug output while retaining private diagnostic logs. Do not mark this remediated based on Xdebug being off; Xdebug and PHP warning display are separate settings.

## Screenshots intentionally excluded

Account-list, user-profile and user-creation images expose email addresses. Permission-denial and later dashboard images expose a personal filesystem path through PHP warnings. Retain originals privately; replace with clean screenshots or explicitly redacted copies before public upload. The Wordfence pricing screen adds little implementation evidence and is omitted.

## Scope limits

No complete vulnerability scan, firewall effectiveness test, brute-force protection test, public deployment, recurring backup schedule, automated security pipeline or measured RTO/RPO is demonstrated. Lockora was considered but not evidenced as implemented.
