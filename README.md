# Claude Skills Collection

Production-ready skills for Claude AI that encode real-world engineering expertise into reusable, composable packages.

[![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg)](LICENSE)
[![Skills](https://img.shields.io/badge/skills-4-green.svg)](#available-skills)
[![PRs Welcome](https://img.shields.io/badge/PRs-welcome-brightgreen.svg)](CONTRIBUTING.md)

## What Are Skills?

Skills extend Claude's capabilities with domain-specific knowledge, workflows, and best practices that no general-purpose model can fully possess. Think of them as "expert onboarding guides" - they transform Claude from a generalist into a specialist for specific tasks.

Each skill in this collection is:
- **Battle-tested** — Built from patterns encountered across dozens of production systems
- **Technology-agnostic** — Works across stacks, not tied to specific frameworks
- **Immediately usable** — Download, install, and start using in minutes

## Available Skills

| Skill | Description |
|-------|-------------|
| [SRE Audit](skills/sre-audit/) | Comprehensive security, performance, cost, and maintainability audits for any codebase |
| [Prompt Injection Security Audit](skills/security-prompt-injection-audit/) | Audit and fix prompt injection vulnerabilities in LLM-powered applications |
| [Doc Release](skills/doc-release/) | `/doc-release`: before merging, sync every doc with what your branch changed and flag missing docs *(Claude Code)* |
| [Doc Generate](skills/doc-generate/) | `/doc-generate`: research the code and write the missing tutorials, how-tos, reference and explanations *(Claude Code)* |

## Quick Start

### Installation

**Claude Code plugin** (recommended for the *Claude Code* skills; updates automatically):

```
/plugin install doc --marketplace 941consulting/claude-skills
```

Or from a terminal:

```bash
claude plugin marketplace add 941consulting/claude-skills
claude plugin install doc@941consulting
```

You get `/doc:doc-release` and `/doc:doc-generate`.

**Roll out to your whole organization:** add this to your Claude Code managed settings (or to a repo's `.claude/settings.json` for one team):

```json
{
  "extraKnownMarketplaces": {
    "941consulting": {
      "source": { "source": "github", "repo": "941consulting/claude-skills", "ref": "v1.0.0" }
    }
  },
  "enabledPlugins": {
    "doc@941consulting": true
  }
}
```

`"ref"` pins everyone to a release tag, so changes on `main` reach nobody until you choose to. To upgrade, point it at a newer tag (see [releases](https://github.com/941consulting/claude-skills/tags)).

If you have `permissions.blockReadsOutsideWorkingDirectories` turned on, also allow the plugin cache, or Claude will refuse to run the bundled scripts (it won't work around your setting):

```json
{ "permissions": { "additionalDirectories": ["/Users/<you>/.claude/plugins/cache"] } }
```

**Claude Code, copy the folders** (all skills, no plugin):

```bash
d="$(mktemp -d)" && git clone --depth 1 https://github.com/941consulting/claude-skills.git "$d" \
  && mkdir -p ~/.claude/skills && cp -R "$d"/skills/* ~/.claude/skills/ && rm -rf "$d"
```

Then type `/` in Claude Code to see them, or just ask for the task. To install only one, copy just that folder.

**Claude.ai** (skills not marked *Claude Code*):

1. Clone the repo or download the skill folder you want
2. Package it as a `.skill` file (see [Building .skill Files](#building-skill-files))
3. In Claude.ai, go to **Settings → Feature Preview → Skills**
4. Upload the `.skill` file
5. Start using it by asking Claude to perform the relevant task

### Usage Example

```
You: Perform an SRE audit on this codebase
Claude: [Reads the skill, systematically audits security, performance, cost, and maintainability]
```

## Repository Structure

```
claude-skills/
├── .claude-plugin/marketplace.json      # Claude Code plugin marketplace (plugin: doc)
├── skills/                              # Production-ready skills
│   ├── sre-audit/                       # SRE audit skill
│   ├── security-prompt-injection-audit/ # LLM prompt injection audit skill
│   ├── doc-release/                     # Release-time docs audit (Claude Code)
│   └── doc-generate/                    # Diataxis docs writer (Claude Code)
├── docs/                                # Guides and tutorials
├── CONTRIBUTING.md                      # How to contribute new skills
└── LICENSE                              # MIT License
```

## Building .skill Files

A `.skill` file is a ZIP archive containing the skill folder. To build one from source:

```bash
# Clone the repo
git clone https://github.com/941consulting/claude-skills.git
cd claude-skills/skills

# Package a skill using zip
zip -r sre-audit.skill sre-audit/
```

The resulting `.skill` file can be uploaded to Claude.ai.

Want to create your own skills? See [docs/creating-skills.md](docs/creating-skills.md) for a complete guide.

## Philosophy

These skills encode hard-won knowledge from years of building and scaling production systems. The goal isn't to replace engineering judgment, but to ensure Claude asks the right questions and checks the right things.

Every skill here represents patterns that:
- Have caught real bugs in production code
- Have saved real money on cloud bills  
- Have prevented real security incidents
- Have made real codebases more maintainable

## Contributing

Contributions welcome! See [CONTRIBUTING.md](CONTRIBUTING.md) for guidelines.

## License

MIT License - use these skills freely in personal and commercial projects.

---

<p align="center">
  <sub>Created and maintained by <a href="https://941consulting.com">941 Consulting</a></sub><br>
  <sub>Fractional CTO services · AI/ML strategy · Technical due diligence</sub>
</p>
