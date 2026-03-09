# Prompt Injection Security Audit Skill

Audit and fix prompt injection vulnerabilities in LLM-powered applications — covering template injection, instruction injection, memory poisoning, and tool argument injection.

## What It Does

When you ask Claude to "audit for prompt injection", this skill guides Claude through a systematic 8-phase workflow:

| Phase | What Happens |
|-------|-------------|
| **1. Map Attack Surface** | Find all LLM call sites, template compilation points, and data flows |
| **2. Classify Vulnerabilities** | Categorise each finding by severity (Critical/High/Medium) |
| **3. Create Sanitisation Utilities** | Build escape, sanitise, and wrap functions |
| **4. Apply Fixes** | Patch each vulnerability at the boundary where untrusted data enters |
| **5. Avoid Common Mistakes** | Check for double-sanitisation, inconsistent code paths, etc. |
| **6. Write Tests** | Unit tests for sanitisation, integration tests with attack payloads |
| **7. Lint and Verify** | Run project linters, formatters, and type checkers |
| **8. Commit** | Create a clear security-focused commit |

## Vulnerability Classes Covered

| Severity | Class | Signal |
|----------|-------|--------|
| Critical | Template Injection | User data passed to `.compile()` / `.format()` without escaping |
| Critical | Instruction Injection | User text interpolated into prompts via f-strings with no delimiter |
| High | Memory/Context Poisoning | Previously extracted LLM outputs fed back into prompts unsanitised |
| Medium | Tool Argument Injection | LLM-generated tool arguments used without validation |

## Installation

1. Build the `.skill` file (see [Building .skill Files](../../README.md#building-skill-files))
2. In Claude.ai: **Settings -> Feature Preview -> Skills**
3. Upload the file

## Usage

```
You: Audit this codebase for prompt injection vulnerabilities

You: Secure my LLM prompts against injection attacks

You: Review this code that builds prompts from user data

You: Check for template injection in my Langfuse prompts
```

## Framework Support

The audit is framework-agnostic and works with:
- **LLM SDKs**: OpenAI, Anthropic, LiteLLM, Google AI
- **Orchestration**: LangChain, LlamaIndex, custom wrappers
- **Template systems**: Langfuse, Jinja2, f-strings, `.format()`
- **Languages**: Python, TypeScript/JavaScript, and any language with similar patterns

## Files

```
security-prompt-injection-audit/
├── SKILL.md                          # Main skill definition (8-phase workflow)
├── README.md                         # This file
└── references/
    ├── vulnerability-classes.md      # Detailed vulnerability descriptions and examples
    └── sanitisation-code.md          # Production-ready sanitisation implementations
```

## Contributing

Found a vulnerability pattern we should add? See [CONTRIBUTING.md](../../CONTRIBUTING.md).
