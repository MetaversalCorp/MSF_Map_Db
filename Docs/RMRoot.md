# RMRoot

**RMRoot** (Class ID: 70) is the root container object in the MSF_Map_Db hierarchy. It represents the top-level "world" or "universe" that contains all other objects.

## Overview

Every MSF map has exactly one root object. The root serves as:

- **The entry point** for clients connecting to the map
- **The container** for top-level celestial, terrestrial, and physical objects
- **The anchor** for the coordinate system

## Properties

| Property | Type | Description |
|----------|------|-------------|
| `ObjectHead_Self_wClass` | SMALLINT | Always 70 (RMRoot class ID) |
| `ObjectHead_Self_twObjectIx` | BIGINT | Unique object index |
| `Name_wsRMRootId` | NVARCHAR(48) | Root name/identifier |
| `Owner_twRPersonaIx` | BIGINT | Owner's persona index |

## Child Objects

RMRoot can contain:

| Child Type | Description |
|------------|-------------|
| RMCObject | Celestial objects (galaxies, star systems, planet systems) |
| RMTObject | Terrestrial objects (countries, cities, parcels) |
| RMPObject | Physical objects (buildings, items) |

## Procedures

### Get Procedures

Retrieve root object data:

- [get_RMRoot_Update](./RMRoot/Get#get_rmroot_update) - Get root with all child types
- [get_RMRoot](./RMRoot/Get#get_rmroot) - Get root with its celestial children, without a session

### Set Procedures

Modify root and create/delete children:

- [set_RMRoot_Name](./RMRoot/Set#set_rmroot_name) - Update root name
- [set_RMRoot_Owner](./RMRoot/Set#set_rmroot_owner) - Transfer ownership
- [set_RMRoot_RMCObject_Open](./RMRoot/Set#set_rmroot_rmcobject_open) - Create celestial child
- [set_RMRoot_RMCObject_Close](./RMRoot/Set#set_rmroot_rmcobject_close) - Delete celestial child
- [set_RMRoot_RMTObject_Open](./RMRoot/Set#set_rmroot_rmtobject_open) - Create terrestrial child
- [set_RMRoot_RMTObject_Close](./RMRoot/Set#set_rmroot_rmtobject_close) - Delete terrestrial child
- [set_RMRoot_RMPObject_Open](./RMRoot/Set#set_rmroot_rmpobject_open) - Create physical child
- [set_RMRoot_RMPObject_Close](./RMRoot/Set#set_rmroot_rmpobject_close) - Delete physical child

### Call Procedures

Internal procedures for events and validation:

- [Event Procedures](./RMRoot/Call#event-procedures) - Generate change events
- [Validation Procedures](./RMRoot/Call#validation-procedures) - Validate input data
- [Utility Procedures](./RMRoot/Call#utility-procedures) - Helper functions

## Quick Example

### Tabs {.tabset}

#### SQL Server

```sql
-- Get the root object
EXEC dbo.get_RMRoot 
    @sIPAddress = '127.0.0.1',
    @twRMRootIx = 1

-- Create a galaxy under the root; returns a result set holding its twRMCObjectIx
EXEC dbo.set_RMRoot_RMCObject_Open
    @sIPAddress = '127.0.0.1',
    @twRPersonaIx = 1,
    @twRMRootIx = 1,
    @Name_wsRMCObjectId = 'Milky Way',
    @Type_bType = 4,           -- Galaxy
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
    @Bound_dX = 5e20,
    @Bound_dY = 5e20,
    @Bound_dZ = 5e20,
    @Properties_fMass = 3e42,
    @Properties_fGravity = 0,
    @Properties_fColor = 16777215,    -- 0xFFFFFF
    @Properties_fBrightness = 0.5,
    @Properties_fReflectivity = 0
```

#### MySQL

```sql
-- Get the root object
CALL get_RMRoot('127.0.0.1', 1, @nResult);

-- Create a galaxy under the root; returns a result set holding its twRMCObjectIx
CALL set_RMRoot_RMCObject_Open(
    '127.0.0.1',
    1,                         -- twRPersonaIx
    1,                         -- twRMRootIx
    'Milky Way',               -- Name
    4,                         -- Type (Galaxy)
    0,                         -- Subtype
    0,                         -- Fiction
    1,                         -- Owner
    0,                         -- Resource
    '',                        -- Resource Name
    '',                        -- Resource Reference
    0, 0, 0,                   -- Position
    0, 0, 0, 1,                -- Rotation (quaternion)
    1, 1, 1,                   -- Scale
    0, 0, 0, 0,                -- Orbit/Spin
    5e20, 5e20, 5e20,          -- Bound
    3e42, 0, 16777215, 0.5, 0, -- Properties
    @nResult
);
```

###

---

**Next:** [RMCObject](./RMCObject)

**See also:** [RMRoot Get Procedures](./RMRoot/Get) | [RMRoot Set Procedures](./RMRoot/Set) | [RMRoot Call Procedures](./RMRoot/Call)
