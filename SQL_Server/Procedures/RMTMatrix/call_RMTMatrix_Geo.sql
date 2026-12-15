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
   @twRMTObjectIx                BIGINT,
   @dLatitude                    FLOAT (53),
   @dLongitude                   FLOAT (53),
   @dRadius                      FLOAT (53)
)
AS
BEGIN
           SET NOCOUNT ON

       DECLARE @RMTMATRIX_COORD_GEO                       INT = 3

       DECLARE @nResult INT = 0

            -- right handed (counter-clockwise rotation), Z up
            -- planet: +Z is the north pole, latitude 0 / longitude 0 lies on +X, latitude 0 / longitude 90 E lies on +Y
            -- local:  +X east, +Y north, +Z up (away from the planet's center)

       DECLARE @dLat    FLOAT (53) = RADIANS (@dLatitude ),
               @dLon    FLOAT (53) = RADIANS (@dLongitude),
               @dRad    FLOAT (53) =          @dRadius,
               @dOI     FLOAT (53) = 1

       DECLARE @dCLat   FLOAT (53) = COS (@dLat),
               @dSLat   FLOAT (53) = SIN (@dLat),
               @dCLon   FLOAT (53) = COS (@dLon),
               @dSLon   FLOAT (53) = SIN (@dLon)

            IF @dRad < 0
         BEGIN
               SET @dRad *= -1
               SET @dOI  *= -1
           END

            -- MXform_Identity     (MXform);
            -- MXform_Translate    (MXform, dRad * dCLat * dCLon, dRad * dCLat * dSLon, dRad * dSLat);
            -- MXform_Rotate_Z     (MXform, dLon);                                                              -- +x axis aligns with longitude
            -- MXform_Rotate_Y     (MXform, -dLat);                                                             -- +x axis aligns with latitude
            -- MXform_Axes         (MXform);                                                                    -- local x, y, z (east, north, up) align with +y, +z, +x
            -- MXform_Rotate_Y     (MXform, 90 -/+ 90);                                                         -- inside or outside (direction depends on dOI)

            -- Matrix multiplication progresses left to right

            -- [ 1   0   0   X ]     [ dCLon  -dSLon   0   0 ]     [  dCLat   0   -dSLat   0 ]     [ 0   0   1   0 ]     [ dOI   0   0     0 ]
            -- [ 0   1   0   Y ]  X  [ dSLon   dCLon   0   0 ]  X  [  0       1    0       0 ]  X  [ 1   0   0   0 ]  X  [ 0     1   0     0 ]
            -- [ 0   0   1   Z ]     [ 0       0       1   0 ]     [  dSLat   0    dCLat   0 ]     [ 0   1   0   0 ]     [ 0     0   dOI   0 ]
            -- [ 0   0   0   1 ]     [ 0       0       0   1 ]     [  0       0    0       1 ]     [ 0   0   0   1 ]     [ 0     0   0     1 ]

        INSERT dbo.RMTSubsurface
               (  twRMTObjectIx, tnGeometry,            dA,         dB,          dC      )
        VALUES ( @twRMTObjectIx, @RMTMATRIX_COORD_GEO, @dLatitude, @dLongitude, @dRadius )

        INSERT dbo.RMTMatrix
               ( bnMatrix,

                 d00,                 d01,                           d02,                   d03,
                 d10,                 d11,                           d12,                   d13,
                 d20,                 d21,                           d22,                   d23,
                 d30,                 d31,                           d32,                   d33
               )
        VALUES ( @twRMTObjectIx,

                 @dOI * -@dSLon ,     -@dSLat * @dCLon ,     @dOI * @dCLat * @dCLon ,     @dRad * @dCLat * @dCLon ,
                 @dOI *  @dCLon ,     -@dSLat * @dSLon ,     @dOI * @dCLat * @dSLon ,     @dRad * @dCLat * @dSLon ,
                         0      ,      @dCLat          ,     @dOI * @dSLat          ,     @dRad * @dSLat          ,
                         0      ,       0              ,            0               ,     1
               )

        INSERT dbo.RMTMatrix
               ( bnMatrix           )
        VALUES ( 0 - @twRMTObjectIx )

          EXEC @nResult = dbo.call_RMTMatrix_Inverse @twRMTObjectIx

        RETURN @nResult
  END
GO

/******************************************************************************************************************************/
