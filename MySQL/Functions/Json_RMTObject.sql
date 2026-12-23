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

DROP FUNCTION IF EXISTS Json_RMTObject;

DROP FUNCTION IF EXISTS Format_RMTObject;

DELIMITER $$

-- The object's fields, without its head or child count: an open event's child.
CREATE FUNCTION Format_RMTObject
(
   twRMTObjectIx            BIGINT
)
RETURNS TEXT
READS SQL DATA
BEGIN
       DECLARE sObject TEXT;

        SELECT CONCAT
               (
                    Format_Type_T
                    (
                       t.Type_bType,
                       t.Type_bSubtype,
                       t.Type_bFiction
                    ),
                    Format_Name
                    (
                       t.Name_wsRMTObjectId
                    ),
                    Format_Position
                    (
                       t.Transform_Position_dX,
                       t.Transform_Position_dY,
                       t.Transform_Position_dZ
                    ),
                    Format_Rotation
                    (
                       t.Transform_Rotation_dX,
                       t.Transform_Rotation_dY,
                       t.Transform_Rotation_dZ,
                       t.Transform_Rotation_dW
                    ),
                    Format_Scale
                    (
                       t.Transform_Scale_dX,
                       t.Transform_Scale_dY,
                       t.Transform_Scale_dZ
                    ),
                    Format_Bound
                    (
                       t.Bound_dX,
                       t.Bound_dY,
                       t.Bound_dZ
                    ),
                    Format_Resource
                    (
                       t.Type_bSubtype,
                       t.Resource_qwResource,
                       t.Resource_sName,
                       t.Resource_sReference
                    ),
                    Format_Properties_T
                    (
                       t.Properties_bLockToGround,
                       t.Properties_bYouth,
                       t.Properties_bAdult,
                       t.Properties_bAvatar
                    )
               )
          INTO sObject
          FROM RMTObject AS t
         WHERE t.ObjectHead_Self_twObjectIx = twRMTObjectIx;

        RETURN sObject;
END$$
  
DELIMITER ;

DELIMITER $$

CREATE FUNCTION Json_RMTObject
(
   twRMTObjectIx            BIGINT,
   wFlags                   SMALLINT
)
RETURNS TEXT
READS SQL DATA
BEGIN
       DECLARE SBO_CLASS_RMTOBJECT                        INT DEFAULT 72;

       DECLARE nChildren INT;
       DECLARE sObject   TEXT;

           SET nChildren = (SELECT COUNT(*) FROM RMTObject WHERE ObjectHead_Parent_wClass = SBO_CLASS_RMTOBJECT AND ObjectHead_Parent_twObjectIx = twRMTObjectIx)
                         + (SELECT COUNT(*) FROM RMPObject WHERE ObjectHead_Parent_wClass = SBO_CLASS_RMTOBJECT AND ObjectHead_Parent_twObjectIx = twRMTObjectIx);

        SELECT CONCAT
               (
                 '{ ',
                    Format_ObjectHead
                    (
                       t.ObjectHead_Parent_wClass,
                       t.ObjectHead_Parent_twObjectIx,
                       t.ObjectHead_Self_wClass,
                       t.ObjectHead_Self_twObjectIx,
                       wFlags,
                       t.ObjectHead_twEventIz
                    ),
                    Format_RMTObject (twRMTObjectIx),
                 ', "nChildren": ', nChildren,
                 ' }'
               )
          INTO sObject
          FROM RMTObject AS t
         WHERE t.ObjectHead_Self_twObjectIx = twRMTObjectIx;

        RETURN sObject;
END$$
  
DELIMITER ;

/* ************************************************************************************************************************** */
