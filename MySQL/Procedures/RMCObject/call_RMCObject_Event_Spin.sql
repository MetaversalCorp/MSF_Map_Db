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

DROP PROCEDURE IF EXISTS call_RMCObject_Event_Spin;

DELIMITER $$

CREATE PROCEDURE call_RMCObject_Event_Spin
(
   IN    twRMCObjectIx                 BIGINT,
   IN    Spin_dttxPeriod               BIGINT,
   IN    Spin_dttxOrigin               BIGINT,
   IN    Transform_Position_dX         DOUBLE,
   IN    Transform_Position_dY         DOUBLE,
   IN    Transform_Position_dZ         DOUBLE,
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
                 -- fBrightness and fReflectivity hold an orbit's axis, so they reset to 0 when the orbit goes.
                 -- MySQL assigns left to right, so these must come before the Orbit_Spin columns change.
                 UPDATE RMCObject AS o
                    SET o.Properties_fBrightness   = IF (o.Orbit_Spin_dttxPeriod <> 0  AND  o.Orbit_Spin_dA > 0  AND  o.Orbit_Spin_dB > 0, 0, o.Properties_fBrightness),
                        o.Properties_fReflectivity = IF (o.Orbit_Spin_dttxPeriod <> 0  AND  o.Orbit_Spin_dA > 0  AND  o.Orbit_Spin_dB > 0, 0, o.Properties_fReflectivity),
                        o.Orbit_Spin_dttxPeriod    = Spin_dttxPeriod,
                        o.Orbit_Spin_dttxOrigin    = Spin_dttxOrigin,
                        o.Orbit_Spin_dA            = 0,
                        o.Orbit_Spin_dB            = 0,
                        o.Transform_Position_dX    = Transform_Position_dX,
                        o.Transform_Position_dY    = Transform_Position_dY,
                        o.Transform_Position_dZ    = Transform_Position_dZ
                  WHERE o.ObjectHead_Self_twObjectIx = twRMCObjectIx;

                    SET bError = IF (ROW_COUNT () = 1, 0, 1);

                     IF bError = 0
                   THEN
                          INSERT INTO Event
                                 (sType, Self_wClass, Self_twObjectIx, Child_wClass, Child_twObjectIx, wFlags, twEventIz, sJSON_Object, sJSON_Child, sJSON_Change)
                          SELECT 'SPIN',

                                 SBO_CLASS_RMCOBJECT,
                                 twRMCObjectIx,
                                 SBO_CLASS_NULL,
                                 0,
                                 SUBSCRIBE_REFRESH_EVENT_EX_FLAG_PARTIAL,
                                 twEventIz,

                                 Format_Change
                                 (
                                    Format_Placement_C (c.Type_bType, c.Orbit_Spin_dttxPeriod, c.Orbit_Spin_dttxOrigin, c.Orbit_Spin_dA, c.Orbit_Spin_dB, c.Transform_Position_dX, c.Transform_Position_dY, c.Transform_Position_dZ, c.Properties_fBrightness, c.Properties_fReflectivity)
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
