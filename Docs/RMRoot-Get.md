# RMRoot Get Procedures

Get procedures read a root and its children without changing anything. Each result set has one `Object` column holding one [object JSON](../Core-Concepts#object-json) string per row.

## get_RMRoot_Update

Reads a root and all of its children, for a session.

### Parameters

| Parameter | Type | Description |
|-----------|------|-------------|
| `@sIPAddress` | NVARCHAR(16) | Client IP address |
| `@twRPersonaIx` | BIGINT | Session persona |
| `@twRMRootIx` | BIGINT | The root |

### Returns

1. **Result set 0**: the root (`ObjectHead.wFlags` = `0x20`)
2. **Result set 1**: its celestial children
3. **Result set 2**: its terrestrial children
4. **Result set 3**: its physical children

Children carry `ObjectHead.wFlags` = `0x10`.

### Tabs {.tabset}

#### SQL Server

```sql
EXEC dbo.get_RMRoot_Update
    @sIPAddress = '127.0.0.1',
    @twRPersonaIx = 1,
    @twRMRootIx = 1
```

#### MySQL

```sql
CALL get_RMRoot_Update ('127.0.0.1', 1, 1, @nResult);
SELECT @nResult;
```

###

### Validation

- `@twRPersonaIx` must be >= 0
- `@twRMRootIx` must be > 0
- The root must exist

### Error Codes

| Code | Message |
|------|---------|
| 1 | Session is invalid |
| 2 | Root is invalid |
| 3 | Root does not exist |

## get_RMRoot

Reads a root and its celestial children, without a session.

### Parameters

| Parameter | Type | Description |
|-----------|------|-------------|
| `@sIPAddress` | NVARCHAR(16) | Client IP address |
| `@twRMRootIx` | BIGINT | The root |

### Returns

1. **Result set 0**: the root
2. **Result set 1**: its celestial children

### Tabs {.tabset}

#### SQL Server

```sql
EXEC dbo.get_RMRoot @sIPAddress = '127.0.0.1', @twRMRootIx = 1
```

#### MySQL

```sql
CALL get_RMRoot ('127.0.0.1', 1, @nResult);
```

###

---

**See also:** [RMRoot](../RMRoot) | [RMRoot Set Procedures](./Set) | [RMRoot Call Procedures](./Call)
