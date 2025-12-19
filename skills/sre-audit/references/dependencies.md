# Dependency Security Audit Patterns

## Universal Checks

Regardless of technology, verify:

1. **Lock files exist and are committed** - Ensures reproducible builds
2. **Dependencies are pinned** - Prevents unexpected updates
3. **No known vulnerabilities** - Check against CVE databases
4. **Minimal dependency tree** - Reduce attack surface
5. **Dependencies are actively maintained** - Check last update, open issues

## Technology-Specific Auditing

### JavaScript/Node.js (npm/yarn/pnpm)

**Files to examine:**
- `package.json` - Direct dependencies
- `package-lock.json` / `yarn.lock` / `pnpm-lock.yaml` - Full dependency tree

**Audit commands:**
```bash
npm audit                    # Built-in vulnerability check
npm audit --json            # Machine-readable output
npm outdated                # Show outdated packages
npx npm-check-updates       # Interactive update checker
```

**Red flags:**
- Missing lock file
- `"*"` or `"latest"` version specifiers
- `package-lock.json` not in git
- Large number of `npm audit` findings
- Dependencies with no recent releases (>2 years)

### Python (pip/poetry/pipenv)

**Files to examine:**
- `requirements.txt` - Direct dependencies
- `requirements-dev.txt` - Development dependencies
- `pyproject.toml` - Modern Python projects
- `Pipfile.lock` / `poetry.lock` - Lock files

**Audit commands:**
```bash
pip-audit                           # PyPI vulnerability scanner
safety check -r requirements.txt    # Safety DB check
pip list --outdated                 # Show outdated packages
```

**Red flags:**
- Unpinned versions (`requests` vs `requests==2.31.0`)
- Missing lock file
- `--trusted-host` flags (bypassing TLS)
- Dependencies installed from git URLs without commit pins

### Go

**Files to examine:**
- `go.mod` - Module dependencies
- `go.sum` - Cryptographic checksums

**Audit commands:**
```bash
go list -m all                      # List all dependencies
govulncheck ./...                   # Official vulnerability checker
go mod verify                       # Verify checksums
```

**Red flags:**
- `replace` directives pointing to local paths in production
- Missing `go.sum`
- Very old module versions
- Pseudo-versions without clear rationale

### Rust (Cargo)

**Files to examine:**
- `Cargo.toml` - Direct dependencies
- `Cargo.lock` - Full dependency tree

**Audit commands:**
```bash
cargo audit                         # RustSec vulnerability check
cargo outdated                      # Show outdated crates
cargo tree                          # Dependency tree visualization
```

**Red flags:**
- Missing `Cargo.lock` for binaries/applications
- `*` version requirements
- Git dependencies without rev/tag pins
- Yanked crate versions

### Java/Kotlin (Maven/Gradle)

**Files to examine:**
- `pom.xml` - Maven dependencies
- `build.gradle` / `build.gradle.kts` - Gradle dependencies
- `gradle.lockfile` - Gradle lock file (if enabled)

**Audit commands:**
```bash
# Maven
mvn dependency:tree
mvn versions:display-dependency-updates
mvn org.owasp:dependency-check-maven:check

# Gradle
gradle dependencies
gradle dependencyUpdates
```

**Red flags:**
- `LATEST` or `RELEASE` version specifiers
- Dependencies from non-standard repositories
- Missing dependency management section
- Vulnerable transitive dependencies

### Ruby (Bundler)

**Files to examine:**
- `Gemfile` - Direct dependencies
- `Gemfile.lock` - Full dependency tree

**Audit commands:**
```bash
bundle audit check                  # Check for vulnerabilities
bundle outdated                     # Show outdated gems
```

**Red flags:**
- Missing `Gemfile.lock`
- Git sources without ref pins
- Gems from private sources without auth

### .NET (NuGet)

**Files to examine:**
- `*.csproj` / `*.fsproj` - Project dependencies
- `packages.lock.json` - Lock file (if enabled)
- `nuget.config` - Package sources

**Audit commands:**
```bash
dotnet list package --vulnerable    # Built-in vulnerability check
dotnet list package --outdated      # Show outdated packages
```

**Red flags:**
- Floating versions (`*`, `1.*`)
- Missing lock file
- Non-official NuGet sources

### PHP (Composer)

**Files to examine:**
- `composer.json` - Direct dependencies
- `composer.lock` - Full dependency tree

**Audit commands:**
```bash
composer audit                      # Built-in security check
composer outdated                   # Show outdated packages
```

**Red flags:**
- Missing `composer.lock`
- `dev-master` or branch dependencies
- Packages from VCS without version constraints

## Vulnerability Databases

Reference these sources for known vulnerabilities:

| Database | Coverage |
|----------|----------|
| [NVD (NIST)](https://nvd.nist.gov/) | Cross-platform CVEs |
| [GitHub Advisory Database](https://github.com/advisories) | Multi-ecosystem |
| [Snyk Vulnerability DB](https://snyk.io/vuln/) | Multi-ecosystem |
| [npm Advisory Database](https://www.npmjs.com/advisories) | JavaScript |
| [PyPI Advisory Database](https://pypi.org/security/) | Python |
| [RustSec Advisory Database](https://rustsec.org/) | Rust |
| [Ruby Advisory Database](https://rubysec.com/) | Ruby |

## Dependency Confusion Risks

Check for:
- Internal package names that could be squatted on public registries
- Missing namespace/scope prefixes (`@company/package`)
- Mixed public/private registry configurations
- `.npmrc`, `pip.conf`, `nuget.config` security

## Supply Chain Indicators

Assess each critical dependency for:
- **Maintainer count** - Single maintainer = risk
- **Commit activity** - Dormant projects may have unpatched issues
- **Download/usage stats** - Very low usage = less scrutiny
- **Typosquatting risk** - Similar names to popular packages
- **Build reproducibility** - Can you verify the published artifact matches source?

## Reporting Template

For each vulnerable dependency:

| Package | Current | Fixed In | Severity | CVE | Action |
|---------|---------|----------|----------|-----|--------|
| lodash | 4.17.20 | 4.17.21 | High | CVE-2021-23337 | Upgrade |
