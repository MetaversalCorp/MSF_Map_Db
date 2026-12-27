# RMTObject

**RMTObject** (Class ID: 72) represents terrestrial objects in the MSF_Map_Db hierarchy: regions on a surface, from a mantle down to a parcel.

## Overview

Terrestrial objects form the second tier of the spatial hierarchy. They exist on the surfaces of celestial bodies and are placed with geodetic, cylindrical, or Cartesian coordinates. Each one's local frame has +X east, +Y north and +Z up.

## Types

| Type ID | Type | Type ID | Type |
|---------|------|---------|------|
| 1 | Mantle | 7 | County |
| 2 | Water | 8 | City |
| 3 | Land | 9 | Community |
| 4 | Country | 10 | Sector |
| 5 | Territory | 11 | Parcel |
| 6 | State | | |

## Properties

| Property | Type | Description |
|----------|------|-------------|
| `ObjectHead_Parent_wClass` | SMALLINT | Parent class (70, 71, or 72) |
| `ObjectHead_Parent_twObjectIx` | BIGINT | Parent object index |
| `ObjectHead_Self_wClass` | SMALLINT | Always 72 |
| `ObjectHead_Self_twObjectIx` | BIGINT | Unique object index |
| `Name_wsRMTObjectId` | NVARCHAR(48) | Object name |
| `Type_bType` | TINYINT | Terrestrial type (0-11) |
| `Type_bSubtype` | TINYINT | Subtype |
| `Type_bFiction` | TINYINT | 0=real, 1=fictional |
| `Owner_twRPersonaIx` | BIGINT | Owner persona index |
| `Resource_*` | Various | Resource reference |
| `Transform_*` | Various | Position, rotation, scale |
| `Bound_dX/Y/Z` | FLOAT(53) | Bounding box (m): full widths X and Y, height Z. The origin sits at the bottom of the box, in the middle of X and Y |
| `Properties_bLockToGround` | TINYINT | Lock children to the ground |
| `Properties_bYouth` | TINYINT | Open to youth |
| `Properties_bAdult` | TINYINT | Adult content |
| `Properties_bAvatar` | TINYINT | Avatars allowed |

## Coordinate Systems

The coordinates an object was placed with are stored in `RMTSubsurface`:

| System | ID | Coordinates | Placement |
|--------|-----|-------------|-----------|
| Null | 0 | Position, rotation, scale | Relative to the parent |
| Cartesian | 1 | X, Y, Z | In the parent's frame |
| Cylindrical | 2 | Angle, Height, Radius | Around the parent's +Z axis; angle 0 lies on +X |
| Geodetic | 3 | Latitude, Longitude, Altitude | On the ellipsoid of the tree's Geo mantle, whose +Z is the north pole; latitude 0, longitude 0 lies on +X; the altitude runs along the normal |

The open procedures and `set_RMTObject_Transform` take the system as `@bCoord`, using the same IDs.

The mantle (type 1) is the topmost terrestrial object of a tree. Its subtype uses the same IDs as a hint of the shape its subsurfaces follow. A Geo mantle's bound is its body's three semi-axes (X toward the prime meridian, Z toward the pole), and Geo placement anywhere in the tree needs one.

## Transformation Matrices

Each terrestrial object has transformation matrices stored in `RMTMatrix`:

- **Forward matrix** (positive index): Converts local -> world coordinates
- **Inverse matrix** (negative index): Converts world -> local coordinates

These matrices enable efficient spatial queries and hierarchical transformations.

## Parent-Child Relationships

RMTObject can be a child of:
- **RMRoot** (Class 70)
- **RMCObject** (Class 71) - A surface (type 20) only
- **RMTObject** (Class 72) - Nested regions

RMTObject can contain:
- **RMTObject** - Child regions (e.g., a city within a county)
- **RMPObject** - Physical objects, in a parcel (type 11) only

## Procedures

### Get Procedures

