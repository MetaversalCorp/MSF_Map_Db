# RMCObject Call Procedures

Call procedures are internal procedures for events, validation, and utilities.

## Event Procedures

### call_RMCObject_Event_Name

Generates an event when the object's name changes. Updates the database and inserts an event record into the `#Event` temporary table.

#### Parameters

| Parameter | Type | Description |
|-----------|------|-------------|
| `@twRMCObjectIx` | BIGINT | Object index |
| `@Name_wsRMCObjectId` | NVARCHAR(48) | New name |

#### Tabs {.tabset}

##### SQL Server

```sql
EXEC dbo.call_RMCObject_Event_Name
    @twRMCObjectIx = 4,
    @Name_wsRMCObjectId = 'Terra'
```

##### MySQL

```sql
CALL call_RMCObject_Event_Name(4, 'Terra');
```

####

#### Generated Event

```json
{ "wsName": "Terra" }
```

---

### call_RMCObject_Event_Type

Generates an event when the celestial object's type classification changes. Updates the database and inserts an event record into the `#Event` temporary table. Its only caller, [set_RMCObject_Type](./Set#set_rmcobject_type), always fails, because a celestial object's type can't be changed.

#### Parameters

| Parameter | Type | Description |
|-----------|------|-------------|
| `@twRMCObjectIx` | BIGINT | Object index |
| `@Type_bType` | TINYINT | Celestial type (0-20) |
| `@Type_bSubtype` | TINYINT | Subtype |
| `@Type_bFiction` | TINYINT | 0=real, 1=fictional |

#### Tabs {.tabset}

##### SQL Server

```sql
EXEC dbo.call_RMCObject_Event_Type
    @twRMCObjectIx = 4,
    @Type_bType = 12,          -- Planet
    @Type_bSubtype = 0,
    @Type_bFiction = 0
```

##### MySQL

```sql
CALL call_RMCObject_Event_Type(4, 12, 0, 0);
```

####

#### Generated Event

The type decides how the object's other columns are read, so the event carries the type together with the placement, colour and resource groups ([Change Events](../Event-System#change-events)):

```json
{ "bType": 12, "bSubtype": 0, "bFiction": 0, "dv3Precession": [0, 0, 0], "fBrightness": 0, "fReflectivity": 0.3, "rgbColor": "4488FF", "Resource": { "qwResource": 0, "sName": "", "sReference": "" } }
```

---

### call_RMCObject_Event_Owner

Changes the owner of the celestial object. The owner is not sent to clients, so no event is recorded and `ObjectHead_twEventIz` does not advance.

#### Parameters

| Parameter | Type | Description |
|-----------|------|-------------|
| `@twRMCObjectIx` | BIGINT | Object index |
| `@Owner_twRPersonaIx` | BIGINT | New owner persona index |

#### Tabs {.tabset}

##### SQL Server

```sql
EXEC dbo.call_RMCObject_Event_Owner
    @twRMCObjectIx = 4,
    @Owner_twRPersonaIx = 2
```

##### MySQL

```sql
CALL call_RMCObject_Event_Owner(4, 2, @bError);
```

####

---

### call_RMCObject_Event_Position

Places the object at a position: sets the Position columns and clears the orbit columns. Leaving an orbit resets `fBrightness` and `fReflectivity` to 0. Inserts an event record into the `#Event` temporary table.

#### Parameters

| Parameter | Type | Description |
|-----------|------|-------------|
| `@twRMCObjectIx` | BIGINT | Object index |
| `@Transform_Position_dX/Y/Z` | FLOAT(53) | Position (m) |

#### Tabs {.tabset}

##### SQL Server

```sql
EXEC dbo.call_RMCObject_Event_Position @twRMCObjectIx = 4, @Transform_Position_dX = 0, @Transform_Position_dY = 0, @Transform_Position_dZ = 0
```

##### MySQL

```sql
CALL call_RMCObject_Event_Position(4, 0, 0, 0, @bError);
```

####

#### Generated Event

