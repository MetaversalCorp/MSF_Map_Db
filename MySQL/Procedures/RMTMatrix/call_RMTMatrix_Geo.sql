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

DROP PROCEDURE IF EXISTS call_RMTMatrix_Geo;

DELIMITER $$

CREATE PROCEDURE call_RMTMatrix_Geo
(
   IN    ObjectHead_Parent_wClass      SMALLINT,
   IN    ObjectHead_Parent_twObjectIx  BIGINT,
   IN    twRMTObjectIx                 BIGINT,
   IN    dLatitude                     DOUBLE,
   IN    dLongitude                    DOUBLE,
   IN    dAltitude                     DOUBLE,
   OUT   nResult                       INT
)
BEGIN
       DECLARE SBO_CLASS_RMTOBJECT                       INT DEFAULT 72;
       DECLARE RMTMATRIX_COORD_GEO                       INT DEFAULT 3;

            -- right handed (counter-clockwise rotation), Z up
            -- mantle: +Z is the north pole, latitude 0 / longitude 0 lies on +X, latitude 0 / longitude 90 E lies on +Y
            -- local:  +X east, +Y north, +Z up (the ellipsoid's outward normal)

            -- The latitude and longitude are geodetic: those of the ellipsoid's normal.  The altitude runs out along the
            -- normal, negative below the surface.  The ellipsoid is the Geo mantle's (call_RMTObject_Mantle_Geo); with no
            -- radii the place measures from the mantle's centre.

       DECLARE dRadius_X DOUBLE DEFAULT 0;
       DECLARE dRadius_Y DOUBLE DEFAULT 0;
       DECLARE dRadius_Z DOUBLE DEFAULT 0;

       DECLARE dLat    DOUBLE DEFAULT RADIANS (dLatitude);
       DECLARE dLon    DOUBLE DEFAULT RADIANS (dLongitude);
       DECLARE dAlt    DOUBLE DEFAULT dAltitude;

       DECLARE dCLat   DOUBLE DEFAULT COS (dLat);
       DECLARE dSLat   DOUBLE DEFAULT SIN (dLat);
       DECLARE dCLon   DOUBLE DEFAULT COS (dLon);
       DECLARE dSLon   DOUBLE DEFAULT SIN (dLon);

       DECLARE dNX     DOUBLE DEFAULT dCLat * dCLon;
       DECLARE dNY     DOUBLE DEFAULT dCLat * dSLon;
       DECLARE dNZ     DOUBLE DEFAULT dSLat;
       DECLARE dA2     DOUBLE;
       DECLARE dB2     DOUBLE;
       DECLARE dC2     DOUBLE;
       DECLARE dD      DOUBLE;
       DECLARE dK      DOUBLE;
       DECLARE dX      DOUBLE;
       DECLARE dY      DOUBLE;
       DECLARE dZ      DOUBLE;

            IF ObjectHead_Parent_wClass = SBO_CLASS_RMTOBJECT
          THEN
                   CALL call_RMTObject_Mantle_Geo (ObjectHead_Parent_twObjectIx, dRadius_X, dRadius_Y, dRadius_Z);
        END IF ;

            -- The normal n, and the surface point it leaves from: (a^2 nx, b^2 ny, c^2 nz) / sqrt (a^2 nx^2 + b^2 ny^2 + c^2 nz^2)

           SET dA2 = dRadius_X * dRadius_X;
           SET dB2 = dRadius_Y * dRadius_Y;
           SET dC2 = dRadius_Z * dRadius_Z;

           SET dD  = SQRT ((dA2 * dNX * dNX) + (dB2 * dNY * dNY) + (dC2 * dNZ * dNZ));

           SET dK  = IF (dD > 0, 1 / dD, 0);

           SET dX  = (dA2 * dNX * dK) + (dAlt * dNX);
           SET dY  = (dB2 * dNY * dK) + (dAlt * dNY);
           SET dZ  = (dC2 * dNZ * dK) + (dAlt * dNZ);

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

           SET nResult = 0;

        INSERT INTO RMTSubsurface
               ( twRMTObjectIx, tnGeometry,          dA,        dB,         dC        )
        VALUES ( twRMTObjectIx, RMTMATRIX_COORD_GEO, dLatitude, dLongitude, dAltitude );

        INSERT INTO RMTMatrix
               ( bnMatrix,

                 d00,                 d01,                           d02,                   d03,
                 d10,                 d11,                           d12,                   d13,
                 d20,                 d21,                           d22,                   d23,
                 d30,                 d31,                           d32,                   d33
               )
        VALUES ( twRMTObjectIx,

                 -dSLon ,            -dSLat * dCLon ,             dCLat * dCLon ,      dX ,
                  dCLon ,            -dSLat * dSLon ,             dCLat * dSLon ,      dY ,
                  0     ,             dCLat         ,             dSLat         ,      dZ ,
                  0     ,             0             ,             0             ,      1
               );

        INSERT INTO RMTMatrix
               ( bnMatrix          )
        VALUES ( 0 - twRMTObjectIx );

          CALL call_RMTMatrix_Inverse (twRMTObjectIx, nResult);
END$$

DELIMITER ;

/* ************************************************************************************************************************** */
