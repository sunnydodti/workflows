# workflows

## Flutter CI/CD Repository - Versioned Tag-Based Workflows

This repository contains standardized CI/CD scripts for building, signing, and publishing Flutter applications. It is designed to be used across multiple app repositories on GitHub.

### Repository Structure

The repository is organized into distinct directories to separate legacy scripts from new versioned workflows:

```
workflows/
├── README.md                                          # This file
├── gemini export.pdf                                  # Reference document
├── examples/                                          # Example workflow files for app repos
│   └── android/
│       ├── stable-release.yml                       # Stable release workflow
│       ├── prerelease-release.yml                   # Pre-release workflow (tags with -alpha, -dev, -beta, -rc suffixes)
│       └── github-pages.yml                         # GitHub Pages deployment
│
├── scripts/                                           # LEGACY v0 scripts (backward compatible)
│   ├── decode-keystore.sh                           # Decodes base64 keystore to file
│   ├── test.sh                                      # Setup script (placeholder)
│   └── android/
│       ├── build-apk.sh                             # Original build (no --build-name)
│       ├── get-app-version.sh                       # Reads version from pubspec.yaml
│       ├── rename-apk.sh                            # Original rename logic
│       ├── setup-android-sdk.sh                     # Android SDK setup
│       └── sign-apk.sh                              # Original signing script
│
├── flutter/                                           # NEW v1 CI/CD scripts for Flutter
│   └── android/
│       ├── build-apk.sh                             # Injects --build-name & --build-number
│       ├── parse-tag.sh                             # Parses tag -> version/flavor/build/prerelease
│       ├── rename-apk.sh                            # <app>_<version>_<abi>-release.apk
│       ├── sign-apk.sh                              # Signs all ABI APKs with KEYSTORE_PATH
│       └── setup-android-sdk.sh                     # Android SDK setup (v1 version)
│
├── ios/                                               # EMPTY - for future iOS scripts
├── windows/                                           # EMPTY - for future Windows scripts
└── web/                                               # EMPTY - for future Web scripts
```

### Version Strategy

The repository uses a **v1 branch** strategy for version isolation:

- **v1 branch**: Contains all new tag-driven CI/CD scripts
- **main branch**: Legacy version (v0), no changes needed for backward compatibility
- Once all app repositories are migrated, the v1 branch will be merged into main and tagged

### Scripts in `flutter/android/`

| Script | Purpose |
|--------|---------|
| `parse-tag.sh` | Parses Git tag into version name, flavor, build number, and prerelease flag |
| `build-apk.sh` | Flutter build with `--build-name` and `--build-number` injected from tag |
| `sign-apk.sh` | Signs all ABI variants using KEYSTORE_PATH (defaults to $GITHUB_WORKSPACE/keystore.jks) |
| `rename-apk.sh` | Renames APKs to `<app>_<version>_<abi>-release.apk` format |
| `setup-android-sdk.sh` | Android SDK setup and build tools installation |

### Tag Convention

Tags are used as the single source of truth for app version. Tag format:

```
vMAJOR.MINOR.PATCH            -> version MAJOR.MINOR.PATCH, flavor=stable, prerelease=false
vMAJOR.MINOR.PATCH-alpha      -> version MAJOR.MINOR.PATCH-alpha, flavor=alpha, prerelease=true
vMAJOR.MINOR.PATCH-dev.N      -> version MAJOR.MINOR.PATCH-dev.N, flavor=dev, prerelease=true
vMAJOR.MINOR.PATCH-beta.N     -> version MAJOR.MINOR.PATCH-beta.N, flavor=beta, prerelease=true
```

Flavor is dynamically inferred from the tag suffix (the token before the first dot in the pre-release segment).

### Example Workflow Files

#### `examples/android/stable-release.yml`

Demonstrates stable release workflow triggered on Git tag push. Key features:

- Triggers on `push: tags: v*` (stable tags without suffix)
- Checks out workflows repo at `ref: v1` for stable, versioned scripts
- Parses tag to extract APP_VERSION, BUILD_NUMBER, FLAVOR, APK_SUFFIX, IS_PRERELEASE
- Builds APK with `--build-name` and `--build-number` from tag
- Signs all ABI variants
- Renames APK to `<app>_<version>_<abi>-release.apk`
- Creates GitHub Release with `prerelease: false` for stable tags

