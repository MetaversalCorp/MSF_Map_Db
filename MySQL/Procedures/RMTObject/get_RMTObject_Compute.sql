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

-- These tables need to be empty for object 999999999 when executing this stored procedure

-- SELECT * FROM RMTMatrix     WHERE bnMatrix      = 999999999
-- SELECT * FROM RMTSubsurface WHERE twRMTObjectIx = 999999999
-- GO

-- This temporary table must exist when executing this stored procedure
-- Populate this table with the points around the geographic region of the subsurface being created prior to executing
-- this stored procedure.  The box holds these points, not the edges between them.

-- CREATE TEMPORARY TABLE _Node
-- (
--    dLatitude                     DOUBLE,
--    dLongitude                    DOUBLE
-- )
-- GO

-- The region stands on the ellipsoid of the Geo mantle above twRMTParentIx.  Each point is taken dHeight above and
-- dDepth below the surface, along its own normal.  The centre moves until the points' box is centred on it, and the box
-- is measured at the centre returned: its half-widths are the farthest points either side, its bottom the lowest point
-- (the altitude returned, where the new object's origin goes) and its top dHeight above the centre.  Without a Geo
-- mantle every output is NULL.

/* ************************************************************************************************************************** */

DROP PROCEDURE IF EXISTS get_RMTObject_Compute;

DELIMITER $$

CREATE PROCEDURE get_RMTObject_Compute
(
   IN    twRMTParentIx                 BIGINT,
   IN    dHeight                       DOUBLE,
   IN    dDepth                        DOUBLE
)
BEGIN
       DECLARE SBO_CLASS_RMTOBJECT                        INT DEFAULT 72;

       DECLARE nResult INT DEFAULT 0;
       DECLARE bDone   INT DEFAULT 0;
       DECLARE bIter   INT DEFAULT 0;
       DECLARE bSafe   INT;

       DECLARE twRMTObjectIx  BIGINT DEFAULT 999999999;
       DECLARE twRMTObjectIx_ BIGINT DEFAULT 0 - twRMTObjectIx;

       DECLARE dRadius_X DOUBLE DEFAULT 0;
       DECLARE dRadius_Y DOUBLE DEFAULT 0;
       DECLARE dRadius_Z DOUBLE DEFAULT 0;

       DECLARE dA2, dB2, dC2 DOUBLE;

       DECLARE dLat_Min, dLat_Max, dLat_Mid DOUBLE;
       DECLARE dLon_Min, dLon_Max, dLon_Mid DOUBLE;
        
       DECLARE dX_Min,   dX_Max,   dX_Mid   DOUBLE;
       DECLARE dY_Min,   dY_Max,   dY_Mid   DOUBLE;
       DECLARE dZ_Min,   dZ_Max,   dZ_Mid   DOUBLE;
                 
       DECLARE dX,       dY,       dZ       DOUBLE;

       DECLARE dX_Bound, dY_Bound, dZ_Bound DOUBLE;

          CALL call_RMTObject_Mantle_Geo (twRMTParentIx, dRadius_X, dRadius_Y, dRadius_Z);

           SET dA2 = dRadius_X * dRadius_X,
               dB2 = dRadius_Y * dRadius_Y,
               dC2 = dRadius_Z * dRadius_Z;

        CREATE TEMPORARY TABLE Node
               (
                  dLatitude  DOUBLE NOT NULL,
                  dLongitude DOUBLE NOT NULL,
                  dAltitude  DOUBLE NOT NULL,

                  dNX        DOUBLE,
                  dNY        DOUBLE,
                  dNZ        DOUBLE,
                  dD         DOUBLE,
               
                  dX         DOUBLE,
                  dY         DOUBLE,
                  dZ         DOUBLE,
               
                  dX_        DOUBLE,
                  dY_        DOUBLE,
                  dZ_        DOUBLE
               );
        
SET bSafe = @@SQL_SAFE_UPDATES;  -- this is necessary to prevent error 1175 in the UPDATE Node statement
SET SQL_SAFE_UPDATES = 0;        -- this is necessary to prevent error 1175 in the UPDATE Node statement

            -- Without a Geo mantle there is no ellipsoid to stand on: no node is added, and every output is NULL

            IF dRadius_X = 0
          THEN
                    SET bDone = 1;
        END IF ;

            -- Add every boundary node into the Node table twice, at the top and at the bottom, along its normal
            -- Node's columns are qualified throughout, because dX, dY and dZ are also this procedure's variables

        INSERT INTO Node
               ( dLatitude, dLongitude, dAltitude, dNX, dNY, dNZ )
        SELECT n.dLatitude, 
               n.dLongitude,
               a.dAltitude,
               COS(RADIANS(n.dLatitude)) * COS(RADIANS(n.dLongitude)),
               COS(RADIANS(n.dLatitude)) * SIN(RADIANS(n.dLongitude)),
               SIN(RADIANS(n.dLatitude))
          FROM _Node AS n
    CROSS JOIN (SELECT dHeight AS dAltitude UNION ALL SELECT 0 - dDepth) AS a
         WHERE bDone = 0;

            -- Convert to cartesian coordinates (relative to the mantle): the surface point the normal leaves from is
            -- (a^2 nx, b^2 ny, c^2 nz) / sqrt (a^2 nx^2 + b^2 ny^2 + c^2 nz^2)

        UPDATE Node AS n
           SET n.dD = SQRT((dA2 * n.dNX * n.dNX) + (dB2 * n.dNY * n.dNY) + (dC2 * n.dNZ * n.dNZ));

        UPDATE Node AS n
           SET n.dX = (dA2 * n.dNX / n.dD) + (n.dAltitude * n.dNX),
               n.dY = (dB2 * n.dNY / n.dD) + (n.dAltitude * n.dNY),
               n.dZ = (dC2 * n.dNZ / n.dD) + (n.dAltitude * n.dNZ);

            -- Choose an origin based on the middle of the latitude and longitude (will need to be corrected in a second round)

        SELECT MIN(n.dLatitude), MAX(n.dLatitude)
          INTO dLat_Min,         dLat_Max
          FROM Node AS n;
        
        SELECT MIN(n.dLongitude), MAX(n.dLongitude)
          INTO dLon_Min,          dLon_Max
          FROM Node AS n;
        
            SET dLat_Mid = (dLat_Min + dLat_Max) / 2;
        
         -- IF (dLon_Min = -180  AND  dLon_Max = 180)
            IF (dLon_Max - dLon_Min > 270)
          THEN
                 SELECT MIN(n.dLongitude) 
                   INTO dLon_Min
                   FROM Node AS n
                  WHERE n.dLongitude >= 0;
                 
                 SELECT MAX(n.dLongitude)
                   INTO dLon_Max
                   FROM Node AS n
                  WHERE n.dLongitude < 0;
        
                    SET dLon_Mid = (dLon_Min + dLon_Max + 360) / 2;
        
                     IF dLon_Mid > 180
                   THEN
                             SET dLon_Mid = dLon_Mid - 360;
                 END IF ;
          ELSE
                    SET dLon_Mid = (dLon_Min + dLon_Max) / 2;
        END IF ;
        
-- SELECT 0, dLat_Mid AS dLat_Mid, dLon_Mid AS dLon_Mid

         WHILE bDone = 0
            DO
                     -- Delete any past attempts

                 DELETE FROM RMTMatrix     WHERE bnMatrix      IN (twRMTObjectIx, twRMTObjectIx_);
                 DELETE FROM RMTSubsurface WHERE RMTSubsurface.twRMTObjectIx IN (twRMTObjectIx);
        
                     -- Compute the subsurface matrix for the origin of the relation

                   CALL call_RMTMatrix_Geo (SBO_CLASS_RMTOBJECT, twRMTParentIx, twRMTObjectIx, dLat_Mid, dLon_Mid, 0, nResult);
                
                     -- Convert all of the nodes from mantle relative to local relative

                 UPDATE Node      AS n
                   JOIN RMTMatrix AS m ON m.bnMatrix = twRMTObjectIx_
                    SET n.dX_ = (m.d00 * n.dX) + (m.d01 * n.dY) + (m.d02 * n.dZ) + (m.d03 * 1),
                        n.dY_ = (m.d10 * n.dX) + (m.d11 * n.dY) + (m.d12 * n.dZ) + (m.d13 * 1),
                        n.dZ_ = (m.d20 * n.dX) + (m.d21 * n.dY) + (m.d22 * n.dZ) + (m.d23 * 1);

                     -- Compute the bounding box values

                 SELECT MIN(n.dX_), MAX(n.dX_), MIN(n.dY_), MAX(n.dY_), MIN(n.dZ_), MAX(n.dZ_)  -- MAX(dZ_) is dHeight at most
                   INTO dX_Min,     dX_Max,     dY_Min,     dY_Max,     dZ_Min,     dZ_Max
                   FROM Node AS n;
                 
                    SET dX_Mid = (dX_Min + dX_Max) / 2,
                        dY_Mid = (dY_Min + dY_Max) / 2;

-- SELECT 1, bIter, dX_Mid AS dX_Mid, dY_Mid AS dY_Mid

                     -- Check to see if the origin is close to the middle of the bounding box.  The last pass always
                     -- measures at the origin returned.

                     IF (ABS(dX_Mid) > 0.000001  OR  ABS(dY_Mid) > 0.000001)  AND  bIter < 10
                   THEN
                         -- Convert the midpoint back to a mantle relative coordinate

                             SET dX_Mid = dX_Mid * 0.97,
                                 dY_Mid = dY_Mid * 0.97;

                             SET dZ_Mid = 0;

-- SELECT 2, dX_Mid AS dX_Mid, dY_Mid AS dY_Mid, dZ_Mid AS dZ_Mid
                  
                          SELECT (m.d00 * dX_Mid) + (m.d01 * dY_Mid) + (m.d02 * dZ_Mid) + (m.d03 * 1),
                                 (m.d10 * dX_Mid) + (m.d11 * dY_Mid) + (m.d12 * dZ_Mid) + (m.d13 * 1),
                                 (m.d20 * dX_Mid) + (m.d21 * dY_Mid) + (m.d22 * dZ_Mid) + (m.d23 * 1)
                            INTO dX, dY, dZ
                            FROM RMTMatrix AS m
                           WHERE m.bnMatrix = twRMTObjectIx;

-- SELECT 3, dX AS dX, dY AS dY, dZ AS dZ

                              -- Convert the midpoint back to latitude and longitude: those of the ellipsoid's normal
                              -- nearby, along (x / a^2, y / b^2, z / c^2)

                             SET dLat_Mid = DEGREES(ATAN2(dZ / dC2, SQRT(POW(dX / dA2, 2) + POW(dY / dB2, 2)))),
                                 dLon_Mid = DEGREES(ATAN2(dY / dB2, dX / dA2));

-- SELECT 5, dLat_Mid AS dLat_Mid, dLon_Mid AS dLon_Mid

                             SET bIter = bIter + 1;
                   ELSE
                             SET bDone = 1;
                 END IF ;
     END WHILE ;

            -- Calculate the bounding box dimensions: the farthest point either side of the origin, and from the lowest
            -- point up to dHeight above the origin

           SET dX_Bound = IF (0 - dX_Min > dX_Max, 0 - dX_Min, dX_Max),
               dY_Bound = IF (0 - dY_Min > dY_Max, 0 - dY_Min, dY_Max),
               dZ_Bound = dHeight - dZ_Min;

-- SELECT 6, dX_Bound AS dX_Bound, dY_Bound AS dY_Bound, dZ_Bound AS dZ_Bound

            -- Now that we have the coordinates of the origin, we need to call call_RMTMatrix_Geo one last time

        DELETE FROM RMTMatrix     WHERE bnMatrix      IN (twRMTObjectIx, twRMTObjectIx_);
        DELETE FROM RMTSubsurface WHERE RMTSubsurface.twRMTObjectIx IN (twRMTObjectIx);
        
            -- Note that dZ_Min sits at the bottom of the bounding box and is the altitude of the new object's origin
            -- All nodes should be above it (positive) after this call

/*
        INSERT RMTObject
             (
               ObjectHead_Parent_wClass, ObjectHead_Parent_twObjectIx,
               ObjectHead_Self_wClass, -- ObjectHead_Self_twObjectIx,
               ObjectHead_twEventIz, ObjectHead_wFlags, 
               Name_wsRMTObjectId, 
               Type_bType, Type_bSubtype, Type_bFiction,
               Owner_twRPersonaIx, 
               Resource_qwResource, Resource_sName, Resource_sReference, 
               Transform_Position_dX, Transform_Position_dY, Transform_Position_dZ, 
               Transform_Rotation_dX, Transform_Rotation_dY, Transform_Rotation_dZ, Transform_Rotation_dW, 
               Transform_Scale_dX, Transform_Scale_dY, Transform_Scale_dZ, 
               Bound_dX, Bound_dY, Bound_dZ, 
               Properties_bLockToGround, Properties_bYouth, Properties_bAdult, Properties_bAvatar
             )
        VALUES
             ( SBO_CLASS_RMTOBJECT, twRMTParentIx, 
               SBO_CLASS_RMTOBJECT, -- twRMTObjectIx, 
               0, 32, 
               '', 
               0, 0, 0,
               1,
               0, '', '', 
               0, 0, 0, 
               0, 0, 0, 1, 
               1, 1, 1, 
               0, 0, 0, 
               dX_Bound * 2, dY_Bound * 2, dZ_Bound, 
               0, 0, 0, 0
             );

           SET twRMTObjectIx = SCOPE_IDENTITY ();

          CALL call_RMTMatrix_Geo (SBO_CLASS_RMTOBJECT, twRMTParentIx, twRMTObjectIx, dLat_Mid, dLon_Mid, dZ_Min, nResult);

          CALL call_RMTMatrix_Relative (SBO_CLASS_RMTOBJECT, twRMTParentIx, twRMTObjectIx);
*/
        SELECT dLat_Mid     AS dLatitude, 
               dLon_Mid     AS dLongitude,
               dZ_Min       AS dAltitude, 
               dX_Bound * 2 AS Bound_dX, 
               dY_Bound * 2 AS Bound_dY, 
               dZ_Bound     AS Bound_dZ;

SET SQL_SAFE_UPDATES = bSafe;    -- this is necessary to prevent error 1175 in the UPDATE Node statement

          DROP TEMPORARY TABLE Node;
END$$
  
DELIMITER ;

/* ************************************************************************************************************************** */
