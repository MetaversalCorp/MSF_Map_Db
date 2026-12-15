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

DROP PROCEDURE IF EXISTS get_RMCObject;

DELIMITER $$

CREATE PROCEDURE get_RMCObject
(
   IN    sIPAddress                    VARCHAR (16),
   IN    twRMCObjectIx                 BIGINT,
   OUT   nResult                       BIGINT
)
BEGIN
       DECLARE SBO_CLASS_RMCOBJECT                        INT DEFAULT 71;
       DECLARE MVO_RMCOBJECT_TYPE_SURFACE                 INT DEFAULT 20;

       DECLARE bError  INT DEFAULT 0;
       DECLARE bCommit INT DEFAULT 0;

       DECLARE bType TINYINT UNSIGNED;

            -- Create the temp Error table
        CREATE TEMPORARY TABLE Error
               (
                  nOrder                        INT             NOT NULL AUTO_INCREMENT PRIMARY KEY,
                  dwError                       INT             NOT NULL,
                  sError                        VARCHAR (255)   NOT NULL
               );

            -- Create the temp Results table
        CREATE TEMPORARY TABLE Results
               (
                  nResultSet                    INT,
                  ObjectHead_Self_twObjectIx    BIGINT
               );

            -- validate input

        SELECT Type_bType INTO bType
          FROM RMCObject
         WHERE ObjectHead_Self_twObjectIx = twRMCObjectIx;

            IF bType IS NULL
          THEN
               SET bError = 1;
        END IF ;

            IF bError = 0
          THEN
                 INSERT INTO Results
                 SELECT 0,
                        ObjectHead_Self_twObjectIx
                   FROM RMCObject
                  WHERE ObjectHead_Self_twObjectIx = twRMCObjectIx;

                     IF bType <> MVO_RMCOBJECT_TYPE_SURFACE
                   THEN
                          INSERT INTO Results
                          SELECT 1,
                                 ObjectHead_Self_twObjectIx
                            FROM RMCObject
                           WHERE ObjectHead_Parent_wClass     = SBO_CLASS_RMCOBJECT
                             AND ObjectHead_Parent_twObjectIx = twRMCObjectIx;
                   ELSE
                          INSERT INTO Results
                          SELECT 1,
                                 ObjectHead_Self_twObjectIx
                            FROM RMTObject
                           WHERE ObjectHead_Parent_wClass     = SBO_CLASS_RMCOBJECT
                             AND ObjectHead_Parent_twObjectIx = twRMCObjectIx;
                 END IF ;

                   CALL call_RMCObject_Select (0);
                     IF bType <> MVO_RMCOBJECT_TYPE_SURFACE
                   THEN
                          CALL call_RMCObject_Select (1);
                   ELSE
                          CALL call_RMTObject_Select (1);
                 END IF ;

                    SET bCommit = 1;
        END IF ;

          DROP TEMPORARY TABLE Error;
          DROP TEMPORARY TABLE Results;

           SET nResult = bCommit - bError - 1;
END$$
  
DELIMITER ;

/* ************************************************************************************************************************** */
