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

DROP PROCEDURE IF EXISTS call_RMCObject_Event_Properties;

DELIMITER $$

CREATE PROCEDURE call_RMCObject_Event_Properties
(
   IN    twRMCObjectIx                 BIGINT,
   IN    Properties_fMass              FLOAT,
   IN    Properties_fGravity           FLOAT,
   IN    Properties_fColor             FLOAT,
   IN    Properties_fBrightness        FLOAT,
   IN    Properties_fReflectivity      FLOAT,
   OUT   bError                        INT
)
BEGIN
       DECLARE SBO_CLASS_NULL                             INT DEFAULT 0;
       DECLARE SBO_CLASS_RMCOBJECT                        INT DEFAULT 71;
       DECLARE SUBSCRIBE_REFRESH_EVENT_EX_FLAG_PARTIAL    INT DEFAULT 0x10;

       DECLARE twEventIz BIGINT;

          CALL call_RMCObject_Event (twRMCObjectIx, twEventIz, bError);
            IF bError = 0
          THEN
                 -- fBrightness and fReflectivity hold an orbit's axis, which only set_RMCObject_Orbit changes.
                 UPDATE RMCObject AS o
                    SET o.Properties_fMass         = Properties_fMass,
                        o.Properties_fGravity      = Properties_fGravity,
                        o.Properties_fColor        = Properties_fColor,
                        o.Properties_fBrightness   = IF (o.Orbit_Spin_dttxPeriod <> 0  AND  o.Orbit_Spin_dA > 0  AND  o.Orbit_Spin_dB > 0, o.Properties_fBrightness,   Properties_fBrightness),
                        o.Properties_fReflectivity = IF (o.Orbit_Spin_dttxPeriod <> 0  AND  o.Orbit_Spin_dA > 0  AND  o.Orbit_Spin_dB > 0, o.Properties_fReflectivity, Properties_fReflectivity)
                  WHERE o.ObjectHead_Self_twObjectIx = twRMCObjectIx;

                    SET bError = IF (ROW_COUNT () = 1, 0, 1);

                     IF bError = 0
                   THEN
                          INSERT INTO Event
                                 (sType, Self_wClass, Self_twObjectIx, Child_wClass, Child_twObjectIx, wFlags, twEventIz, sJSON_Object, sJSON_Child, sJSON_Change)
                          SELECT 'PROPERTIES',

                                 SBO_CLASS_RMCOBJECT,
                                 twRMCObjectIx,
                                 SBO_CLASS_NULL,
                                 0,
                                 SUBSCRIBE_REFRESH_EVENT_EX_FLAG_PARTIAL,
                                 twEventIz,

                                 Format_Change
                                 (
                                    CONCAT
                                    (
                                       Format_Properties_C (c.Type_bType, Properties_fMass, Properties_fGravity, Properties_fColor),
                                       Format_Placement_C  (c.Type_bType, c.Orbit_Spin_dttxPeriod, c.Orbit_Spin_dttxOrigin, c.Orbit_Spin_dA, c.Orbit_Spin_dB, c.Transform_Position_dX, c.Transform_Position_dY, c.Transform_Position_dZ, c.Properties_fBrightness, c.Properties_fReflectivity)
                                    )
                                 ),

                                 '{ }',

                                 '{ }'

                            FROM RMCObject AS c
                           WHERE c.ObjectHead_Self_twObjectIx = twRMCObjectIx;

                             SET bError = IF (ROW_COUNT () = 1, 0, 1);
                 END IF ;
        END IF ;
END$$

DELIMITER ;

/* ************************************************************************************************************************** */
