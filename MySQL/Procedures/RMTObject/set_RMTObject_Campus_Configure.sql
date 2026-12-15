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

DROP PROCEDURE IF EXISTS set_RMTObject_Campus_Configure;

DELIMITER $$

CREATE PROCEDURE set_RMTObject_Campus_Configure
(
   IN    sIPAddress                    VARCHAR (16),
   IN    twRPersonaIx                  BIGINT,
-- IN    twRMTObjectIx                 BIGINT,
   IN    twRMTObjectIx_Configure       BIGINT,
   IN    Name_wsRMTObjectId            VARCHAR (48),
   IN    Type_bType                    TINYINT UNSIGNED,
-- IN    Type_bSubtype                 TINYINT UNSIGNED,
-- IN    Type_bFiction                 TINYINT UNSIGNED,
   IN    Owner_twRPersonaIx            BIGINT,
   IN    Resource_qwResource           BIGINT,
   IN    Resource_sName                VARCHAR (48),
   IN    Resource_sReference           VARCHAR (128),
   OUT   nResult                       INT
)
BEGIN
       DECLARE SBO_CLASS_RMTOBJECT                        INT DEFAULT 72;
       DECLARE MVO_RMTOBJECT_TYPE_PARCEL                  INT DEFAULT 11;
       DECLARE RMTOBJECT_OP_CAMPUS_CONFIGURE              INT DEFAULT 23;

       DECLARE nError  INT DEFAULT 0;
       DECLARE bCommit INT DEFAULT 0;
       DECLARE bError  INT;

       DECLARE ObjectHead_Parent_wClass     SMALLINT;
       DECLARE ObjectHead_Parent_twObjectIx BIGINT;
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

        SELECT t.ObjectHead_Parent_wClass, t.ObjectHead_Parent_twObjectIx, t.Type_bSubtype
          INTO   ObjectHead_Parent_wClass,   ObjectHead_Parent_twObjectIx,   Self_Type_bSubtype
          FROM RMTObject AS t
         WHERE t.ObjectHead_Self_wClass     = SBO_CLASS_RMTOBJECT
           AND t.ObjectHead_Self_twObjectIx = twRMTObjectIx_Configure;

            IF ObjectHead_Parent_wClass IS NULL
          THEN
                   CALL call_Error (1, 'Unknown Object', nError);
        ELSEIF ObjectHead_Parent_wClass <> SBO_CLASS_RMTOBJECT
          THEN
                   CALL call_Error (2, 'Invalid Object', nError);
        ELSEIF Self_Type_bSubtype <> 255
          THEN
                   CALL call_Error (3, 'Invalid Object', nError);
        END IF ;

      -- CALL call_RMTObject_Validate (twRPersonaIx, twRMTObjectIx, ObjectHead_Parent_wClass, ObjectHead_Parent_twObjectIx, nError);

            IF nError = 0
          THEN
                   CALL call_RMTObject_Validate_Name       (SBO_CLASS_RMTOBJECT, twRMTObjectIx_Configure, 0, Name_wsRMTObjectId, nError);
                -- CALL call_RMTObject_Validate_Type       (SBO_CLASS_RMTOBJECT, twRMTObjectIx_Configure, 0, Type_bType, Type_bSubtype, Type_bFiction, nError);
                   CALL call_RMTObject_Validate_Owner      (SBO_CLASS_RMTOBJECT, twRMTObjectIx_Configure, 0, Owner_twRPersonaIx, nError);
                   CALL call_RMTObject_Validate_Resource   (SBO_CLASS_RMTOBJECT, twRMTObjectIx_Configure, 0, Resource_qwResource, Resource_sName, Resource_sReference, nError);
        END IF ;

            IF nError = 0
          THEN
                   CALL call_RMTObject_Event_Name (twRMTObjectIx_Configure, Name_wsRMTObjectId, bError);
                     IF bError = 0
                   THEN
                            CALL call_RMTObject_Event_Type (twRMTObjectIx_Configure, Type_bType, 255, 0, bError);
                              IF bError = 0
                            THEN
                                     CALL call_RMTObject_Event_Owner (twRMTObjectIx_Configure, Owner_twRPersonaIx, bError);
                                       IF bError = 0
                                     THEN
                                              CALL call_RMTObject_Event_Resource (twRMTObjectIx_Configure, Resource_qwResource, Resource_sName, Resource_sReference, bError);
                                                IF bError = 0
                                              THEN
                                                        SET bCommit = 1;
                                              ELSE
                                                       CALL call_Error (-4, 'Failed to update RMTObject', nError);
                                            END IF ;
                                     ELSE
                                              CALL call_Error (-3, 'Failed to update RMTObject', nError);
                                   END IF ;
                            ELSE
                                     CALL call_Error (-2, 'Failed to update RMTObject', nError);
                          END IF ;
                   ELSE
                            CALL call_Error (-1, 'Failed to update RMTObject', nError);
                 END IF ;
        END IF ;

            IF bCommit = 1
          THEN
                    SET bCommit = 0;
                 
                   CALL call_RMTObject_Log (RMTOBJECT_OP_CAMPUS_CONFIGURE, sIPAddress, twRPersonaIx, twRMTObjectIx_Configure, bError);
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
