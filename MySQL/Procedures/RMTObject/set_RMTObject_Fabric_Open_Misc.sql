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

DROP PROCEDURE IF EXISTS set_RMTObject_Fabric_Open;

DELIMITER $$

CREATE PROCEDURE set_RMTObject_Fabric_Open
(
   IN    sIPAddress                    VARCHAR (16),
   IN    twRPersonaIx                  BIGINT,
   IN    twRMTObjectIx_Root            BIGINT,
   IN    Name_wsRMTObjectId            VARCHAR (48),
   IN    Type_bType                    TINYINT UNSIGNED,
-- IN    Type_bSubtype                 TINYINT UNSIGNED,
-- IN    Type_bFiction                 TINYINT UNSIGNED,
-- IN    Type_bMovable                 TINYINT UNSIGNED,
   IN    Owner_twRPersonaIx            BIGINT,
   IN    Resource_qwResource           BIGINT,
   IN    Resource_sName                VARCHAR (48),
   IN    Resource_sReference           VARCHAR (128),
   IN    Transform_Position_dX         DOUBLE,
   IN    Transform_Position_dY         DOUBLE,
   IN    Transform_Position_dZ         DOUBLE,
   IN    Transform_Rotation_dX         DOUBLE,
   IN    Transform_Rotation_dY         DOUBLE,
   IN    Transform_Rotation_dZ         DOUBLE,
   IN    Transform_Rotation_dW         DOUBLE,
   IN    Transform_Scale_dX            DOUBLE,
   IN    Transform_Scale_dY            DOUBLE,
   IN    Transform_Scale_dZ            DOUBLE,
   IN    Bound_dX                      DOUBLE,
   IN    Bound_dY                      DOUBLE,
   IN    Bound_dZ                      DOUBLE,
-- IN    Properties_bLockToGround      TINYINT UNSIGNED,
-- IN    Properties_bYouth             TINYINT UNSIGNED,
-- IN    Properties_bAdult             TINYINT UNSIGNED,
-- IN    Properties_bAvatar            TINYINT UNSIGNED,
   IN    Transform_Rotate              DOUBLE,
   IN    bCoord                        TINYINT UNSIGNED,
   IN    dA                            DOUBLE,
   IN    dB                            DOUBLE,
   IN    dC                            DOUBLE,
   OUT   nResult                       INT
)
BEGIN
       DECLARE SBO_CLASS_RMTOBJECT                        INT DEFAULT 72;
       DECLARE SBO_CLASS_RMPOBJECT                        INT DEFAULT 73;
       DECLARE MVO_RMTOBJECT_TYPE_PARCEL                  INT DEFAULT 11;
       DECLARE RMTOBJECT_OP_FABRIC_OPEN                   INT DEFAULT 18;
       DECLARE RMTMATRIX_COORD_NUL                        INT DEFAULT 0;
       DECLARE RMTMATRIX_COORD_CAR                        INT DEFAULT 1;
       DECLARE RMTMATRIX_COORD_CYL                        INT DEFAULT 2;
       DECLARE RMTMATRIX_COORD_GEO                        INT DEFAULT 3;

       DECLARE nError  INT DEFAULT 0;
       DECLARE bCommit INT DEFAULT 0;
       DECLARE bError  INT;

       DECLARE twRMTObjectIx                BIGINT DEFAULT 0;
       DECLARE twRMTObjectIx_Open           BIGINT;
       DECLARE twRMPObjectIx_Open           BIGINT;

       DECLARE nCount                       INT;
       DECLARE nMatrix                      INT;

       DECLARE nTry                         INT DEFAULT 10;
       DECLARE nRetry                       INT DEFAULT 1;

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

