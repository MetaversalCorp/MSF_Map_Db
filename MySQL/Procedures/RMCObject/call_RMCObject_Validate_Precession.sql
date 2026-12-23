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

DROP PROCEDURE IF EXISTS call_RMCObject_Validate_Precession;

DELIMITER $$

CREATE PROCEDURE call_RMCObject_Validate_Precession
(
   IN    ObjectHead_Parent_wClass      SMALLINT,
   IN    ObjectHead_Parent_twObjectIx  BIGINT,
   IN    twRMCObjectIx                 BIGINT,
   IN    Precession_dX                 DOUBLE,
   IN    Precession_dY                 DOUBLE,
   IN    Precession_dZ                 DOUBLE,
   INOUT nError                        INT
)
BEGIN
            -- A ring is placed only by set_RMCObject_Ring.
            IF IsRing_C (twRMCObjectIx) = 1
          THEN
                   CALL call_Error (21, 'A ring''s placement is set by set_RMCObject_Ring', nError);
        ELSEIF IsBody_C (twRMCObjectIx) = 0
          THEN
                   CALL call_Error (21, 'The object isn''t a body', nError);
        END IF ;

            IF Precession_dX IS NULL OR Precession_dX <> Precession_dX
          THEN
                   CALL call_Error (21, 'Precession_dX is NULL or NaN', nError);
        END IF ;

            IF Precession_dY IS NULL OR Precession_dY <> Precession_dY
          THEN
                   CALL call_Error (21, 'Precession_dY is NULL or NaN', nError);
        END IF ;

            IF Precession_dZ IS NULL OR Precession_dZ <> Precession_dZ
          THEN
                   CALL call_Error (21, 'Precession_dZ is NULL or NaN', nError);
        END IF ;
END$$
  
DELIMITER ;

/* ************************************************************************************************************************** */
