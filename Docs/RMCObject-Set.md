# RMCObject Set Procedures

Set procedures modify RMCObject data and manage child objects. All set procedures generate events.

## Property Modification

### set_RMCObject_Name

Updates the celestial object's name.

#### Parameters

| Parameter | Type | Description |
|-----------|------|-------------|
| `@sIPAddress` | NVARCHAR(16) | Client IP address |
| `@twRPersonaIx` | BIGINT | Session persona index |
| `@twRMCObjectIx` | BIGINT | Object index |
| `@Name_wsRMCObjectId` | NVARCHAR(48) | New name |

#### Tabs {.tabset}

##### SQL Server

```sql
EXEC dbo.set_RMCObject_Name
    @sIPAddress = '127.0.0.1',
    @twRPersonaIx = 1,
    @twRMCObjectIx = 4,
    @Name_wsRMCObjectId = 'Terra'
```

##### MySQL

```sql
CALL set_RMCObject_Name('127.0.0.1', 1, 4, 'Terra', @nResult);
```

####

---

### set_RMCObject_Type

Changing a celestial object's type is not allowed: once the object is validated, the procedure fails with error 21, "A celestial object's type can't be changed", and changes nothing. Several columns mean different things for different types (`Transform_Position` is a body's precession, `Properties_fColor` a star's temperature, the `Resource` columns an attachment point's reference), so a new type would misread them.

#### Parameters

| Parameter | Type | Description |
|-----------|------|-------------|
| `@sIPAddress` | NVARCHAR(16) | Client IP address |
| `@twRPersonaIx` | BIGINT | Session persona index |
| `@twRMCObjectIx` | BIGINT | Object index |
| `@Type_bType` | TINYINT | New type (0-20) |
| `@Type_bSubtype` | TINYINT | New subtype |
| `@Type_bFiction` | TINYINT | Fiction flag |

#### Tabs {.tabset}

##### SQL Server

```sql
EXEC dbo.set_RMCObject_Type
    @sIPAddress = '127.0.0.1',
    @twRPersonaIx = 1,
    @twRMCObjectIx = 4,
    @Type_bType = 12,          -- Planet
    @Type_bSubtype = 0,
    @Type_bFiction = 0
```

##### MySQL

```sql
CALL set_RMCObject_Type('127.0.0.1', 1, 4, 12, 0, 0, @nResult);
```

####

---

### set_RMCObject_Owner

Transfers ownership of the celestial object.

#### Parameters

| Parameter | Type | Description |
|-----------|------|-------------|
| `@sIPAddress` | NVARCHAR(16) | Client IP address |
| `@twRPersonaIx` | BIGINT | Session persona index |
| `@twRMCObjectIx` | BIGINT | Object index |
| `@Owner_twRPersonaIx` | BIGINT | New owner persona index |

#### Tabs {.tabset}

##### SQL Server

```sql
EXEC dbo.set_RMCObject_Owner
    @sIPAddress = '127.0.0.1',
    @twRPersonaIx = 1,
    @twRMCObjectIx = 4,
    @Owner_twRPersonaIx = 2
```

##### MySQL

```sql
CALL set_RMCObject_Owner('127.0.0.1', 1, 4, 2, @nResult);
```

####

---

### Placement

A celestial object is placed in one of five forms, each set by its own procedure: a position, an orbit, a spin, a ring, or a body's precession. The forms share columns (see [Database Schema](../Database-Schema#rmcobject)), so each procedure writes every column of its form at once and setting one form replaces the others. `fBrightness` and `fReflectivity` hold an orbit's axis, so leaving an orbit resets them to 0. Rotation and scale are set separately and leave the placement alone. Each procedure sends the event of the same name (see [Event System](../Event-System)).

Which procedure places an object depends on what it is, and the others fail with error 21:

| Object | Placed by |
|--------|-----------|
| A ring: debris (type 16) whose subtype is ring (1) | `set_RMCObject_Ring` |
| Any other body: star (10), planet (12), moon (14), debris (16) or satellite (18) | `set_RMCObject_Precession` |
| Anything else | `set_RMCObject_Position`, `set_RMCObject_Orbit` or `set_RMCObject_Spin` |

### set_RMCObject_Position

Places the object at a position.

#### Parameters

| Parameter | Type | Description |
|-----------|------|-------------|
| `@sIPAddress` | NVARCHAR(16) | Client IP address |
| `@twRPersonaIx` | BIGINT | Session persona index |
| `@twRMCObjectIx` | BIGINT | Object index |
| `@Transform_Position_dX/Y/Z` | FLOAT(53) | Position (m) |

