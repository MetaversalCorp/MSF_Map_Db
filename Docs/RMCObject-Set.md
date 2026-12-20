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

Updates the celestial object's type classification.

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

### set_RMCObject_Transform

Updates position, rotation, and scale. For an object with an orbit, the Position columns hold the orbit's precession rates instead of a position (see [Database Schema](../Database-Schema#rmcobject)).

#### Parameters

| Parameter | Type | Description |
|-----------|------|-------------|
| `@sIPAddress` | NVARCHAR(16) | Client IP address |
| `@twRPersonaIx` | BIGINT | Session persona index |
| `@twRMCObjectIx` | BIGINT | Object index |
| `@Transform_Position_dX/Y/Z` | FLOAT(53) | New position |
| `@Transform_Rotation_dX/Y/Z/W` | FLOAT(53) | New rotation (quaternion) |
| `@Transform_Scale_dX/Y/Z` | FLOAT(53) | New scale |

#### Tabs {.tabset}

##### SQL Server

```sql
EXEC dbo.set_RMCObject_Transform
    @sIPAddress = '127.0.0.1',
    @twRPersonaIx = 1,
    @twRMCObjectIx = 4,
    @Transform_Position_dX = 0,       -- an orbit's precession rates
    @Transform_Position_dY = 0,
    @Transform_Position_dZ = 0,
    @Transform_Rotation_dX = 0,
    @Transform_Rotation_dY = 0,
    @Transform_Rotation_dZ = 0.119,
    @Transform_Rotation_dW = 0.993,
    @Transform_Scale_dX = 1,
    @Transform_Scale_dY = 1,
    @Transform_Scale_dZ = 1
```

##### MySQL

```sql
CALL set_RMCObject_Transform(
    '127.0.0.1', 1, 4,
    0, 0, 0,
    0, 0, 0.119, 0.993,
    1, 1, 1,
    @nResult
);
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

Updates physical properties (mass, gravity, color, brightness, reflectivity).

#### Parameters

| Parameter | Type | Description |
|-----------|------|-------------|
| `@sIPAddress` | NVARCHAR(16) | Client IP address |
| `@twRPersonaIx` | BIGINT | Session persona index |
| `@twRMCObjectIx` | BIGINT | Object index |
| `@Properties_fMass` | FLOAT(24) | Mass |
| `@Properties_fGravity` | FLOAT(24) | Surface gravity |
| `@Properties_fColor` | FLOAT(24) | Colour as 0xRRGGBB; a star's temperature in kelvin |
| `@Properties_fBrightness` | FLOAT(24) | Brightness, or an orbit's node axis X |
| `@Properties_fReflectivity` | FLOAT(24) | Reflectivity, or an orbit's node axis Y |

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

### set_RMCObject_Orbit_Spin

Updates orbital and rotational parameters.

#### Parameters

| Parameter | Type | Description |
|-----------|------|-------------|
| `@sIPAddress` | NVARCHAR(16) | Client IP address |
| `@twRPersonaIx` | BIGINT | Session persona index |
| `@twRMCObjectIx` | BIGINT | Object index |
| `@Orbit_Spin_dttxPeriod` | BIGINT | Period in ticks (1/64 s); negative is retrograde |
| `@Orbit_Spin_dttxOrigin` | BIGINT | Phase offset in ticks (1/64 s) |
| `@Orbit_Spin_dA` | FLOAT(53) | Semi-major axis in metres |
| `@Orbit_Spin_dB` | FLOAT(53) | Semi-minor axis in metres |

#### Tabs {.tabset}

##### SQL Server

```sql
EXEC dbo.set_RMCObject_Orbit_Spin
    @sIPAddress = '127.0.0.1',
    @twRPersonaIx = 1,
    @twRMCObjectIx = 4,
    @Orbit_Spin_dttxPeriod = 2019686400,   -- 365.25 days
    @Orbit_Spin_dttxOrigin = 0,
    @Orbit_Spin_dA = 149598023000,
    @Orbit_Spin_dB = 149577110000
```

##### MySQL

```sql
CALL set_RMCObject_Orbit_Spin(
    '127.0.0.1', 1, 4,
    2019686400, 0, 149598023000, 149577110000,
    @nResult
);
```

####

---

## Child Object Creation

### set_RMCObject_RMCObject_Open

Creates a new celestial object as a child (e.g., moon under planet).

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

Creates a new terrestrial object on a celestial surface.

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
