# SRE Audit Skill

Comprehensive Site Reliability Engineering audit for any codebase — covering security, performance, cost, and maintainability.

## What It Does

When you ask Claude to "perform an SRE audit", this skill guides Claude through a systematic review of:

| Area | What's Checked |
|------|---------------|
| **Security** | SQL injection, input validation, data exposure, auth issues, dependency vulnerabilities |
| **Performance** | N+1 queries, missing indexes, memory leaks, blocking I/O, algorithmic complexity |
| **Cost** | Redundant API calls, unnecessary DB writes, compute inefficiency, storage bloat |
| **Maintainability** | Code duplication, error handling, test coverage, documentation, architecture |

## Installation

1. Build the `.skill` file (see [Building .skill Files](../../README.md#building-skill-files))
2. In Claude.ai: **Settings -> Feature Preview -> Skills**
3. Upload the file

## Usage

```
You: Perform an SRE audit on this codebase

You: Review this code for security vulnerabilities

You: Check this project for performance issues

You: Audit the dependencies in this repo
```

## Output

The skill produces a structured report with:
- Executive summary
- Findings by category (with severity, location, and recommendations)
- Summary statistics
- Prioritized action items

## Technology Support

### Languages & Frameworks
The audit patterns work across Python, JavaScript/TypeScript, Go, Rust, Java, Ruby, PHP, .NET, and more.

### Dependency Scanning
Ecosystem-specific checks for:
- npm/yarn/pnpm (JavaScript)
- pip/poetry/pipenv (Python)
- Go modules
- Cargo (Rust)
- Maven/Gradle (Java)
- Bundler (Ruby)
- Composer (PHP)
- NuGet (.NET)

## Files

```
sre-audit/
├── SKILL.md                      # Main skill definition
├── README.md                     # This file
└── references/
    ├── security.md               # Security vulnerability patterns
    ├── performance.md            # Performance anti-patterns
    ├── cost.md                   # Cost optimization patterns
    ├── maintainability.md        # Code quality patterns
    └── dependencies.md           # Package security by ecosystem
```

## Contributing

Found a pattern we should add? See [CONTRIBUTING.md](../../CONTRIBUTING.md).
