# RMCObject Get Procedures

Get procedures read a celestial object and its children without changing anything. Each result set has one `Object` column holding one [object JSON](../Core-Concepts#object-json) string per row.

## get_RMCObject_Update

Reads a celestial object and its children, for a session.

### Parameters

| Parameter | Type | Description |
|-----------|------|-------------|
| `@sIPAddress` | NVARCHAR(16) | Client IP address |
| `@twRPersonaIx` | BIGINT | Session persona |
| `@twRMCObjectIx` | BIGINT | The celestial object |

### Returns

1. **Result set 0**: the object (`ObjectHead.wFlags` = `0x20`)
2. **Result set 1**: its children (`ObjectHead.wFlags` = `0x10`): terrestrial objects if it is a surface (type 20), celestial objects otherwise

### Tabs {.tabset}

#### SQL Server

```sql
EXEC dbo.get_RMCObject_Update
    @sIPAddress = '127.0.0.1',
    @twRPersonaIx = 1,
    @twRMCObjectIx = 1
```

#### MySQL

```sql
CALL get_RMCObject_Update ('127.0.0.1', 1, 1, @nResult);
```

###

### Validation

- `@twRPersonaIx` must be >= 0
- `@twRMCObjectIx` must be > 0
- The object must exist

### Error Codes

| Code | Message |
|------|---------|
| 1 | Session is invalid |
| 2 | CObject is invalid |
| 3 | CObject does not exist |

## get_RMCObject

The same read without a session.

### Parameters

| Parameter | Type | Description |
|-----------|------|-------------|
| `@sIPAddress` | NVARCHAR(16) | Client IP address |
| `@twRMCObjectIx` | BIGINT | The celestial object |

### Returns

The same two result sets as `get_RMCObject_Update`.

### Tabs {.tabset}

#### SQL Server

```sql
EXEC dbo.get_RMCObject @sIPAddress = '127.0.0.1', @twRMCObjectIx = 1
```

#### MySQL

```sql
CALL get_RMCObject ('127.0.0.1', 1, @nResult);
```

###

---

**See also:** [RMCObject](../RMCObject) | [RMCObject Search Procedures](./Search) | [RMCObject Set Procedures](./Set) | [RMCObject Call Procedures](./Call)
