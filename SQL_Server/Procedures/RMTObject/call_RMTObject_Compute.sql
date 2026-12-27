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

/******************************************************************************************************************************/

-- These tables need to be empty for object 999999999 when executing this stored procedure

-- SELECT * FROM dbo.RMTMatrix     WHERE bnMatrix      = 999999999
-- SELECT * FROM dbo.RMTSubsurface WHERE twRMTObjectIx = 999999999
-- GO

-- This temporary table must exist when executing this stored procedure
-- Populate this table with the points around the geographic region of the subsurface being created prior to executing
-- this stored procedure.  The box holds these points, not the edges between them.

-- CREATE TABLE #Node
-- (
--    dLatitude                     FLOAT (53),
--    dLongitude                    FLOAT (53)
-- )
-- GO

-- The region stands on the ellipsoid of the Geo mantle above @twRMTParentIx.  Each point is taken @dHeight above and
-- @dDepth below the surface, along its own normal.  The centre moves until the points' box is centred on it, and the box
-- is measured at the centre returned: its half-widths are the farthest points either side, its bottom the lowest point
-- (the altitude returned, where the new object's origin goes) and its top @dHeight above the centre.  Without a Geo
-- mantle every output is NULL.

/******************************************************************************************************************************/

DROP PROCEDURE IF EXISTS dbo.call_RMTObject_Compute
GO

CREATE PROCEDURE dbo.call_RMTObject_Compute
(
   @twRMTParentIx             BIGINT,
   @dHeight                   FLOAT (53),
   @dDepth                    FLOAT (53),
   @dLatitude                 FLOAT (53) OUTPUT, 
   @dLongitude                FLOAT (53) OUTPUT,
   @dAltitude                 FLOAT (53) OUTPUT, 
   @Bound_dX                  FLOAT (53) OUTPUT, 
   @Bound_dY                  FLOAT (53) OUTPUT, 
   @Bound_dZ                  FLOAT (53) OUTPUT
)
AS
BEGIN
            SET NOCOUNT ON

        DECLARE @SBO_CLASS_RMTOBJECT                       INT = 72

        DECLARE @nResult INT = 0,
                @bDone   INT = 0,
                @bIter   INT = 0

        DECLARE @twRMTObjectIx  BIGINT = 999999999
        DECLARE @twRMTObjectIx_ BIGINT = 0 - @twRMTObjectIx

        DECLARE @dRadius_X FLOAT (53) = 0,
                @dRadius_Y FLOAT (53) = 0,
                @dRadius_Z FLOAT (53) = 0

           EXEC dbo.call_RMTObject_Mantle_Geo @twRMTParentIx, @dRadius_X OUTPUT, @dRadius_Y OUTPUT, @dRadius_Z OUTPUT

        DECLARE @dA2 FLOAT (53) = @dRadius_X * @dRadius_X,
                @dB2 FLOAT (53) = @dRadius_Y * @dRadius_Y,
                @dC2 FLOAT (53) = @dRadius_Z * @dRadius_Z

        DECLARE @Node TABLE
                (
                   dLatitude  FLOAT (53),
                   dLongitude FLOAT (53),
                   dAltitude  FLOAT (53),

                   dNX        FLOAT (53),
                   dNY        FLOAT (53),
                   dNZ        FLOAT (53),
                   dD         FLOAT (53),
                
                   dX         FLOAT (53),
                   dY         FLOAT (53),
                   dZ         FLOAT (53),
                
                   dX_        FLOAT (53),
                   dY_        FLOAT (53),
                   dZ_        FLOAT (53)
                )
         
        DECLARE @dLat_Min FLOAT (53), @dLat_Max FLOAT (53), @dLat_Mid FLOAT (53),
                @dLon_Min FLOAT (53), @dLon_Max FLOAT (53), @dLon_Mid FLOAT (53)
         
        DECLARE @dX_Min   FLOAT (53), @dX_Max   FLOAT (53), @dX_Mid   FLOAT (53),
                @dY_Min   FLOAT (53), @dY_Max   FLOAT (53), @dY_Mid   FLOAT (53),
                @dZ_Min   FLOAT (53), @dZ_Max   FLOAT (53), @dZ_Mid   FLOAT (53)
                  
        DECLARE @dX       FLOAT (53), @dY       FLOAT (53), @dZ       FLOAT (53)

        DECLARE @dX_Bound FLOAT (53), @dY_Bound FLOAT (53), @dZ_Bound FLOAT (53)

             -- Without a Geo mantle there is no ellipsoid to stand on: no node is added, and every output is NULL

             IF @dRadius_X = 0
                SELECT @bDone = 1

             -- Add every boundary node into the @Node table twice, at the top and at the bottom, along its normal

         INSERT @Node
                ( dLatitude, dLongitude, dAltitude, dNX, dNY, dNZ )
         SELECT n.dLatitude, 
                n.dLongitude,
                a.dAltitude,
                COS (RADIANS (n.dLatitude)) * COS (RADIANS (n.dLongitude)),
                COS (RADIANS (n.dLatitude)) * SIN (RADIANS (n.dLongitude)),
                SIN (RADIANS (n.dLatitude))
           FROM #Node AS n
     CROSS JOIN (SELECT @dHeight AS dAltitude UNION ALL SELECT 0 - @dDepth) AS a
          WHERE @bDone = 0

             -- Convert to cartesian coordinates (relative to the mantle): the surface point the normal leaves from is
             -- (a^2 nx, b^2 ny, c^2 nz) / sqrt (a^2 nx^2 + b^2 ny^2 + c^2 nz^2)

         UPDATE @Node
            SET dD = SQRT ((@dA2 * dNX * dNX) + (@dB2 * dNY * dNY) + (@dC2 * dNZ * dNZ))

         UPDATE @Node
            SET dX = (@dA2 * dNX / dD) + (dAltitude * dNX),
                dY = (@dB2 * dNY / dD) + (dAltitude * dNY),
                dZ = (@dC2 * dNZ / dD) + (dAltitude * dNZ)

             -- Choose an origin based on the middle of the latitude and longitude (will need to be corrected in a second round)

         SELECT @dLat_Min = MIN (dLatitude), 
                @dLat_Max = MAX (dLatitude)
           FROM @Node
         
         SELECT @dLon_Min = MIN (dLongitude), 
                @dLon_Max = MAX (dLongitude)
           FROM @Node
         
         SELECT @dLat_Mid = (@dLat_Min + @dLat_Max) / 2
         
          -- IF (@dLon_Min = -180  AND  @dLon_Max = 180)
             IF (@dLon_Max - @dLon_Min > 270)
          BEGIN
                  SELECT @dLon_Min = MIN (dLongitude) 
                    FROM @Node
                   WHERE dLongitude >= 0
                  
                  SELECT @dLon_Max = MAX (dLongitude)
                    FROM @Node
                   WHERE dLongitude < 0
         
                  SELECT @dLon_Mid = (@dLon_Min + @dLon_Max + 360) / 2
         
                      IF @dLon_Mid > 180
                           SELECT @dLon_Mid -= 360
            END
           ELSE   SELECT @dLon_Mid = (@dLon_Min + @dLon_Max) / 2
         
-- SELECT 0, @dLat_Mid AS dLat_Mid, @dLon_Mid AS dLon_Mid

          WHILE @bDone = 0
          BEGIN
                      -- Delete any past attempts

                  DELETE dbo.RMTMatrix     WHERE bnMatrix      IN (@twRMTObjectIx, @twRMTObjectIx_)
                  DELETE dbo.RMTSubsurface WHERE twRMTObjectIx IN (@twRMTObjectIx)
         
                      -- Compute the subsurface matrix for the origin of the relation

                    EXEC dbo.call_RMTMatrix_Geo @SBO_CLASS_RMTOBJECT, @twRMTParentIx, @twRMTObjectIx, @dLat_Mid, @dLon_Mid, 0
                 
                      -- Convert all of the nodes from mantle relative to local relative

                  UPDATE n
                     SET n.dX_ = (m.d00 * n.dX) + (m.d01 * n.dY) + (m.d02 * n.dZ) + (m.d03 * 1),
                         n.dY_ = (m.d10 * n.dX) + (m.d11 * n.dY) + (m.d12 * n.dZ) + (m.d13 * 1),
                         n.dZ_ = (m.d20 * n.dX) + (m.d21 * n.dY) + (m.d22 * n.dZ) + (m.d23 * 1)
                    FROM @Node      AS n
                    JOIN dbo.RMTMatrix AS m on m.bnMatrix = @twRMTObjectIx_
                  
                      -- Compute the bounding box values

                  SELECT @dX_Min = MIN (dX_), 
                         @dX_Max = MAX (dX_),
                         @dY_Min = MIN (dY_), 
                         @dY_Max = MAX (dY_),
                         @dZ_Min = MIN (dZ_), 
                         @dZ_Max = MAX (dZ_)    -- @dHeight at most
                    FROM @Node
                  
                  SELECT @dX_Mid = (@dX_Min + @dX_Max) / 2,
                         @dY_Mid = (@dY_Min + @dY_Max) / 2

-- SELECT 1, @bIter, @dX_Mid AS dX_Mid, @dY_Mid AS dY_Mid

                      -- Check to see if the origin is close to the middle of the bounding box.  The last pass always
                      -- measures at the origin returned.

                      IF (ABS (@dX_Mid) > 0.000001  OR  ABS (@dY_Mid) > 0.000001)  AND  @bIter < 10
                   BEGIN
                          -- Convert the midpoint back to a mantle relative coordinate

                           SELECT @dX_Mid *= 0.97,
                                  @dY_Mid *= 0.97

                           SELECT @dZ_Mid = 0

-- SELECT 2, @dX_Mid AS dX_Mid, @dY_Mid AS dY_Mid, @dZ_Mid AS dZ_Mid
                  
                           SELECT @dX = (m.d00 * @dX_Mid) + (m.d01 * @dY_Mid) + (m.d02 * @dZ_Mid) + (m.d03 * 1),
                                  @dY = (m.d10 * @dX_Mid) + (m.d11 * @dY_Mid) + (m.d12 * @dZ_Mid) + (m.d13 * 1),
                                  @dZ = (m.d20 * @dX_Mid) + (m.d21 * @dY_Mid) + (m.d22 * @dZ_Mid) + (m.d23 * 1)
                             FROM dbo.RMTMatrix AS m
                            WHERE m.bnMatrix = @twRMTObjectIx

-- SELECT 3, @dX AS dX, @dY AS dY, @dZ AS dZ

                               -- Convert the midpoint back to latitude and longitude: those of the ellipsoid's normal
                               -- nearby, along (x / a^2, y / b^2, z / c^2)

                           SELECT @dLat_Mid = DEGREES (ATN2 (@dZ / @dC2, SQRT (SQUARE (@dX / @dA2) + SQUARE (@dY / @dB2)))),
                                  @dLon_Mid = DEGREES (ATN2 (@dY / @dB2, @dX / @dA2))

-- SELECT 5, @dLat_Mid AS dLat_Mid, @dLon_Mid AS dLon_Mid

                           SELECT @bIter += 1
                     END
                    ELSE   SELECT @bDone = 1
            END

             -- Calculate the bounding box dimensions: the farthest point either side of the origin, and from the lowest
             -- point up to @dHeight above the origin

         SELECT @dX_Bound = IIF (0 - @dX_Min > @dX_Max, 0 - @dX_Min, @dX_Max),
                @dY_Bound = IIF (0 - @dY_Min > @dY_Max, 0 - @dY_Min, @dY_Max),
                @dZ_Bound = @dHeight - @dZ_Min

--  SELECT 6, @dX_Bound AS dX_Bound, @dY_Bound AS dY_Bound, @dZ_Bound AS dZ_Bound

             -- Now that we have the coordinates of the origin, we need to call call_RMTMatrix_Geo one last time

         DELETE dbo.RMTMatrix     WHERE bnMatrix      IN (@twRMTObjectIx, @twRMTObjectIx_)
         DELETE dbo.RMTSubsurface WHERE twRMTObjectIx IN (@twRMTObjectIx)
         
             -- Note that dZ_Min sits at the bottom of the bounding box and is the altitude of the new object's origin
             -- All nodes should be above it (positive) after this call

/*
         INSERT dbo.RMTObject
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
              ( @SBO_CLASS_RMTOBJECT, @twRMTParentIx, 
                @SBO_CLASS_RMTOBJECT, -- @twRMTObjectIx, 
                0, 32, 
                '', 
                0, 0, 0,
                1,
                0, '', '', 
                0, 0, 0, 
                0, 0, 0, 1, 
                1, 1, 1, 
                0, 0, 0, 
                @dX_Bound * 2, @dY_Bound * 2, @dZ_Bound, 
                0, 0, 0, 0
              )

            SET @twRMTObjectIx = SCOPE_IDENTITY ()

           EXEC dbo.call_RMTMatrix_Geo @SBO_CLASS_RMTOBJECT, @twRMTParentIx, @twRMTObjectIx, @dLat_Mid, @dLon_Mid, @dZ_Min

           EXEC dbo.call_RMTMatrix_Relative @SBO_CLASS_RMTOBJECT, @twRMTParentIx, @twRMTObjectIx
*/
         SELECT @dLatitude  = @dLat_Mid,
                @dLongitude = @dLon_Mid,
                @dAltitude  = @dZ_Min,
                @Bound_dX   = @dX_Bound * 2,
                @Bound_dY   = @dY_Bound * 2,
                @Bound_dZ   = @dZ_Bound
  END
GO

/******************************************************************************************************************************/
