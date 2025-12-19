# Creating Claude Skills

This guide covers how to create effective skills for Claude.

## What Makes a Good Skill?

Skills work best when they encode knowledge that:
- **Isn't obvious** — Domain expertise, not basic instructions
- **Is procedural** — Step-by-step workflows, not just facts
- **Is reusable** — Applies across many similar tasks

## Skill Structure

Every skill needs a `SKILL.md` file with:

```markdown
---
name: your-skill-name
description: What the skill does and when Claude should use it. Be specific about triggers.
---

# Skill Title

Instructions for Claude to follow...
```

### The Description is Critical

The `description` field determines when Claude loads your skill. Include:
- What the skill does
- Trigger phrases ("audit code", "review security", etc.)
- Types of tasks it handles

### Optional: Reference Files

For complex skills, split detailed information into `references/` files:

```
your-skill/
├── SKILL.md              # Core workflow (keep under 500 lines)
└── references/
    ├── patterns.md       # Detailed patterns
    └── examples.md       # Extended examples
```

Reference SKILL.md loads always; reference files load only when Claude needs them.

## Design Principles

### 1. Be Specific, Not Generic

```markdown
# Bad: Too vague
Check for security issues.

# Good: Actionable
Check for SQL injection by looking for:
- String concatenation in queries
- f-strings with user input
- Missing parameterized queries
```

### 2. Provide Examples

Show what good and bad look like:

```markdown
**Vulnerable:**
query = f"SELECT * FROM users WHERE id = {user_id}"

**Safe:**
cursor.execute("SELECT * FROM users WHERE id = ?", (user_id,))
```

### 3. Structure for Scanning

Claude reads skills quickly. Use:
- Clear headers
- Bullet points for lists
- Code blocks for patterns
- Tables for comparisons

### 4. Include Output Format

Tell Claude what the result should look like:

```markdown
## Output Format

Generate a report with:
- Executive summary
- Findings table (Severity | Issue | Location | Fix)
- Priority recommendations
```

## Testing Your Skill

Before contributing:

1. Use the skill on 3+ real projects
2. Verify it catches issues you know exist
3. Check it doesn't produce false positives
4. Confirm the output format is useful

## Packaging a .skill File

A `.skill` file is simply a ZIP archive with a different extension. You can create one using standard command-line tools.

### Using the Command Line

From the repository root, run:

```bash
# Navigate to the skills directory
cd skills

# Create the .skill file (zip the skill folder)
zip -r sre-audit.skill sre-audit/

# Or for any skill:
zip -r <skill-name>.skill <skill-name>/
```

### Using Finder/Explorer

1. Right-click the skill folder (e.g., `sre-audit/`)
2. Select "Compress" (macOS) or "Send to → Compressed folder" (Windows)
3. Rename the resulting `.zip` file to `.skill`

### What Gets Included

The `.skill` file should contain:

```
your-skill.skill
└── your-skill/
    ├── SKILL.md           # Required: Core skill definition
    ├── README.md          # Optional: User documentation
    └── references/        # Optional: Additional reference files
        ├── patterns.md
        └── examples.md
```

### Verifying Your .skill File

You can inspect the contents of a `.skill` file:

```bash
# List contents
unzip -l sre-audit.skill

# Extract to verify structure
unzip sre-audit.skill -d test-output/
```
