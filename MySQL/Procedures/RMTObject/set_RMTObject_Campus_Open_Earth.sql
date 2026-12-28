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

DROP PROCEDURE IF EXISTS set_RMTObject_Campus_Open;

DELIMITER $$

CREATE PROCEDURE set_RMTObject_Campus_Open
(
   IN    sIPAddress                    VARCHAR (16),
   IN    twRPersonaIx                  BIGINT,
   IN    twRMTObjectIx_Root            BIGINT,
   IN    Name_wsRMTObjectId            VARCHAR (48),
   IN    Owner_twRPersonaIx            BIGINT,
   IN    Resource_qwResource           BIGINT,
   IN    Resource_sName                VARCHAR (48),
   IN    Resource_sReference           VARCHAR (128),
   IN    dLatitude_Min                 DOUBLE,
   IN    dLatitude_Max                 DOUBLE,
   IN    dLongitude_Min                DOUBLE,
   IN    dLongitude_Max                DOUBLE,
   OUT   nResult                       INT
)
BEGIN
       DECLARE SBO_CLASS_RMTOBJECT                        INT DEFAULT 72;
       DECLARE SBO_CLASS_RMPOBJECT                        INT DEFAULT 73;
       DECLARE MVO_RMTOBJECT_TYPE_SECTOR                  INT DEFAULT 10;
       DECLARE RMTOBJECT_OP_CAMPUS_OPEN                   INT DEFAULT 21;
       DECLARE RMTMATRIX_COORD_GEO                        INT DEFAULT 3;

       DECLARE nError  INT DEFAULT 0;
       DECLARE bCommit INT DEFAULT 0;
       DECLARE bError  INT;

       DECLARE ObjectHead_Parent_wClass     SMALLINT;
       DECLARE ObjectHead_Parent_twObjectIx BIGINT;

       DECLARE twRMTParentIx                BIGINT;
       DECLARE twRMTObjectIx_Open           BIGINT;

       DECLARE nCount                       INT DEFAULT 0;
       DECLARE bSubtype                     TINYINT UNSIGNED DEFAULT 2;

       DECLARE dLongitude_Mid               DOUBLE;
       DECLARE dLatitude_Equator            DOUBLE;

       DECLARE dLatitude                    DOUBLE;
       DECLARE dLongitude                   DOUBLE;
       DECLARE dAltitude                    DOUBLE;
       DECLARE Bound_dX                     DOUBLE;
       DECLARE Bound_dY                     DOUBLE;
       DECLARE Bound_dZ                     DOUBLE;

       DECLARE dHeight                      DOUBLE;
       DECLARE dDepth                       DOUBLE;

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

            IF nError = 0
          THEN
                    SET ObjectHead_Parent_wClass     = SBO_CLASS_RMTOBJECT;
                    SET ObjectHead_Parent_twObjectIx = twRMTObjectIx_Root;

                   CALL call_RMTObject_Validate_Name       (ObjectHead_Parent_wClass, ObjectHead_Parent_twObjectIx, 0, Name_wsRMTObjectId, nError);
                -- CALL call_RMTObject_Validate_Type       (ObjectHead_Parent_wClass, ObjectHead_Parent_twObjectIx, 0, Type_bType, Type_bSubtype, Type_bFiction, nError);
                   CALL call_RMTObject_Validate_Owner      (ObjectHead_Parent_wClass, ObjectHead_Parent_twObjectIx, 0, Owner_twRPersonaIx, nError);
                   CALL call_RMTObject_Validate_Resource   (ObjectHead_Parent_wClass, ObjectHead_Parent_twObjectIx, 0, Resource_qwResource, Resource_sName, Resource_sReference, nError);
                -- CALL call_RMTObject_Validate_Transform  (ObjectHead_Parent_wClass, ObjectHead_Parent_twObjectIx, 0, Transform_Position_dX, Transform_Position_dY, Transform_Position_dZ, Transform_Rotation_dX, Transform_Rotation_dY, Transform_Rotation_dZ, Transform_Rotation_dW, Transform_Scale_dX, Transform_Scale_dY, Transform_Scale_dZ, nError);
                -- CALL call_RMTObject_Validate_Bound      (ObjectHead_Parent_wClass, ObjectHead_Parent_twObjectIx, 0, Bound_dX, Bound_dY, Bound_dZ, nError);
                -- CALL call_RMTObject_Validate_Properties (ObjectHead_Parent_wClass, ObjectHead_Parent_twObjectIx, 0, Properties_bLockToGround, Properties_bYouth, Properties_bAdult, Properties_bAvatar, nError);

                   CALL call_RMTObject_Validate_Campus     (ObjectHead_Parent_wClass, ObjectHead_Parent_twObjectIx, 0, dLatitude_Min, dLatitude_Max, dLongitude_Min, dLongitude_Max, nError);
        END IF ;

            IF nError = 0
          THEN
                     -- Make sure these queries return no results:

                 SELECT COUNT(*) + nCount INTO nCount FROM RMTMatrix     AS m WHERE m.bnMatrix      = 999999999;
                 SELECT COUNT(*) + nCount INTO nCount FROM RMTSubsurface AS s WHERE s.twRMTObjectIx = 999999999;

                     IF nCount = 0
                   THEN
                             SET nError = 0;
                   ELSE
                            CALL call_Error (-1, 'RMTMatrix or RMTSubsurface scratch rows are not empty', nError);
                 END IF ;
        END IF ;

            IF nError = 0
          THEN
               --------------------------------------------------------------------------------------------------------------------------------------------------------------------------
               -- Step 1
               --------------------------------------------------------------------------------------------------------------------------------------------------------------------------

                     -- Create a temporary table to hold the campus nodes (call_RMTObject_Compute reads it):

                 CREATE TEMPORARY TABLE _Node
                        (
                           dLatitude             DOUBLE,
                           dLongitude            DOUBLE
                        );

               --------------------------------------------------------------------------------------------------------------------------------------------------------------------------
               -- Step 2
               --------------------------------------------------------------------------------------------------------------------------------------------------------------------------

                     -- The corners, and each edge's extreme: each parallel at the middle longitude, and each meridian at the
                     -- latitude nearest the equator.  Together they bound the rectangle exactly.

                    SET dLongitude_Mid    = (dLongitude_Min + dLongitude_Max) / 2,
                        dLatitude_Equator = IF (dLatitude_Min > 0, dLatitude_Min, IF (dLatitude_Max < 0, dLatitude_Max, 0));

                     IF ABS (dLongitude_Max - dLongitude_Min) > 180
                   THEN
                             SET dLongitude_Mid = dLongitude_Mid + IF (dLongitude_Mid > 0, -180, 180);
                 END IF ;

                 INSERT INTO _Node
                        ( dLatitude,         dLongitude     )
                 VALUES ( dLatitude_Min,     dLongitude_Min ),
                        ( dLatitude_Min,     dLongitude_Max ),
                        ( dLatitude_Max,     dLongitude_Min ),
                        ( dLatitude_Max,     dLongitude_Max ),
                        ( dLatitude_Min,     dLongitude_Mid ),
                        ( dLatitude_Max,     dLongitude_Mid ),
                        ( dLatitude_Equator, dLongitude_Min ),
                        ( dLatitude_Equator, dLongitude_Max );

               --------------------------------------------------------------------------------------------------------------------------------------------------------------------------
               -- Step 3
               --------------------------------------------------------------------------------------------------------------------------------------------------------------------------

                   CALL call_RMTObject_Compute
                        (
                           twRMTObjectIx_Root, 
                           0.0, 
                           0.0, 

                           dLatitude, 
                           dLongitude, 
                           dAltitude, 
                                    
                           Bound_dX, 
                           Bound_dY, 
                           Bound_dZ
                        );

                     -- Make note of the center point of the campus (dLatitude, dLongitude)

               --------------------------------------------------------------------------------------------------------------------------------------------------------------------------
               -- Step 4
               --------------------------------------------------------------------------------------------------------------------------------------------------------------------------

                   CALL call_RMTObject_Parent_Geo (twRMTObjectIx_Root, 6, dLatitude, dLongitude, 0, twRMTParentIx);

              -- SELECT twRMTParentIx;
              -- SELECT * FROM RMTObject AS o WHERE o.ObjectHead_Self_twObjectIx = twRMTParentIx;

                     -- Make note of the parent object (twRMTParentIx)

                     IF twRMTParentIx = 0
                   THEN
                            CALL call_Error (98, 'Coordinate is not within a mapped land area', nError);
                 END IF ;
        END IF ;

            IF nError = 0
          THEN
               --------------------------------------------------------------------------------------------------------------------------------------------------------------------------
               -- Step 5
               --------------------------------------------------------------------------------------------------------------------------------------------------------------------------

                    -- Every campus is 500 m high and 500 m deep

                    SET dHeight  = 500.0;
                    SET dDepth   = 500.0;

                    -- Sectors with bSubtype = 0 use 1000 m for depth and height, and are roughly 50 - 100 km in diameter
                    -- Sectors with bSubtype = 1 use  750 m for depth and height, and are roughly 10 -  50 km in diameter
                    -- Sectors with bSubtype = 2 use  500 m for depth and height, and are roughly  1 -   5 km in diameter
                    -- Sectors with bSubtype = 3 use  250 m for depth and height, and are roughly .1 -  .5 km in diameter

                -- SET bSubtype = CASE
                --                WHEN Bound_dX * Bound_dX <     250000 THEN 3
                --                WHEN Bound_dX * Bound_dX <   25000000 THEN 2
                --                WHEN Bound_dX * Bound_dX < 2500000000 THEN 1
                --                ELSE                                       0
                --                 END;

                -- SET dHeight  = CASE bSubtype
                --                WHEN 0 THEN 1000.0
                --                WHEN 1 THEN  750.0
                --                WHEN 2 THEN  500.0
                --                WHEN 3 THEN  250.0
                --                 END;

                -- SET dDepth   = dHeight;

                   -- find the appropriate parent
                   -- WHILE
                   -- twRMTParentIx 
        END IF ;

            IF nError = 0
          THEN
               --------------------------------------------------------------------------------------------------------------------------------------------------------------------------
               -- Step 6
               --------------------------------------------------------------------------------------------------------------------------------------------------------------------------

                   CALL call_RMTObject_Compute
                        (
                           twRMTParentIx, 
                           dHeight, 
                           dDepth, 
                                    
                           dLatitude, 
                           dLongitude, 
                           dAltitude, 
                                    
                           Bound_dX, 
                           Bound_dY, 
                           Bound_dZ
                        );

               --------------------------------------------------------------------------------------------------------------------------------------------------------------------------
               -- Step 7
               --------------------------------------------------------------------------------------------------------------------------------------------------------------------------

                   CALL call_RMTObject_Event_RMTObject_Open 
                        (
                           twRMTParentIx,                      -- twRMTObjectIx                    -- from step 4
                           Name_wsRMTObjectId,                 -- Name_wsRMTObjectId
                           MVO_RMTOBJECT_TYPE_SECTOR,          -- Type_bType
                           255,                                -- Type_bSubtype
                           0,                                  -- Type_bFiction
                           Owner_twRPersonaIx,                 -- Owner_twRPersonaIx
                           0,                                  -- Resource_qwResource
                           Resource_sName,                     -- Resource_sName                   -- <company>
                           Resource_sReference,                -- Resource_sReference              -- <campus.msf>
                           0,                                  -- Transform_Position_dX
                           0,                                  -- Transform_Position_dY
                           0,                                  -- Transform_Position_dZ
                           0,                                  -- Transform_Rotation_dX
                           0,                                  -- Transform_Rotation_dY
                           0,                                  -- Transform_Rotation_dZ
                           1,                                  -- Transform_Rotation_dW
                           1,                                  -- Transform_Scale_dX
                           1,                                  -- Transform_Scale_dY
                           1,                                  -- Transform_Scale_dZ
                           Bound_dX,                           -- Bound_dX                         -- from step 6
                           Bound_dY,                           -- Bound_dY                         -- from step 6
                           Bound_dZ,                           -- Bound_dZ                         -- from step 6
                           0,                                  -- Properties_bLockToGround
                           0,                                  -- Properties_bYouth
                           0,                                  -- Properties_bAdult
                           0,                                  -- Properties_bAvatar
                           RMTMATRIX_COORD_GEO,                -- bCoord
                           dLatitude,                          -- dA                               -- from step 6
                           dLongitude,                         -- dB                               -- from step 6
                           dAltitude,                          -- dC                               -- from step 6
                           twRMTObjectIx_Open,                 -- twRMTObjectIx_Open
                           bError
                        );

                     IF bError = 0
                   THEN
                          SELECT SBO_CLASS_RMTOBJECT AS wClass,
                                 twRMTObjectIx_Open  AS twRMTObjectIx;
   
                             SET bCommit = 1;
                   ELSE
                            CALL call_Error (-1, 'Failed to insert RMTObject', nError);
                 END IF ;
        END IF ;

            IF bCommit = 1
          THEN
               --------------------------------------------------------------------------------------------------------------------------------------------------------------------------
               -- Step 8
               --------------------------------------------------------------------------------------------------------------------------------------------------------------------------

                   SELECT CONCAT
                          (
                            '{ "parent":{ "class":', t.ObjectHead_Parent_wClass, ', "object":', t.ObjectHead_Parent_twObjectIx, ' }, ',
                              '"object":{ "class":', t.ObjectHead_Self_wClass, ', "object":', t.ObjectHead_Self_twObjectIx, ' }, ',
                              '"campus":{ "bounds":{ "x":"', Format_Double (t.Bound_dX), '", "y":"', Format_Double (t.Bound_dY), '", "z":"', Format_Double (t.Bound_dZ), '" }',
                                    --   ', "subtype":"', bSubtype, '"',
                                         ' }, ',
                              '"planet":{ "matrix":{ "d00":"', Format_Double (mp.d00), '", "d01":"', Format_Double (mp.d01), '", "d02":"', Format_Double (mp.d02), '", "d03":"', Format_Double (mp.d03), '", ',
                                                    '"d10":"', Format_Double (mp.d10), '", "d11":"', Format_Double (mp.d11), '", "d12":"', Format_Double (mp.d12), '", "d13":"', Format_Double (mp.d13), '", ',
                                                    '"d20":"', Format_Double (mp.d20), '", "d21":"', Format_Double (mp.d21), '", "d22":"', Format_Double (mp.d22), '", "d23":"', Format_Double (mp.d23), '", ',
                                                    '"d30":"', Format_Double (mp.d30), '", "d31":"', Format_Double (mp.d31), '", "d32":"', Format_Double (mp.d32), '", "d33":"', Format_Double (mp.d33), '" }, ',
                                         '"altitude":"', Format_Double (s.dC), '", ',
                                         '"subsurface":{ "dA":', Format_Double (s.dA), ', "dB":', Format_Double (s.dB), ', "dC":', Format_Double (s.dC), ', "tnGeometry":', s.tnGeometry, ' }, ',
                                         '"matrixInverse":{ "d00":"', Format_Double (mn.d00), '", "d01":"', Format_Double (mn.d01), '", "d02":"', Format_Double (mn.d02), '", "d03":"', Format_Double (mn.d03), '", ',
                                                           '"d10":"', Format_Double (mn.d10), '", "d11":"', Format_Double (mn.d11), '", "d12":"', Format_Double (mn.d12), '", "d13":"', Format_Double (mn.d13), '", ',
                                                           '"d20":"', Format_Double (mn.d20), '", "d21":"', Format_Double (mn.d21), '", "d22":"', Format_Double (mn.d22), '", "d23":"', Format_Double (mn.d23), '", ',
                                                           '"d30":"', Format_Double (mn.d30), '", "d31":"', Format_Double (mn.d31), '", "d32":"', Format_Double (mn.d32), '", "d33":"', Format_Double (mn.d33), '" }',
                               ' } }'
                          ) AS Response
                     FROM RMTMatrix     AS mp
                     JOIN RMTMatrix     AS mn ON mn.bnMatrix = 0 - mp.bnMatrix
                     JOIN RMTSubsurface AS s  ON s.twRMTObjectIx = mp.bnMatrix
                     JOIN RMTObject     AS t  ON t.ObjectHead_Self_twObjectIx = mp.bnMatrix
                    WHERE mp.bnMatrix = twRMTObjectIx_Open; -- from step 7
        END IF ;

            IF bCommit = 1
          THEN
                    SET bCommit = 0;
                 
                   CALL call_RMTObject_Log (RMTOBJECT_OP_CAMPUS_OPEN, sIPAddress, twRPersonaIx, twRMTParentIx, bError);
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

          DROP TEMPORARY TABLE IF EXISTS _Node;
          DROP TEMPORARY TABLE Error;
          DROP TEMPORARY TABLE Event;

           SET nResult = bCommit - 1 - nError;
END$$
  
DELIMITER ;

-- this procedure shouldn't always be added to the database, but there's no way to only add it based on a condition
DROP PROCEDURE IF EXISTS set_RMTObject_Campus_Open;

/* ************************************************************************************************************************** */
