# WordPress continuous delivery to Docker staging

## Deployment model

GitHub Actions builds a versioned must-use hardening plugin, installs that exact file in the temporary CI site, runs the existing baseline tests plus release checks, and publishes the tested file with commit metadata and a checksum. After the run succeeds, the project owner explicitly approves its run ID from the Mac. A local script downloads that artifact and automatically deploys and verifies it on a persistent Docker staging site.

This is **continuous delivery with manual promotion**, not unattended continuous deployment. GitHub does not connect to the Mac or run a self-hosted Actions runner there. No firewall port forwarding, public URL, company service or paid hosting is required.

The deployable unit is a small PHP must-use plugin. It disables dashboard file editing and adds `X-Content-Type-Options: nosniff` and `Referrer-Policy: strict-origin-when-cross-origin` to WordPress front-end responses. A staging-only `X-WP-Lab-Release` header identifies the deployed commit. This is a plugin release, not a migration of your LocalWP site or a complete WordPress/container release.

## Files and repository layout

This package matches your existing layout: root workflow, inner `wordpress-security/ci` folder. Copy the package contents into your cloned repository. Replace the workflow and the two CI files; add `deploy` and `staging`. Keep the case-study README, docs and evidence.

| Repository path | Purpose |
| --- | --- |
| `.github/workflows/wordpress-security.yml` | Existing CI extended to test and publish a release |
| `wordpress-security/ci/compose.yml` | Corrected WP-CLI entrypoint |
| `wordpress-security/ci/security-checks.php` | Existing checks plus hardening-plugin assertions |
| `wordpress-security/deploy/wp-security-hardening.php` | Version-controlled deployment source |
| `staging/compose.yml` | Persistent staging containers on loopback port 8090 |
| `staging/bootstrap.sh` | Generate private credentials and initialize staging |
| `staging/deploy.sh` | Approve, verify, deploy, health-check and roll back a release |
| `staging/.gitignore` | Exclude credentials and local deployment state |

## 1. Clone and open in VS Code

Docker Desktop must be running. Prerequisites: Git, Docker Compose, GitHub CLI and Python 3. If `gh auth status` says you are not signed in, use `gh auth login` and complete its browser flow; do not paste access tokens into chat.

```bash
gh auth status
docker info
python3 --version
```

If you do not already have a local clone:

```bash
mkdir -p ~/Projects
cd ~/Projects
gh repo clone BademosiFolashade/wordpress-security
cd wordpress-security
```

Open that repository folder in VS Code. If already cloned, use that existing directory and pull current changes first. Do not create a nested duplicate clone.

## 2. Apply and push the extension

Copy this package's contents into the repository, preserving directory structure and including hidden files. On macOS, Command + Shift + period shows hidden items in Finder. In VS Code Source Control, review the file changes before committing. Credentials must never appear in the diff.

```bash
git status --short
git add .github/workflows/wordpress-security.yml wordpress-security/ci/compose.yml wordpress-security/ci/security-checks.php wordpress-security/deploy staging CD-SETUP.md
git commit -m "Add tested hardening release and Docker staging delivery"
git push
```

Inspect the new Actions run. It must pass before deployment. It should contain the report artifact and an additional artifact named `wp-hardening-<40-character-commit>`.

## 3. Initialize separate staging

From the repository root:

```bash
bash staging/bootstrap.sh
```

Open `http://localhost:8090`. This is a new Docker WordPress instance, separate from `wordpress-security.local`. The staging admin is `stage-admin`; its generated password is saved in `staging/.env`. Open that file privately in VS Code if needed. Never upload or screenshot its contents. The Two Factor plugin is activated, but authenticator enrolment for this new staging admin is separate from the LocalWP account.

Port 8090 is bound only to loopback. This staging instance uses HTTP and is not evidence of public HTTPS deployment. Keep Docker Desktop running. To stop staging without deleting its data:

```bash
docker compose --env-file staging/.env -f staging/compose.yml stop
```

## 4. Promote a successful release

Find the new Actions run ID in its URL, or list runs:

```bash
gh run list --repo BademosiFolashade/wordpress-security --workflow wordpress-security.yml --branch main --limit 5
```

Replace `RUN_ID` with the numeric ID of the successful run created after adding this extension. The earlier baseline-only run does not contain a release artifact.

```bash
bash staging/deploy.sh RUN_ID
```

The script accepts only a successful push/manual run on `main` from the expected repository and workflow. It verifies the commit and file checksum, saves the previous plugin if present, lints the candidate, installs it atomically and checks homepage status and all three release headers. On a deployment or post-deployment failure it restores the previous plugin state and checks availability. A failed promotion returns a nonzero exit code.

Local evidence is stored under `staging/.state/` and ignored by Git. Docker volumes retain the website/database; the deployment script changes only its owned plugin file. The saved previous plugin supports plugin rollback, not full database disaster recovery. If rollback reports a failure, investigate before another deployment.

## 5. Exercise rollback

After one successful deployment, make a small reviewed change to the plugin, commit and push, then wait for that new run to pass. Deploy the new run with deliberate failure simulation:

```bash
bash staging/deploy.sh NEW_RUN_ID --simulate-failure
```

Expect a nonzero result and `ROLLED BACK` message. The previous plugin checksum is verified after restoration, and the homepage is checked. Then deploy the same new run normally to complete the release.

## Portfolio evidence

1. Plugin source and workflow in VS Code, with no credentials visible.
2. Successful CI including release-header checks and the tested artifact.
3. Mac terminal showing approved commit/checksum, deployment result and release headers.
4. Staging page at localhost:8090.
5. Deliberate failed promotion followed by verified rollback.

Accurate portfolio wording after successful execution: **Implemented continuous delivery of a versioned WordPress hardening plugin, with GitHub Actions validation, manual promotion to Docker staging, checksum verification, post-deployment checks and automatic plugin rollback.**

## Validation and boundaries

During preparation, YAML and shell syntax and mocked promotion/rollback flows are checked where available. Live Docker and GitHub execution must still be completed on your Mac and in your repository before calling CD implemented. The source plugin's PHP and HTTP behaviour are checked by the new CI run.

Upstream image tags and the MFA plugin track current upstream releases; they are not immutable dependency pins. CI and staging use the same image tags but may resolve different digests over time. The exact promoted artifact is the hardening PHP file, not the entire runtime. Checksums check consistency against the downloaded manifest, not independent cryptographic provenance. Trust relies on control of the source repository and successful expected workflow.

References: https://developer.wordpress.org/advanced-administration/plugins/mu-plugins/ · https://cli.github.com/manual/gh_run_download · https://developer.wordpress.org/reference/hooks/wp_headers/
