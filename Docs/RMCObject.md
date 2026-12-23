# RMCObject

**RMCObject** (Class ID: 71) represents celestial objects in the MSF_Map_Db hierarchy: everything from the universe down to the surface of a body.

## Overview

Celestial objects form the first tier of the spatial hierarchy. They represent:

- Universes, clusters and galaxies holding star systems
- Star, planet, moon, debris and satellite systems, each holding a body of its kind and whatever orbits it
- Bodies holding their surfaces
- Surfaces, where terrestrial objects exist

## Types

| Type ID | Type | Type ID | Type |
|---------|------|---------|------|
| 1 | Universe | 11 | Planet System |
| 2 | Supercluster | 12 | Planet |
| 3 | Galaxy Cluster | 13 | Moon System |
| 4 | Galaxy | 14 | Moon |
| 5 | Galaxy Sector | 15 | Debris System |
| 6 | Nebula | 16 | Debris |
| 7 | Star Cluster | 17 | Satellite System |
| 8 | Black Hole | 18 | Satellite |
| 9 | Star System | 19 | Transport |
| 10 | Star | 20 | Surface |

## Properties

| Property | Type | Description |
|----------|------|-------------|
| `ObjectHead_Parent_wClass` | SMALLINT | Parent class (70=Root, 71=CObject) |
| `ObjectHead_Parent_twObjectIx` | BIGINT | Parent object index |
| `ObjectHead_Self_wClass` | SMALLINT | Always 71 |
| `ObjectHead_Self_twObjectIx` | BIGINT | Unique object index |
| `ObjectHead_twEventIz` | BIGINT | Last event sequence |
| `ObjectHead_wFlags` | SMALLINT | Object flags |
| `Name_wsRMCObjectId` | NVARCHAR(48) | Object name |
| `Type_bType` | TINYINT | Celestial type (0-20) |
| `Type_bSubtype` | TINYINT | Subtype; 255 is an attachment point |
| `Type_bFiction` | TINYINT | 0=real, 1=fictional |
| `Owner_twRPersonaIx` | BIGINT | Owner persona index |
| `Resource_qwResource` | BIGINT | Resource identifier |
| `Resource_sName` | NVARCHAR(48) | Resource name |
| `Resource_sReference` | NVARCHAR(128) | Resource path/URL |
| `Transform_Position_dX/Y/Z` | FLOAT(53) | Position relative to parent, or precession rates |
| `Transform_Rotation_dX/Y/Z/W` | FLOAT(53) | Rotation quaternion |
| `Transform_Scale_dX/Y/Z` | FLOAT(53) | Scale factors |
| `Orbit_Spin_dttxPeriod` | BIGINT | Orbit or spin period in ticks (1/64 s); negative is retrograde |
| `Orbit_Spin_dttxOrigin` | BIGINT | Orbit or spin phase offset in ticks (1/64 s) |
| `Orbit_Spin_dA` | FLOAT(53) | Semi-major axis, or a ring's outer radius (m) |
| `Orbit_Spin_dB` | FLOAT(53) | Semi-minor axis, or a ring's inner radius (m) |
| `Bound_dX/Y/Z` | FLOAT(53) | Bound semi-axes about the origin (m) |
| `Properties_fMass` | FLOAT(24) | Mass (kg) |
| `Properties_fGravity` | FLOAT(24) | Surface gravity |
| `Properties_fColor` | FLOAT(24) | Colour as 0xRRGGBB; a star's temperature in kelvin |
| `Properties_fBrightness` | FLOAT(24) | Brightness, or an orbit's node axis X |
| `Properties_fReflectivity` | FLOAT(24) | Reflectivity, or an orbit's node axis Y |

