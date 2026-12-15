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

DROP PROCEDURE IF EXISTS call_RMTMatrix_Cyl;

DELIMITER $$

CREATE PROCEDURE call_RMTMatrix_Cyl
(
   IN    twRMTObjectIx                 BIGINT,
   IN    dTheta                        DOUBLE,
   IN    dHeight                       DOUBLE,
   IN    dRadius                       DOUBLE,
   OUT   nResult                       INT
)
BEGIN
       DECLARE RMTMATRIX_COORD_CYL                       INT DEFAULT 2;

            -- right handed (counter-clockwise rotation), Z up
            -- cylinder: the axis is +Z, theta == 0 degrees lies on +X, theta == 90 degrees lies on +Y
            -- local:    +X along theta, +Y along the axis, +Z away from the axis
         
            -- this is a special case of the geographic coordiate system with latitude = 0

       DECLARE dThe    DOUBLE DEFAULT RADIANS (dTheta);
       DECLARE dRad    DOUBLE DEFAULT          dRadius;
       DECLARE dOI     DOUBLE DEFAULT 1;

       DECLARE dCThe DOUBLE DEFAULT COS (dThe);
       DECLARE dSThe DOUBLE DEFAULT SIN (dThe);

            IF dRad < 0
          THEN
                    SET dRad = dRad * -1;
                    SET dOI = dOI * -1;
        END IF ;

            -- MXform_Identity     (MXform);
            -- MXform_Translate    (MXform, dRad * dCThe, dRad * dSThe, dHeight);
            -- MXform_Rotate_Z     (MXform, dThe);                                                              -- +x axis aligns with theta
            -- MXform_Axes         (MXform);                                                                    -- local x, y, z (along theta, along the axis, outward) align with +y, +z, +x
            -- MXform_Rotate_Y     (MXform, 90 -/+ 90);                                                         -- inside or outside (direction depends on dOI)
         
            -- Matrix multiplication progresses left to right
         
            -- [ 1   0   0   X ]     [ dCThe  -dSThe   0   0 ]     [ 0   0   1   0 ]     [ dOI   0   0     0 ]
            -- [ 0   1   0   Y ]  X  [ dSThe   dCThe   0   0 ]  X  [ 1   0   0   0 ]  X  [ 0     1   0     0 ]
            -- [ 0   0   1   Z ]     [ 0       0       1   0 ]     [ 0   1   0   0 ]     [ 0     0   dOI   0 ]
            -- [ 0   0   0   1 ]     [ 0       0       0   1 ]     [ 0   0   0   1 ]     [ 0     0   0     1 ]

           SET nResult = 0;

        INSERT INTO RMTSubsurface
               ( twRMTObjectIx, tnGeometry,          dA,     dB,      dC      )
        VALUES ( twRMTObjectIx, RMTMATRIX_COORD_CYL, dTheta, dHeight, dRadius );

        INSERT INTO RMTMatrix
               ( bnMatrix,

                 d00,                 d01,                d02,     d03,
                 d10,                 d11,                d12,     d13,
                 d20,                 d21,                d22,     d23,
                 d30,                 d31,                d32,     d33
               )
        VALUES ( twRMTObjectIx,

                 dOI * -dSThe ,     0 ,     dOI * dCThe ,     dRad * dCThe ,
                 dOI *  dCThe ,     0 ,     dOI * dSThe ,     dRad * dSThe ,
                        0     ,     1 ,            0     ,     dHeight      ,
                        0     ,     0 ,            0     ,     1             
               );

        INSERT INTO RMTMatrix
               ( bnMatrix           )
        VALUES ( 0 - twRMTObjectIx );

          CALL call_RMTMatrix_Inverse (twRMTObjectIx, nResult);
END$$
  
DELIMITER ;

/* ************************************************************************************************************************** */
