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

DROP PROCEDURE IF EXISTS call_RMCObject_Validate_Placement;

DELIMITER $$

CREATE PROCEDURE call_RMCObject_Validate_Placement
(
   IN    Type_bType                    TINYINT UNSIGNED,
   IN    Type_bSubtype                 TINYINT UNSIGNED,
   IN    Transform_Position_dX         DOUBLE,
   IN    Transform_Position_dY         DOUBLE,
   IN    Transform_Position_dZ         DOUBLE,
   IN    Orbit_Spin_dttxPeriod         BIGINT,
   IN    Orbit_Spin_dA                 DOUBLE,
   IN    Orbit_Spin_dB                 DOUBLE,
   IN    Properties_fBrightness        FLOAT,
   IN    Properties_fReflectivity      FLOAT,
   INOUT nError                        INT
)
BEGIN
       DECLARE MVO_RMCOBJECT_TYPE_STAR                    INT DEFAULT 10;
       DECLARE MVO_RMCOBJECT_TYPE_PLANET                  INT DEFAULT 12;
       DECLARE MVO_RMCOBJECT_TYPE_MOON                    INT DEFAULT 14;
       DECLARE MVO_RMCOBJECT_TYPE_DEBRIS                  INT DEFAULT 16;
       DECLARE MVO_RMCOBJECT_TYPE_SATELLITE               INT DEFAULT 18;
       DECLARE MVO_RMCOBJECT_SUBTYPE_DEBRIS_RING          INT DEFAULT 1;

            -- A new object's placement columns must hold one of the five forms, the one set_RMCObject_Ring, _Precession,
            -- _Orbit, _Spin or _Position would write. Its type and subtype decide which. The columns' own values were
            -- checked by call_RMCObject_Validate_Transform and call_RMCObject_Validate_Orbit_Spin.
            IF nError = 0
          THEN
                    IF Type_bType = MVO_RMCOBJECT_TYPE_DEBRIS  AND  Type_bSubtype = MVO_RMCOBJECT_SUBTYPE_DEBRIS_RING
                  THEN
                         IF Orbit_Spin_dttxPeriod <> 0  OR  Transform_Position_dX <> 0  OR  Transform_Position_dY <> 0  OR  Transform_Position_dZ <> 0
                       THEN
                            CALL call_Error (21, 'A ring has no orbit, spin or position', nError);
                     ELSEIF Orbit_Spin_dB <= 0  OR  Orbit_Spin_dA <= Orbit_Spin_dB
                       THEN
                            CALL call_Error (21, 'A ring needs 0 < Orbit_Spin_dB < Orbit_Spin_dA', nError);
                     END IF ;
                ELSEIF Type_bType IN (MVO_RMCOBJECT_TYPE_STAR, MVO_RMCOBJECT_TYPE_PLANET, MVO_RMCOBJECT_TYPE_MOON, MVO_RMCOBJECT_TYPE_DEBRIS, MVO_RMCOBJECT_TYPE_SATELLITE)
                  THEN
                         IF Orbit_Spin_dttxPeriod <> 0  OR  Orbit_Spin_dA <> 0  OR  Orbit_Spin_dB <> 0
                       THEN
                            CALL call_Error (21, 'A body has no orbit or spin', nError);
                     END IF ;
                ELSEIF Orbit_Spin_dttxPeriod <> 0  AND  Orbit_Spin_dA > 0  AND  Orbit_Spin_dB > 0
                  THEN
                         -- The axis is a unit vector whose z is implied, so x and y can't reach past the unit circle.
                         IF Properties_fBrightness * Properties_fBrightness + Properties_fReflectivity * Properties_fReflectivity > 1
                       THEN
                            CALL call_Error (21, 'An orbit''s axis (Properties_fBrightness, Properties_fReflectivity) is invalid', nError);
                     END IF ;
                ELSEIF Orbit_Spin_dttxPeriod <> 0
                  THEN
                         IF Orbit_Spin_dA <> 0  OR  Orbit_Spin_dB <> 0
                       THEN
                            CALL call_Error (21, 'An orbit needs Orbit_Spin_dA and Orbit_Spin_dB, a spin neither', nError);
                     END IF ;
                ELSEIF Orbit_Spin_dA <> 0  OR  Orbit_Spin_dB <> 0
                  THEN
                       CALL call_Error (21, 'A position has no Orbit_Spin_dA or Orbit_Spin_dB', nError);
                END IF ;
        END IF ;
END$$
  
DELIMITER ;

/* ************************************************************************************************************************** */
