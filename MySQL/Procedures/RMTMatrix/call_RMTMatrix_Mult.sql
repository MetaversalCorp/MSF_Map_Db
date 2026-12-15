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

DROP PROCEDURE IF EXISTS call_RMTMatrix_Mult;

DELIMITER $$

CREATE PROCEDURE call_RMTMatrix_Mult
(
   IN    bnMatrix_R                    BIGINT,
   IN    bnMatrix_L                    BIGINT
)
BEGIN
       DECLARE r00, r01, r02, r03 DOUBLE;
       DECLARE r10, r11, r12, r13 DOUBLE;
       DECLARE r20, r21, r22, r23 DOUBLE;
       DECLARE r30, r31, r32, r33 DOUBLE;

            -- MySQL applies SET assignments left to right, so the old cells are read first

        SELECT mr.d00, mr.d01, mr.d02, mr.d03,
               mr.d10, mr.d11, mr.d12, mr.d13,
               mr.d20, mr.d21, mr.d22, mr.d23,
               mr.d30, mr.d31, mr.d32, mr.d33
          INTO r00, r01, r02, r03,
               r10, r11, r12, r13,
               r20, r21, r22, r23,
               r30, r31, r32, r33
          FROM RMTMatrix AS mr
         WHERE mr.bnMatrix = bnMatrix_R;

        UPDATE RMTMatrix AS mr
          JOIN RMTMatrix AS ml ON ml.bnMatrix = bnMatrix_L
           SET mr.d00 = (ml.d00 * r00) + (ml.d01 * r10) + (ml.d02 * r20) + (ml.d03 * r30),
               mr.d01 = (ml.d00 * r01) + (ml.d01 * r11) + (ml.d02 * r21) + (ml.d03 * r31),
               mr.d02 = (ml.d00 * r02) + (ml.d01 * r12) + (ml.d02 * r22) + (ml.d03 * r32),
               mr.d03 = (ml.d00 * r03) + (ml.d01 * r13) + (ml.d02 * r23) + (ml.d03 * r33),

               mr.d10 = (ml.d10 * r00) + (ml.d11 * r10) + (ml.d12 * r20) + (ml.d13 * r30),
               mr.d11 = (ml.d10 * r01) + (ml.d11 * r11) + (ml.d12 * r21) + (ml.d13 * r31),
               mr.d12 = (ml.d10 * r02) + (ml.d11 * r12) + (ml.d12 * r22) + (ml.d13 * r32),
               mr.d13 = (ml.d10 * r03) + (ml.d11 * r13) + (ml.d12 * r23) + (ml.d13 * r33),

               mr.d20 = (ml.d20 * r00) + (ml.d21 * r10) + (ml.d22 * r20) + (ml.d23 * r30),
               mr.d21 = (ml.d20 * r01) + (ml.d21 * r11) + (ml.d22 * r21) + (ml.d23 * r31),
               mr.d22 = (ml.d20 * r02) + (ml.d21 * r12) + (ml.d22 * r22) + (ml.d23 * r32),
               mr.d23 = (ml.d20 * r03) + (ml.d21 * r13) + (ml.d22 * r23) + (ml.d23 * r33),

               mr.d30 = (ml.d30 * r00) + (ml.d31 * r10) + (ml.d32 * r20) + (ml.d33 * r30),
               mr.d31 = (ml.d30 * r01) + (ml.d31 * r11) + (ml.d32 * r21) + (ml.d33 * r31),
               mr.d32 = (ml.d30 * r02) + (ml.d31 * r12) + (ml.d32 * r22) + (ml.d33 * r32),
               mr.d33 = (ml.d30 * r03) + (ml.d31 * r13) + (ml.d32 * r23) + (ml.d33 * r33)

         WHERE mr.bnMatrix = bnMatrix_R;
END$$
  
DELIMITER ;

/* ************************************************************************************************************************** */
