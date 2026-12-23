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

DROP PROCEDURE IF EXISTS call_RMCObject_Validate_Ring;

DELIMITER $$

CREATE PROCEDURE call_RMCObject_Validate_Ring
(
   IN    ObjectHead_Parent_wClass      SMALLINT,
   IN    ObjectHead_Parent_twObjectIx  BIGINT,
   IN    twRMCObjectIx                 BIGINT,
   IN    Ring_dInner                   DOUBLE,
   IN    Ring_dOuter                   DOUBLE,
   INOUT nError                        INT
)
BEGIN
            -- A ring is a debris body whose subtype is ring.
            IF IsRing_C (twRMCObjectIx) = 0
          THEN
                   CALL call_Error (21, 'The object isn''t a ring', nError);
        END IF ;

            IF Ring_dInner IS NULL OR Ring_dInner <> Ring_dInner
          THEN
                   CALL call_Error (21, 'Ring_dInner is NULL or NaN', nError);
        ELSEIF Ring_dInner <= 0
          THEN
                   CALL call_Error (21, 'Ring_dInner is invalid', nError);
        END IF ;

            IF Ring_dOuter IS NULL OR Ring_dOuter <> Ring_dOuter
          THEN
                   CALL call_Error (21, 'Ring_dOuter is NULL or NaN', nError);
        ELSEIF Ring_dOuter <= Ring_dInner
          THEN
                   CALL call_Error (21, 'Ring_dOuter is invalid', nError);
        END IF ;
END$$
  
DELIMITER ;

/* ************************************************************************************************************************** */
