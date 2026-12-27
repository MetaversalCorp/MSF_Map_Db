# Database Schema

This page documents every table in the MSF_Map_Db database. SQL Server and MySQL have the same tables and columns; the types below are SQL Server's (MySQL uses `DOUBLE` for `FLOAT(53)`, `FLOAT` for `FLOAT(24)` and `VARCHAR` for `NVARCHAR`).

## Coordinate Frame

All positions, rotations, scales and bounds are right-handed and Z-up:

- In an object's local frame, +X is east, +Y is north and +Z is up.
- At the root of a terrestrial tree (a planet), +Z is the spin axis through the north pole, +X points to latitude 0, longitude 0, and +Y to latitude 0, longitude 90 E.
- Rotations are quaternions `(dX, dY, dZ, dW)`.
- A celestial bound is three semi-axes about the object's origin. A terrestrial or physical bound is a box standing on the object's origin: the origin sits at the bottom of the box, in the middle of X and Y, so the box reaches from -X/2 to +X/2, -Y/2 to +Y/2, and 0 to Z. X and Y are full widths and Z is the full height. The one exception is a Geo or Cyl mantle (terrestrial type 1, subtype 3 or 2): its bound is its body's three semi-axes about the mantle's origin, the body's centre, X toward the prime meridian and Z toward the north pole.

## Object Tables

Every object table starts with the same `ObjectHead` columns:

| Column | Type | Description |
|--------|------|-------------|
| `ObjectHead_Parent_wClass` | SMALLINT | Parent's class (0 for a root) |
| `ObjectHead_Parent_twObjectIx` | BIGINT | Parent's object index (0 for a root) |
| `ObjectHead_Self_wClass` | SMALLINT | This object's class (70-73) |
| `ObjectHead_Self_twObjectIx` | BIGINT | Primary key, identity |
| `ObjectHead_twEventIz` | BIGINT | Sequence number of the object's last event |
| `ObjectHead_wFlags` | SMALLINT | Object flags |

### RMRoot

The root of a map.

| Column | Type | Description |
|--------|------|-------------|
| `ObjectHead_*` | | See above; class 70 |
| `Name_wsRMRootId` | NVARCHAR(48) | Name |
| `Owner_twRPersonaIx` | BIGINT | Owner persona |

### RMCObject

Celestial objects: everything from the universe down to a body's surface.