- [get_RMTObject_Update](./RMTObject/Get#get_rmtobject_update) - Get object with full child list
- [get_RMTObject](./RMTObject/Get#get_rmtobject) - Get object with full child list, without a session
- [get_RMTObject_Compute](./RMTObject/Get#get_rmtobject_compute) - Get computed spatial data

### Search Procedures

- [search_RMTObject](./RMTObject/Search#search_rmtobject) - Find terrestrial objects by name and proximity

### Set Procedures

- [set_RMTObject_Name](./RMTObject/Set#set_rmtobject_name) - Update name
- [set_RMTObject_Type](./RMTObject/Set#set_rmtobject_type) - Update type
- [set_RMTObject_Owner](./RMTObject/Set#set_rmtobject_owner) - Transfer ownership
- [set_RMTObject_Transform](./RMTObject/Set#set_rmtobject_transform) - Update position/rotation/scale
- [set_RMTObject_Bound](./RMTObject/Set#set_rmtobject_bound) - Update bounding box
- [set_RMTObject_Resource](./RMTObject/Set#set_rmtobject_resource) - Update resource reference
- [set_RMTObject_Properties](./RMTObject/Set#set_rmtobject_properties) - Update properties
- [set_RMTObject_RMTObject_Open](./RMTObject/Set#set_rmtobject_rmtobject_open) - Create terrestrial child
- [set_RMTObject_RMTObject_Close](./RMTObject/Set#set_rmtobject_rmtobject_close) - Delete terrestrial child
- [set_RMTObject_RMPObject_Open](./RMTObject/Set#set_rmtobject_rmpobject_open) - Create physical child
- [set_RMTObject_RMPObject_Close](./RMTObject/Set#set_rmtobject_rmpobject_close) - Delete physical child
- [set_RMTObject_Fabric_*](./RMTObject/Set#fabric-procedures) - Fabric configuration

### Call Procedures

- [Event Procedures](./RMTObject/Call#event-procedures) - Generate change events
- [Validation Procedures](./RMTObject/Call#validation-procedures) - Validate input data
- [Geo Procedures](./RMTObject/Call#geo-procedures) - Geodetic coordinate operations
- [Matrix Procedures](./RMTObject/Call#matrix-procedures) - Transformation matrix operations
- [Utility Procedures](./RMTObject/Call#utility-procedures) - Helper functions

## Quick Example

### Tabs {.tabset}

#### SQL Server

```sql
-- Create a parcel placed with geodetic coordinates (NYC: 40.7829 N, 73.9654 W)
EXEC dbo.set_RMTObject_RMTObject_Open
    @sIPAddress = '127.0.0.1',
    @twRPersonaIx = 1,
    @twRMTObjectIx = 100,      -- Parent (city)
    @Name_wsRMTObjectId = 'Central Park',
    @Type_bType = 11,          -- Parcel
    @Type_bSubtype = 0,
    @Type_bFiction = 0,
    @Owner_twRPersonaIx = 1,
    @Resource_qwResource = 0,
    @Resource_sName = 'park',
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
    @Bound_dX = 4000,          -- east-west
    @Bound_dY = 800,           -- north-south
    @Bound_dZ = 100,           -- height
    @Properties_bLockToGround = 1,
    @Properties_bYouth = 1,
    @Properties_bAdult = 0,
    @Properties_bAvatar = 1,
    @bCoord = 3,               -- Geo
    @dA = 40.7829,             -- Latitude
    @dB = -73.9654,            -- Longitude
    @dC = 0                    -- Altitude in metres
-- Returns result set: twRMTObjectIx
```

#### MySQL

```sql
CALL set_RMTObject_RMTObject_Open(
    '127.0.0.1', 1, 100,
    'Central Park', 11, 0, 0, 1,
    0, 'park', '',
    0, 0, 0,
    0, 0, 0, 1,
    1, 1, 1,
    4000, 800, 100,
    1, 1, 0, 1,
    3, 40.7829, -73.9654, 0,
    @nResult
);
```

###

---

**Previous:** [RMCObject](./RMCObject) | **Next:** [RMPObject](./RMPObject)

**See also:** [RMTObject Get Procedures](./RMTObject/Get) | [RMTObject Search Procedures](./RMTObject/Search) | [RMTObject Set Procedures](./RMTObject/Set) | [RMTObject Call Procedures](./RMTObject/Call)
