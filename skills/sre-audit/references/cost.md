# Cost Audit Patterns

## API/Service Calls

### Redundant Calls
Look for:
- Same API called multiple times with identical parameters
- Data fetched but not used
- Calls inside loops that could be batched

```python
# BAD: Redundant calls
for user_id in user_ids:
    config = get_config()  # Same config fetched N times
    process_user(user_id, config)

# GOOD: Fetch once
config = get_config()
for user_id in user_ids:
    process_user(user_id, config)
```

### Missing Batching
Check for:
- Individual API calls instead of bulk endpoints
- Lack of request aggregation
- No request deduplication

### Rate Limit Risks
Identify:
- Unbounded concurrent requests
- Missing retry with backoff
- No request throttling

## Database Write Operations

### Unnecessary Writes
Look for:
- Updates that don't change values
- Redundant INSERT/UPDATE cycles
- Writing computed fields that could be derived

```python
# BAD: Update even if unchanged
db.execute("UPDATE users SET last_seen = ?", (now,))

# GOOD: Conditional update
db.execute("UPDATE users SET last_seen = ? WHERE last_seen < ?", 
           (now, threshold))
```

### Transaction Overhead
Check for:
- Individual operations that could be batched in single transaction
- Overly large transactions holding locks
- Nested transactions when flat would suffice

### Write Amplification
Identify:
- Triggers causing cascading updates
- Denormalized data requiring multi-table updates
- Audit logs bloating from high-frequency updates

## Compute Resources

### CPU-Intensive Operations
Look for:
- JSON parsing/serialization in hot paths
- Regex compilation inside loops
- Cryptographic operations without caching

```python
# BAD: Compile regex per call
def is_valid_email(email):
    return re.match(r'^[\w\.-]+@[\w\.-]+\.\w+$', email)

# GOOD: Pre-compiled regex
EMAIL_PATTERN = re.compile(r'^[\w\.-]+@[\w\.-]+\.\w+$')
def is_valid_email(email):
    return EMAIL_PATTERN.match(email)
```

### Scaling Inefficiencies
Check for:
- Stateful services that prevent horizontal scaling
- Missing connection pooling
- No graceful degradation under load

## Storage Costs

### Data Retention
Review:
- Log retention policies
- Temp file cleanup
- Old data archival strategy

### Blob Storage
Check for:
- Uncompressed large files
- Duplicate blob storage
- Missing lifecycle policies

### Caching Strategy
Evaluate:
- TTL appropriateness
- Cache invalidation logic
- Memory vs. disk trade-offs

## Third-Party Services

### Usage Patterns
Analyze:
- API call frequency vs. tier limits
- Feature usage vs. pricing
- Opportunities for tier optimization

### Vendor Lock-in Costs
Consider:
- Migration complexity if switching providers
- Proprietary API dependencies
- Data export capabilities

## Metrics to Track

Recommend implementing:
- API call counts per endpoint
- Database query counts and latency
- Storage growth rate
- Cost attribution per feature/tenant