| Column | Type | Description |
|--------|------|-------------|
| `ObjectHead_*` | | See above; class 71, parent class 70 or 71 |
| `Name_wsRMCObjectId` | NVARCHAR(48) | Name |
| `Type_bType` | TINYINT | Celestial type (see [RMCType](#rmctype)) |
| `Type_bSubtype` | TINYINT | Subtype; 255 marks an attachment point |
| `Type_bFiction` | TINYINT | 0 = real, 1 = fictional |
| `Owner_twRPersonaIx` | BIGINT | Owner persona |
| `Resource_qwResource` | BIGINT | Resource identifier |
| `Resource_sName` | NVARCHAR(48) | Resource name |
| `Resource_sReference` | NVARCHAR(128) | Resource URL; the attached fabric's URL for an attachment point |
| `Transform_Position_dX/dY/dZ` | FLOAT(53) | Position, or precession rates (see below) |
| `Transform_Rotation_dX/dY/dZ/dW` | FLOAT(53) | Rotation quaternion |
| `Transform_Scale_dX/dY/dZ` | FLOAT(53) | Scale |
| `Orbit_Spin_dttxPeriod` | BIGINT | Orbit or spin period, in ticks of 1/64 s |
| `Orbit_Spin_dttxOrigin` | BIGINT | Orbit or spin phase offset, in ticks of 1/64 s |
| `Orbit_Spin_dA` | FLOAT(53) | Orbit semi-major axis, or ring outer radius (m) |
| `Orbit_Spin_dB` | FLOAT(53) | Orbit semi-minor axis, or ring inner radius (m) |
| `Bound_dX/dY/dZ` | FLOAT(53) | Bound semi-axes about the origin (m) |
| `Properties_fMass` | FLOAT(24) | Mass |
| `Properties_fGravity` | FLOAT(24) | Surface gravity |
| `Properties_fColor` | FLOAT(24) | Colour as 0xRRGGBB; a star's temperature in kelvin |
| `Properties_fBrightness` | FLOAT(24) | Brightness, or an orbit's node axis X |
| `Properties_fReflectivity` | FLOAT(24) | Reflectivity, or an orbit's node axis Y |

Several celestial columns mean different things depending on the row. The row's form is chosen in this order:

| Form | When | Meaning |
|------|------|---------|
| Orbit | `dttxPeriod` <> 0, `dA` > 0, `dB` > 0 | An orbiting system. `dA`/`dB` are the ellipse's semi-axes, the Position columns are the orbit's precession rates (rad/tick), and `fBrightness`/`fReflectivity` are the X and Y of the node axis (Z is derived). |
| Spin | `dttxPeriod` <> 0, `dA` = `dB` = 0 | A spinning surface. A negative period spins retrograde. Position is a real position. |
| Ring | `dttxPeriod` = 0, `dA` > 0, `dB` > 0 | A ring (debris, type 16, whose subtype is ring, 1), `dB` inner radius to `dA` outer radius. Its Position columns are 0. |
| Precession | A body: star (10), planet (12), moon (14), debris (16) or satellite (18) | The Position columns are the body's axial precession rates (rad/tick). |
| Position | Anything else | Position is a real position. |

Orbit and spin phases are measured from J2000.0 (2000-01-01 12:00:00 TT): the phase at time t is `(dttxOrigin + t) mod dttxPeriod`, with t in ticks since J2000.0.

### RMTObject

Terrestrial objects: regions on a surface, down to parcels.

| Column | Type | Description |
|--------|------|-------------|
| `ObjectHead_*` | | See above; class 72, parent class 70, 71 or 72 |
| `Name_wsRMTObjectId` | NVARCHAR(48) | Name |
| `Type_bType` | TINYINT | Terrestrial type (see [RMTType](#rmttype)) |
| `Type_bSubtype` | TINYINT | Subtype; a mantle's is a hint of the shape its subsurfaces follow: 0 = Nul, 1 = Car, 2 = Cyl, 3 = Geo (an ellipsoid) |
| `Type_bFiction` | TINYINT | 0 = real, 1 = fictional |
| `Owner_twRPersonaIx` | BIGINT | Owner persona |
| `Resource_qwResource` | BIGINT | Resource identifier |
| `Resource_sName` | NVARCHAR(48) | Resource name |
| `Resource_sReference` | NVARCHAR(128) | Resource URL |
| `Transform_Position_dX/dY/dZ` | FLOAT(53) | Position |
| `Transform_Rotation_dX/dY/dZ/dW` | FLOAT(53) | Rotation quaternion |
| `Transform_Scale_dX/dY/dZ` | FLOAT(53) | Scale |
| `Bound_dX/dY/dZ` | FLOAT(53) | Bound box (m): full widths X and Y, height Z above the origin at its bottom centre; a Geo or Cyl mantle's is its body's semi-axes about its origin |
| `Properties_bLockToGround` | TINYINT | Lock children to the ground |
| `Properties_bYouth` | TINYINT | Open to youth |
| `Properties_bAdult` | TINYINT | Adult content |
| `Properties_bAvatar` | TINYINT | Avatars allowed |

### RMPObject

Physical objects: buildings, furniture, vehicles and other things placed in the world.

| Column | Type | Description |
|--------|------|-------------|
| `ObjectHead_*` | | See above; class 73, parent class 70, 72 or 73 |
| `Name_wsRMPObjectId` | NVARCHAR(48) | Name |
| `Type_bType` | TINYINT | Physical type (see [RMPType](#rmptype)) |
| `Type_bSubtype` | TINYINT | Subtype |
| `Type_bFiction` | TINYINT | 0 = real, 1 = fictional |
| `Type_bMovable` | TINYINT | 0 = fixed, 1 = movable |
| `Owner_twRPersonaIx` | BIGINT | Owner persona |
| `Resource_qwResource` | BIGINT | Resource identifier |
| `Resource_sName` | NVARCHAR(48) | Resource name |
| `Resource_sReference` | NVARCHAR(128) | Resource URL |
| `Transform_Position_dX/dY/dZ` | FLOAT(53) | Position |
| `Transform_Rotation_dX/dY/dZ/dW` | FLOAT(53) | Rotation quaternion |
| `Transform_Scale_dX/dY/dZ` | FLOAT(53) | Scale |
| `Bound_dX/dY/dZ` | FLOAT(53) | Bound box (m): full widths X and Y, height Z above the origin at its bottom centre |

---

## Event Table

### RMEvent

The queue of change events waiting to be sent to clients. See [Event System](./Event-System).

| Column | Type | Description |
|--------|------|-------------|
| `twEventIx` | BIGINT | Primary key, identity |
| `sType` | VARCHAR(32) | Event type (for example `NAME` or `RMCOBJECT_OPEN`) |
| `Self_wClass` | TINYINT | Class of the object the event is about |
| `Self_twObjectIx` | BIGINT | Index of the object the event is about |
| `Child_wClass` | TINYINT | Class of the opened or closed child (0 otherwise) |
| `Child_twObjectIx` | BIGINT | Index of the opened or closed child (0 otherwise) |
| `wFlags` | SMALLINT | Event flags |
| `twEventIz` | BIGINT | The object's event sequence number |
| `sJSON_Object` | NVARCHAR(4000) | The changed fields, for a change event |
| `sJSON_Child` | NVARCHAR(4000) | The new child, for an open event |
| `sJSON_Change` | NVARCHAR(4000) | Unused (`{ }`) |

---

## Spatial Tables

### RMTSubsurface

The coordinates a terrestrial object was placed with.

| Column | Type | Description |
|--------|------|-------------|
| `twRMTObjectIx` | BIGINT | Primary key, the terrestrial object |
| `tnGeometry` | TINYINT | Coordinate system: 0 = Nul, 1 = Car, 2 = Cyl, 3 = Geo |
| `dA` | FLOAT(53) | Car x, Cyl angle, Geo geodetic latitude |
| `dB` | FLOAT(53) | Car y, Cyl height, Geo longitude |
| `dC` | FLOAT(53) | Car z, Cyl radius, Geo altitude along the normal (negative below the surface) |

### RMTMatrix

4x4 transformation matrices for terrestrial objects.

| Column | Type | Description |
|--------|------|-------------|
| `bnMatrix` | BIGINT | Primary key: N for object N's transform, -N for its inverse |
| `d00` - `d33` | FLOAT(53) | Matrix elements, row-major |

```
| d00  d01  d02  d03 |
| d10  d11  d12  d13 |
| d20  d21  d22  d23 |
| d30  d31  d32  d33 |
```

The translation is in `d03`, `d13`, `d23`.

---

## Administrative Tables

### Admin

Personas listed here are administrators.

| Column | Type | Description |
|--------|------|-------------|
| `twRPersonaIx` | BIGINT | Primary key, the administrator persona |

### Version

One row per upgrade script applied.

| Column | Type | Description |
|--------|------|-------------|
| `dtStamp` | DATETIME2 | When the script ran |
| `nVersion` | INT | Primary key, version number |
| `sDescription` | VARCHAR(255) | What the script did |

| Version | Description |
|---------|-------------|
| 0 | Initialize database |
| 1 | Copy data from the old database |
| 2 | Rename `tmStart` to `tmOrigin` |
| 3 | Convert to Z-up, rename `tm` to `dttx`, renumber the celestial types |

---

## Log Tables

Each object table has a log table recording every change: `RMRootLog`, `RMCObjectLog`, `RMTObjectLog` and `RMPObjectLog`.

| Column | Type | Description |
|--------|------|-------------|
| `dtCreated` | DATETIME2 | When the change happened |
| `twLogIx` | BIGINT | Primary key, identity |
| `bOp` | TINYINT | Operation code |
| `dwIPAddress` | BINARY(4) | Client IP address |
| `twRPersonaIx` | BIGINT | Persona that made the change |
| `tw<Class>Ix` | BIGINT | The changed object |

---

## Type Reference Tables

### RMCType

| Type | Name |
|------|------|
| 0 | (none) |
| 1 | Universe |
| 2 | Supercluster |
| 3 | Galaxy Cluster |
| 4 | Galaxy |
| 5 | Galaxy Sector |
| 6 | Nebula |
| 7 | Star Cluster |
| 8 | Black Hole |
| 9 | Star System |
| 10 | Star |
| 11 | Planet System |
| 12 | Planet |
| 13 | Moon System |
| 14 | Moon |
| 15 | Debris System |
| 16 | Debris |
| 17 | Satellite System |
| 18 | Satellite |
| 19 | Transport |
| 20 | Surface |

### RMTType

| Type | Name |
|------|------|
| 0 | (none) |
| 1 | Mantle |
| 2 | Water |
| 3 | Land |
| 4 | Country |
| 5 | Territory |
| 6 | State |
| 7 | County |
| 8 | City |
| 9 | Community |
| 10 | Sector |
| 11 | Parcel |

### RMPType

| Type | Name |
|------|------|
| 0 | (none) |
| 1 | Transport |
| 2 | Other |

---

## Class IDs

| Class | ID | Table |
|-------|-----|-------|
| RMRoot | 70 | RMRoot |
| RMCObject | 71 | RMCObject |
| RMTObject | 72 | RMTObject |
| RMPObject | 73 | RMPObject |

---

## Indexes

Every object table's primary key is `ObjectHead_Self_twObjectIx`. In addition:

| Table | Index |
|-------|-------|
| RMCObject | `ObjectHead_Parent_twObjectIx`, `Name_wsRMCObjectId` |
| RMTObject | `ObjectHead_Parent_twObjectIx`, `Name_wsRMTObjectId` |
| RMPObject | `ObjectHead_Parent_twObjectIx` |

---

**Previous:** [Core Concepts](./Core-Concepts) | **Next:** [Event System](./Event-System)

**See also:** [Glossary](./Glossary)
