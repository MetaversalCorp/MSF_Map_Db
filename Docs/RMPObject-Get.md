# RMPObject Get Procedures

Get procedures read a physical object and its children without changing anything. Each result set has one `Object` column holding one [object JSON](../Core-Concepts#object-json) string per row.

## get_RMPObject_Update

Reads a physical object and its children, for a session.

### Parameters

| Parameter | Type | Description |
|-----------|------|-------------|
| `@sIPAddress` | NVARCHAR(16) | Client IP address |
| `@twRPersonaIx` | BIGINT | Session persona |
| `@twRMPObjectIx` | BIGINT | The physical object |

### Returns

1. **Result set 0**: the object (`ObjectHead.wFlags` = `0x20`)
2. **Result set 1**: its physical children (`ObjectHead.wFlags` = `0x10`)

### Tabs {.tabset}

#### SQL Server

```sql
EXEC dbo.get_RMPObject_Update
    @sIPAddress = '127.0.0.1',
    @twRPersonaIx = 1,
    @twRMPObjectIx = 1000
```

#### MySQL

```sql
CALL get_RMPObject_Update ('127.0.0.1', 1, 1000, @nResult);
```

###

### Validation

- `@twRPersonaIx` must be >= 0
- `@twRMPObjectIx` must be > 0
- The object must exist

### Error Codes

| Code | Message |
|------|---------|
| 1 | Session is invalid |
| 2 | PObject is invalid |
| 3 | PObject does not exist |

## get_RMPObject

The same read without a session.

### Parameters

| Parameter | Type | Description |
|-----------|------|-------------|
| `@sIPAddress` | NVARCHAR(16) | Client IP address |
| `@twRMPObjectIx` | BIGINT | The physical object |

### Returns

The same two result sets as `get_RMPObject_Update`.

### Tabs {.tabset}

#### SQL Server

```sql
EXEC dbo.get_RMPObject @sIPAddress = '127.0.0.1', @twRMPObjectIx = 1000
```

#### MySQL

```sql
CALL get_RMPObject ('127.0.0.1', 1000, @nResult);
```

###

---

**See also:** [RMPObject](../RMPObject) | [RMPObject Set Procedures](./Set) | [RMPObject Call Procedures](./Call)
