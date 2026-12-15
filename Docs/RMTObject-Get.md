# RMTObject Get Procedures

Get procedures read a terrestrial object and its children without changing anything. Each object result set has one `Object` column holding one [object JSON](../Core-Concepts#object-json) string per row.

## get_RMTObject_Update

Reads a terrestrial object and its children, for a session.

### Parameters

| Parameter | Type | Description |
|-----------|------|-------------|
| `@sIPAddress` | NVARCHAR(16) | Client IP address |
| `@twRPersonaIx` | BIGINT | Session persona |
| `@twRMTObjectIx` | BIGINT | The terrestrial object |

### Returns

1. **Result set 0**: the object (`ObjectHead.wFlags` = `0x20`)
2. **Result set 1**: its children (`ObjectHead.wFlags` = `0x10`): physical objects if it is a parcel (type 11), terrestrial objects otherwise

### Tabs {.tabset}

#### SQL Server

```sql
EXEC dbo.get_RMTObject_Update
    @sIPAddress = '127.0.0.1',
    @twRPersonaIx = 1,
    @twRMTObjectIx = 100
```

#### MySQL

```sql
CALL get_RMTObject_Update ('127.0.0.1', 1, 100, @nResult);
```

###

### Validation

- `@twRPersonaIx` must be >= 0
- `@twRMTObjectIx` must be > 0
- The object must exist

### Error Codes

| Code | Message |
|------|---------|
| 1 | Session is invalid |
| 2 | TObject is invalid |
| 3 | TObject does not exist |

## get_RMTObject

The same read without a session.

### Parameters

| Parameter | Type | Description |
|-----------|------|-------------|
| `@sIPAddress` | NVARCHAR(16) | Client IP address |
| `@twRMTObjectIx` | BIGINT | The terrestrial object |

### Returns

The same two result sets as `get_RMTObject_Update`.

### Tabs {.tabset}

#### SQL Server

```sql
EXEC dbo.get_RMTObject @sIPAddress = '127.0.0.1', @twRMTObjectIx = 100
```

#### MySQL

```sql
CALL get_RMTObject ('127.0.0.1', 100, @nResult);
```

###

---

## get_RMTObject_Compute

Finds the centre and bounding box of a region on a sphere, given the latitude and longitude of points around it.

### Prerequisites

1. `RMTMatrix` and `RMTSubsurface` must have no rows for object 999999999 (the procedure uses that index as scratch space).
2. A temporary `#Node` table must hold the region's points:

```sql
CREATE TABLE #Node
(
   dLatitude   FLOAT(53),
   dLongitude  FLOAT(53)
)
```

### Parameters

| Parameter | Type | Description |
|-----------|------|-------------|
| `@dRad` | FLOAT(53) | Sphere radius in metres (6371000 for Earth) |
| `@dHeight` | FLOAT(53) | How far the box reaches above the surface, in metres |
| `@dDepth` | FLOAT(53) | How far the box reaches below the surface, in metres |

### Returns

One row:

| Column | Type | Description |
|--------|------|-------------|
| `dLatitude` | FLOAT(53) | Latitude of the region's centre (degrees) |
| `dLongitude` | FLOAT(53) | Longitude of the region's centre (degrees) |
| `dRadius` | FLOAT(53) | Distance from the sphere's centre to the bottom of the box |
| `Bound_dX` | FLOAT(53) | Full east-west width |
| `Bound_dY` | FLOAT(53) | Full north-south width |
| `Bound_dZ` | FLOAT(53) | Height, from the bottom of the box to `@dHeight` above the surface |

### Tabs {.tabset}

#### SQL Server

```sql
EXEC dbo.get_RMTObject_Compute
    @dRad = 6371000,
    @dHeight = 100,
    @dDepth = 50
```

#### MySQL

```sql
CALL get_RMTObject_Compute (6371000, 100, 50);
```

###

### Behavior

The procedure repeats up to 10 times to centre the region:

1. Converts every `#Node` point to Cartesian coordinates on the sphere (+Z through the north pole, +X at latitude 0, longitude 0).
2. Takes the middle of the points' latitude and longitude ranges as a first centre.
3. Builds a local frame at that centre with `call_RMTMatrix_Geo` (+X east, +Y north, +Z up).
4. Converts every point into that frame and takes the bounding box of their X and Y.
5. If the box is not centred, moves the centre toward the box's middle and repeats.

The box then covers the points' X and Y extent (widened to `@dHeight` above the surface) and runs from `@dDepth` below the surface at the region's edge up to `@dHeight` above it.

---

**See also:** [RMTObject](../RMTObject) | [RMTObject Search Procedures](./Search) | [RMTObject Set Procedures](./Set) | [RMTObject Call Procedures](./Call)
