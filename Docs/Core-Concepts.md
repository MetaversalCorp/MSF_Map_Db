# Core Concepts

This page explains how MSF_Map_Db organizes a map and how clients read and change it.

## The Streaming Paradigm

MSF does not load a whole world at once. Clients stream it:

1. **Start with the root** - a client first reads one object.
2. **Discover by opening** - reading an object also returns its immediate children.
3. **Load on demand** - a client opens only the children it needs.
4. **Stay current** - every change is pushed to the clients looking at the changed object.

A client exploring Earth never loads Mars, and a user in New York never loads Tokyo's buildings.

## The Hierarchy

A map is a tree with a root (RMRoot, class 70) and three tiers of objects.

### Tier 1: Celestial Objects (RMCObject, class 71)

Everything from the universe down to the surface of a body.

| Type | Name | Type | Name |
|------|------|------|------|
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

A system (star, planet, moon, debris or satellite system) holds a body of the same kind and whatever orbits it. A body holds its surface. Celestial objects carry an orbit, a spin or a ring, plus mass, gravity, colour, brightness and reflectivity; see [Database Schema](./Database-Schema#rmcobject) for how those columns are read.

### Tier 2: Terrestrial Objects (RMTObject, class 72)

Regions on a surface.

| Type | Name | Type | Name |
|------|------|------|------|
| 1 | Mantle | 7 | County |
| 2 | Water | 8 | City |
| 3 | Land | 9 | Community |
| 4 | Country | 10 | Sector |
| 5 | Territory | 11 | Parcel |
| 6 | State | | |

Terrestrial objects are placed with geodetic, cylindrical, or Cartesian coordinates (see [Coordinate Systems](#coordinate-systems)).

### Tier 3: Physical Objects (RMPObject, class 73)

Things placed in the world: buildings, vegetation, furniture, vehicles. A physical object has a type (1 = Transport, 2 = Other), and is either fixed or movable.

## Parent-Child Relationships

Every object except a root has a parent, recorded in its `ObjectHead`:

```
ObjectHead_Parent_wClass      -- class of the parent (70-73)
ObjectHead_Parent_twObjectIx  -- index of the parent
ObjectHead_Self_wClass        -- class of this object
ObjectHead_Self_twObjectIx    -- index of this object
```

| Parent | Can contain |
|--------|-------------|
| RMRoot | RMCObject, RMTObject, RMPObject |
| RMCObject | RMCObject; a surface (type 20) holds RMTObjects instead |
| RMTObject | RMTObject; a parcel (type 11) holds RMPObjects instead |
| RMPObject | RMPObject |

Within a tier a child's type must be greater than or equal to its parent's, and if equal its subtype must be greater. An object with subtype 255 is an attachment point: it stands for another fabric (named by its resource reference) and has no children of its own.

## The Coordinate Frame

All positions, rotations, scales and bounds are right-handed and Z-up:

- In an object's local frame, +X is east, +Y is north and +Z is up.
- At the root of a terrestrial tree (a planet), +Z is the spin axis through the north pole, +X points to latitude 0, longitude 0, and +Y to latitude 0, longitude 90 E.
- Rotations are quaternions `(x, y, z, w)`.
- A celestial bound is three semi-axes about the object's origin. A terrestrial or physical bound is a box standing on the object's origin: the origin sits at the bottom of the box, in the middle of X and Y, so the box reaches from -X/2 to +X/2, -Y/2 to +Y/2, and 0 to Z. X and Y are full widths and Z is the full height. The one exception is a Geo or Cyl mantle (terrestrial type 1, subtype 3 or 2): its bound is its body's three semi-axes about the mantle's origin, the body's centre, X toward the prime meridian and Z toward the north pole.

## Coordinate Systems

A terrestrial object is placed with one of four coordinate systems. The coordinates are kept in `RMTSubsurface`, and the transform they produce in `RMTMatrix`.

### Geodetic (Geo)
On an ellipsoid, such as a planet:
- **Latitude**: -90 to +90 degrees, geodetic (the latitude of the ellipsoid's normal)
- **Longitude**: -180 to +180 degrees, east positive
- **Altitude**: metres along the normal, negative below the surface

The ellipsoid is the bound of the tree's mantle, which must be a Geo mantle (type 1, subtype 3) with three radii. The object's local +X points east, +Y north and +Z along the normal, away from the surface.

### Cylindrical (Cyl)
On the inside or outside of a cylinder, such as a rotating habitat:
- **Angle**: around the cylinder's Z axis
- **Height**: along the Z axis
- **Radius**: distance from the axis

### Cartesian (Car)
A plain offset (x, y, z) in the frame of the terrestrial tree's root.

### Null (Nul)
The object's own transform (position, rotation, scale) relative to its parent.

## Transformation Matrices

Each terrestrial object has two 4x4 matrices in `RMTMatrix`:
- `bnMatrix = N`: object N's frame to the frame of its terrestrial tree's root
- `bnMatrix = -N`: the inverse

An object's stored transform (relative to its parent) is derived from these: `call_RMTMatrix_Relative` multiplies the parent's inverse by the object's matrix. Searches use the matrices to measure distances.

## Object JSON

Every procedure that returns objects writes the object as a single JSON string. The keys are the same for all four classes; each class writes the ones it has, in this order:

| Key | Classes | Value |
|-----|---------|-------|
| `ObjectHead` | all | `{ "Parent": { "wClass", "twObjectIx" }, "Self": { "wClass", "twObjectIx" }, "twEventIz", "wFlags" }` |
| `bType`, `bSubtype`, `bFiction` | RMC, RMT, RMP | Type |
| `bMovable` | RMP | 0 = fixed, 1 = movable |
| `wsName` | all | Name |
| `Orbit` | RMC orbit | `{ "dttxPeriod", "dttxOrigin", "dA", "dB", "d3Precession": [x, y, z], "dv3Axis": [x, y, z] }` |
| `Spin` | RMC spin | `{ "dttxPeriod", "dttxOrigin" }` |
| `Ring` | RMC ring | `{ "dInner", "dOuter" }` |
| `dv3Precession` | RMC body | `[x, y, z]`, axial precession, rad/tick |
| `dp3Position` | RMC spin or position, RMT, RMP | `[x, y, z]` |
| `dq4Rotation` | RMC, RMT, RMP | `[x, y, z, w]` |
| `dd3Scale` | RMC, RMT, RMP | `[x, y, z]` |
| `dd3Bound` | RMC, RMT, RMP | `[x, y, z]` |
| `Resource` | RMC, RMT, RMP | `{ "qwResource", "sName", "sReference" }` |
| `sAttachment` | RMC, RMT and RMP attachment points | The attached fabric's URL |
| `fMass`, `fGravity` | RMC | Mass, gravity |
| `rgbColor` | RMC except stars | `"RRGGBB"` |
| `fTemperature` | RMC star | Kelvin |
| `fBrightness`, `fReflectivity` | RMC except orbits | Brightness, reflectivity |
| `bLockToGround`, `bYouth`, `bAdult`, `bAvatar` | RMT | Properties |
| `nChildren` | RMC, RMT, RMP | Number of children |

An orbit's precession key is `d3Precession` while a body's is `dv3Precession`; both are as written. A resource name of the form `~<prefix>:<10 digits>` is expanded into the sector URL `https://<prefix>-cdn.rp1.com/sector/...json`.

`ObjectHead.wFlags` is `0x20` for the object a client asked for and `0x10` for its children. The owner (`Owner_twRPersonaIx`) is stored but never written. Events write the same keys but never `ObjectHead` or `nChildren` (see [Event System](./Event-System)).

An orbiting planet system, for example:

```json
{ "ObjectHead": { "Parent": { "wClass": 71, "twObjectIx": 2 }, "Self": { "wClass": 71, "twObjectIx": 104 }, "twEventIz": 0, "wFlags": 16 },
  "bType": 11, "bSubtype": 0, "bFiction": 0,
  "wsName": "Earth System",
  "Orbit": { "dttxPeriod": 2019686400, "dttxOrigin": 0, "dA": 149598023000, "dB": 149577110000, "d3Precession": [0, 0, 0], "dv3Axis": [0, 0, 1] },
  "dq4Rotation": [0, 0, 0, 1],
  "dd3Scale": [1, 1, 1],
  "dd3Bound": [1500000000, 1500000000, 1500000000],
  "Resource": { "qwResource": 0, "sName": "", "sReference": "" },
  "fMass": 6.0457e24, "fGravity": 0, "rgbColor": "4488FF",
  "nChildren": 2 }
```

## The Event System

Every change made through a `set_*` procedure records an event, and MSF_Map_Svc pushes it to the clients subscribed to the changed object. See [Event System](./Event-System).

## Procedure Categories

### get_* Procedures
Read an object and its immediate children:
- `get_<Class>_Update` - for a session (takes `twRPersonaIx`)
- `get_<Class>` - without a session (`get_RMRoot` returns only the root's celestial children)
- `get_RMTObject_Compute` - the centre, altitude and bound of a region given by latitude/longitude points

### search_* Procedures
Find objects by name near a position: `search_RMCObject`, `search_RMTObject`.

### set_* Procedures
Change the map, recording events:
- `set_<Parent>_<Child>_Open` / `_Close` - create or delete a child
- `set_<Class>_Name`, `_Type`, `_Owner`, `_Resource`, `_Bound`, `_Properties` - change one aspect of an object (`_Owner` records no event)
- `set_RMTObject_Transform`, `set_RMPObject_Transform` - change a terrestrial or physical object's position, rotation and scale
- `set_RMCObject_Position`, `_Orbit`, `_Spin`, `_Ring`, `_Precession` - place a celestial object in one of its five forms, replacing the others; `_Rotation`, `_Scale` - change its rotation or scale
- `set_RMPObject_Parent` - move a physical object to a new parent
- `set_RMTObject_Fabric_*` and `set_RMTObject_Campus_*` - place parcels and campuses by latitude and longitude

### call_* Procedures
Internal procedures, not called by clients:
- `call_*_Validate_*` - validate inputs
- `call_*_Event_*` - apply a change and record its event
- `call_*_Select` - return result sets as object JSON
- `call_RMTMatrix_*` - matrix operations for terrestrial objects

## Error Handling

Every procedure follows the same pattern:

1. Create a temporary Error table.
2. Validate the inputs; `call_Error` adds a row for each problem.
3. If there were no errors, do the work.
4. If the work did not complete, return the Error rows as a result set and roll back.
5. Return 0 on success, negative otherwise (SQL Server's return value; MySQL's `nResult` output).

## Tabs {.tabset}

### SQL Server

```sql
SELECT * INTO #Error FROM dbo.Table_Error ()

DECLARE @nError  INT = 0,
        @bCommit INT = 0

IF @twRMRootIx <= 0
   EXEC dbo.call_Error 2, 'Root is invalid', @nError OUTPUT

IF @nError = 0
BEGIN
   -- do the work
   SET @bCommit = 1
END

IF @bCommit = 0
   SELECT dwError, sError FROM #Error

RETURN @bCommit - 1 - @nError
```

### MySQL

```sql
CREATE TEMPORARY TABLE Error
(
   nOrder   INT          NOT NULL AUTO_INCREMENT PRIMARY KEY,
   dwError  INT          NOT NULL,
   sError   VARCHAR(255) NOT NULL
);

IF twRMRootIx <= 0 THEN
   CALL call_Error (2, 'Root is invalid', nError);
END IF;

IF nError = 0 THEN
   -- do the work
   SET bCommit = 1;
END IF;

IF bCommit = 0 THEN
   SELECT dwError, sError FROM Error;
END IF;

DROP TEMPORARY TABLE Error;

SET nResult = bCommit - 1 - nError;
```

##

---

**Next:** [Database Schema](./Database-Schema)

**See also:** [Event System](./Event-System) | [Glossary](./Glossary)
