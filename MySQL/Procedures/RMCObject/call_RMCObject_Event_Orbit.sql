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

DROP PROCEDURE IF EXISTS call_RMCObject_Event_Orbit_Spin;

DROP PROCEDURE IF EXISTS call_RMCObject_Event_Orbit;

DELIMITER $$

CREATE PROCEDURE call_RMCObject_Event_Orbit
(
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
                 -- An orbit keeps its precession in Transform_Position and its axis in fBrightness and fReflectivity.
                 UPDATE RMCObject AS o
                    SET o.Properties_fBrightness   = Orbit_Axis_dX,
                        o.Properties_fReflectivity = Orbit_Axis_dY,
                        o.Orbit_Spin_dttxPeriod    = Orbit_dttxPeriod,
                        o.Orbit_Spin_dttxOrigin    = Orbit_dttxOrigin,
                        o.Orbit_Spin_dA            = Orbit_dA,
                        o.Orbit_Spin_dB            = Orbit_dB,
                        o.Transform_Position_dX    = Orbit_Precession_dX,
                        o.Transform_Position_dY    = Orbit_Precession_dY,
                        o.Transform_Position_dZ    = Orbit_Precession_dZ
                  WHERE o.ObjectHead_Self_twObjectIx = twRMCObjectIx;

                    SET bError = IF (ROW_COUNT () = 1, 0, 1);

                     IF bError = 0
                   THEN
                          INSERT INTO Event
                                 (sType, Self_wClass, Self_twObjectIx, Child_wClass, Child_twObjectIx, wFlags, twEventIz, sJSON_Object, sJSON_Child, sJSON_Change)
                          SELECT 'ORBIT',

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
