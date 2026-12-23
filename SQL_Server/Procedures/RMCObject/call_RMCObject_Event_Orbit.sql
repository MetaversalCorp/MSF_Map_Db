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

/******************************************************************************************************************************/

DROP PROCEDURE IF EXISTS dbo.call_RMCObject_Event_Orbit_Spin
GO

DROP PROCEDURE IF EXISTS dbo.call_RMCObject_Event_Orbit
GO

CREATE PROCEDURE dbo.call_RMCObject_Event_Orbit
(
   @twRMCObjectIx                BIGINT,
   @Orbit_dttxPeriod             BIGINT,
   @Orbit_dttxOrigin             BIGINT,
   @Orbit_dA                     FLOAT (53),
   @Orbit_dB                     FLOAT (53),
   @Orbit_Precession_dX          FLOAT (53),
   @Orbit_Precession_dY          FLOAT (53),
   @Orbit_Precession_dZ          FLOAT (53),
   @Orbit_Axis_dX                FLOAT (53),
   @Orbit_Axis_dY                FLOAT (53)
)
AS
BEGIN
           SET NOCOUNT ON

       DECLARE @SBO_CLASS_NULL                            INT = 0
       DECLARE @SBO_CLASS_RMCOBJECT                       INT = 71
       DECLARE @SUBSCRIBE_REFRESH_EVENT_EX_FLAG_PARTIAL   INT = 0x10

       DECLARE @bError    INT,
               @twEventIz BIGINT

          EXEC @bError = dbo.call_RMCObject_Event @twRMCObjectIx, @twEventIz OUTPUT

            IF @bError = 0
         BEGIN
               -- An orbit keeps its precession in Transform_Position and its axis in fBrightness and fReflectivity.
               UPDATE dbo.RMCObject
                  SET Properties_fBrightness   = @Orbit_Axis_dX,
                      Properties_fReflectivity = @Orbit_Axis_dY,
                      Orbit_Spin_dttxPeriod    = @Orbit_dttxPeriod,
                      Orbit_Spin_dttxOrigin    = @Orbit_dttxOrigin,
                      Orbit_Spin_dA            = @Orbit_dA,
                      Orbit_Spin_dB            = @Orbit_dB,
                      Transform_Position_dX    = @Orbit_Precession_dX,
                      Transform_Position_dY    = @Orbit_Precession_dY,
                      Transform_Position_dZ    = @Orbit_Precession_dZ
                WHERE ObjectHead_Self_twObjectIx = @twRMCObjectIx

                  SET @bError = IIF (@@ROWCOUNT = 1, @@ERROR, 1)

                   IF @bError = 0
                BEGIN
                      INSERT #Event
                             (sType, Self_wClass, Self_twObjectIx, Child_wClass, Child_twObjectIx, wFlags, twEventIz, sJSON_Object, sJSON_Child, sJSON_Change)
                      SELECT 'ORBIT',

                             @SBO_CLASS_RMCOBJECT,
                             @twRMCObjectIx,
                             @SBO_CLASS_NULL,
                             0,
                             @SUBSCRIBE_REFRESH_EVENT_EX_FLAG_PARTIAL,
                             @twEventIz,

                             dbo.Format_Change
                             (
                                dbo.Format_Placement_C (c.Type_bType, c.Orbit_Spin_dttxPeriod, c.Orbit_Spin_dttxOrigin, c.Orbit_Spin_dA, c.Orbit_Spin_dB, c.Transform_Position_dX, c.Transform_Position_dY, c.Transform_Position_dZ, c.Properties_fBrightness, c.Properties_fReflectivity)
                             ),

                             '{ }',

                             '{ }'

                        FROM dbo.RMCObject AS c
                       WHERE c.ObjectHead_Self_twObjectIx = @twRMCObjectIx

                         SET @bError = IIF (@@ROWCOUNT = 1, @@ERROR, 1)
                  END
           END

        RETURN @bError
  END
GO

/******************************************************************************************************************************/