The event carries the placement group ([Change Events](../Event-System#change-events)). For a planet system:

```json
{ "dp3Position": [0, 0, 0], "fBrightness": 0, "fReflectivity": 0 }
```

---

### call_RMCObject_Event_Orbit

Places the object on an orbit: sets the orbit columns, the precession (in the Position columns) and the node axis (in `fBrightness` and `fReflectivity`). Inserts an event record into the `#Event` temporary table.

#### Parameters

| Parameter | Type | Description |
|-----------|------|-------------|
| `@twRMCObjectIx` | BIGINT | Object index |
| `@Orbit_dttxPeriod` | BIGINT | Period in ticks (1/64 s); negative is retrograde |
| `@Orbit_dttxOrigin` | BIGINT | Phase offset in ticks |
| `@Orbit_dA` | FLOAT(53) | Semi-major axis (m) |
| `@Orbit_dB` | FLOAT(53) | Semi-minor axis (m) |
| `@Orbit_Precession_dX/Y/Z` | FLOAT(53) | Element rates (rad/tick) |
| `@Orbit_Axis_dX/dY` | FLOAT(53) | Node axis x and y |

#### Tabs {.tabset}

##### SQL Server

```sql
EXEC dbo.call_RMCObject_Event_Orbit @twRMCObjectIx = 4, @Orbit_dttxPeriod = 2019686400, @Orbit_dttxOrigin = 0, @Orbit_dA = 149598023000, @Orbit_dB = 149577110000,
     @Orbit_Precession_dX = 0, @Orbit_Precession_dY = 0, @Orbit_Precession_dZ = 0, @Orbit_Axis_dX = 0, @Orbit_Axis_dY = 0
```

##### MySQL

```sql
CALL call_RMCObject_Event_Orbit(4, 2019686400, 0, 149598023000, 149577110000, 0, 0, 0, 0, 0, @bError);
```

####

#### Generated Event

The event carries the placement group ([Change Events](../Event-System#change-events)):

```json
{ "Orbit": { "dttxPeriod": 2019686400, "dttxOrigin": 0, "dA": 149598023000, "dB": 149577110000, "d3Precession": [0, 0, 0], "dv3Axis": [0, 0, 1] } }
```

---

### call_RMCObject_Event_Spin

Places the object at a position and spins it: sets the period, origin and Position columns and clears the axes. Leaving an orbit resets `fBrightness` and `fReflectivity` to 0. Inserts an event record into the `#Event` temporary table.

#### Parameters

| Parameter | Type | Description |
|-----------|------|-------------|
| `@twRMCObjectIx` | BIGINT | Object index |
| `@Spin_dttxPeriod` | BIGINT | Period in ticks (1/64 s); negative is retrograde |
| `@Spin_dttxOrigin` | BIGINT | Phase offset in ticks |
| `@Transform_Position_dX/Y/Z` | FLOAT(53) | Position (m) |

#### Tabs {.tabset}

##### SQL Server

```sql
EXEC dbo.call_RMCObject_Event_Spin @twRMCObjectIx = 4, @Spin_dttxPeriod = 5514502, @Spin_dttxOrigin = 0, @Transform_Position_dX = 0, @Transform_Position_dY = 0, @Transform_Position_dZ = 0
```

##### MySQL

```sql
CALL call_RMCObject_Event_Spin(4, 5514502, 0, 0, 0, 0, @bError);
```

####

#### Generated Event

The event carries the placement group ([Change Events](../Event-System#change-events)):

```json
{ "Spin": { "dttxPeriod": 5514502, "dttxOrigin": 0 }, "dp3Position": [0, 0, 0], "fBrightness": 0, "fReflectivity": 0.3 }
```

---

### call_RMCObject_Event_Ring

Makes a ring an annulus: clears the period, origin and Position columns and keeps the outer radius in `Orbit_Spin_dA`, the inner in `Orbit_Spin_dB`. Leaving an orbit resets `fBrightness` and `fReflectivity` to 0. Inserts an event record into the `#Event` temporary table.

#### Parameters

| Parameter | Type | Description |
|-----------|------|-------------|
| `@twRMCObjectIx` | BIGINT | Object index |
| `@Ring_dInner` | FLOAT(53) | Inner radius (m) |
| `@Ring_dOuter` | FLOAT(53) | Outer radius (m) |

#### Tabs {.tabset}

##### SQL Server

```sql
EXEC dbo.call_RMCObject_Event_Ring @twRMCObjectIx = 4, @Ring_dInner = 68980000, @Ring_dOuter = 141740000
```

##### MySQL

```sql
CALL call_RMCObject_Event_Ring(4, 68980000, 141740000, @bError);
```

####

#### Generated Event

The event carries the placement group ([Change Events](../Event-System#change-events)):

```json
{ "Ring": { "dInner": 68980000, "dOuter": 141740000 }, "fBrightness": 0, "fReflectivity": 0.5 }
```

---

### call_RMCObject_Event_Precession

Sets a body's axial precession: sets the Position columns and clears the orbit columns. Leaving an orbit resets `fBrightness` and `fReflectivity` to 0. Inserts an event record into the `#Event` temporary table.

#### Parameters

| Parameter | Type | Description |
|-----------|------|-------------|
| `@twRMCObjectIx` | BIGINT | Object index |
| `@Precession_dX/Y/Z` | FLOAT(53) | Precession (rad/tick) |

#### Tabs {.tabset}

##### SQL Server

```sql
EXEC dbo.call_RMCObject_Event_Precession @twRMCObjectIx = 4, @Precession_dX = 0, @Precession_dY = 0, @Precession_dZ = 0
```

##### MySQL

```sql
CALL call_RMCObject_Event_Precession(4, 0, 0, 0, @bError);
```

####

#### Generated Event

The event carries the placement group ([Change Events](../Event-System#change-events)). For a planet:

```json
{ "dv3Precession": [0, 0, 0], "fBrightness": 0, "fReflectivity": 0.3 }
```

---

### call_RMCObject_Event_Rotation

Updates the rotation. Inserts an event record into the `#Event` temporary table.

#### Parameters

| Parameter | Type | Description |
|-----------|------|-------------|
| `@twRMCObjectIx` | BIGINT | Object index |
| `@Transform_Rotation_dX/Y/Z/W` | FLOAT(53) | Rotation (quaternion) |

#### Tabs {.tabset}

##### SQL Server

```sql
EXEC dbo.call_RMCObject_Event_Rotation @twRMCObjectIx = 4, @Transform_Rotation_dX = 0, @Transform_Rotation_dY = 0, @Transform_Rotation_dZ = 0.119, @Transform_Rotation_dW = 0.993
```

##### MySQL

```sql
CALL call_RMCObject_Event_Rotation(4, 0, 0, 0.119, 0.993, @bError);
```

####

#### Generated Event

The event carries the rotation:

```json
{ "dq4Rotation": [0, 0, 0.119, 0.993] }
```

---

### call_RMCObject_Event_Scale

Updates the scale. Inserts an event record into the `#Event` temporary table.

#### Parameters

| Parameter | Type | Description |
|-----------|------|-------------|
| `@twRMCObjectIx` | BIGINT | Object index |
| `@Transform_Scale_dX/Y/Z` | FLOAT(53) | Scale |

#### Tabs {.tabset}

##### SQL Server

```sql
EXEC dbo.call_RMCObject_Event_Scale @twRMCObjectIx = 4, @Transform_Scale_dX = 1, @Transform_Scale_dY = 1, @Transform_Scale_dZ = 1
```

##### MySQL

```sql
CALL call_RMCObject_Event_Scale(4, 1, 1, 1, @bError);
```

####

#### Generated Event

The event carries the scale:

```json
{ "dd3Scale": [1, 1, 1] }
```

---

### call_RMCObject_Event_Bound

Generates an event when the celestial object's bounding box dimensions change. Updates the database and inserts an event record into the `#Event` temporary table.

#### Parameters

| Parameter | Type | Description |
|-----------|------|-------------|
| `@twRMCObjectIx` | BIGINT | Object index |
| `@Bound_dX` | FLOAT(53) | Bounding box X dimension (radius) |
| `@Bound_dY` | FLOAT(53) | Bounding box Y dimension (radius) |
| `@Bound_dZ` | FLOAT(53) | Bounding box Z dimension (radius) |

#### Tabs {.tabset}

##### SQL Server

```sql
EXEC dbo.call_RMCObject_Event_Bound
    @twRMCObjectIx = 4,
    @Bound_dX = 6371000,       -- Earth radius in metres
    @Bound_dY = 6371000,
    @Bound_dZ = 6371000
```

##### MySQL

```sql
CALL call_RMCObject_Event_Bound(4, 6371000, 6371000, 6371000);
```

####

#### Generated Event

```json
{ "dd3Bound": [6371000, 6371000, 6371000] }
```

---

### call_RMCObject_Event_Resource

Generates an event when the celestial object's resource reference (3D model, texture, etc.) changes. Updates the database and inserts an event record into the `#Event` temporary table.

#### Parameters

| Parameter | Type | Description |
|-----------|------|-------------|
| `@twRMCObjectIx` | BIGINT | Object index |
| `@Resource_qwResource` | BIGINT | Resource identifier |
| `@Resource_sName` | NVARCHAR(48) | Resource name |
| `@Resource_sReference` | NVARCHAR(128) | Resource path/URL |

#### Tabs {.tabset}

##### SQL Server

```sql
EXEC dbo.call_RMCObject_Event_Resource
    @twRMCObjectIx = 4,
    @Resource_qwResource = 1001,
    @Resource_sName = 'earth_hd',
    @Resource_sReference = 'models/planets/earth_8k.glb'
```

##### MySQL

```sql
CALL call_RMCObject_Event_Resource(
    4,
    1001,
    'earth_hd',
    'models/planets/earth_8k.glb'
);
```

####

#### Generated Event

An attachment point (subtype 255) writes `sAttachment` instead of `Resource`:

```json
{ "Resource": { "qwResource": 1001, "sName": "earth_hd", "sReference": "models/planets/earth_8k.glb" } }
```

---

### call_RMCObject_Event_Properties

Generates an event when physical properties change. Updates the database and inserts an event record into the `#Event` temporary table. An orbit keeps its `fBrightness` and `fReflectivity`, which hold its node axis.

#### Parameters

| Parameter | Type | Description |
|-----------|------|-------------|
| `@twRMCObjectIx` | BIGINT | Object index |
| `@Properties_fMass` | FLOAT(24) | Mass |
| `@Properties_fGravity` | FLOAT(24) | Surface gravity |
| `@Properties_fColor` | FLOAT(24) | Colour as 0xRRGGBB; a star's temperature in kelvin |
| `@Properties_fBrightness` | FLOAT(24) | Brightness; ignored on an orbit |
| `@Properties_fReflectivity` | FLOAT(24) | Reflectivity; ignored on an orbit |

#### Tabs {.tabset}

##### SQL Server

```sql
EXEC dbo.call_RMCObject_Event_Properties
    @twRMCObjectIx = 4,
    @Properties_fMass = 0.000003,
    @Properties_fGravity = 9.8,
    @Properties_fColor = 4491519,     -- 0x4488FF
    @Properties_fBrightness = 0,
    @Properties_fReflectivity = 0.3
```

##### MySQL

```sql
CALL call_RMCObject_Event_Properties(4, 0.000003, 9.8, 4491519, 0, 0.3);
```

####

#### Generated Event

An orbit keeps its node axis in `fBrightness` and `fReflectivity`, and a star's `fColor` is a temperature, so the event carries the mass and gravity with the colour and placement groups ([Change Events](../Event-System#change-events)). For a planet body:

```json
{ "fMass": 3e-06, "fGravity": 9.8, "rgbColor": "4488FF", "dv3Precession": [0, 0, 0], "fBrightness": 0, "fReflectivity": 0.3 }
```

---

### call_RMCObject_Event_RMCObject_Open

Generates an event when a new celestial child object is created (e.g., a moon under a planet). Inserts the new object into the database and inserts an event record into the `#Event` temporary table with complete child object data.

#### Parameters

| Parameter | Type | Description |
|-----------|------|-------------|
| `@twRMCObjectIx` | BIGINT | Parent celestial object index |
| `@Name_wsRMCObjectId` | NVARCHAR(48) | Child object name |
| `@Type_bType` | TINYINT | Celestial type (0-20) |
| `@Type_bSubtype` | TINYINT | Subtype |
| `@Type_bFiction` | TINYINT | 0=real, 1=fictional |
| `@Owner_twRPersonaIx` | BIGINT | Owner persona index |
| `@Resource_qwResource` | BIGINT | Resource identifier |
| `@Resource_sName` | NVARCHAR(48) | Resource name |
| `@Resource_sReference` | NVARCHAR(128) | Resource path/URL |
| `@Transform_Position_dX/Y/Z` | FLOAT(53) | Position coordinates |
| `@Transform_Rotation_dX/Y/Z/W` | FLOAT(53) | Rotation quaternion |
| `@Transform_Scale_dX/Y/Z` | FLOAT(53) | Scale factors |
| `@Orbit_Spin_dttxPeriod` | BIGINT | Period in ticks (1/64 s); negative is retrograde |
| `@Orbit_Spin_dttxOrigin` | BIGINT | Phase offset in ticks (1/64 s) |
| `@Orbit_Spin_dA` | FLOAT(53) | Semi-major axis, or ring outer radius (m) |
| `@Orbit_Spin_dB` | FLOAT(53) | Semi-minor axis, or ring inner radius (m) |
| `@Bound_dX/Y/Z` | FLOAT(53) | Bounding box dimensions |
| `@Properties_fMass` | FLOAT(24) | Mass |
| `@Properties_fGravity` | FLOAT(24) | Surface gravity |
| `@Properties_fColor` | FLOAT(24) | Colour as 0xRRGGBB; a star's temperature in kelvin |
| `@Properties_fBrightness` | FLOAT(24) | Brightness, or an orbit's node axis X |
| `@Properties_fReflectivity` | FLOAT(24) | Reflectivity, or an orbit's node axis Y |
| `@twRMCObjectIx_Open` | BIGINT OUTPUT | Created child object index |

#### Tabs {.tabset}

##### SQL Server

```sql
DECLARE @twMoonIx BIGINT

EXEC dbo.call_RMCObject_Event_RMCObject_Open
    @twRMCObjectIx = 4,        -- Earth
    @Name_wsRMCObjectId = 'Moon System',
    @Type_bType = 13,          -- Moon System
    @Type_bSubtype = 0,
    @Type_bFiction = 0,
    @Owner_twRPersonaIx = 1,
    @Resource_qwResource = 0,
    @Resource_sName = 'moon',
    @Resource_sReference = 'models/moons/luna.glb',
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
    @Properties_fReflectivity = 0,    -- an orbit's node axis Y
    @twRMCObjectIx_Open = @twMoonIx OUTPUT
```

##### MySQL

```sql
SET @twMoonIx = 0;

CALL call_RMCObject_Event_RMCObject_Open(
    4, 'Moon System', 13, 0, 0, 1,
    0, 'moon', 'models/moons/luna.glb',
    0, 0, 0,
    0, 0, 0, 1,
    1, 1, 1,
    151077888, 0, 384400000, 383800000,
    60000000, 60000000, 60000000,
    0.0123, 1.62, 11184810, 0, 0,
    @twMoonIx
);
```

####

---

### call_RMCObject_Event_RMCObject_Close

Generates an event when a celestial child object is deleted. Recursively deletes all descendants (celestial, terrestrial, and physical) and inserts an event record into the `#Event` temporary table.

#### Parameters

| Parameter | Type | Description |
|-----------|------|-------------|
| `@twRMCObjectIx` | BIGINT | Parent celestial object index |
| `@twRMCObjectIx_Close` | BIGINT | Child celestial object index to delete |

#### Tabs {.tabset}

##### SQL Server

```sql
EXEC dbo.call_RMCObject_Event_RMCObject_Close
    @twRMCObjectIx = 4,
    @twRMCObjectIx_Close = 5
```

##### MySQL

```sql
CALL call_RMCObject_Event_RMCObject_Close(4, 5);
```

####

#### Behavior

1. Creates temporary tables for tracking deletions (`#CObject`, `#TObject`, `#PObject`)
2. Gets the next event sequence number from the parent
3. Calls `call_RMCObject_Delete_Descendants` to recursively delete all celestial descendants
4. Calls `call_RMTObject_Delete_Descendants` to delete terrestrial descendants
5. Calls `call_RMPObject_Delete_Descendants` to delete physical descendants
6. Inserts a `RMCOBJECT_CLOSE` event with flag `0x02` (CLOSE)

---

### call_RMCObject_Event_RMTObject_Open

Generates an event when a new terrestrial child object is created on a celestial surface. Inserts the new object into the database, places it (`call_RMTMatrix_Nul`, `_Car`, `_Cyl` or `_Geo` by `@bCoord`, then `call_RMTMatrix_Relative`), and inserts an event record into the `#Event` temporary table with complete child object data. The event carries the transform the matrices give, not the one passed in.

#### Parameters

| Parameter | Type | Description |
|-----------|------|-------------|
| `@twRMCObjectIx` | BIGINT | Parent celestial object index |
| `@Name_wsRMTObjectId` | NVARCHAR(48) | Child object name |
| `@Type_bType` | TINYINT | Terrestrial type (0-11) |
| `@Type_bSubtype` | TINYINT | Subtype |
| `@Type_bFiction` | TINYINT | 0=real, 1=fictional |
| `@Owner_twRPersonaIx` | BIGINT | Owner persona index |
| `@Resource_qwResource` | BIGINT | Resource identifier |
| `@Resource_sName` | NVARCHAR(48) | Resource name |
| `@Resource_sReference` | NVARCHAR(128) | Resource path/URL |
| `@Transform_Position_dX/Y/Z` | FLOAT(53) | Position coordinates |
| `@Transform_Rotation_dX/Y/Z/W` | FLOAT(53) | Rotation quaternion |
| `@Transform_Scale_dX/Y/Z` | FLOAT(53) | Scale factors |
| `@Bound_dX/Y/Z` | FLOAT(53) | Bounding box dimensions |
| `@Properties_bLockToGround` | TINYINT | Lock to ground surface |
| `@Properties_bYouth` | TINYINT | Youth content rating |
| `@Properties_bAdult` | TINYINT | Adult content rating |
| `@Properties_bAvatar` | TINYINT | Avatar access allowed |
| `@bCoord` | TINYINT | Coordinate system (0=Nul, 1=Car, 2=Cyl, 3=Geo); with Nul the transform passed in places the object |
| `@dA`, `@dB`, `@dC` | FLOAT(53) | Coordinates |
| `@twRMTObjectIx` | BIGINT OUTPUT | Created child object index |

#### Tabs {.tabset}

##### SQL Server

```sql
DECLARE @twContinentIx BIGINT

EXEC dbo.call_RMCObject_Event_RMTObject_Open
    @twRMCObjectIx = 10,       -- Earth Surface
    @Name_wsRMTObjectId = 'North America',
    @Type_bType = 3,           -- Land
    @Type_bSubtype = 0,
    @Type_bFiction = 0,
    @Owner_twRPersonaIx = 1,
    @Resource_qwResource = 0,
    @Resource_sName = '',
    @Resource_sReference = '',
    @Transform_Position_dX = 0,
    @Transform_Position_dY = 0,
    @Transform_Position_dZ = 0,
    @Transform_Rotation_dX = 0,
    @Transform_Rotation_dY = 0,
    @Transform_Rotation_dZ = 0,
    @Transform_Rotation_dW = 1,
    @Transform_Scale_dX = 1,
    @Transform_Scale_dY = 1,
    @Transform_Scale_dZ = 1,
    @Bound_dX = 5000000,
    @Bound_dY = 5000000,
    @Bound_dZ = 1000,
    @Properties_bLockToGround = 1,
    @Properties_bYouth = 1,
    @Properties_bAdult = 0,
    @Properties_bAvatar = 1,
    @bCoord = 0,               -- Nul
    @dA = 0,
    @dB = 0,
    @dC = 0,
    @twRMTObjectIx = @twContinentIx OUTPUT
```

##### MySQL

```sql
SET @twContinentIx = 0;

CALL call_RMCObject_Event_RMTObject_Open(
    10, 'North America', 3, 0, 0, 1,
    0, '', '',
    0, 0, 0,
    0, 0, 0, 1,
    1, 1, 1,
    5000000, 5000000, 1000,
    1, 1, 0, 1,
    0, 0, 0, 0,
    @twContinentIx, @bError
);
```

####

---

### call_RMCObject_Event_RMTObject_Close

Generates an event when a terrestrial child object is deleted from a celestial surface. Recursively deletes all descendants (terrestrial and physical) and inserts an event record into the `#Event` temporary table.

#### Parameters

| Parameter | Type | Description |
|-----------|------|-------------|
| `@twRMCObjectIx` | BIGINT | Parent celestial object index |
| `@twRMTObjectIx_Close` | BIGINT | Child terrestrial object index to delete |

#### Tabs {.tabset}

##### SQL Server

```sql
EXEC dbo.call_RMCObject_Event_RMTObject_Close
    @twRMCObjectIx = 10,
    @twRMTObjectIx_Close = 100
```

##### MySQL

```sql
CALL call_RMCObject_Event_RMTObject_Close(10, 100);
```

####

#### Behavior

1. Creates temporary tables for tracking deletions (`#TObject`, `#PObject`)
2. Gets the next event sequence number from the parent
3. Calls `call_RMTObject_Delete_Descendants` to recursively delete all terrestrial descendants
4. Calls `call_RMPObject_Delete_Descendants` to delete physical descendants
5. Inserts a `RMTOBJECT_CLOSE` event with flag `0x02` (CLOSE)

---

## Validation Procedures

### call_RMCObject_Validate

Main validation procedure that validates access permissions and retrieves parent information.

#### Parameters

| Parameter | Type | Description |
|-----------|------|-------------|
| `@twRPersonaIx` | BIGINT | Session persona index |
| `@twRMCObjectIx` | BIGINT | Object index |
| `@ObjectHead_Parent_wClass` | SMALLINT OUTPUT | Parent class ID |
| `@ObjectHead_Parent_twObjectIx` | BIGINT OUTPUT | Parent object index |
| `@nError` | INT OUTPUT | Error count (default 0) |

#### Tabs {.tabset}

##### SQL Server

```sql
DECLARE @ObjectHead_Parent_wClass SMALLINT
DECLARE @ObjectHead_Parent_twObjectIx BIGINT
DECLARE @nError INT = 0

EXEC dbo.call_RMCObject_Validate
    @twRPersonaIx = 1,
    @twRMCObjectIx = 4,
    @ObjectHead_Parent_wClass = @ObjectHead_Parent_wClass OUTPUT,
    @ObjectHead_Parent_twObjectIx = @ObjectHead_Parent_twObjectIx OUTPUT,
    @nError = @nError OUTPUT
```

##### MySQL

```sql
SET @nError = 0;

CALL call_RMCObject_Validate(1, 4, @ObjectHead_Parent_wClass, @ObjectHead_Parent_twObjectIx, @nError);
```

####

---

### call_RMCObject_Validate_Name

Validates a celestial object name.

#### Parameters

| Parameter | Type | Description |
|-----------|------|-------------|
| `@ObjectHead_Parent_wClass` | SMALLINT | Parent class ID |
| `@ObjectHead_Parent_twObjectIx` | BIGINT | Parent object index |
| `@twRMCObjectIx` | BIGINT | Object index (0 for new objects) |
| `@Name_wsRMCObjectId` | NVARCHAR(48) | Name to validate |
| `@nError` | INT OUTPUT | Error count (default 0) |

#### Validation Rules

- Name must not be NULL

#### Tabs {.tabset}

##### SQL Server

```sql
DECLARE @nError INT = 0

EXEC dbo.call_RMCObject_Validate_Name
    @ObjectHead_Parent_wClass = 70,
    @ObjectHead_Parent_twObjectIx = 1,
    @twRMCObjectIx = 0,
    @Name_wsRMCObjectId = 'Earth',
    @nError = @nError OUTPUT
```

##### MySQL

```sql
SET @nError = 0;

CALL call_RMCObject_Validate_Name(70, 1, 0, 'Earth', @nError);
```

####

---

### call_RMCObject_Validate_Type

Validates type classification.

#### Parameters

| Parameter | Type | Description |
|-----------|------|-------------|
| `@ObjectHead_Parent_wClass` | SMALLINT | Parent class ID |
| `@ObjectHead_Parent_twObjectIx` | BIGINT | Parent object index |
| `@twRMCObjectIx` | BIGINT | Object index (0 for new objects) |
| `@Type_bType` | TINYINT | Celestial type (0-20) |
| `@Type_bSubtype` | TINYINT | Subtype |
| `@Type_bFiction` | TINYINT | 0=real, 1=fictional |
| `@nError` | INT OUTPUT | Error count (default 0) |

#### Validation Rules

- Type must not be NULL
- Subtype must not be NULL
- Fiction flag must not be NULL
- Fiction flag must be 0 or 1
- If parent is a surface (type 20): a surface can't have celestial children
- If parent is RMCObject: child type must be greater than or equal to parent type
- If parent is RMCObject and same type: child subtype must be greater than parent subtype

#### Tabs {.tabset}

##### SQL Server

```sql
DECLARE @nError INT = 0

EXEC dbo.call_RMCObject_Validate_Type
    @ObjectHead_Parent_wClass = 70,
    @ObjectHead_Parent_twObjectIx = 1,
    @twRMCObjectIx = 0,
    @Type_bType = 12,
    @Type_bSubtype = 0,
    @Type_bFiction = 0,
    @nError = @nError OUTPUT
```

##### MySQL

```sql
SET @nError = 0;

CALL call_RMCObject_Validate_Type(70, 1, 0, 12, 0, 0, @nError);
```

####

---

### call_RMCObject_Validate_Owner

Validates the owner persona index for a celestial object.

#### Parameters

| Parameter | Type | Description |
|-----------|------|-------------|
| `@ObjectHead_Parent_wClass` | SMALLINT | Parent class ID |
| `@ObjectHead_Parent_twObjectIx` | BIGINT | Parent object index |
| `@twRMCObjectIx` | BIGINT | Object index (0 for new objects) |
| `@Owner_twRPersonaIx` | BIGINT | Owner persona index to validate |
| `@nError` | INT OUTPUT | Error count (default 0) |

#### Validation Rules

- `Owner_twRPersonaIx` must not be NULL
- `Owner_twRPersonaIx` must be between 1 and 0x0000FFFFFFFFFFFC

#### Tabs {.tabset}

##### SQL Server

```sql
DECLARE @nError INT = 0

EXEC dbo.call_RMCObject_Validate_Owner
    @ObjectHead_Parent_wClass = 70,
    @ObjectHead_Parent_twObjectIx = 1,
    @twRMCObjectIx = 0,
    @Owner_twRPersonaIx = 1,
    @nError = @nError OUTPUT

IF @nError > 0
    SELECT dwError, sError FROM #Error
```

##### MySQL

```sql
SET @nError = 0;

CALL call_RMCObject_Validate_Owner(70, 1, 0, 1, @nError);

IF @nError > 0 THEN
    SELECT dwError, sError FROM Error;
END IF;
```

####

---

### call_RMCObject_Validate_Transform

Validates position, rotation, and scale values for the open procedures, which create an object with its whole transform.

#### Parameters

| Parameter | Type | Description |
|-----------|------|-------------|
| `@ObjectHead_Parent_wClass` | SMALLINT | Parent class ID |
| `@ObjectHead_Parent_twObjectIx` | BIGINT | Parent object index |
| `@twRMCObjectIx` | BIGINT | Object index |
| `@Transform_Position_dX/Y/Z` | FLOAT(53) | Position coordinates |
| `@Transform_Rotation_dX/Y/Z/W` | FLOAT(53) | Rotation quaternion |
| `@Transform_Scale_dX/Y/Z` | FLOAT(53) | Scale factors |
| `@nError` | INT OUTPUT | Error count (default 0) |

#### Validation Rules

- All values must not be NULL
- All values must not be NaN

#### Tabs {.tabset}

##### SQL Server

```sql
EXEC dbo.call_RMCObject_Validate_Transform
    @Transform_Position_dX = 0,
    @Transform_Position_dY = 0,
    @Transform_Position_dZ = 0,
    @Transform_Rotation_dX = 0,
    @Transform_Rotation_dY = 0,
    @Transform_Rotation_dZ = 0,
    @Transform_Rotation_dW = 1,
    @Transform_Scale_dX = 1,
    @Transform_Scale_dY = 1,
    @Transform_Scale_dZ = 1,
    @nError = @nError OUTPUT
```

##### MySQL

```sql
CALL call_RMCObject_Validate_Transform(
    0, 0, 0,
    0, 0, 0, 1,
    1, 1, 1,
    nError
);
```

####

---

### call_RMCObject_Validate_Bound

Validates bounding box dimensions.

#### Parameters

| Parameter | Type | Description |
|-----------|------|-------------|
| `@ObjectHead_Parent_wClass` | SMALLINT | Parent class ID |
| `@ObjectHead_Parent_twObjectIx` | BIGINT | Parent object index |
| `@twRMCObjectIx` | BIGINT | Object index (0 for new objects) |
| `@Bound_dX` | FLOAT(53) | Bounding box X dimension |
| `@Bound_dY` | FLOAT(53) | Bounding box Y dimension |
| `@Bound_dZ` | FLOAT(53) | Bounding box Z dimension |
| `@nError` | INT OUTPUT | Error count (default 0) |

#### Validation Rules

- All dimensions must be >= 0
- Values must not be NULL or NaN

#### Tabs {.tabset}

##### SQL Server

```sql
DECLARE @nError INT = 0

EXEC dbo.call_RMCObject_Validate_Bound
    @ObjectHead_Parent_wClass = 70,
    @ObjectHead_Parent_twObjectIx = 1,
    @twRMCObjectIx = 0,
    @Bound_dX = 6371000,
    @Bound_dY = 6371000,
    @Bound_dZ = 6371000,
    @nError = @nError OUTPUT
```

##### MySQL

```sql
SET @nError = 0;

CALL call_RMCObject_Validate_Bound(70, 1, 0, 6371000, 6371000, 6371000, @nError);
```

####

---

### call_RMCObject_Validate_Resource

Validates the resource reference fields for a celestial object.

#### Parameters

| Parameter | Type | Description |
|-----------|------|-------------|
| `@ObjectHead_Parent_wClass` | SMALLINT | Parent class ID |
| `@ObjectHead_Parent_twObjectIx` | BIGINT | Parent object index |
| `@twRMCObjectIx` | BIGINT | Object index (0 for new objects) |
| `@Resource_qwResource` | BIGINT | Resource identifier |
| `@Resource_sName` | NVARCHAR(48) | Resource name |
| `@Resource_sReference` | NVARCHAR(128) | Resource path/URL |
| `@nError` | INT OUTPUT | Error count (default 0) |

#### Validation Rules

- `Resource_qwResource` must not be NULL
- `Resource_sName` must not be NULL
- `Resource_sReference` must not be NULL

#### Tabs {.tabset}

##### SQL Server

```sql
DECLARE @nError INT = 0

EXEC dbo.call_RMCObject_Validate_Resource
    @ObjectHead_Parent_wClass = 70,
    @ObjectHead_Parent_twObjectIx = 1,
    @twRMCObjectIx = 0,
    @Resource_qwResource = 1001,
    @Resource_sName = 'earth_hd',
    @Resource_sReference = 'models/planets/earth_8k.glb',
    @nError = @nError OUTPUT

IF @nError > 0
    SELECT dwError, sError FROM #Error
```

##### MySQL

```sql
SET @nError = 0;

CALL call_RMCObject_Validate_Resource(
    70, 1, 0,
    1001, 'earth_hd', 'models/planets/earth_8k.glb',
    @nError
);

IF @nError > 0 THEN
    SELECT dwError, sError FROM Error;
END IF;
```

####

---

### call_RMCObject_Validate_Properties

Validates physical properties.

#### Parameters

| Parameter | Type | Description |
|-----------|------|-------------|
| `@ObjectHead_Parent_wClass` | SMALLINT | Parent class ID |
| `@ObjectHead_Parent_twObjectIx` | BIGINT | Parent object index |
| `@twRMCObjectIx` | BIGINT | Object index (0 for new objects) |
| `@Properties_fMass` | FLOAT(24) | Mass |
| `@Properties_fGravity` | FLOAT(24) | Surface gravity |
| `@Properties_fColor` | FLOAT(24) | Colour as 0xRRGGBB; a star's temperature in kelvin |
| `@Properties_fBrightness` | FLOAT(24) | Brightness, or an orbit's node axis X |
| `@Properties_fReflectivity` | FLOAT(24) | Reflectivity, or an orbit's node axis Y |
| `@nError` | INT OUTPUT | Error count (default 0) |

#### Validation Rules

- All properties must not be NULL or NaN
- Mass must be >= 0
- Gravity must be >= 0
- Color must be >= 0
- Brightness and reflectivity may have any sign, because an orbit keeps its node axis X and Y in them

#### Tabs {.tabset}

##### SQL Server

```sql
DECLARE @nError INT = 0

EXEC dbo.call_RMCObject_Validate_Properties
    @ObjectHead_Parent_wClass = 70,
    @ObjectHead_Parent_twObjectIx = 1,
    @twRMCObjectIx = 0,
    @Properties_fMass = 0.000003,
    @Properties_fGravity = 9.8,
    @Properties_fColor = 4491519,     -- 0x4488FF
    @Properties_fBrightness = 0,
    @Properties_fReflectivity = 0.3,
    @nError = @nError OUTPUT
```

##### MySQL

```sql
SET @nError = 0;

CALL call_RMCObject_Validate_Properties(70, 1, 0, 0.000003, 9.8, 4491519, 0, 0.3, @nError);
```

####

---

### call_RMCObject_Validate_Orbit_Spin

Validates orbital parameters for the open procedures, which create an object with its orbit columns.

#### Parameters

| Parameter | Type | Description |
|-----------|------|-------------|
| `@ObjectHead_Parent_wClass` | SMALLINT | Parent class ID |
| `@ObjectHead_Parent_twObjectIx` | BIGINT | Parent object index |
| `@twRMCObjectIx` | BIGINT | Object index (0 for new objects) |
| `@Orbit_Spin_dttxPeriod` | BIGINT | Period in ticks (1/64 s); negative is retrograde |
| `@Orbit_Spin_dttxOrigin` | BIGINT | Phase offset in ticks (1/64 s) |
| `@Orbit_Spin_dA` | FLOAT(53) | Semi-major axis, or ring outer radius (m) |
| `@Orbit_Spin_dB` | FLOAT(53) | Semi-minor axis, or ring inner radius (m) |
| `@nError` | INT OUTPUT | Error count (default 0) |

#### Validation Rules

- Period must not be NULL; a negative period turns the other way (retrograde)
- Origin must be between 0 and the magnitude of the period
- Semi-major axis (dA) must be >= 0
- Semi-minor axis (dB) must be >= 0

#### Tabs {.tabset}

##### SQL Server

```sql
DECLARE @nError INT = 0

EXEC dbo.call_RMCObject_Validate_Orbit_Spin
    @ObjectHead_Parent_wClass = 70,
    @ObjectHead_Parent_twObjectIx = 1,
    @twRMCObjectIx = 0,
    @Orbit_Spin_dttxPeriod = 2019686400,   -- 365.25 days
    @Orbit_Spin_dttxOrigin = 0,
    @Orbit_Spin_dA = 149598023000,
    @Orbit_Spin_dB = 149577110000,
    @nError = @nError OUTPUT
```

##### MySQL

```sql
SET @nError = 0;

CALL call_RMCObject_Validate_Orbit_Spin(70, 1, 0, 2019686400, 0, 149598023000, 149577110000, @nError);
```

####

---

### call_RMCObject_Validate_Placement

Validates that an open procedure's placement columns hold the one form the new object's type and subtype allow. Runs after the other validators and only if they passed.

#### Parameters

| Parameter | Type | Description |
|-----------|------|-------------|
| `@Type_bType` | TINYINT | Celestial type |
| `@Type_bSubtype` | TINYINT | Subtype |
| `@Transform_Position_dX/Y/Z` | FLOAT(53) | Position, a body's axial precession, or an orbit's precession rates |
| `@Orbit_Spin_dttxPeriod` | BIGINT | Period in ticks (1/64 s) |
| `@Orbit_Spin_dA` | FLOAT(53) | Semi-major axis, or ring outer radius (m) |
| `@Orbit_Spin_dB` | FLOAT(53) | Semi-minor axis, or ring inner radius (m) |
| `@Properties_fBrightness` | FLOAT(24) | An orbit's node axis X |
| `@Properties_fReflectivity` | FLOAT(24) | An orbit's node axis Y |
| `@nError` | INT OUTPUT | Error count (default 0) |

#### Validation Rules

- A ring (debris, subtype 1) has no period and a zero Position, and 0 < dB < dA
- Any other body (star, planet, moon, debris, satellite) has no period, dA or dB
- With a period and dA and dB both > 0 (an orbit), fBrightness^2 + fReflectivity^2 must be <= 1
- With a period and no orbit (a spin), dA and dB must both be 0
- With no period (a position), dA and dB must both be 0

#### Tabs {.tabset}

##### SQL Server

```sql
DECLARE @nError INT = 0

EXEC dbo.call_RMCObject_Validate_Placement
    @Type_bType = 11,                      -- Planet System
    @Type_bSubtype = 0,
    @Transform_Position_dX = 0,            -- the orbit's precession rates
    @Transform_Position_dY = 0,
    @Transform_Position_dZ = 0,
    @Orbit_Spin_dttxPeriod = 2019686400,   -- 365.25 days
    @Orbit_Spin_dA = 149598023000,
    @Orbit_Spin_dB = 149577110000,
    @Properties_fBrightness = 0,           -- the orbit's node axis
    @Properties_fReflectivity = 0,
    @nError = @nError OUTPUT
```

##### MySQL

```sql
SET @nError = 0;

CALL call_RMCObject_Validate_Placement(11, 0, 0, 0, 0, 2019686400, 149598023000, 149577110000, 0, 0, @nError);
```

####

---

### Placement and Transform Validators

`call_RMCObject_Validate_Position`, `_Orbit`, `_Spin`, `_Ring`, `_Precession`, `_Rotation` and `_Scale` validate the parameters of the `set_` procedure of the same name. Each takes `@ObjectHead_Parent_wClass`, `@ObjectHead_Parent_twObjectIx` and `@twRMCObjectIx`, then that procedure's parameters, then `@nError` OUTPUT, and reports every failure as error 21.

#### Validation Rules

- Every value must not be NULL or NaN
- Ring fails on anything but a ring; Precession fails on a ring and on anything but a body; Position, Orbit and Spin fail on any body. `dbo.IsRing_C (@twRMCObjectIx)` returns 1 for a ring: debris (type 16) whose subtype is ring (1). `dbo.IsBody_C (@twRMCObjectIx)` returns 1 for a body: a star (10), planet (12), moon (14), debris (16) or satellite (18)
- Orbit and Spin: the period must not be 0 (a negative period is retrograde), and the origin must be between 0 and the period's magnitude
- Orbit: both axes must be more than 0, and the node axis's x^2 + y^2 must be at most 1
- Ring: the inner radius must be more than 0 and the outer more than the inner

#### Tabs {.tabset}

##### SQL Server

```sql
DECLARE @nError INT = 0

EXEC dbo.call_RMCObject_Validate_Ring 71, 3, 4, 68980000, 141740000, @nError OUTPUT
```

##### MySQL

```sql
SET @nError = 0;

CALL call_RMCObject_Validate_Ring(71, 3, 4, 68980000, 141740000, @nError);
```

####

---

## Utility Procedures

### call_RMCObject_Event

Gets the next event sequence number for the object.

#### Parameters

| Parameter | Type | Description |
|-----------|------|-------------|
| `@twRMCObjectIx` | BIGINT | Object index |
| `@twEventIz` | BIGINT OUTPUT | Event sequence number |

#### Tabs {.tabset}

##### SQL Server

```sql
DECLARE @twEventIz BIGINT

EXEC @bError = dbo.call_RMCObject_Event
    @twRMCObjectIx = 4,
    @twEventIz = @twEventIz OUTPUT
```

##### MySQL

```sql
CALL call_RMCObject_Event(4, @twEventIz);
```

####

---

### call_RMCObject_Select

Returns the rows of the temporary Results table that belong to result set `@nResultSet`, one [object JSON](../Core-Concepts#object-json) string per row in an `Object` column. Result set 0 is written with `ObjectHead.wFlags` = `0x20`, the others with `0x10`.

#### Parameters

| Parameter | Type | Description |
|-----------|------|-------------|
| `@nResultSet` | INT | Result set number to output |

#### Tabs {.tabset}

##### SQL Server

```sql
EXEC dbo.call_RMCObject_Select 0
```

##### MySQL

```sql
CALL call_RMCObject_Select(0);
```

####

---

### call_RMCObject_Log

Logs an operation on the celestial object for auditing purposes.

#### Parameters

| Parameter | Type | Description |
|-----------|------|-------------|
| `@bOp` | TINYINT | Operation code |
| `@sIPAddress` | NVARCHAR(16) | Client IP address |
| `@twRPersonaIx` | BIGINT | Session persona index |
| `@twRMCObjectIx` | BIGINT | Object index |

#### Tabs {.tabset}

##### SQL Server

```sql
EXEC dbo.call_RMCObject_Log
    @bOp = 11,                 -- RMCObject_RMCObject_Open
    @sIPAddress = '127.0.0.1',
    @twRPersonaIx = 1,
    @twRMCObjectIx = 4
```

##### MySQL

```sql
CALL call_RMCObject_Log(11, '127.0.0.1', 1, 4);
```

####

---

### call_RMCObject_Delete_Descendants

Recursively deletes all celestial descendants of a celestial object using a common table expression (CTE) to traverse the hierarchy.

#### Parameters

| Parameter | Type | Description |
|-----------|------|-------------|
| `@twRMCObjectIx` | BIGINT | Root object index to delete from (NULL to use `#Roots` table) |

#### Tabs {.tabset}

##### SQL Server

```sql
EXEC dbo.call_RMCObject_Delete_Descendants
    @twRMCObjectIx = 4
```

##### MySQL

```sql
CALL call_RMCObject_Delete_Descendants(4);
```

####

#### Behavior

1. If `@twRMCObjectIx` is NULL, uses the `#Roots` temporary table to find root objects
2. Uses a recursive CTE to find all celestial descendants in the hierarchy
3. Inserts all found object indices into the `#CObject` temporary table
4. Deletes all objects from `RMCObject` that match the collected indices
5. Returns error if fewer rows were deleted than expected

#### Dependencies

This procedure expects the following temporary tables to exist:
- `#CObject` - Stores object indices to delete
- `#Roots` - (Optional) Contains root objects when `@twRMCObjectIx` is NULL

---

**See also:** [RMCObject](../RMCObject) | [RMCObject Get Procedures](./Get) | [RMCObject Search Procedures](./Search) | [RMCObject Set Procedures](./Set) | [Event System](../Event-System)
