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

Finds the centre and bounding box of a region that will be a child of `@twRMTParentIx`, given the geodetic latitude and longitude of points around it. The region stands on the ellipsoid of the Geo mantle above the parent (see [Geo Procedures](./Call#geo-procedures)).

### Prerequisites

1. `RMTMatrix` and `RMTSubsurface` must have no rows for object 999999999 (the procedure uses that index as scratch space).
2. A temporary table must hold the region's points: `#Node` in SQL Server, `_Node` in MySQL. The box holds these points, not the edges between them, so a region list gives its corners and the farthest point of each edge.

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
| `@twRMTParentIx` | BIGINT | The terrestrial object the region will be placed under |
| `@dHeight` | FLOAT(53) | How far the box reaches above the surface, in metres |
| `@dDepth` | FLOAT(53) | How far the box reaches below the surface, in metres |

### Returns

One row:

| Column | Type | Description |
|--------|------|-------------|
| `dLatitude` | FLOAT(53) | Geodetic latitude of the region's centre (degrees) |
| `dLongitude` | FLOAT(53) | Longitude of the region's centre (degrees) |
| `dAltitude` | FLOAT(53) | Altitude of the bottom of the box, along the normal at the centre (metres, negative below the surface) |
| `Bound_dX` | FLOAT(53) | Full east-west width |
| `Bound_dY` | FLOAT(53) | Full north-south width |
| `Bound_dZ` | FLOAT(53) | Height, from the bottom of the box to `@dHeight` above the surface at the centre |

Without a Geo mantle above the parent every column is NULL.

Placing the new object with Geo coordinates (`dLatitude`, `dLongitude`, `dAltitude`) puts its origin at the bottom of the box, in the middle of X and Y, as a terrestrial bound requires.

### Tabs {.tabset}

#### SQL Server

```sql
EXEC dbo.get_RMTObject_Compute
    @twRMTParentIx = 1,
    @dHeight = 100,
    @dDepth = 50
```

#### MySQL

```sql
CALL get_RMTObject_Compute (1, 100, 50);
```

###

### Behavior

1. Takes every point twice, `@dHeight` above and `@dDepth` below the ellipsoid along its own normal, in the mantle's frame (+Z through the north pole, +X at latitude 0, longitude 0).
2. Takes the middle of the points' latitude and longitude ranges as a first centre.
3. Builds a local frame at that centre with `call_RMTMatrix_Geo` (+X east, +Y north, +Z up) and converts every point into it.
4. If the points' X and Y extent is not centred on the origin, moves the centre most of the way toward its middle (through the ellipsoid's normal there) and repeats, at most 10 times.
5. Measures the box at the centre returned: each half-width is the farthest point on either side, the bottom is the lowest point, and the top is `@dHeight` above the centre.

---

**See also:** [RMTObject](../RMTObject) | [RMTObject Search Procedures](./Search) | [RMTObject Set Procedures](./Set) | [RMTObject Call Procedures](./Call)
