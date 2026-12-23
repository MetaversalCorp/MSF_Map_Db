/*
** Copyright 2025 Metaversal Corporation.
** 
** Licensed under the Apache License, Version 2.0 (the "License"); 
** you may not use this file except in compliance with the License. 
** You may obtain a copy of the License at 
** 
**    https://www.apache.org/licenses/LICENSE-2.0
** 
** Unless required by applicable law or agreed to in writing, software 
** distributed under the License is distributed on an "AS IS" BASIS, 
** WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied. 
** See the License for the specific language governing permissions and 
** limitations under the License.
** 
** SPDX-License-Identifier: Apache-2.0
*/

/******************************************************************************************************************************/

IF OBJECT_ID (N'dbo.RMCType', 'U') IS NULL
CREATE TABLE dbo.RMCType
(
   bType                     TINYINT         NOT NULL,
   sType                     NVARCHAR (31)   NOT NULL,

   CONSTRAINT PK_RMCType PRIMARY KEY CLUSTERED
   (
      bType ASC
   )
)
ON [PRIMARY]
GO

/******************************************************************************************************************************/

IF OBJECT_ID (N'dbo.RMCObject', 'U') IS NULL
CREATE TABLE dbo.RMCObject
(
   ObjectHead_Parent_wClass            SMALLINT        NOT NULL,
   ObjectHead_Parent_twObjectIx        BIGINT          NOT NULL,
   ObjectHead_Self_wClass              SMALLINT        NOT NULL,
   ObjectHead_Self_twObjectIx          BIGINT          NOT NULL IDENTITY (1, 1),
   ObjectHead_twEventIz                BIGINT          NOT NULL,
   ObjectHead_wFlags                   SMALLINT        NOT NULL,

   Name_wsRMCObjectId                  NVARCHAR (48)   NOT NULL,
   Type_bType                          TINYINT         NOT NULL,
   Type_bSubtype                       TINYINT         NOT NULL,
   Type_bFiction                       TINYINT         NOT NULL,
   Owner_twRPersonaIx                  BIGINT          NOT NULL,
   Resource_qwResource                 BIGINT          NOT NULL,
   Resource_sName                      NVARCHAR (48)   NOT NULL DEFAULT (''),
   Resource_sReference                 NVARCHAR (128)  NOT NULL DEFAULT (''),
   Transform_Position_dX               FLOAT (53)      NOT NULL,
   Transform_Position_dY               FLOAT (53)      NOT NULL,
   Transform_Position_dZ               FLOAT (53)      NOT NULL,
   Transform_Rotation_dX               FLOAT (53)      NOT NULL,
   Transform_Rotation_dY               FLOAT (53)      NOT NULL,
   Transform_Rotation_dZ               FLOAT (53)      NOT NULL,
   Transform_Rotation_dW               FLOAT (53)      NOT NULL,
   Transform_Scale_dX                  FLOAT (53)      NOT NULL,
   Transform_Scale_dY                  FLOAT (53)      NOT NULL,
   Transform_Scale_dZ                  FLOAT (53)      NOT NULL,
   Orbit_Spin_tmPeriod                 BIGINT          NOT NULL,   -- this will get renamed to Orbit_Spin_dttxPeriod at Version 3
   Orbit_Spin_tmStart                  BIGINT          NOT NULL,   -- this will get renamed to Orbit_Spin_tmOrigin at Version 2 and Orbit_Spin_dttxOrigin at Version 3
   Orbit_Spin_dA                       FLOAT (53)      NOT NULL,
   Orbit_Spin_dB                       FLOAT (53)      NOT NULL,
   Bound_dX                            FLOAT (53)      NOT NULL,
   Bound_dY                            FLOAT (53)      NOT NULL,
   Bound_dZ                            FLOAT (53)      NOT NULL,
   Properties_fMass                    FLOAT (24)      NOT NULL,                        
   Properties_fGravity                 FLOAT (24)      NOT NULL,                        
   Properties_fColor                   FLOAT (24)      NOT NULL,                        
   Properties_fBrightness              FLOAT (24)      NOT NULL,                        
   Properties_fReflectivity            FLOAT (24)      NOT NULL                        

   CONSTRAINT PK_RMCObject PRIMARY KEY CLUSTERED
   (
      ObjectHead_Self_twObjectIx       ASC
   ),

   INDEX      IX_RMCObject_ObjectHead_Parent_twObjectIx NONCLUSTERED
   (
      ObjectHead_Parent_twObjectIx     ASC
   ),

   INDEX      IX_RMCObject_Name_wsRMCObjectId    NONCLUSTERED
   (
      Name_wsRMCObjectId               ASC
   ),
)
ON [PRIMARY]
GO

/******************************************************************************************************************************/

-- bOp     Meaning
-- 0       NULL
-- 1       RMCObject_Name
-- 2       RMCObject_Type
-- 3       RMCObject_Owner
-- 4       RMCObject_Resource
-- 5       RMCObject_Transform (retired)
-- 6       RMCObject_Orbit_Spin (retired)
-- 7       RMCObject_Bound
-- 8       RMCObject_Properties
-- 11      RMCObject_RMCObject_Open
-- 12      RMCObject_RMCObject_Close
-- 13      RMCObject_RMTObject_Open
-- 14      RMCObject_RMTObject_Close
-- 17      RMCObject_Position
-- 18      RMCObject_Orbit
-- 19      RMCObject_Spin
-- 20      RMCObject_Ring
-- 21      RMCObject_Rotation
-- 22      RMCObject_Scale
-- 23      RMCObject_Precession

IF OBJECT_ID (N'dbo.RMCObjectLog', 'U') IS NULL
CREATE TABLE dbo.RMCObjectLog
(
   dtCreated                    DATETIME2       NOT NULL    CONSTRAINT DF_RMCObjectLog_dtCreated     DEFAULT SYSUTCDATETIME (),
   twLogIx                      BIGINT          NOT NULL    IDENTITY (1, 1),

   bOp                          TINYINT         NOT NULL,
   dwIPAddress                  BINARY (4)      NOT NULL,
   twRPersonaIx                 BIGINT          NOT NULL,
   twRMCObjectIx                BIGINT          NOT NULL

   CONSTRAINT PK_RMCObjectLog PRIMARY KEY CLUSTERED
   (
      twLogIx                   ASC
   ),
)
ON [PRIMARY]
GO

/******************************************************************************************************************************/
