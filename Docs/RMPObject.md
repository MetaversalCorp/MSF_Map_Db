# RMPObject

**RMPObject** (Class ID: 73) represents physical objects in the MSF_Map_Db hierarchy. These are tangible 3D items like buildings, trees, furniture, and vehicles.

## Overview

Physical objects form the third tier of the spatial hierarchy. They are the objects users directly interact with in the metaverse. A physical object's frame has +X east, +Y north and +Z up, like its parent's.

## Types

| Type ID | Type |
|---------|------|
| 1 | Transport |
| 2 | Other |

## Properties

| Property | Type | Description |
|----------|------|-------------|
| `ObjectHead_Parent_wClass` | SMALLINT | Parent class (70, 72, or 73) |
| `ObjectHead_Parent_twObjectIx` | BIGINT | Parent object index |
| `ObjectHead_Self_wClass` | SMALLINT | Always 73 |
| `ObjectHead_Self_twObjectIx` | BIGINT | Unique object index |
| `Name_wsRMPObjectId` | NVARCHAR(48) | Object name |
| `Type_bType` | TINYINT | Physical type |
| `Type_bSubtype` | TINYINT | Subtype |
| `Type_bFiction` | TINYINT | 0=real, 1=fictional |
| `Type_bMovable` | TINYINT | 0=fixed, 1=movable |
| `Owner_twRPersonaIx` | BIGINT | Owner persona index |
| `Resource_qwResource` | BIGINT | Resource identifier |
| `Resource_sName` | NVARCHAR(48) | Resource name |
| `Resource_sReference` | NVARCHAR(128) | Resource path/URL |
| `Transform_Position_dX/Y/Z` | FLOAT(53) | Position relative to parent (m) |
| `Transform_Rotation_dX/Y/Z/W` | FLOAT(53) | Rotation quaternion |
| `Transform_Scale_dX/Y/Z` | FLOAT(53) | Scale factors |
| `Bound_dX/Y/Z` | FLOAT(53) | Bounding box (m): full widths X and Y, height Z. The origin sits at the bottom of the box, in the middle of X and Y |

## Parent-Child Relationships

RMPObject can be a child of:
- **RMRoot** (Class 70)
- **RMTObject** (Class 72) - A parcel (type 11) only
- **RMPObject** (Class 73) - Nested objects. A child's type must be at least its parent's; with the same type, its subtype must be greater

RMPObject can contain:
- **RMPObject** - Child objects (e.g., furniture inside a building)

## Procedures

### Get Procedures

- [get_RMPObject_Update](./RMPObject/Get#get_rmpobject_update) - Get object with full child list
- [get_RMPObject](./RMPObject/Get#get_rmpobject) - Get object with full child list, without a session

### Set Procedures

- [set_RMPObject_Name](./RMPObject/Set#set_rmpobject_name) - Update name
- [set_RMPObject_Type](./RMPObject/Set#set_rmpobject_type) - Update type
- [set_RMPObject_Owner](./RMPObject/Set#set_rmpobject_owner) - Transfer ownership
- [set_RMPObject_Transform](./RMPObject/Set#set_rmpobject_transform) - Update position/rotation/scale
- [set_RMPObject_Bound](./RMPObject/Set#set_rmpobject_bound) - Update bounding box
- [set_RMPObject_Resource](./RMPObject/Set#set_rmpobject_resource) - Update resource reference
- [set_RMPObject_Parent](./RMPObject/Set#set_rmpobject_parent) - Move to different parent
- [set_RMPObject_RMPObject_Open](./RMPObject/Set#set_rmpobject_rmpobject_open) - Create physical child
- [set_RMPObject_RMPObject_Close](./RMPObject/Set#set_rmpobject_rmpobject_close) - Delete physical child

### Call Procedures

- [Event Procedures](./RMPObject/Call#event-procedures) - Generate change events
- [Validation Procedures](./RMPObject/Call#validation-procedures) - Validate input data
- [Utility Procedures](./RMPObject/Call#utility-procedures) - Helper functions

## Quick Example

### Tabs {.tabset}

#### SQL Server

```sql
-- Create a building in a parcel
EXEC dbo.set_RMTObject_RMPObject_Open
    @sIPAddress = '127.0.0.1',
    @twRPersonaIx = 1,
    @twRMTObjectIx = 100,      -- Parent parcel
    @Name_wsRMPObjectId = 'Office Building',
    @Type_bType = 2,           -- Other
    @Type_bSubtype = 0,
    @Type_bFiction = 0,
    @Type_bMovable = 0,
    @Owner_twRPersonaIx = 1,
    @Resource_qwResource = 0,
    @Resource_sName = 'office_modern',
    @Resource_sReference = 'models/buildings/office_modern.glb',
    @Transform_Position_dX = 50,
    @Transform_Position_dY = -30,
    @Transform_Position_dZ = 0,
    @Transform_Rotation_dX = 0,
    @Transform_Rotation_dY = 0,
    @Transform_Rotation_dZ = 0,
    @Transform_Rotation_dW = 1,
    @Transform_Scale_dX = 1,
    @Transform_Scale_dY = 1,
    @Transform_Scale_dZ = 1,
    @Bound_dX = 40,
    @Bound_dY = 30,
    @Bound_dZ = 100
-- Returns result set: twRMPObjectIx

-- Add furniture inside the building (twRMPObjectIx 1001)
EXEC dbo.set_RMPObject_RMPObject_Open
    @sIPAddress = '127.0.0.1',
    @twRPersonaIx = 1,
    @twRMPObjectIx = 1001,
    @Name_wsRMPObjectId = 'Reception Desk',
    @Type_bType = 2,           -- Other
    @Type_bSubtype = 1,        -- Greater than the building's
    @Type_bFiction = 0,
    @Type_bMovable = 1,
    @Owner_twRPersonaIx = 1,
    @Resource_qwResource = 0,
    @Resource_sName = 'desk_reception',
    @Resource_sReference = 'models/furniture/desk_reception.glb',
    @Transform_Position_dX = 5,
    @Transform_Position_dY = -3,
    @Transform_Position_dZ = 0,
    @Transform_Rotation_dX = 0,
    @Transform_Rotation_dY = 0,
    @Transform_Rotation_dZ = 0,
    @Transform_Rotation_dW = 1,
    @Transform_Scale_dX = 1,
    @Transform_Scale_dY = 1,
    @Transform_Scale_dZ = 1,
    @Bound_dX = 2,
    @Bound_dY = 1,
    @Bound_dZ = 1
```

#### MySQL

```sql
CALL set_RMTObject_RMPObject_Open(
    '127.0.0.1', 1, 100,
    'Office Building', 2, 0, 0, 0, 1,
    0, 'office_modern', 'models/buildings/office_modern.glb',
    50, -30, 0,
    0, 0, 0, 1,
    1, 1, 1,
    40, 30, 100,
    @nResult
);

CALL set_RMPObject_RMPObject_Open(
    '127.0.0.1', 1, 1001,
    'Reception Desk', 2, 1, 0, 1, 1,
    0, 'desk_reception', 'models/furniture/desk_reception.glb',
    5, -3, 0,
    0, 0, 0, 1,
    1, 1, 1,
    2, 1, 1,
    @nResult
);
```

###

---

**Previous:** [RMTObject](./RMTObject)

**See also:** [RMPObject Get Procedures](./RMPObject/Get) | [RMPObject Set Procedures](./RMPObject/Set) | [RMPObject Call Procedures](./RMPObject/Call)
