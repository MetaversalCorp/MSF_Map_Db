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

/* ************************************************************************************************************************** */

CREATE TABLE IF NOT EXISTS RMCType
(
   bType                               TINYINT UNSIGNED  NOT NULL,
   sType                               VARCHAR (31)      NOT NULL,

   CONSTRAINT PK_RMCType PRIMARY KEY
   (
      bType                            ASC
   )
)
ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

/* ************************************************************************************************************************** */

CREATE TABLE IF NOT EXISTS RMCObject
(
   ObjectHead_Parent_wClass            SMALLINT          NOT NULL,
   ObjectHead_Parent_twObjectIx        BIGINT            NOT NULL,
   ObjectHead_Self_wClass              SMALLINT          NOT NULL,
   ObjectHead_Self_twObjectIx          BIGINT            NOT NULL AUTO_INCREMENT,
   ObjectHead_twEventIz                BIGINT            NOT NULL,
   ObjectHead_wFlags                   SMALLINT          NOT NULL,

   Name_wsRMCObjectId                  VARCHAR (48)      NOT NULL,
   Type_bType                          TINYINT UNSIGNED  NOT NULL,
   Type_bSubtype                       TINYINT UNSIGNED  NOT NULL,
   Type_bFiction                       TINYINT UNSIGNED  NOT NULL,
   Owner_twRPersonaIx                  BIGINT            NOT NULL,
   Resource_qwResource                 BIGINT            NOT NULL,
   Resource_sName                      VARCHAR (48)      NOT NULL DEFAULT '',
   Resource_sReference                 VARCHAR (128)     NOT NULL DEFAULT '',
   Transform_Position_dX               DOUBLE            NOT NULL,
   Transform_Position_dY               DOUBLE            NOT NULL,
   Transform_Position_dZ               DOUBLE            NOT NULL,
   Transform_Rotation_dX               DOUBLE            NOT NULL,
   Transform_Rotation_dY               DOUBLE            NOT NULL,
   Transform_Rotation_dZ               DOUBLE            NOT NULL,
   Transform_Rotation_dW               DOUBLE            NOT NULL,
   Transform_Scale_dX                  DOUBLE            NOT NULL,
   Transform_Scale_dY                  DOUBLE            NOT NULL,
   Transform_Scale_dZ                  DOUBLE            NOT NULL,
   Orbit_Spin_tmPeriod                 BIGINT            NOT NULL,   -- this will get renamed to Orbit_Spin_dttxPeriod at Version 3
   Orbit_Spin_tmStart                  BIGINT            NOT NULL,   -- this will get renamed to Orbit_Spin_tmOrigin at Version 2 and Orbit_Spin_dttxOrigin at Version 3
   Orbit_Spin_dA                       DOUBLE            NOT NULL,
   Orbit_Spin_dB                       DOUBLE            NOT NULL,
   Bound_dX                            DOUBLE            NOT NULL,
   Bound_dY                            DOUBLE            NOT NULL,
   Bound_dZ                            DOUBLE            NOT NULL,
   Properties_fMass                    FLOAT             NOT NULL,                        
   Properties_fGravity                 FLOAT             NOT NULL,                        
   Properties_fColor                   FLOAT             NOT NULL,                        
   Properties_fBrightness              FLOAT             NOT NULL,                        
   Properties_fReflectivity            FLOAT             NOT NULL,                        

   CONSTRAINT PK_RMCObject PRIMARY KEY
   (
      ObjectHead_Self_twObjectIx       ASC
   ),

   INDEX IX_RMCObject_ObjectHead_Parent_twObjectIx
   (
      ObjectHead_Parent_twObjectIx     ASC
   ),

   INDEX IX_RMCObject_Name_wsRMCObjectId
   (
      Name_wsRMCObjectId               ASC
   )
)
ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

/* ************************************************************************************************************************** */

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

CREATE TABLE IF NOT EXISTS RMCObjectLog
(
   dtCreated                           DATETIME          NOT NULL    DEFAULT CURRENT_TIMESTAMP,
   twLogIx                             BIGINT            NOT NULL    AUTO_INCREMENT,

   bOp                                 TINYINT UNSIGNED  NOT NULL,
   dwIPAddress                         BINARY(4)         NOT NULL,
   twRPersonaIx                        BIGINT            NOT NULL,
   twRMCObjectIx                       BIGINT            NOT NULL,

   CONSTRAINT PK_RMCObjectLog PRIMARY KEY
   (
      twLogIx                          ASC
   )
)
ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

/* ************************************************************************************************************************** */
