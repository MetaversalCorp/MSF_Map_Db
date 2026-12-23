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

DROP PROCEDURE IF EXISTS call_RMCObject_Validate_Spin;

DELIMITER $$

CREATE PROCEDURE call_RMCObject_Validate_Spin
(
   IN    ObjectHead_Parent_wClass      SMALLINT,
   IN    ObjectHead_Parent_twObjectIx  BIGINT,
   IN    twRMCObjectIx                 BIGINT,
   IN    Spin_dttxPeriod               BIGINT,
   IN    Spin_dttxOrigin               BIGINT,
   IN    Transform_Position_dX         DOUBLE,
   IN    Transform_Position_dY         DOUBLE,
   IN    Transform_Position_dZ         DOUBLE,
   INOUT nError                        INT
)
BEGIN
            -- A ring is placed only by set_RMCObject_Ring, any other body only by set_RMCObject_Precession.
            IF IsRing_C (twRMCObjectIx) = 1
          THEN
                   CALL call_Error (21, 'A ring''s placement is set by set_RMCObject_Ring', nError);
        ELSEIF IsBody_C (twRMCObjectIx) = 1
          THEN
                   CALL call_Error (21, 'A body''s placement is set by set_RMCObject_Precession', nError);
        END IF ;

            -- a negative period turns the other way (retrograde)
            IF Spin_dttxPeriod IS NULL
          THEN
                   CALL call_Error (21, 'Spin_dttxPeriod is NULL', nError);
        ELSEIF Spin_dttxPeriod = 0
          THEN
                   CALL call_Error (21, 'Spin_dttxPeriod is invalid', nError);
        END IF ;

            IF Spin_dttxOrigin IS NULL
          THEN
                   CALL call_Error (21, 'Spin_dttxOrigin is NULL', nError);
        ELSEIF Spin_dttxOrigin NOT BETWEEN 0 AND ABS (Spin_dttxPeriod)
          THEN
                   CALL call_Error (21, 'Spin_dttxOrigin is invalid', nError);
        END IF ;

            IF Transform_Position_dX IS NULL OR Transform_Position_dX <> Transform_Position_dX
          THEN
                   CALL call_Error (21, 'Transform_Position_dX is NULL or NaN', nError);
        END IF ;

            IF Transform_Position_dY IS NULL OR Transform_Position_dY <> Transform_Position_dY
          THEN
                   CALL call_Error (21, 'Transform_Position_dY is NULL or NaN', nError);
        END IF ;

            IF Transform_Position_dZ IS NULL OR Transform_Position_dZ <> Transform_Position_dZ
          THEN
                   CALL call_Error (21, 'Transform_Position_dZ is NULL or NaN', nError);
        END IF ;
END$$
  
DELIMITER ;

/* ************************************************************************************************************************** */
