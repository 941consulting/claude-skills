# Doc Release Skill

Keeps your docs in sync with your code before a branch merges. Type `/doc-release` on a feature branch and Claude checks every doc against what changed, fixes what's clearly out of date, and asks you about the rest.

> **Needs [Claude Code](https://claude.com/claude-code).** This skill works on your git repo (diff, commit, push, PR), so it does not work as a Claude.ai upload.

## Install (30 seconds)

As a Claude Code plugin (also installs the companion skill; commands become `/doc:doc-release` and `/doc:doc-generate`):

```
/plugin install doc --marketplace 941consulting/claude-skills
```

Or copy the folders:

```bash
d="$(mktemp -d)" && git clone --depth 1 https://github.com/941consulting/claude-skills.git "$d" \
  && mkdir -p ~/.claude/skills && cp -R "$d"/skills/doc-release "$d"/skills/doc-generate ~/.claude/skills/ && rm -rf "$d"
```

That installs it for all your projects. To share it with your team through one repo instead, copy the folders into that repo's `.claude/skills/` and commit them.

Requirements: `git` and `bash`. Optional: `gh` (GitHub) or `glab` (GitLab) to update the pull request description.

## Usage

Commit your code on a feature branch, then:

```
/doc-release
```

Or just ask: "update the docs for this branch", "document what changed".

## What It Does

| Step | What happens |
|------|--------------|
| **Diff** | Compares your branch with its base branch (refuses to run on the base branch itself) |
| **Coverage map** | Lists every new command, flag, option or endpoint, and whether it has reference, how-to, tutorial and explanation docs ([Diataxis](https://diataxis.fr)) |
| **Fix** | Applies factual fixes directly: README tables, paths, counts, project trees, CLAUDE.md commands |
| **Ask** | Asks before anything risky: rewrites, removed sections, positioning, security wording |
| **CHANGELOG** | Polishes wording only. Never deletes, reorders or regenerates entries |
| **TODOS** | Marks items the branch completed, offers to capture new `TODO`/`FIXME`s |
| **Version** | Asks before any bump (VERSION, package.json, Cargo.toml, pyproject.toml). Never bumps silently |
| **Review** | A second, independent Claude agent checks the docs against the diff |
| **Ship** | Scans for leaked secrets, commits only doc files, pushes, and adds a `## Documentation` section (with any documentation debt) to the PR |

It flags missing docs but never writes new pages. Run [`/doc-generate`](../doc-generate/) to fill the gaps.

## Example Output

```
Documentation health:
  README.md       Updated (added --loud to usage, example added)
  CHANGELOG.md    Voice polished
  TODOS.md        Updated (1 item marked complete)
  VERSION         Not bumped (user chose to skip)

Documentation coverage:
  [entity]   [reference] [how-to] [tutorial] [explanation]
  --loud     ✅          ❌       ❌         ❌
```

## Files

```
doc-release/
├── SKILL.md                   # Steps 0-1.5: diff, discovery, coverage map
├── README.md                  # This file
├── NOTICE.md                  # Attribution
├── references/
│   ├── release-body.md        # Steps 2-9: audit, fixes, CHANGELOG, version, review, commit, PR
│   └── todos-format.md        # Default TODOS.md format
└── scripts/
    ├── detect-base.sh         # Platform, base branch, merge-base
    ├── scan-secrets.sh        # Masked credential scan (exit 3 high, 2 medium, 0 clean)
    └── version-info.sh        # Finds the project's version source
```

## Credits

Adapted from gstack's `document-release` skill (MIT, © Garry Tan). See [NOTICE.md](NOTICE.md).
