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

DROP PROCEDURE IF EXISTS dbo.call_RMTMatrix_Geo
GO

CREATE PROCEDURE dbo.call_RMTMatrix_Geo
(
   @ObjectHead_Parent_wClass     SMALLINT,
   @ObjectHead_Parent_twObjectIx BIGINT,
   @twRMTObjectIx                BIGINT,
   @dLatitude                    FLOAT (53),
   @dLongitude                   FLOAT (53),
   @dAltitude                    FLOAT (53)
)
AS
BEGIN
           SET NOCOUNT ON

       DECLARE @SBO_CLASS_RMTOBJECT                       INT = 72
       DECLARE @RMTMATRIX_COORD_GEO                       INT = 3

       DECLARE @nResult INT = 0

            -- right handed (counter-clockwise rotation), Z up
            -- mantle: +Z is the north pole, latitude 0 / longitude 0 lies on +X, latitude 0 / longitude 90 E lies on +Y
            -- local:  +X east, +Y north, +Z up (the ellipsoid's outward normal)

            -- The latitude and longitude are geodetic: those of the ellipsoid's normal.  The altitude runs out along the
            -- normal, negative below the surface.  The ellipsoid is the Geo mantle's (call_RMTObject_Mantle_Geo); with no
            -- radii the place measures from the mantle's centre.

       DECLARE @dRadius_X FLOAT (53) = 0,
               @dRadius_Y FLOAT (53) = 0,
               @dRadius_Z FLOAT (53) = 0

            IF @ObjectHead_Parent_wClass = @SBO_CLASS_RMTOBJECT
               EXEC dbo.call_RMTObject_Mantle_Geo @ObjectHead_Parent_twObjectIx, @dRadius_X OUTPUT, @dRadius_Y OUTPUT, @dRadius_Z OUTPUT

       DECLARE @dLat    FLOAT (53) = RADIANS (@dLatitude ),
               @dLon    FLOAT (53) = RADIANS (@dLongitude),
               @dAlt    FLOAT (53) =          @dAltitude

       DECLARE @dCLat   FLOAT (53) = COS (@dLat),
               @dSLat   FLOAT (53) = SIN (@dLat),
               @dCLon   FLOAT (53) = COS (@dLon),
               @dSLon   FLOAT (53) = SIN (@dLon)

            -- The normal n, and the surface point it leaves from: (a^2 nx, b^2 ny, c^2 nz) / sqrt (a^2 nx^2 + b^2 ny^2 + c^2 nz^2)

       DECLARE @dNX     FLOAT (53) = @dCLat * @dCLon,
               @dNY     FLOAT (53) = @dCLat * @dSLon,
               @dNZ     FLOAT (53) = @dSLat,
               @dA2     FLOAT (53) = @dRadius_X * @dRadius_X,
               @dB2     FLOAT (53) = @dRadius_Y * @dRadius_Y,
               @dC2     FLOAT (53) = @dRadius_Z * @dRadius_Z

       DECLARE @dD      FLOAT (53) = SQRT ((@dA2 * @dNX * @dNX) + (@dB2 * @dNY * @dNY) + (@dC2 * @dNZ * @dNZ))

       DECLARE @dK      FLOAT (53) = IIF (@dD > 0, 1 / @dD, 0)

       DECLARE @dX      FLOAT (53) = (@dA2 * @dNX * @dK) + (@dAlt * @dNX),
               @dY      FLOAT (53) = (@dB2 * @dNY * @dK) + (@dAlt * @dNY),
               @dZ      FLOAT (53) = (@dC2 * @dNZ * @dK) + (@dAlt * @dNZ)

            -- MXform_Identity     (MXform);
            -- MXform_Translate    (MXform, dX, dY, dZ);
            -- MXform_Rotate_Z     (MXform, dLon);                                                              -- +x axis aligns with longitude
            -- MXform_Rotate_Y     (MXform, -dLat);                                                             -- +x axis aligns with latitude
            -- MXform_Axes         (MXform);                                                                    -- local x, y, z (east, north, up) align with +y, +z, +x

            -- Matrix multiplication progresses left to right

            -- [ 1   0   0   X ]     [ dCLon  -dSLon   0   0 ]     [  dCLat   0   -dSLat   0 ]     [ 0   0   1   0 ]
            -- [ 0   1   0   Y ]  X  [ dSLon   dCLon   0   0 ]  X  [  0       1    0       0 ]  X  [ 1   0   0   0 ]
            -- [ 0   0   1   Z ]     [ 0       0       1   0 ]     [  dSLat   0    dCLat   0 ]     [ 0   1   0   0 ]
            -- [ 0   0   0   1 ]     [ 0       0       0   1 ]     [  0       0    0       1 ]     [ 0   0   0   1 ]

        INSERT dbo.RMTSubsurface
               (  twRMTObjectIx, tnGeometry,            dA,         dB,          dC        )
        VALUES ( @twRMTObjectIx, @RMTMATRIX_COORD_GEO, @dLatitude, @dLongitude, @dAltitude )

        INSERT dbo.RMTMatrix
               ( bnMatrix,

                 d00,                 d01,                           d02,                   d03,
                 d10,                 d11,                           d12,                   d13,
                 d20,                 d21,                           d22,                   d23,
                 d30,                 d31,                           d32,                   d33
               )
        VALUES ( @twRMTObjectIx,

                 -@dSLon ,            -@dSLat * @dCLon ,             @dCLat * @dCLon ,      @dX ,
                  @dCLon ,            -@dSLat * @dSLon ,             @dCLat * @dSLon ,      @dY ,
                  0      ,             @dCLat          ,             @dSLat          ,      @dZ ,
                  0      ,             0               ,             0               ,      1
               )

        INSERT dbo.RMTMatrix
               ( bnMatrix           )
        VALUES ( 0 - @twRMTObjectIx )

          EXEC @nResult = dbo.call_RMTMatrix_Inverse @twRMTObjectIx

        RETURN @nResult
  END
GO

/******************************************************************************************************************************/
