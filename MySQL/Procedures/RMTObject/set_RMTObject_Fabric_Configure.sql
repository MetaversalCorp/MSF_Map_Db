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

DROP PROCEDURE IF EXISTS set_RMTObject_Fabric_Configure;

DELIMITER $$

CREATE PROCEDURE set_RMTObject_Fabric_Configure
(
   IN    sIPAddress                    VARCHAR (16),
   IN    twRPersonaIx                  BIGINT,
-- IN    twRMTObjectIx                 BIGINT,
   IN    twRMPObjectIx_Configure       BIGINT,
   IN    Name_wsRMTObjectId            VARCHAR (48),
   IN    Type_bType                    TINYINT UNSIGNED,
-- IN    Type_bSubtype                 TINYINT UNSIGNED,
-- IN    Type_bFiction                 TINYINT UNSIGNED,
-- IN    Type_bMovable                 TINYINT UNSIGNED,
   IN    Owner_twRPersonaIx            BIGINT,
   IN    Resource_qwResource           BIGINT,
   IN    Resource_sName                VARCHAR (48),
   IN    Resource_sReference           VARCHAR (128),
   OUT   nResult                       INT
)
BEGIN
       DECLARE SBO_CLASS_RMTOBJECT                        INT DEFAULT 72;
       DECLARE SBO_CLASS_RMPOBJECT                        INT DEFAULT 73;
       DECLARE MVO_RMTOBJECT_TYPE_PARCEL                  INT DEFAULT 11;
       DECLARE RMTOBJECT_OP_FABRIC_CONFIGURE              INT DEFAULT 20;

       DECLARE nError  INT DEFAULT 0;
       DECLARE bCommit INT DEFAULT 0;
       DECLARE bError  INT;

       DECLARE ObjectHead_Grand_wClass      SMALLINT;
       DECLARE ObjectHead_Grand_twObjectIx  BIGINT;
       DECLARE ObjectHead_Parent_wClass     SMALLINT;
       DECLARE ObjectHead_Parent_twObjectIx BIGINT;
       DECLARE ObjectHead_Self_wClass       SMALLINT;
       DECLARE ObjectHead_Self_twObjectIx   BIGINT;
       DECLARE Parent_Type_bType            TINYINT UNSIGNED;
       DECLARE Self_Type_bSubtype           TINYINT UNSIGNED;

            -- Create the temp Error table
        CREATE TEMPORARY TABLE Error
               (
                  nOrder                        INT             NOT NULL AUTO_INCREMENT PRIMARY KEY,
                  dwError                       INT             NOT NULL,
                  sError                        VARCHAR (255)   NOT NULL
               );

            -- Create the temp Event table
        CREATE TEMPORARY TABLE Event
               (
                  nOrder                        INT             NOT NULL AUTO_INCREMENT PRIMARY KEY,
                  sType                         VARCHAR (50)    NOT NULL,
                  Self_wClass                   SMALLINT        NOT NULL,
                  Self_twObjectIx               BIGINT          NOT NULL,
                  Child_wClass                  SMALLINT        NOT NULL,
                  Child_twObjectIx              BIGINT          NOT NULL,
                  wFlags                        SMALLINT        NOT NULL,
                  twEventIz                     BIGINT          NOT NULL,
                  sJSON_Object                  TEXT            NOT NULL,
                  sJSON_Child                   TEXT            NOT NULL,
                  sJSON_Change                  TEXT            NOT NULL
               );

           SET twRPersonaIx  = IFNULL (twRPersonaIx,  0);

         START TRANSACTION;

        SELECT t.ObjectHead_Parent_wClass, t.ObjectHead_Parent_twObjectIx, t.ObjectHead_Self_wClass,   t.ObjectHead_Self_twObjectIx,   t.Type_bType,      p.ObjectHead_Self_wClass, p.ObjectHead_Self_twObjectIx, p.Type_bSubtype
          INTO   ObjectHead_Grand_wClass,    ObjectHead_Grand_twObjectIx,    ObjectHead_Parent_wClass,   ObjectHead_Parent_twObjectIx,   Parent_Type_bType,   ObjectHead_Self_wClass,   ObjectHead_Self_twObjectIx,   Self_Type_bSubtype
          FROM RMPObject AS p
          JOIN RMTObject AS t  ON t.ObjectHead_Self_wClass     = p.ObjectHead_Parent_wClass
                              AND t.ObjectHead_Self_twObjectIx = p.ObjectHead_Parent_twObjectIx
         WHERE p.ObjectHead_Self_wClass     = SBO_CLASS_RMPOBJECT
           AND p.ObjectHead_Self_twObjectIx = twRMPObjectIx_Configure;

            IF ObjectHead_Grand_wClass IS NULL
          THEN
                   CALL call_Error (1, 'Unknown Object', nError);
        ELSEIF ObjectHead_Grand_wClass <> SBO_CLASS_RMTOBJECT  OR  ObjectHead_Parent_wClass <> SBO_CLASS_RMTOBJECT  OR  Parent_Type_bType <> MVO_RMTOBJECT_TYPE_PARCEL
          THEN
                   CALL call_Error (2, 'Invalid Object', nError);
        ELSEIF Self_Type_bSubtype <> 255
          THEN
                   CALL call_Error (3, 'Invalid Object', nError);
        END IF ;

      -- CALL call_RMTObject_Validate (twRPersonaIx, twRMTObjectIx, ObjectHead_Parent_wClass, ObjectHead_Parent_twObjectIx, nError);

            IF nError = 0
          THEN
                   CALL call_RMTObject_Validate_Name       (SBO_CLASS_RMTOBJECT, ObjectHead_Parent_twObjectIx, 0, Name_wsRMTObjectId, nError);
                -- CALL call_RMPObject_Validate_Type       (SBO_CLASS_RMPOBJECT, ObjectHead_Self_twObjectIx,   0, Type_bType, Type_bSubtype, Type_bFiction, Type_bMovable, nError);
                   CALL call_RMPObject_Validate_Owner      (SBO_CLASS_RMPOBJECT, ObjectHead_Self_twObjectIx,   0, Owner_twRPersonaIx, nError);
                   CALL call_RMPObject_Validate_Resource   (SBO_CLASS_RMPOBJECT, ObjectHead_Self_twObjectIx,   0, Resource_qwResource, Resource_sName, Resource_sReference, nError);
        END IF ;

            IF nError = 0
          THEN
                   CALL call_RMTObject_Event_Name (ObjectHead_Parent_twObjectIx, Name_wsRMTObjectId, bError);
                     IF bError = 0
                   THEN
                            CALL call_RMPObject_Event_Type (ObjectHead_Self_twObjectIx, Type_bType, 255, 0, 0, bError);
                              IF bError = 0
                            THEN
                                     CALL call_RMPObject_Event_Owner (ObjectHead_Self_twObjectIx, Owner_twRPersonaIx, bError);
                                       IF bError = 0
                                     THEN
                                              CALL call_RMPObject_Event_Resource (ObjectHead_Self_twObjectIx, Resource_qwResource, Resource_sName, Resource_sReference, bError);
                                                IF bError = 0
                                              THEN
                                                        SET bCommit = 1;
                                              ELSE
                                                       CALL call_Error (-4, 'Failed to update RMPObject', nError);
                                            END IF ;
                                     ELSE
                                              CALL call_Error (-3, 'Failed to update RMPObject', nError);
                                   END IF ;
                            ELSE
                                     CALL call_Error (-2, 'Failed to update RMPObject', nError);
                          END IF ;
                   ELSE
                            CALL call_Error (-1, 'Failed to update RMTObject', nError);
                 END IF ;
        END IF ;

            IF bCommit = 1
          THEN
                    SET bCommit = 0;
                 
                   CALL call_RMTObject_Log (RMTOBJECT_OP_FABRIC_CONFIGURE, sIPAddress, twRPersonaIx, ObjectHead_Grand_twObjectIx, bError);
                     IF bError = 0
                   THEN
                            CALL call_Event_Push (bError);
                              IF bError = 0
                            THEN
                                      SET bCommit = 1;
                            ELSE
                                     CALL call_Error (-9, 'Failed to push events', nError);
                          END IF ;
                   ELSE
                            CALL call_Error (-8, 'Failed to log action', nError);
                 END IF ;
        END IF ;

            IF bCommit = 0
          THEN
                 SELECT dwError, sError FROM Error;

               ROLLBACK ;
          ELSE
                 COMMIT ;
        END IF ;

          DROP TEMPORARY TABLE Error;
          DROP TEMPORARY TABLE Event;

           SET nResult = bCommit - 1 - nError;
END$$
  
DELIMITER ;

/* ************************************************************************************************************************** */