/*
   validate the input
   find a parcel parent
      determine which bounding box(es) contain that coordinate (with type < parcel)
      pick the one with the largest type
      select the closest
   create a parcel (TObject)
   create an attachment point (PObject)
   return the attachment point object index

*/
       -- CALL call_RMTObject_Validate (twRPersonaIx, twRMTObjectIx, ObjectHead_Parent_wClass, ObjectHead_Parent_twObjectIx, nError);

           SET Bound_dZ = (Bound_dX + Bound_dY) / 4.0;

         WHILE nTry > 0  AND  nRetry > 0
            DO
                    SET nTry   = nTry - 1;
                    SET nRetry = 0;

                    SET Transform_Rotate = RAND() * 360.0;           --   0.0 -> 360.0
                    SET dA               = RAND() * 120.0 - 60.0;    -- -60.0 ->  60.0
                    SET dB               = RAND() * 340.0 + 10.0;    --  10.0 -> 350.0
                     IF dB > 180.0
                   THEN
                             SET dB = dB - 360.0;
                 END IF ;

                     IF twRMTObjectIx_Root = 5 -- Elysium (ROOT)
                   THEN
                            CALL call_Error (99, 'twRMTObjectIx_Root = 5 is not yet supported', nError);
                 ELSEIF twRMTObjectIx_Root = 6 -- Karona  (ROOT)
                   THEN
                             SET dC = 6371000.0;
                 ELSEIF twRMTObjectIx_Root = 7 -- Simetra (ROOT)
                   THEN
                             SET dC = 3469400.0;
                   ELSE
                            CALL call_Error (99, 'twRMTObjectIx_Root is invalid', nError);
                 END IF ;

                     IF nError = 0
                   THEN
                            CALL call_RMTObject_Validate_Name       (SBO_CLASS_RMTOBJECT, twRMTObjectIx, 0, Name_wsRMTObjectId, nError);
                         -- CALL call_RMPObject_Validate_Type       (SBO_CLASS_RMPOBJECT, 0,             0, Type_bType, Type_bSubtype, Type_bFiction, Type_bMovable, nError);
                            CALL call_RMPObject_Validate_Owner      (SBO_CLASS_RMPOBJECT, 0,             0, Owner_twRPersonaIx, nError);
                            CALL call_RMPObject_Validate_Resource   (SBO_CLASS_RMPOBJECT, 0,             0, Resource_qwResource, Resource_sName, Resource_sReference, nError);
                         -- CALL call_RMTObject_Validate_Transform  (SBO_CLASS_RMTOBJECT, twRMTObjectIx, 0, Transform_Position_dX, Transform_Position_dY, Transform_Position_dZ, Transform_Rotation_dX, Transform_Rotation_dY, Transform_Rotation_dZ, Transform_Rotation_dW, Transform_Scale_dX, Transform_Scale_dY, Transform_Scale_dZ, nError);
                         -- CALL call_RMTObject_Validate_Bound      (SBO_CLASS_RMTOBJECT, twRMTObjectIx, 0, Bound_dX, Bound_dY, Bound_dZ, nError);
                         -- CALL call_RMTObject_Validate_Properties (SBO_CLASS_RMTOBJECT, twRMTObjectIx, 0, Properties_bLockToGround, Properties_bYouth, Properties_bAdult, Properties_bAvatar, nError);

                              IF bCoord = RMTMATRIX_COORD_NUL
                            THEN
                                     CALL call_RMTObject_Validate_Coord_Nul (SBO_CLASS_RMTOBJECT, twRMTObjectIx, 0, Transform_Position_dX, Transform_Position_dY, Transform_Position_dZ, Transform_Rotation_dX, Transform_Rotation_dY, Transform_Rotation_dZ, Transform_Rotation_dW, Transform_Scale_dX, Transform_Scale_dY, Transform_Scale_dZ, nError);
                          ELSEIF bCoord = RMTMATRIX_COORD_CAR
                            THEN
                                     CALL call_RMTObject_Validate_Coord_Car (SBO_CLASS_RMTOBJECT, twRMTObjectIx, 0, dA, dB, dC, nError);
                          ELSEIF bCoord = RMTMATRIX_COORD_CYL
                            THEN
                                     CALL call_RMTObject_Validate_Coord_Cyl (SBO_CLASS_RMTOBJECT, twRMTObjectIx, 0, dA, dB, dC, nError);
                          ELSEIF bCoord = RMTMATRIX_COORD_GEO
                            THEN
                                     CALL call_RMTObject_Validate_Coord_Geo (SBO_CLASS_RMTOBJECT, twRMTObjectIx, 0, dA, dB, dC, nError);
                            ELSE
                                     CALL call_Error (99, 'bCoord is invalid', nError);
                          END IF ;
                 END IF ;

                     IF nError = 0  AND  bCoord = RMTMATRIX_COORD_GEO
                   THEN
                          SELECT COUNT(*)
                            INTO nCount
                            FROM RMTSubsurface AS s
                            JOIN RMTObject     AS o ON o.ObjectHead_Self_twObjectIx = s.twRMTObjectIx
                           WHERE o.Type_bType = 11
                             AND 2 * dC * ASIN(SQRT(POW(SIN((RADIANS(s.dA) - RADIANS(dA)) / 2), 2) + (COS(RADIANS(s.dA)) * COS(RADIANS(dA)) * POW(SIN((RADIANS(s.dB) - RADIANS(dB)) / 2), 2)))) < 2500; -- (SQRT(POW(o.Bound_dX, 2) + POW(o.Bound_dY, 2)) + SQRT(POW(Bound_dX, 2) + POW(Bound_dY, 2))) / 2

                              IF nCount > 0
                            THEN
                                      SET nRetry = 1;
                          END IF ;
                 END IF ;

                     IF nError = 0  AND  nRetry = 0
                   THEN
                              IF bCoord = RMTMATRIX_COORD_NUL
                            THEN
                                     CALL call_Error (99, 'bCoord is invalid', nError);
                          ELSEIF bCoord = RMTMATRIX_COORD_CAR
                            THEN
                                     CALL call_Error (99, 'bCoord is invalid', nError);
                          ELSEIF bCoord = RMTMATRIX_COORD_CYL
                            THEN
                                     CALL call_Error (99, 'bCoord is invalid', nError);
                          ELSEIF bCoord = RMTMATRIX_COORD_GEO
                            THEN
                                     CALL call_RMTObject_Parent_Geo (twRMTObjectIx_Root, 3, dA, dB, dC, twRMTObjectIx); -- LAND
                            ELSE
                                     CALL call_Error (99, 'bCoord is invalid', nError);
                          END IF ;

                              IF twRMTObjectIx = 0
                            THEN
                                     CALL call_Error (98, 'Coordinate is not within a mapped land area', nError);
                          END IF ;
                 END IF ;

                     IF nError = 0  AND  nRetry = 0
                   THEN
                            CALL call_RMTObject_Event_RMTObject_Open (twRMTObjectIx, Name_wsRMTObjectId, MVO_RMTOBJECT_TYPE_PARCEL, 0, 0,  1,  0, '', '',  0, 0, 0,  0, 0, 0, 1,  1, 1, 1,  Bound_dX, Bound_dY, Bound_dZ,  0, 0, 0, 0,  twRMTObjectIx_Open, bError);
                              IF bError = 0
                            THEN
                                       IF bCoord = RMTMATRIX_COORD_NUL
                                     THEN
                                              CALL call_RMTMatrix_Nul (SBO_CLASS_RMTOBJECT, twRMTObjectIx, twRMTObjectIx_Open,  Transform_Position_dX, Transform_Position_dY, Transform_Position_dZ, Transform_Rotation_dX, Transform_Rotation_dY, Transform_Rotation_dZ, Transform_Rotation_dW, Transform_Scale_dX, Transform_Scale_dY, Transform_Scale_dZ, nMatrix);
                                   ELSEIF bCoord = RMTMATRIX_COORD_CAR
                                     THEN
                                              CALL call_RMTMatrix_Car (twRMTObjectIx_Open, dA, dB, dC, nMatrix);
                                   ELSEIF bCoord = RMTMATRIX_COORD_CYL
                                     THEN
                                              CALL call_RMTMatrix_Cyl (twRMTObjectIx_Open, dA, dB, dC, nMatrix);
                                   ELSEIF bCoord = RMTMATRIX_COORD_GEO
                                     THEN
                                              CALL call_RMTMatrix_Geo (twRMTObjectIx_Open, dA, dB, dC, nMatrix);
                                   END IF ;

                                     CALL call_RMTMatrix_Relative (SBO_CLASS_RMTOBJECT, twRMTObjectIx, twRMTObjectIx_Open);

                                      SET Transform_Rotation_dX = 0,
                                          Transform_Rotation_dY = 0,
                                          Transform_Rotation_dZ = SIN(RADIANS(Transform_Rotate) * 0.5),
                                          Transform_Rotation_dW = COS(RADIANS(Transform_Rotate) * 0.5);

                                     CALL call_RMTObject_Event_RMPObject_Open (twRMTObjectIx_Open, 'Attachment Point', Type_bType, 255, 0, 0,  Owner_twRPersonaIx,  Resource_qwResource, Resource_sName, Resource_sReference,  0, 0, 0,  Transform_Rotation_dX, Transform_Rotation_dY, Transform_Rotation_dZ, Transform_Rotation_dW,  1, 1, 1,  Bound_dX, Bound_dY, Bound_dZ,  twRMPObjectIx_Open, bError, 0);
                                       IF bError = 0
                                     THEN
                                            SELECT SBO_CLASS_RMPOBJECT AS wClass,
                                                   twRMPObjectIx_Open  AS twRMPObjectIx;
   
                                               SET bCommit = 1;
                                     ELSE
                                              CALL call_Error (-2, 'Failed to insert RMPObject', nError);
                                   END IF ;
                            ELSE
                                     CALL call_Error (-1, 'Failed to insert RMTObject', nError);
                          END IF ;
                 END IF ;
     END WHILE ; -- retry

            IF nRetry = 1
          THEN
                   CALL call_Error (97, 'Parcel overlaps with another parcel', nError);
        END IF ;

            IF bCommit = 1
          THEN
                    SET bCommit = 0;
                 
                   CALL call_RMTObject_Log (RMTOBJECT_OP_FABRIC_OPEN, sIPAddress, twRPersonaIx, twRMTObjectIx, bError);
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

-- this procedure shouldn't always be added to the database, but there's no way to only add it based on a condition
DROP PROCEDURE IF EXISTS set_RMTObject_Fabric_Open;

/* ************************************************************************************************************************** */
