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

DROP PROCEDURE IF EXISTS call_RMTMatrix_Rotate;

DELIMITER $$

CREATE PROCEDURE call_RMTMatrix_Rotate
(
   IN bnMatrix_L                   BIGINT,
   IN dX                           DOUBLE,
   IN dY                           DOUBLE,
   IN dZ                           DOUBLE,
   IN dW                           DOUBLE
)
BEGIN
       DECLARE d00 DOUBLE DEFAULT 1 - 2 * dY * dY - 2 * dZ * dZ;
       DECLARE d01 DOUBLE DEFAULT     2 * dX * dY - 2 * dZ * dW;
       DECLARE d02 DOUBLE DEFAULT     2 * dX * dZ + 2 * dY * dW;
       DECLARE d03 DOUBLE DEFAULT                                 0;

       DECLARE d10 DOUBLE DEFAULT     2 * dX * dY + 2 * dZ * dW;
       DECLARE d11 DOUBLE DEFAULT 1 - 2 * dX * dX - 2 * dZ * dZ;
       DECLARE d12 DOUBLE DEFAULT     2 * dY * dZ - 2 * dX * dW;
       DECLARE d13 DOUBLE DEFAULT                                 0;

       DECLARE d20 DOUBLE DEFAULT     2 * dX * dZ - 2 * dY * dW;
       DECLARE d21 DOUBLE DEFAULT     2 * dY * dZ + 2 * dX * dW;
       DECLARE d22 DOUBLE DEFAULT 1 - 2 * dX * dX - 2 * dY * dY;
       DECLARE d23 DOUBLE DEFAULT                                 0;

       DECLARE d30 DOUBLE DEFAULT                                 0;
       DECLARE d31 DOUBLE DEFAULT                                 0;
       DECLARE d32 DOUBLE DEFAULT                                 0;
       DECLARE d33 DOUBLE DEFAULT                                 1;

       DECLARE l00, l01, l02, l03 DOUBLE;
       DECLARE l10, l11, l12, l13 DOUBLE;
       DECLARE l20, l21, l22, l23 DOUBLE;
       DECLARE l30, l31, l32, l33 DOUBLE;

            -- MySQL applies SET assignments left to right, so the old cells are read first

        SELECT ml.d00, ml.d01, ml.d02, ml.d03,
               ml.d10, ml.d11, ml.d12, ml.d13,
               ml.d20, ml.d21, ml.d22, ml.d23,
               ml.d30, ml.d31, ml.d32, ml.d33
          INTO l00, l01, l02, l03,
               l10, l11, l12, l13,
               l20, l21, l22, l23,
               l30, l31, l32, l33
          FROM RMTMatrix AS ml
         WHERE ml.bnMatrix = bnMatrix_L;

        UPDATE RMTMatrix AS ml
           SET ml.d00 = (l00 * d00) + (l01 * d10) + (l02 * d20) + (l03 * d30),
               ml.d01 = (l00 * d01) + (l01 * d11) + (l02 * d21) + (l03 * d31),
               ml.d02 = (l00 * d02) + (l01 * d12) + (l02 * d22) + (l03 * d32),
               ml.d03 = (l00 * d03) + (l01 * d13) + (l02 * d23) + (l03 * d33),

               ml.d10 = (l10 * d00) + (l11 * d10) + (l12 * d20) + (l13 * d30),
               ml.d11 = (l10 * d01) + (l11 * d11) + (l12 * d21) + (l13 * d31),
               ml.d12 = (l10 * d02) + (l11 * d12) + (l12 * d22) + (l13 * d32),
               ml.d13 = (l10 * d03) + (l11 * d13) + (l12 * d23) + (l13 * d33),

               ml.d20 = (l20 * d00) + (l21 * d10) + (l22 * d20) + (l23 * d30),
               ml.d21 = (l20 * d01) + (l21 * d11) + (l22 * d21) + (l23 * d31),
               ml.d22 = (l20 * d02) + (l21 * d12) + (l22 * d22) + (l23 * d32),
               ml.d23 = (l20 * d03) + (l21 * d13) + (l22 * d23) + (l23 * d33),

               ml.d30 = (l30 * d00) + (l31 * d10) + (l32 * d20) + (l33 * d30),
               ml.d31 = (l30 * d01) + (l31 * d11) + (l32 * d21) + (l33 * d31),
               ml.d32 = (l30 * d02) + (l31 * d12) + (l32 * d22) + (l33 * d32),
               ml.d33 = (l30 * d03) + (l31 * d13) + (l32 * d23) + (l33 * d33)

         WHERE ml.bnMatrix = bnMatrix_L;
END$$
  
DELIMITER ;

/* ************************************************************************************************************************** */