The period and axes decide whether an object has an orbit, a spin or a ring, and so how its Position and Properties columns are read; see [Database Schema](./Database-Schema#rmcobject).

## Parent-Child Relationships

RMCObject can be a child of:
- **RMRoot** (Class 70) - Top-level celestial objects
- **RMCObject** (Class 71) - Nested celestial objects (e.g., a planet system under a star system)

RMCObject can contain:
- **RMCObject** - Child celestial objects (e.g., a moon system under a planet system)
- **RMTObject** - Terrestrial objects, on a surface (type 20) only

## Procedures

### Get Procedures

- [get_RMCObject_Update](./RMCObject/Get#get_rmcobject_update) - Get object with full child list
- [get_RMCObject](./RMCObject/Get#get_rmcobject) - Get object with full child list, without a session

### Search Procedures

- [search_RMCObject](./RMCObject/Search#search_rmcobject) - Find celestial objects by name and proximity

### Set Procedures

- [set_RMCObject_Name](./RMCObject/Set#set_rmcobject_name) - Update name
- [set_RMCObject_Type](./RMCObject/Set#set_rmcobject_type) - Always fails: a celestial object's type can't be changed
- [set_RMCObject_Owner](./RMCObject/Set#set_rmcobject_owner) - Transfer ownership
- [set_RMCObject_Position](./RMCObject/Set#set_rmcobject_position) - Place at a position (replaces an orbit or spin; not on a body)
- [set_RMCObject_Orbit](./RMCObject/Set#set_rmcobject_orbit) - Place on an orbit (replaces a position or spin; not on a body)
- [set_RMCObject_Spin](./RMCObject/Set#set_rmcobject_spin) - Place at a position and spin (replaces a position or orbit; not on a body)
- [set_RMCObject_Ring](./RMCObject/Set#set_rmcobject_ring) - Set a ring's radii (rings only)
- [set_RMCObject_Precession](./RMCObject/Set#set_rmcobject_precession) - Set a body's axial precession (bodies other than rings only)
- [set_RMCObject_Rotation](./RMCObject/Set#set_rmcobject_rotation) - Update rotation
- [set_RMCObject_Scale](./RMCObject/Set#set_rmcobject_scale) - Update scale
- [set_RMCObject_Bound](./RMCObject/Set#set_rmcobject_bound) - Update bounding box
- [set_RMCObject_Resource](./RMCObject/Set#set_rmcobject_resource) - Update resource reference
- [set_RMCObject_Properties](./RMCObject/Set#set_rmcobject_properties) - Update physical properties
- [set_RMCObject_RMCObject_Open](./RMCObject/Set#set_rmcobject_rmcobject_open) - Create celestial child
- [set_RMCObject_RMCObject_Close](./RMCObject/Set#set_rmcobject_rmcobject_close) - Delete celestial child
- [set_RMCObject_RMTObject_Open](./RMCObject/Set#set_rmcobject_rmtobject_open) - Create terrestrial child
- [set_RMCObject_RMTObject_Close](./RMCObject/Set#set_rmcobject_rmtobject_close) - Delete terrestrial child

### Call Procedures

- [Event Procedures](./RMCObject/Call#event-procedures) - Generate change events
- [Validation Procedures](./RMCObject/Call#validation-procedures) - Validate input data
- [Utility Procedures](./RMCObject/Call#utility-procedures) - Helper functions

## Quick Example

### Tabs {.tabset}

#### SQL Server

```sql
-- Create a star system with a planet system orbiting in it.
-- Each open returns a result set holding the new object's twRMCObjectIx.

-- Create the star system under the root
EXEC dbo.set_RMRoot_RMCObject_Open
    @sIPAddress = '127.0.0.1',
    @twRPersonaIx = 1,
    @twRMRootIx = 1,
    @Name_wsRMCObjectId = 'Solar System',
    @Type_bType = 9,           -- Star System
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
    @Orbit_Spin_dttxPeriod = 0,
    @Orbit_Spin_dttxOrigin = 0,
    @Orbit_Spin_dA = 0,
    @Orbit_Spin_dB = 0,
    @Bound_dX = 1.5e13,
    @Bound_dY = 1.5e13,
    @Bound_dZ = 1.5e13,
    @Properties_fMass = 1.9918e30,
    @Properties_fGravity = 0,
    @Properties_fColor = 0,
    @Properties_fBrightness = 0,
    @Properties_fReflectivity = 0

-- Create the Earth System orbiting in it
EXEC dbo.set_RMCObject_RMCObject_Open
    @sIPAddress = '127.0.0.1',
    @twRPersonaIx = 1,
    @twRMCObjectIx = 2,                    -- the Solar System, returned above
    @Name_wsRMCObjectId = 'Earth System',
    @Type_bType = 11,          -- Planet System
    @Type_bSubtype = 0,
    @Type_bFiction = 0,
    @Owner_twRPersonaIx = 1,
    @Resource_qwResource = 0,
    @Resource_sName = '',
    @Resource_sReference = '',
    @Transform_Position_dX = 0,            -- the orbit's precession rates
    @Transform_Position_dY = 0,
    @Transform_Position_dZ = 0,
    @Transform_Rotation_dX = 0,
    @Transform_Rotation_dY = 0,
    @Transform_Rotation_dZ = 0,
    @Transform_Rotation_dW = 1,
    @Transform_Scale_dX = 1,
    @Transform_Scale_dY = 1,
    @Transform_Scale_dZ = 1,
    @Orbit_Spin_dttxPeriod = 2019686400,    -- 365.25 days
    @Orbit_Spin_dttxOrigin = 0,
    @Orbit_Spin_dA = 149598023000,         -- Semi-major axis (m)
    @Orbit_Spin_dB = 149577110000,         -- Semi-minor axis (m)
    @Bound_dX = 1500000000,
    @Bound_dY = 1500000000,
    @Bound_dZ = 1500000000,
    @Properties_fMass = 6.0457e24,
    @Properties_fGravity = 0,
    @Properties_fColor = 4491519,          -- 0x4488FF
    @Properties_fBrightness = 0,           -- the orbit's node axis X
    @Properties_fReflectivity = 0          -- the orbit's node axis Y
```

#### MySQL

```sql
-- Each open returns a result set holding the new object's twRMCObjectIx.

-- Create the star system under the root
CALL set_RMRoot_RMCObject_Open(
    '127.0.0.1', 1, 1,
    'Solar System', 9, 0, 0, 1,
    0, '', '',
    0, 0, 0,
    0, 0, 0, 1,
    1, 1, 1,
    0, 0, 0, 0,
    1.5e13, 1.5e13, 1.5e13,
    1.9918e30, 0, 0, 0, 0,
    @nResult
);

-- Create the Earth System orbiting in it
CALL set_RMCObject_RMCObject_Open(
    '127.0.0.1', 1, 2,            -- the Solar System, returned above
    'Earth System', 11, 0, 0, 1,
    0, '', '',
    0, 0, 0,
    0, 0, 0, 1,
    1, 1, 1,
    2019686400, 0, 149598023000, 149577110000,
    1500000000, 1500000000, 1500000000,
    6.0457e24, 0, 4491519, 0, 0,
    @nResult
);
```

###

---

**Previous:** [RMRoot](./RMRoot) | **Next:** [RMTObject](./RMTObject)

**See also:** [RMCObject Get Procedures](./RMCObject/Get) | [RMCObject Search Procedures](./RMCObject/Search) | [RMCObject Set Procedures](./RMCObject/Set) | [RMCObject Call Procedures](./RMCObject/Call)
