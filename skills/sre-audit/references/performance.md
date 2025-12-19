# Performance Audit Patterns

## Database Operations

### N+1 Query Pattern
Look for loops that execute queries:
```python
# BAD: N+1 queries
users = get_all_users()
for user in users:
    orders = get_orders_for_user(user.id)  # Query per user

# GOOD: Batch fetch
users = get_all_users()
user_ids = [u.id for u in users]
orders = get_orders_for_users(user_ids)  # Single query
```

### Missing Batch Operations
Check for:
- Individual INSERTs in loops instead of bulk insert
- Single UPDATE calls instead of batch updates
- Sequential API calls instead of bulk endpoints

```python
# BAD: Individual inserts
for item in items:
    db.execute("INSERT INTO items VALUES (?)", (item,))

# GOOD: Bulk insert
db.executemany("INSERT INTO items VALUES (?)", [(i,) for i in items])
```

### Index Analysis
Verify indexes exist for:
- WHERE clause columns
- JOIN columns
- ORDER BY columns
- Columns used in frequent queries

### Query Efficiency
Watch for:
- SELECT * when only specific columns needed
- Missing LIMIT on unbounded queries
- Inefficient JOINs (cartesian products)
- Subqueries that could be JOINs

## Memory Usage

### Unbounded Collections
Look for:
- Lists that grow without limit
- Missing pagination on large result sets
- In-memory caching without eviction
- Loading entire files into memory

```python
# BAD: Loading all records
all_records = db.query("SELECT * FROM huge_table").fetchall()

# GOOD: Streaming/pagination
for batch in db.query("SELECT * FROM huge_table").fetchmany(1000):
    process(batch)
```

### Memory Leaks
Check for:
- Event listeners not removed
- Circular references
- Resources not closed (files, connections)
- Global caches that grow indefinitely

## I/O Patterns

### Blocking Operations
Identify:
- Synchronous I/O in async contexts
- File operations without buffering
- Network calls without timeouts

### Missing Caching
Look for:
- Repeated identical database queries
- Repeated API calls for same data
- Computed values that could be cached

## Algorithmic Complexity

### Hot Path Analysis
Identify code paths executed frequently and check for:
- O(n²) nested loops
- Repeated string concatenation
- Unnecessary sorting or searching
- Linear search instead of hash lookup

```python
# BAD: O(n²) lookup
for item in items:
    if item in other_items:  # O(n) per iteration
        process(item)

# GOOD: O(n) with set
other_set = set(other_items)
for item in items:
    if item in other_set:  # O(1) per iteration
        process(item)
```

## Concurrency

### Thread Safety
Check for:
- Shared mutable state without locks
- Race conditions in read-modify-write
- Missing atomic operations

### Async Patterns
Look for:
- Blocking calls in async functions
- Missing await keywords
- Sequential awaits that could be parallel

```python
# BAD: Sequential async
result1 = await fetch_data_1()
result2 = await fetch_data_2()

# GOOD: Parallel async
result1, result2 = await asyncio.gather(
    fetch_data_1(),
    fetch_data_2()
)
```

## Transaction Handling

Check for:
- Long-running transactions
- Missing transaction boundaries
- Deadlock potential
- Isolation level appropriateness
