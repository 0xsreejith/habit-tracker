# Dependabot Setup & Developer Guide

Gridly uses [GitHub Dependabot](https://docs.github.com/en/code-security/tutorials/secure-your-dependencies/dependabot-quickstart) to keep dependencies secure and up to date automatically. This document explains **why** it is configured and **how** it works in this repository.

---

## Why Dependabot?

Even though Gridly is a hobby project, it follows production engineering practices:

- **Security:** Detects known vulnerabilities (CVEs) in project dependencies and opens pull requests to patch them quickly.
- **Freshness without manual effort:** Automatically checks for newer versions of Flutter/Dart packages, Android Gradle dependencies, and GitHub Actions so updates happen in small, reviewable PRs rather than risky big-bang upgrades.
- **CI-verified updates:** Every Dependabot PR targeting `main` automatically runs the CI checks in [`.github/workflows/build-apk.yml`](../.github/workflows/build-apk.yml) (`dart format`, `flutter analyze`, and `flutter test`) before merging.

---

## How It Is Configured

### 1. Version Updates ([`.github/dependabot.yml`](../.github/dependabot.yml))

Dependabot version updates are configured for all three package ecosystems used in this repository:

| Ecosystem | Directory | What It Monitors | Schedule | Commit Prefix |
| --- | --- | --- | --- | --- |
| `pub` | `/` | `pubspec.yaml` & `pubspec.lock` (Dart/Flutter packages) | Weekly | `chore(deps)` |
| `github-actions` | `/` | `.github/workflows/*.yml` (CI action versions) | Weekly | `chore(ci)` |
| `gradle` | `/android` | Android Gradle build scripts & plugins | Weekly | `chore(android)` |

Each ecosystem is capped at `open-pull-requests-limit: 5` to keep PR noise manageable.

### 2. GitHub Repository Settings (Alerts & Security Updates)

`.github/dependabot.yml` handles **version updates** (routine dependency bumps). To also enable **Dependabot alerts** and **Dependabot security updates** (automatic PRs for vulnerable dependencies), enable them in GitHub:

1. Open the repository on GitHub and go to **Settings** → **Code security** (or **Security & analysis**).
2. Enable **Dependabot alerts**.
3. Enable **Dependabot security updates**.

---

## Reviewing & Merging Dependabot PRs

When Dependabot opens a PR:

1. Wait for the **Flutter Android CI/CD** workflow (`dart format`, `flutter analyze`, `flutter test`) to pass.
2. Check the release notes/changelog included in the PR description for any breaking changes (especially for `isar`, `sentry_flutter`, or Gradle plugin bumps).
3. Merge once checks are green.
