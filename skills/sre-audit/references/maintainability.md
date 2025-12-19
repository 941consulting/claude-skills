# Maintainability Audit Patterns

## Code Quality

### Code Duplication
Look for:
- Copy-pasted logic across files
- Similar functions with minor variations
- Repeated error handling blocks
- Duplicate constants or configuration

**Detection approach:**
- Search for identical multi-line blocks
- Look for functions with similar names and signatures
- Check for repeated patterns that could be abstracted

### Complexity
Identify:
- Functions longer than 50 lines
- Deeply nested conditionals (>3 levels)
- High cyclomatic complexity
- God classes/modules with too many responsibilities

### Naming Clarity
Check for:
- Single-letter variables (except loop counters)
- Ambiguous names (data, info, temp, result)
- Inconsistent naming conventions
- Names that don't match behavior

## Error Handling

### Consistency
Look for:
- Mixed exception types for similar errors
- Inconsistent error message formats
- Some functions throwing, others returning None
- Silent failures (bare except, swallowed errors)

```python
# BAD: Inconsistent handling
def method_a():
    if error:
        return None  # Silent failure

def method_b():
    if error:
        raise ValueError("Error occurred")  # Raises
```

### Error Coverage
Check for:
- Unhandled edge cases
- Missing validation errors
- Network/IO operations without error handling
- Database operations without transaction rollback

### Error Messages
Evaluate:
- Actionable information for debugging
- User-friendly messages for end users
- Context inclusion (what, where, why)
- Localization support if needed

## Testing

### Coverage Gaps
Identify untested:
- Error paths and edge cases
- Boundary conditions
- Integration points
- New or modified code

### Test Quality
Check for:
- Tests that always pass (no assertions)
- Flaky tests (timing-dependent)
- Tests tightly coupled to implementation
- Missing test isolation

### Testability
Look for code that's hard to test:
- Hard-coded dependencies
- Global state
- Tight coupling
- Hidden side effects

```python
# BAD: Hard to test
def process_data():
    data = requests.get(API_URL).json()  # Hard-coded dependency
    return transform(data)

# GOOD: Testable
def process_data(fetcher=requests.get):
    data = fetcher(API_URL).json()  # Injectable dependency
    return transform(data)
```

## Documentation

### API Documentation
Check for:
- Missing function/method docstrings
- Outdated parameter descriptions
- Undocumented return values
- Missing exception documentation

### Inline Comments
Evaluate:
- Complex logic without explanation
- "Why" comments for non-obvious decisions
- TODO/FIXME items not tracked
- Outdated comments that contradict code

### README Completeness
Verify presence of:
- Project purpose and overview
- Setup/installation instructions
- Configuration documentation
- Usage examples
- Contributing guidelines

## Architecture

### Coupling
Look for:
- Direct dependencies on concrete implementations
- Circular dependencies
- God objects everything depends on
- Feature envy (methods using other class's data)

### Cohesion
Check for:
- Classes/modules doing unrelated things
- Methods that don't use instance state
- Scattered related functionality
- Mixed abstraction levels

### Separation of Concerns
Identify:
- Business logic in controllers/handlers
- Data access scattered throughout
- UI logic mixed with business rules
- Configuration hardcoded in multiple places

## Code Organization

### File Structure
Check for:
- Inconsistent directory organization
- Overly large files
- Misplaced utilities
- Clear module boundaries

### Dependency Management
Review:
- Pinned versions for reproducibility
- Unused dependencies
- Circular imports
- Clear separation of dev/prod dependencies
