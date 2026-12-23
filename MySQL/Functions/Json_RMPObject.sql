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

DROP FUNCTION IF EXISTS Json_RMPObject;

DROP FUNCTION IF EXISTS Format_RMPObject;

DELIMITER $$

-- The object's fields, without its head or child count: an open event's child.
CREATE FUNCTION Format_RMPObject
(
   twRMPObjectIx            BIGINT
)
RETURNS TEXT
READS SQL DATA
BEGIN
       DECLARE sObject TEXT;

        SELECT CONCAT
               (
                    Format_Type_P
                    (
                       p.Type_bType,
                       p.Type_bSubtype,
                       p.Type_bFiction,
                       p.Type_bMovable
                    ),
                    Format_Name
                    (
                       p.Name_wsRMPObjectId
                    ),
                    Format_Position
                    (
                       p.Transform_Position_dX,
                       p.Transform_Position_dY,
                       p.Transform_Position_dZ
                    ),
                    Format_Rotation
                    (
                       p.Transform_Rotation_dX,
                       p.Transform_Rotation_dY,
                       p.Transform_Rotation_dZ,
                       p.Transform_Rotation_dW
                    ),
                    Format_Scale
                    (
                       p.Transform_Scale_dX,
                       p.Transform_Scale_dY,
                       p.Transform_Scale_dZ
                    ),
                    Format_Bound
                    (
                       p.Bound_dX,
                       p.Bound_dY,
                       p.Bound_dZ
                    ),
                    Format_Resource
                    (
                       p.Type_bSubtype,
                       p.Resource_qwResource,
                       p.Resource_sName,
                       p.Resource_sReference
                    )
               )
          INTO sObject
          FROM RMPObject AS p
         WHERE p.ObjectHead_Self_twObjectIx = twRMPObjectIx;

        RETURN sObject;
END$$
  
DELIMITER ;

DELIMITER $$

CREATE FUNCTION Json_RMPObject
(
   twRMPObjectIx            BIGINT,
   wFlags                   SMALLINT
)
RETURNS TEXT
READS SQL DATA
BEGIN
       DECLARE SBO_CLASS_RMPOBJECT                        INT DEFAULT 73;

       DECLARE nChildren INT;
       DECLARE sObject   TEXT;

           SET nChildren = (SELECT COUNT(*) FROM RMPObject WHERE ObjectHead_Parent_wClass = SBO_CLASS_RMPOBJECT AND ObjectHead_Parent_twObjectIx = twRMPObjectIx);

        SELECT CONCAT
               (
                 '{ ',
                    Format_ObjectHead
                    (
                       p.ObjectHead_Parent_wClass,
                       p.ObjectHead_Parent_twObjectIx,
                       p.ObjectHead_Self_wClass,
                       p.ObjectHead_Self_twObjectIx,
                       wFlags,
                       p.ObjectHead_twEventIz
                    ),
                    Format_RMPObject (twRMPObjectIx),
                 ', "nChildren": ', nChildren,
                 ' }'
               )
          INTO sObject
          FROM RMPObject AS p
         WHERE p.ObjectHead_Self_twObjectIx = twRMPObjectIx;

        RETURN sObject;
END$$
  
DELIMITER ;

/* ************************************************************************************************************************** */
