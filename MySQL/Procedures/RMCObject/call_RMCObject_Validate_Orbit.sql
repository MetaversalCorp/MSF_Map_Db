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

DROP PROCEDURE IF EXISTS call_RMCObject_Validate_Orbit;

DELIMITER $$

CREATE PROCEDURE call_RMCObject_Validate_Orbit
(
   IN    ObjectHead_Parent_wClass      SMALLINT,
   IN    ObjectHead_Parent_twObjectIx  BIGINT,
   IN    twRMCObjectIx                 BIGINT,
   IN    Orbit_dttxPeriod              BIGINT,
   IN    Orbit_dttxOrigin              BIGINT,
   IN    Orbit_dA                      DOUBLE,
   IN    Orbit_dB                      DOUBLE,
   IN    Orbit_Precession_dX           DOUBLE,
   IN    Orbit_Precession_dY           DOUBLE,
   IN    Orbit_Precession_dZ           DOUBLE,
   IN    Orbit_Axis_dX                 DOUBLE,
   IN    Orbit_Axis_dY                 DOUBLE,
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
            IF Orbit_dttxPeriod IS NULL
          THEN
                   CALL call_Error (21, 'Orbit_dttxPeriod is NULL', nError);
        ELSEIF Orbit_dttxPeriod = 0
          THEN
                   CALL call_Error (21, 'Orbit_dttxPeriod is invalid', nError);
        END IF ;

            IF Orbit_dttxOrigin IS NULL
          THEN
                   CALL call_Error (21, 'Orbit_dttxOrigin is NULL', nError);
        ELSEIF Orbit_dttxOrigin NOT BETWEEN 0 AND ABS (Orbit_dttxPeriod)
          THEN
                   CALL call_Error (21, 'Orbit_dttxOrigin is invalid', nError);
        END IF ;

            IF Orbit_dA IS NULL OR Orbit_dA <> Orbit_dA
          THEN
                   CALL call_Error (21, 'Orbit_dA is NULL or NaN', nError);
        ELSEIF Orbit_dA <= 0
          THEN
                   CALL call_Error (21, 'Orbit_dA is invalid', nError);
        END IF ;

            IF Orbit_dB IS NULL OR Orbit_dB <> Orbit_dB
          THEN
                   CALL call_Error (21, 'Orbit_dB is NULL or NaN', nError);
        ELSEIF Orbit_dB <= 0
          THEN
                   CALL call_Error (21, 'Orbit_dB is invalid', nError);
        END IF ;

            IF Orbit_Precession_dX IS NULL OR Orbit_Precession_dX <> Orbit_Precession_dX
          THEN
                   CALL call_Error (21, 'Orbit_Precession_dX is NULL or NaN', nError);
        END IF ;

            IF Orbit_Precession_dY IS NULL OR Orbit_Precession_dY <> Orbit_Precession_dY
          THEN
                   CALL call_Error (21, 'Orbit_Precession_dY is NULL or NaN', nError);
        END IF ;

            IF Orbit_Precession_dZ IS NULL OR Orbit_Precession_dZ <> Orbit_Precession_dZ
          THEN
                   CALL call_Error (21, 'Orbit_Precession_dZ is NULL or NaN', nError);
        END IF ;

            IF Orbit_Axis_dX IS NULL OR Orbit_Axis_dX <> Orbit_Axis_dX
          THEN
                   CALL call_Error (21, 'Orbit_Axis_dX is NULL or NaN', nError);
        END IF ;

            IF Orbit_Axis_dY IS NULL OR Orbit_Axis_dY <> Orbit_Axis_dY
          THEN
                   CALL call_Error (21, 'Orbit_Axis_dY is NULL or NaN', nError);
        END IF ;

            -- The axis is a unit vector whose z is implied, so x and y can't reach past the unit circle.
            IF nError = 0  AND  Orbit_Axis_dX * Orbit_Axis_dX + Orbit_Axis_dY * Orbit_Axis_dY > 1
          THEN
                   CALL call_Error (21, 'Orbit_Axis is invalid', nError);
        END IF ;
END$$
  
DELIMITER ;

/* ************************************************************************************************************************** */