#### Tabs {.tabset}

##### SQL Server

```sql
EXEC dbo.set_RMCObject_Position
    @sIPAddress = '127.0.0.1',
    @twRPersonaIx = 1,
    @twRMCObjectIx = 4,
    @Transform_Position_dX = 0,
    @Transform_Position_dY = 0,
    @Transform_Position_dZ = 0
```

##### MySQL

```sql
CALL set_RMCObject_Position('127.0.0.1', 1, 4, 0, 0, 0, @nResult);
```

####

### set_RMCObject_Orbit

Places the object on an orbit: its ellipse, its precession and its node axis.

#### Parameters

| Parameter | Type | Description |
|-----------|------|-------------|
| `@sIPAddress` | NVARCHAR(16) | Client IP address |
| `@twRPersonaIx` | BIGINT | Session persona index |
| `@twRMCObjectIx` | BIGINT | Object index |
| `@Orbit_dttxPeriod` | BIGINT | Period in ticks (1/64 s), not 0; negative is retrograde |
| `@Orbit_dttxOrigin` | BIGINT | Phase offset in ticks, 0 to the period's magnitude |
| `@Orbit_dA` | FLOAT(53) | Semi-major axis (m), more than 0 |
| `@Orbit_dB` | FLOAT(53) | Semi-minor axis (m), more than 0 |
| `@Orbit_Precession_dX/Y/Z` | FLOAT(53) | Element rates (rad/tick), kept in the Position columns |
| `@Orbit_Axis_dX/dY` | FLOAT(53) | Node axis x and y (z is implied, so x^2 + y^2 at most 1), kept in `fBrightness` and `fReflectivity` |

#### Tabs {.tabset}

##### SQL Server

```sql
EXEC dbo.set_RMCObject_Orbit
    @sIPAddress = '127.0.0.1',
    @twRPersonaIx = 1,
    @twRMCObjectIx = 4,
    @Orbit_dttxPeriod = 2019686400,   -- 365.25 days
    @Orbit_dttxOrigin = 0,
    @Orbit_dA = 149598023000,
    @Orbit_dB = 149577110000,
    @Orbit_Precession_dX = 0,
    @Orbit_Precession_dY = 0,
    @Orbit_Precession_dZ = 0,
    @Orbit_Axis_dX = 0,
    @Orbit_Axis_dY = 0
```

##### MySQL

```sql
CALL set_RMCObject_Orbit(
    '127.0.0.1', 1, 4,
    2019686400, 0, 149598023000, 149577110000,
    0, 0, 0,
    0, 0,
    @nResult
);
```

####

### set_RMCObject_Spin

