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

DROP PROCEDURE IF EXISTS call_RMPObject_Validate_Type;

DELIMITER $$

CREATE PROCEDURE call_RMPObject_Validate_Type
(
   IN    ObjectHead_Parent_wClass      SMALLINT,
   IN    ObjectHead_Parent_twObjectIx  BIGINT,
   IN    twRMPObjectIx                 BIGINT,
   IN    Type_bType                    TINYINT UNSIGNED,
   IN    Type_bSubtype                 TINYINT UNSIGNED,
   IN    Type_bFiction                 TINYINT UNSIGNED,
   IN    Type_bMovable                 TINYINT UNSIGNED,
   INOUT nError                        INT
)
BEGIN
       DECLARE SBO_CLASS_RMTOBJECT                        INT DEFAULT 72;
       DECLARE SBO_CLASS_RMPOBJECT                        INT DEFAULT 73;
       DECLARE MVO_RMTOBJECT_TYPE_PARCEL                  INT DEFAULT 11;

       DECLARE Parent_bType    TINYINT UNSIGNED;
       DECLARE Parent_bSubtype TINYINT UNSIGNED;
       DECLARE Self_bType      TINYINT UNSIGNED;
       DECLARE Self_bSubtype   TINYINT UNSIGNED;

            IF ObjectHead_Parent_wClass = SBO_CLASS_RMTOBJECT
          THEN
                 SELECT o.Type_bType
                   INTO Parent_bType
                   FROM RMTObject AS o
                  WHERE o.ObjectHead_Self_twObjectIx = ObjectHead_Parent_twObjectIx;
        ELSEIF ObjectHead_Parent_wClass = SBO_CLASS_RMPOBJECT
          THEN
                 SELECT o.Type_bType, o.Type_bSubtype
                   INTO Parent_bType, Parent_bSubtype
                   FROM RMPObject AS o
                  WHERE o.ObjectHead_Self_twObjectIx = ObjectHead_Parent_twObjectIx;
        END IF ;

            IF twRMPObjectIx > 0
          THEN
                 SELECT o.Type_bType, o.Type_bSubtype
                   INTO   Self_bType,   Self_bSubtype
                   FROM RMPObject AS o
                  WHERE o.ObjectHead_Self_twObjectIx = twRMPObjectIx;
-- get max children's type and subtype

        END IF ;

-- attachment points can't have cildren

            IF Type_bType IS NULL
          THEN
                   CALL call_Error (21, 'Type_bType is NULL',       nError);
        END IF ;

            -- An attachment point (subtype 255) keeps its reference in the Resource columns.
            IF Type_bSubtype IS NULL
          THEN
                   CALL call_Error (21, 'Type_bSubtype is NULL',    nError);
        ELSEIF twRMPObjectIx > 0  AND  (Type_bSubtype = 255) <> (Self_bSubtype = 255)
          THEN
                   CALL call_Error (21, 'Type_bSubtype can''t change to or from 255', nError);
        END IF ;

            IF Type_bFiction IS NULL
          THEN
                   CALL call_Error (21, 'Type_bFiction is NULL',    nError);
        ELSEIF Type_bFiction NOT BETWEEN 0 AND 1
          THEN
                   CALL call_Error (21, 'Type_bFiction is invalid', nError);
        END IF ;

            IF Type_bMovable IS NULL
          THEN
                   CALL call_Error (21, 'Type_bMovable is NULL',    nError);
        ELSEIF Type_bMovable NOT BETWEEN 0 AND 1
          THEN
                   CALL call_Error (21, 'Type_bMovable is invalid', nError);
        END IF ;

            IF ObjectHead_Parent_wClass = SBO_CLASS_RMTOBJECT  AND  Parent_bType <> MVO_RMTOBJECT_TYPE_PARCEL
          THEN
                   CALL call_Error (21, 'Parent\'s Type_bType must be equal to PARCEL when its parent\'s class is RMTOBJECT', nError);
/*
        ELSEIF ObjectHead_Parent_wClass = SBO_CLASS_RMPOBJECT  AND  Type_bType < Parent_bType
          THEN
                   CALL call_Error (21, 'Type_bType must be greater than or equal to its parent\'s Type_bType', nError);
        ELSEIF ObjectHead_Parent_wClass = SBO_CLASS_RMPOBJECT  AND  Type_bType = Parent_bType  AND  Type_bSubtype <= Parent_bSubtype
          THEN
                   CALL call_Error (21, 'Type_bSubtype must be greater than its parent\'s Type_bType', nError);
*/
        END IF ;
END$$
  
DELIMITER ;

/* ************************************************************************************************************************** */
