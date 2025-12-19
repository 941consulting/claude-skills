# Security Audit Patterns

## Injection Vulnerabilities

### SQL Injection
Look for:
- String concatenation in SQL queries
- f-strings or format() with user input in queries
- Missing parameterized queries
- ORM raw query methods with user input

**Vulnerable patterns:**
```python
# BAD: String concatenation
query = f"SELECT * FROM users WHERE id = {user_id}"
cursor.execute(query)

# BAD: Format strings
query = "SELECT * FROM jobs WHERE id IN ({})".format(",".join(job_ids))
```

**Safe patterns:**
```python
# GOOD: Parameterized query
cursor.execute("SELECT * FROM users WHERE id = ?", (user_id,))

# GOOD: ORM with parameters
User.objects.filter(id=user_id)
```

### Command Injection
Look for:
- subprocess with shell=True and user input
- os.system() calls
- eval() or exec() with external data

### Path Traversal
Look for:
- File operations with user-controlled paths
- Missing path sanitization
- Relative path components (../)

## Input Validation

### Parameter Validation
Check for:
- Type validation on function parameters
- Range/boundary checks on numeric inputs
- Length limits on string inputs
- Whitelist validation for enumerated values

**Example checks:**
```python
def process_items(item_ids: list[int], days: int):
    if not isinstance(item_ids, list):
        raise ValueError("item_ids must be a list")
    if not all(isinstance(id, int) for id in item_ids):
        raise ValueError("All item_ids must be integers")
    if days < 0 or days > 365:
        raise ValueError("days must be between 0 and 365")
```

### Negative Testing
Verify handling of:
- Empty inputs (None, [], "", 0)
- Boundary values (MAX_INT, very long strings)
- Invalid types
- Malformed data

## Data Exposure

### Logging Sensitive Data
Scan logs for:
- Passwords, API keys, tokens
- PII (emails, SSNs, phone numbers)
- Credit card numbers
- Session identifiers

**Red flags:**
```python
# BAD: Logging credentials
logger.info(f"User {username} logged in with password {password}")

# BAD: Logging full request
logger.debug(f"Request: {request.json()}")
```

### Error Messages
Check that errors don't expose:
- Internal paths or structure
- Database schemas or queries
- Stack traces to end users
- Version information

## Authentication & Authorization

Check for:
- Hardcoded credentials
- Weak password policies
- Missing session expiration
- Insecure token storage
- Broken access control (IDOR, privilege escalation)

## Dependency Security

Analyze:
- Known CVEs in dependencies
- Outdated packages with security patches
- Unused dependencies (attack surface)
- Dependency confusion risks