Places the object at a position and spins it about its +Z (a surface's daily rotation).

#### Parameters

| Parameter | Type | Description |
|-----------|------|-------------|
| `@sIPAddress` | NVARCHAR(16) | Client IP address |
| `@twRPersonaIx` | BIGINT | Session persona index |
| `@twRMCObjectIx` | BIGINT | Object index |
| `@Spin_dttxPeriod` | BIGINT | Period in ticks (1/64 s), not 0; negative is retrograde |
| `@Spin_dttxOrigin` | BIGINT | Phase offset in ticks, 0 to the period's magnitude |
| `@Transform_Position_dX/Y/Z` | FLOAT(53) | Position (m) |

#### Tabs {.tabset}

##### SQL Server

```sql
EXEC dbo.set_RMCObject_Spin
    @sIPAddress = '127.0.0.1',
    @twRPersonaIx = 1,
    @twRMCObjectIx = 4,
    @Spin_dttxPeriod = 5514502,       -- 23.93 hours
    @Spin_dttxOrigin = 0,
    @Transform_Position_dX = 0,
    @Transform_Position_dY = 0,
    @Transform_Position_dZ = 0
```

##### MySQL

```sql
CALL set_RMCObject_Spin('127.0.0.1', 1, 4, 5514502, 0, 0, 0, 0, @nResult);
```

####

### set_RMCObject_Ring

Makes a ring an annulus in its body's equatorial plane.

#### Parameters

| Parameter | Type | Description |
|-----------|------|-------------|
| `@sIPAddress` | NVARCHAR(16) | Client IP address |
| `@twRPersonaIx` | BIGINT | Session persona index |
| `@twRMCObjectIx` | BIGINT | Object index; must be a ring |
| `@Ring_dInner` | FLOAT(53) | Inner radius (m), more than 0 |
| `@Ring_dOuter` | FLOAT(53) | Outer radius (m), more than the inner |

#### Tabs {.tabset}

##### SQL Server

```sql
EXEC dbo.set_RMCObject_Ring
    @sIPAddress = '127.0.0.1',
    @twRPersonaIx = 1,
    @twRMCObjectIx = 4,
    @Ring_dInner = 68980000,
    @Ring_dOuter = 141740000
```

##### MySQL

```sql
CALL set_RMCObject_Ring('127.0.0.1', 1, 4, 68980000, 141740000, @nResult);
```

####

### set_RMCObject_Precession

Sets a body's axial precession: the rate at which its axis turns. A body sits at its system's origin, so it has no position of its own.

#### Parameters

| Parameter | Type | Description |
|-----------|------|-------------|
| `@sIPAddress` | NVARCHAR(16) | Client IP address |
| `@twRPersonaIx` | BIGINT | Session persona index |
| `@twRMCObjectIx` | BIGINT | Object index; must be a body other than a ring |
| `@Precession_dX/Y/Z` | FLOAT(53) | Precession (rad/tick), kept in the Position columns |

#### Tabs {.tabset}

##### SQL Server

```sql
EXEC dbo.set_RMCObject_Precession
    @sIPAddress = '127.0.0.1',
    @twRPersonaIx = 1,
    @twRMCObjectIx = 4,
    @Precession_dX = 0,
    @Precession_dY = 0,
    @Precession_dZ = 0
```

##### MySQL

```sql
CALL set_RMCObject_Precession('127.0.0.1', 1, 4, 0, 0, 0, @nResult);
```

####

### set_RMCObject_Rotation

Updates the rotation.

#### Parameters

| Parameter | Type | Description |
|-----------|------|-------------|
| `@sIPAddress` | NVARCHAR(16) | Client IP address |
| `@twRPersonaIx` | BIGINT | Session persona index |
| `@twRMCObjectIx` | BIGINT | Object index |
| `@Transform_Rotation_dX/Y/Z/W` | FLOAT(53) | Rotation (quaternion) |

#### Tabs {.tabset}

##### SQL Server

```sql
EXEC dbo.set_RMCObject_Rotation
    @sIPAddress = '127.0.0.1',
    @twRPersonaIx = 1,
    @twRMCObjectIx = 4,
    @Transform_Rotation_dX = 0,
    @Transform_Rotation_dY = 0,
    @Transform_Rotation_dZ = 0.119,
    @Transform_Rotation_dW = 0.993
```

##### MySQL

```sql
CALL set_RMCObject_Rotation('127.0.0.1', 1, 4, 0, 0, 0.119, 0.993, @nResult);
```

####

### set_RMCObject_Scale

Updates the scale.

#### Parameters

| Parameter | Type | Description |
|-----------|------|-------------|
| `@sIPAddress` | NVARCHAR(16) | Client IP address |
| `@twRPersonaIx` | BIGINT | Session persona index |
| `@twRMCObjectIx` | BIGINT | Object index |
| `@Transform_Scale_dX/Y/Z` | FLOAT(53) | Scale |

#### Tabs {.tabset}

##### SQL Server

```sql
EXEC dbo.set_RMCObject_Scale
    @sIPAddress = '127.0.0.1',
    @twRPersonaIx = 1,
    @twRMCObjectIx = 4,
    @Transform_Scale_dX = 1,
    @Transform_Scale_dY = 1,
    @Transform_Scale_dZ = 1
```

##### MySQL

```sql
CALL set_RMCObject_Scale('127.0.0.1', 1, 4, 1, 1, 1, @nResult);
```

####

---

### set_RMCObject_Bound

Updates the bounding box dimensions.

#### Parameters

| Parameter | Type | Description |
|-----------|------|-------------|
| `@sIPAddress` | NVARCHAR(16) | Client IP address |
| `@twRPersonaIx` | BIGINT | Session persona index |
| `@twRMCObjectIx` | BIGINT | Object index |
| `@Bound_dX` | FLOAT(53) | Bounding box X dimension |
| `@Bound_dY` | FLOAT(53) | Bounding box Y dimension |
| `@Bound_dZ` | FLOAT(53) | Bounding box Z dimension |

#### Tabs {.tabset}

##### SQL Server

```sql
EXEC dbo.set_RMCObject_Bound
    @sIPAddress = '127.0.0.1',
    @twRPersonaIx = 1,
    @twRMCObjectIx = 4,
    @Bound_dX = 6371000,
    @Bound_dY = 6371000,
    @Bound_dZ = 6371000
```

##### MySQL

```sql
CALL set_RMCObject_Bound('127.0.0.1', 1, 4, 6371000, 6371000, 6371000, @nResult);
```

####

---

### set_RMCObject_Resource

Updates the resource reference (3D model, texture, etc.).

#### Parameters

| Parameter | Type | Description |
|-----------|------|-------------|
| `@sIPAddress` | NVARCHAR(16) | Client IP address |
| `@twRPersonaIx` | BIGINT | Session persona index |
| `@twRMCObjectIx` | BIGINT | Object index |
| `@Resource_qwResource` | BIGINT | Resource identifier |
| `@Resource_sName` | NVARCHAR(48) | Resource name |
| `@Resource_sReference` | NVARCHAR(128) | Resource path/URL |

#### Tabs {.tabset}

##### SQL Server

```sql
EXEC dbo.set_RMCObject_Resource
    @sIPAddress = '127.0.0.1',
    @twRPersonaIx = 1,
    @twRMCObjectIx = 4,
    @Resource_qwResource = 1001,
    @Resource_sName = 'earth_hd',
    @Resource_sReference = 'models/planets/earth_8k.glb'
```

##### MySQL

```sql
CALL set_RMCObject_Resource(
    '127.0.0.1', 1, 4,
    1001, 'earth_hd', 'models/planets/earth_8k.glb',
    @nResult
);
```

####

---

### set_RMCObject_Properties

Updates physical properties (mass, gravity, color, brightness, reflectivity). On an orbit, `fBrightness` and `fReflectivity` hold its node axis, which only `set_RMCObject_Orbit` changes, so the two values passed here are ignored.

#### Parameters

| Parameter | Type | Description |
|-----------|------|-------------|
| `@sIPAddress` | NVARCHAR(16) | Client IP address |
| `@twRPersonaIx` | BIGINT | Session persona index |
| `@twRMCObjectIx` | BIGINT | Object index |
| `@Properties_fMass` | FLOAT(24) | Mass |
| `@Properties_fGravity` | FLOAT(24) | Surface gravity |
| `@Properties_fColor` | FLOAT(24) | Colour as 0xRRGGBB; a star's temperature in kelvin |
| `@Properties_fBrightness` | FLOAT(24) | Brightness; ignored on an orbit |
| `@Properties_fReflectivity` | FLOAT(24) | Reflectivity; ignored on an orbit |

#### Tabs {.tabset}

##### SQL Server

```sql
EXEC dbo.set_RMCObject_Properties
    @sIPAddress = '127.0.0.1',
    @twRPersonaIx = 1,
    @twRMCObjectIx = 4,
    @Properties_fMass = 0.000003,
    @Properties_fGravity = 9.8,
    @Properties_fColor = 4491519,     -- 0x4488FF
    @Properties_fBrightness = 0,
    @Properties_fReflectivity = 0.3
```

##### MySQL

```sql
CALL set_RMCObject_Properties(
    '127.0.0.1', 1, 4,
    0.000003, 9.8, 4491519, 0, 0.3,
    @nResult
);
```

####

---

## Child Object Creation

### set_RMCObject_RMCObject_Open

Creates a new celestial object as a child (e.g., moon under planet).

The placement columns must hold the one form the object's type and subtype allow, the form `set_RMCObject_Ring`, `_Precession`, `_Orbit`, `_Spin` or `_Position` would write:

- A ring has no period and no Position, and 0 < `dB` (inner) < `dA` (outer).
- Any other body has no period, `dA` or `dB`; its Position columns are its axial precession.
- Anything else has an orbit (period, `dA` and `dB` set; Position holds the orbit's precession rates and `fBrightness`/`fReflectivity` its node axis, x^2 + y^2 <= 1), a spin (period set, `dA` = `dB` = 0, Position an offset) or a position (period, `dA` and `dB` all 0).

Anything else fails with error 21 (`call_RMCObject_Validate_Placement`).

#### Parameters

| Parameter | Type | Description |
|-----------|------|-------------|
| `@sIPAddress` | NVARCHAR(16) | Client IP address |
| `@twRPersonaIx` | BIGINT | Session persona index |
| `@twRMCObjectIx` | BIGINT | Parent object index |
| `@Name_wsRMCObjectId` | NVARCHAR(48) | Child name |
| `@Type_bType` | TINYINT | Celestial type (0-20) |
| `@Type_bSubtype` | TINYINT | Subtype |
| `@Type_bFiction` | TINYINT | Fiction flag |
| `@Owner_twRPersonaIx` | BIGINT | Owner persona index |
| `@Resource_*` | Various | Resource reference |
| `@Transform_*` | Various | Position/rotation/scale |
| `@Orbit_Spin_*` | Various | Orbital parameters |
| `@Bound_*` | Various | Bounding box |
| `@Properties_*` | Various | Physical properties |

#### Returns

Returns a single result set with column `twRMCObjectIx` (BIGINT) - the index of the newly created object.

#### Tabs {.tabset}

##### SQL Server

```sql
EXEC dbo.set_RMCObject_RMCObject_Open
    @sIPAddress = '127.0.0.1',
    @twRPersonaIx = 1,
    @twRMCObjectIx = 4,        -- Earth
    @Name_wsRMCObjectId = 'Moon System',
    @Type_bType = 13,          -- Moon System
    @Type_bSubtype = 0,
    @Type_bFiction = 0,
    @Owner_twRPersonaIx = 1,
    @Resource_qwResource = 0,
    @Resource_sName = 'moon',
    @Resource_sReference = '',
    @Transform_Position_dX = 0,       -- an orbit's precession rates
    @Transform_Position_dY = 0,
    @Transform_Position_dZ = 0,
    @Transform_Rotation_dX = 0,
    @Transform_Rotation_dY = 0,
    @Transform_Rotation_dZ = 0,
    @Transform_Rotation_dW = 1,
    @Transform_Scale_dX = 1,
    @Transform_Scale_dY = 1,
    @Transform_Scale_dZ = 1,
    @Orbit_Spin_dttxPeriod = 151077888,    -- 27.32 days
    @Orbit_Spin_dttxOrigin = 0,
    @Orbit_Spin_dA = 384400000,
    @Orbit_Spin_dB = 383800000,
    @Bound_dX = 60000000,
    @Bound_dY = 60000000,
    @Bound_dZ = 60000000,
    @Properties_fMass = 0.0123,
    @Properties_fGravity = 1.62,
    @Properties_fColor = 11184810,    -- 0xAAAAAA
    @Properties_fBrightness = 0,      -- an orbit's node axis X
    @Properties_fReflectivity = 0     -- an orbit's node axis Y
```

##### MySQL

```sql
CALL set_RMCObject_RMCObject_Open(
    '127.0.0.1', 1, 4,
    'Moon System', 13, 0, 0, 1,
    0, 'moon', '',
    0, 0, 0,
    0, 0, 0, 1,
    1, 1, 1,
    151077888, 0, 384400000, 383800000,
    60000000, 60000000, 60000000,
    0.0123, 1.62, 11184810, 0, 0
);
```

####

---

### set_RMCObject_RMTObject_Open

Creates a new terrestrial object on a celestial surface, places it, and records an `RMTOBJECT_OPEN` event. With `@bCoord` 0 (Nul) the transform passed in places it; with any other system `@dA`, `@dB` and `@dC` do, and the transform passed in is ignored. Either way the object's stored transform, and the one the event carries, is the one its matrices give relative to the surface.

#### Parameters

| Parameter | Type | Description |
|-----------|------|-------------|
| `@sIPAddress` | NVARCHAR(16) | Client IP address |
| `@twRPersonaIx` | BIGINT | Session persona index |
| `@twRMCObjectIx` | BIGINT | Parent celestial object index |
| `@Name_wsRMTObjectId` | NVARCHAR(48) | Child name |
| `@Type_bType` | TINYINT | Terrestrial type (0-11) |
| `@Type_bSubtype` | TINYINT | Subtype |
| `@Type_bFiction` | TINYINT | Fiction flag |
| `@Owner_twRPersonaIx` | BIGINT | Owner persona index |
| `@Resource_*` | Various | Resource reference |
| `@Transform_*` | Various | Position/rotation/scale |
| `@Bound_*` | Various | Bounding box |
| `@Properties_*` | Various | Terrain properties |
| `@bCoord` | TINYINT | Coordinate system (0=Nul, 1=Car, 2=Cyl, 3=Geo) |
| `@dA` | FLOAT(53) | Coordinate A value |
| `@dB` | FLOAT(53) | Coordinate B value |
| `@dC` | FLOAT(53) | Coordinate C value |

#### Returns

Returns a single result set with column `twRMTObjectIx` (BIGINT) - the index of the newly created object.

#### Tabs {.tabset}

##### SQL Server

```sql
-- First create a surface on Earth; returns a result set holding its twRMCObjectIx
EXEC dbo.set_RMCObject_RMCObject_Open
    @sIPAddress = '127.0.0.1',
    @twRPersonaIx = 1,
    @twRMCObjectIx = 4,        -- Earth
    @Name_wsRMCObjectId = 'Earth Surface',
    @Type_bType = 20,          -- Surface
    -- ... parameters ...

-- Then create a country on the surface
EXEC dbo.set_RMCObject_RMTObject_Open
    @sIPAddress = '127.0.0.1',
    @twRPersonaIx = 1,
    @twRMCObjectIx = 5,        -- Earth Surface, returned above
    @Name_wsRMTObjectId = 'United States',
    @Type_bType = 4,           -- Country
    -- ... parameters ...
```

##### MySQL

```sql
-- Create surface, then country
CALL set_RMCObject_RMCObject_Open(
    '127.0.0.1', 1, 4,
    'Earth Surface', 20, 0, 0, 1,
    -- ... parameters ...
);

CALL set_RMCObject_RMTObject_Open(
    '127.0.0.1', 1, 5,         -- Earth Surface, returned above
    'United States', 4, 0, 0, 1,
    -- ... parameters ...
);
```

####

---

## Child Object Deletion

### set_RMCObject_RMCObject_Close

Deletes a celestial child object.

#### Parameters

| Parameter | Type | Description |
|-----------|------|-------------|
| `@sIPAddress` | NVARCHAR(16) | Client IP address |
| `@twRPersonaIx` | BIGINT | Session persona index |
| `@twRMCObjectIx` | BIGINT | Parent object index |
| `@twRMCObjectIx_Close` | BIGINT | Child object to delete |
| `@bDeleteAll` | TINYINT | 1 = delete all descendants, 0 = fail if has children |

#### Tabs {.tabset}

##### SQL Server

```sql
EXEC dbo.set_RMCObject_RMCObject_Close
    @sIPAddress = '127.0.0.1',
    @twRPersonaIx = 1,
    @twRMCObjectIx = 4,           -- Parent (Earth)
    @twRMCObjectIx_Close = 5,     -- Child to delete (Moon System)
    @bDeleteAll = 1
```

##### MySQL

```sql
CALL set_RMCObject_RMCObject_Close('127.0.0.1', 1, 4, 5, 1, @nResult);
```

####

#### Behavior

- Validates the parent object and access permissions
- If `@bDeleteAll = 1`, recursively deletes all descendants
- If `@bDeleteAll = 0`, fails if the object has children
- Generates close events for all deleted objects
- Cannot be undone

---

### set_RMCObject_RMTObject_Close

Deletes a terrestrial child object.

#### Parameters

| Parameter | Type | Description |
|-----------|------|-------------|
| `@sIPAddress` | NVARCHAR(16) | Client IP address |
| `@twRPersonaIx` | BIGINT | Session persona index |
| `@twRMCObjectIx` | BIGINT | Parent object index |
| `@twRMTObjectIx_Close` | BIGINT | Child object to delete |
| `@bDeleteAll` | TINYINT | 1 = delete all descendants, 0 = fail if has children |

#### Tabs {.tabset}

##### SQL Server

```sql
EXEC dbo.set_RMCObject_RMTObject_Close
    @sIPAddress = '127.0.0.1',
    @twRPersonaIx = 1,
    @twRMCObjectIx = 10,          -- Surface
    @twRMTObjectIx_Close = 100,   -- Country to delete
    @bDeleteAll = 1
```

##### MySQL

```sql
CALL set_RMCObject_RMTObject_Close('127.0.0.1', 1, 10, 100, 1, @nResult);
```

####

#### Behavior

- Validates the parent object and access permissions
- If `@bDeleteAll = 1`, recursively deletes all terrestrial and physical descendants
- If `@bDeleteAll = 0`, fails if the object has children
- Generates close events for all deleted objects
- Cannot be undone

---

**See also:** [RMCObject](../RMCObject) | [RMCObject Get Procedures](./Get) | [RMCObject Search Procedures](./Search) | [RMCObject Call Procedures](./Call)
