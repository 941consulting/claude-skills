# Doc Generate Skill

Writes the docs your project is missing. Point Claude at a feature, a module or the whole project, and it reads the code and tests first, then writes accurate docs organised the [Diataxis](https://diataxis.fr) way.

> **Needs [Claude Code](https://claude.com/claude-code).** This skill reads your repo and commits the docs it writes, so it does not work as a Claude.ai upload.

## Install (30 seconds)

As a Claude Code plugin (also installs the companion skill; commands become `/doc:doc-release` and `/doc:doc-generate`):

```
/plugin install doc --marketplace 941consulting/claude-skills
```

Or copy the folders:

```bash
d="$(mktemp -d)" && git clone --depth 1 https://github.com/941consulting/claude-skills.git "$d" \
  && mkdir -p ~/.claude/skills && cp -R "$d"/skills/doc-generate "$d"/skills/doc-release ~/.claude/skills/ && rm -rf "$d"
```

That installs it for all your projects. To share it with your team through one repo instead, copy the folders into that repo's `.claude/skills/` and commit them.

Requirements: `git` and `bash`. Optional: `gh` or `glab` to add a summary to the pull request.

## Usage

```
/doc-generate src/billing          # one module
/doc-generate the --dry-run flag   # one feature
/doc-generate                      # the whole project (it asks first)
```

Or just ask: "write docs for this", "create a tutorial for the CLI", "explain how the scheduler works".

## What It Does

1. **Researches first.** Reads the implementation, tests and existing docs before writing a word.
2. **Picks the right kind of doc** for each thing, from the four Diataxis types:

| Type | For readers who want to… | Example |
|------|--------------------------|---------|
| **Tutorial** | learn by doing | "Build your first widget" |
| **How-to** | get a specific task done | "How to add a custom widget" |
| **Reference** | look up exact facts | Every option, type and default |
| **Explanation** | understand why | "Why the scheduler is Bayesian" |

3. **Writes reference first**, then explanation, how-tos and tutorials.
4. **Links everything** together and from the README, so nothing is orphaned.
5. **Checks quality**: examples must run, every option documented, tutorials show a result within 3 steps.
6. **Ships safely**: scans for leaked secrets, commits only doc files, pushes, and lists the new docs in the PR.

It follows your existing `docs/` conventions or doc framework (MkDocs, Docusaurus, VitePress, Sphinx…), and uses plain Markdown in `docs/` otherwise.

## Pairs With

[`/doc-release`](../doc-release/) finds documentation gaps on a branch; `/doc-generate` fills them.

## Files

```
doc-generate/
├── SKILL.md               # The workflow
├── README.md              # This file
├── NOTICE.md              # Attribution
└── scripts/
    ├── detect-base.sh     # Platform and base branch
    └── scan-secrets.sh    # Masked credential scan before commit
```

## Credits

Adapted from gstack's `document-generate` skill (MIT, © Garry Tan). See [NOTICE.md](NOTICE.md).