#### `examples/android/prerelease-release.yml`

Demonstrates pre-release workflow triggered on tags with suffixes. Key features:

- Triggers on `push: tags: v[0-9]+.[0-9]+.[0-9]+-*-*` (tags with -alpha, -dev, -beta, -rc suffixes)
- The tag suffix determines `prerelease: true` automatically
- `parse-tag.sh` extracts flavor from suffix (e.g., `-dev` → flavor `dev`, `-alpha` → flavor `alpha`)
- Always sets `prerelease: true` in the GitHub Release
- Same build/sign/rename pipeline as stable release

- The core principle: **The Git tag suffix is the single source of truth for prerelease status**.
- Tags without suffix (e.g., `v1.0.0`) → `prerelease: false` (stable release)
- Tags with `-alpha`, `-dev`, `-beta`, `-rc` suffixes → `prerelease: true` (pre-release)
- `-dev` is a type of pre-release, not a separate category

Flavor is dynamically inferred from the tag suffix (the token before the first dot in the pre-release segment, e.g., `alpha.1` → flavor `alpha`, `dev` → flavor `dev`).

GitHub Pages deployment workflow conditioned on tag pattern. Key features:

- Triggers on `workflow_run` from the Android release workflows
- Configurable `PAGES_TAG_REGEX` controls which tags trigger deployment
- Only stable tags deploy by default (`^v[0-9]+\.[0-9]+\.[0-9]+$`)
- Can be configured to allow alpha/beta tags or any tag
- Deploys web build to GitHub Pages only when tag matches the regex

### Migration Path

1. **Test on v1 branch**: Already on `v1` branch, test tag-based scripts on 1-2 app repositories
2. **Pilot migration**: Update pilot app repositories to checkout `ref: v1` instead of `ref: main`
3. **Final cutover**: Once all repositories verified on `v1`, merge v1 into main:
   ```
   git merge --no-ff v1 -m "Merge v1 tag-driven CI workflows"
   git push origin main
   git tag -a v1.0.0 -m "Release v1.0.0 tag-driven workflows"
   git push origin v1.0.0
   ```
4. **Post-cutover**: Point all app repositories to `ref: v1.0.0` or `ref: main` for automatic updates

### Backward Compatibility

The `scripts/android/` directory contains legacy v0 scripts that remain unchanged. App repositories still pinned to `ref: main` continue working without modification. Migration is incremental - one repository at a time.

### How App Repositories Use the Scripts

Each app repository should include a GitHub workflow that:

1. Clones the app repository at `ref: ${{ github.ref_name }}` (the pushed tag)
2. Checkouts the workflows repository at `ref: v1` (or `ref: v1.0.0` after cutover)
3. Runs `parse-tag.sh` to extract version, flavor, build number from the tag
4. Passes extracted values to `build-apk.sh`, `sign-apk.sh`, `rename-apk.sh`
5. Creates a GitHub Release with the appropriate `prerelease` flag

### Configuration Per App Repository

In each app workflow, set these environment variables:

- `FLUTTER_BASE`: `"."` for root Flutter app, or `"authenticator"`, `"expense_tracker"`, etc.
- `MAIN_FILE`: `"main.dart"` or flavor-specific entrypoint
- `DEFAULT_FLAVOR`: `"prod"` (used when tag has no `-<flavor>` suffix)
- `PAGES_TAG_REGEX`: Regex to control GitHub Pages deployment (see `github-pages.yml` example)

### Release Behavior

- **Stable tag** (e.g., `v1.2.0`): `prerelease: false`, release created under the tag
- **Pre-release tag** (e.g., `v1.2.0-alpha.1`): `prerelease: true`, release created under the tag
- Artifacts match pattern: `<app-slug>_<version>-<flavor>_<abi>-release.apk`

### Contact and Maintenance

This repository is maintained for use across 10+ app repositories on GitHub. New flavors and build targets can be added as needed. The scripts follow standard Flutter CI/CD patterns and are designed for single-developer or small-team workflows.

---
*Last updated: 2026-11-27*