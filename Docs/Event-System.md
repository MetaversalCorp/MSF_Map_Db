# Event System

Every change made through a `set_*` procedure records an event. MSF_Map_Svc drains the events and pushes them to the clients subscribed to the changed object, so a change made by one user is seen by everyone looking at that object.

## The Event Lifecycle

### 1. Request

A client calls a `set_*` procedure:

## Tabs {.tabset}

### SQL Server

```sql
EXEC dbo.set_RMCObject_Name
    @sIPAddress = '127.0.0.1',
    @twRPersonaIx = 1,
    @twRMCObjectIx = 42,
    @Name_wsRMCObjectId = 'New Star Name'
```

### MySQL

```sql
CALL set_RMCObject_Name ('127.0.0.1', 1, 42, 'New Star Name', @nResult);
```

##

### 2. Validation

The procedure validates its inputs with `call_*_Validate_*` procedures, each of which adds a row to the temporary Error table for every problem it finds.

### 3. Update and Event

If validation passed, the procedure calls a `call_*_Event_*` procedure. That procedure:

1. Calls `call_<Class>_Event`, which advances the object's `ObjectHead_twEventIz` and returns it.
2. Updates (or inserts, or deletes) the rows.
3. Adds one row describing the change to the temporary Event table.

### 4. Push

The procedure logs the action in the class's log table (`call_<Class>_Log`), then calls `call_Event_Push`, which copies the temporary Event table into `RMEvent` in order, and commits. On any error everything is rolled back and no event is recorded.

### 5. Delivery

MSF_Map_Svc calls `etl_Events` periodically. Each call returns up to 100 events, oldest first, removes them from `RMEvent`, and returns the number still waiting.

## The RMEvent Table

| Column | Type | Description |
|--------|------|-------------|
| `twEventIx` | BIGINT | Queue order |
| `sType` | VARCHAR(32) | Event type |
| `Self_wClass` | TINYINT | Class of the object the event is about |
| `Self_twObjectIx` | BIGINT | Index of the object the event is about |
| `Child_wClass` | TINYINT | Class of the opened or closed child (0 otherwise) |
| `Child_twObjectIx` | BIGINT | Index of the opened or closed child (0 otherwise) |
| `wFlags` | SMALLINT | Event flags |
| `twEventIz` | BIGINT | The object's event sequence number |
| `sJSON_Object` | NVARCHAR(4000) | The changed fields, for a change event |
| `sJSON_Child` | NVARCHAR(4000) | The new child, for an open event |
| `sJSON_Change` | NVARCHAR(4000) | Unused (`{ }`) |

## Event Types

### Change Events

A change event is about the object that changed (Self), has no child, and carries flag `0x10`. `sJSON_Object` holds the changed fields, written exactly as they appear in the [object JSON](./Core-Concepts#object-json), so a client can merge it into its copy of the object.

| Event | Classes | sJSON_Object |
|-------|---------|---------------------|
| `NAME` | all | `wsName` |
| `OWNER` | all | `twRPersonaIx` |
| `BOUND` | RMCObject, RMTObject, RMPObject | `dd3Bound` |
| `TYPE` | RMTObject | `bType`, `bSubtype`, `bFiction` |
| `TYPE` | RMPObject | `bType`, `bSubtype`, `bFiction`, `bMovable` |
| `RESOURCE` | RMTObject, RMPObject | `Resource` |
| `TRANSFORM` | RMTObject, RMPObject | `dp3Position`, `dq4Rotation`, `dd3Scale` |
| `PROPERTIES` | RMTObject | `bLockToGround`, `bYouth`, `bAdult`, `bAvatar` |
| `TYPE`, `RESOURCE`, `TRANSFORM`, `ORBIT_SPIN`, `PROPERTIES` | RMCObject | The whole object |

A celestial object's type, subtype, orbit and properties decide how its other columns are read (see [Database Schema](./Database-Schema#rmcobject)), so a change to any of them can change several fields at once; those events carry the whole object.

For example, renaming a star produces:

```json
{ "wsName": "New Star Name" }
```

### Open and Close Events

An open or close event is about the parent (Self) and names the child that was added or removed.

| Event | Flag | sJSON_Child |
|-------|------|-------------|
| `RMCOBJECT_OPEN` | `0x01` | The new celestial object |
| `RMTOBJECT_OPEN` | `0x01` | The new terrestrial object |
| `RMPOBJECT_OPEN` | `0x01` | The new physical object |
| `RMCOBJECT_CLOSE` | `0x02` | `{ }` |
| `RMTOBJECT_CLOSE` | `0x02` | `{ }` |
| `RMPOBJECT_CLOSE` | `0x02` | `{ }` |

An open event's child is the full [object JSON](./Core-Concepts#object-json), with `ObjectHead.wFlags` = `0x10`. A close also deletes all of the child's descendants, without events of their own.

Moving an object to a new parent (`set_RMPObject_Parent`) produces a close on the old parent followed by an open on the new one.

## Event Flags

| Flag | Value | Meaning |
|------|-------|---------|
| Open | `0x01` | A child was added |
| Close | `0x02` | A child was removed |
| Partial | `0x10` | A change to the object itself |

## What etl_Events Returns

Each event is returned as one JSON object in an `Object` column:

```json
{
  "sType": "NAME",
  "pControl": {
    "wClass_Object": 71,
    "twObjectIx": 42,
    "wClass_Child": 0,
    "twChildIx": 0,
    "wFlags": 16,
    "twEventIz": 7
  },
  "pObject": { "wsName": "New Star Name" },
  "pChild": { },
  "pChange": { }
}
```

`pControl` is built from the RMEvent columns; `pObject`, `pChild` and `pChange` are `sJSON_Object`, `sJSON_Child` and `sJSON_Change`. A second result set holds `nCount`, the number of events still queued.

## Inspecting the Queue

## Tabs {.tabset}

### SQL Server

```sql
SELECT TOP 100 twEventIx, sType, Self_wClass, Self_twObjectIx, Child_wClass, Child_twObjectIx, wFlags, twEventIz, sJSON_Object, sJSON_Child
  FROM dbo.RMEvent
 ORDER BY twEventIx DESC
```

### MySQL

```sql
SELECT twEventIx, sType, Self_wClass, Self_twObjectIx, Child_wClass, Child_twObjectIx, wFlags, twEventIz, sJSON_Object, sJSON_Child
  FROM RMEvent
 ORDER BY twEventIx DESC
 LIMIT 100;
```

##

The queue is normally near empty, since `etl_Events` removes events as it returns them.

---

**Previous:** [Database Schema](./Database-Schema) | **Next:** [Glossary](./Glossary)

**See also:** [Core Concepts](./Core-Concepts)
