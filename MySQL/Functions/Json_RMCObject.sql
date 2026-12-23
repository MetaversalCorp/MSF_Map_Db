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

DROP FUNCTION IF EXISTS Json_RMCObject;

DROP FUNCTION IF EXISTS Format_RMCObject;

DELIMITER $$

-- The object's fields, without its head or child count: an open event's child.
CREATE FUNCTION Format_RMCObject
(
   twRMCObjectIx            BIGINT
)
RETURNS TEXT
READS SQL DATA
BEGIN
       DECLARE sObject TEXT;

        SELECT CONCAT
               (
                    Format_Type_C
                    (
                       c.Type_bType,
                       c.Type_bSubtype,
                       c.Type_bFiction
                    ),
                    Format_Name
                    (
                       c.Name_wsRMCObjectId
                    ),
                    Format_Placement_C
                    (
                       c.Type_bType,
                       c.Orbit_Spin_dttxPeriod,
                       c.Orbit_Spin_dttxOrigin,
                       c.Orbit_Spin_dA,
                       c.Orbit_Spin_dB,
                       c.Transform_Position_dX,
                       c.Transform_Position_dY,
                       c.Transform_Position_dZ,
                       c.Properties_fBrightness,
                       c.Properties_fReflectivity
                    ),
                    Format_Rotation
                    (
                       c.Transform_Rotation_dX,
                       c.Transform_Rotation_dY,
                       c.Transform_Rotation_dZ,
                       c.Transform_Rotation_dW
                    ),
                    Format_Scale
                    (
                       c.Transform_Scale_dX,
                       c.Transform_Scale_dY,
                       c.Transform_Scale_dZ
                    ),
                    Format_Bound
                    (
                       c.Bound_dX,
                       c.Bound_dY,
                       c.Bound_dZ
                    ),
                    Format_Resource
                    (
                       c.Type_bSubtype,
                       c.Resource_qwResource,
                       c.Resource_sName,
                       c.Resource_sReference
                    ),
                    Format_Properties_C
                    (
                       c.Type_bType,
                       c.Properties_fMass,
                       c.Properties_fGravity,
                       c.Properties_fColor
                    )
               )
          INTO sObject
          FROM RMCObject AS c
         WHERE c.ObjectHead_Self_twObjectIx = twRMCObjectIx;

        RETURN sObject;
END$$
  
DELIMITER ;

DELIMITER $$

CREATE FUNCTION Json_RMCObject
(
   twRMCObjectIx            BIGINT,
   wFlags                   SMALLINT
)
RETURNS TEXT
READS SQL DATA
BEGIN
       DECLARE SBO_CLASS_RMCOBJECT                        INT DEFAULT 71;

       DECLARE nChildren INT;
       DECLARE sObject   TEXT;

           SET nChildren = (SELECT COUNT(*) FROM RMCObject WHERE ObjectHead_Parent_wClass = SBO_CLASS_RMCOBJECT AND ObjectHead_Parent_twObjectIx = twRMCObjectIx)
                         + (SELECT COUNT(*) FROM RMTObject WHERE ObjectHead_Parent_wClass = SBO_CLASS_RMCOBJECT AND ObjectHead_Parent_twObjectIx = twRMCObjectIx);

        SELECT CONCAT
               (
                 '{ ',
                    Format_ObjectHead
                    (
                       c.ObjectHead_Parent_wClass,
                       c.ObjectHead_Parent_twObjectIx,
                       c.ObjectHead_Self_wClass,
                       c.ObjectHead_Self_twObjectIx,
                       wFlags,
                       c.ObjectHead_twEventIz
                    ),
                    Format_RMCObject (twRMCObjectIx),
                 ', "nChildren": ', nChildren,
                 ' }'
               )
          INTO sObject
          FROM RMCObject AS c
         WHERE c.ObjectHead_Self_twObjectIx = twRMCObjectIx;

        RETURN sObject;
END$$
  
DELIMITER ;

/* ************************************************************************************************************************** */
