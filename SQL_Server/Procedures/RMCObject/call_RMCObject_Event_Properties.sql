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

DROP PROCEDURE IF EXISTS dbo.call_RMCObject_Event_Properties
GO

CREATE PROCEDURE dbo.call_RMCObject_Event_Properties
(
   @twRMCObjectIx                BIGINT,
   @Properties_fMass             FLOAT (24),
   @Properties_fGravity          FLOAT (24),
   @Properties_fColor            FLOAT (24),
   @Properties_fBrightness       FLOAT (24),
   @Properties_fReflectivity     FLOAT (24)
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
               -- fBrightness and fReflectivity hold an orbit's axis, which only set_RMCObject_Orbit changes.
               UPDATE dbo.RMCObject
                  SET Properties_fMass         = @Properties_fMass,
                      Properties_fGravity      = @Properties_fGravity,
                      Properties_fColor        = @Properties_fColor,
                      Properties_fBrightness   = IIF (Orbit_Spin_dttxPeriod <> 0  AND  Orbit_Spin_dA > 0  AND  Orbit_Spin_dB > 0, Properties_fBrightness,   @Properties_fBrightness),
                      Properties_fReflectivity = IIF (Orbit_Spin_dttxPeriod <> 0  AND  Orbit_Spin_dA > 0  AND  Orbit_Spin_dB > 0, Properties_fReflectivity, @Properties_fReflectivity)
                WHERE ObjectHead_Self_twObjectIx = @twRMCObjectIx

                  SET @bError = IIF (@@ROWCOUNT = 1, @@ERROR, 1)

                   IF @bError = 0
                BEGIN
                      INSERT #Event
                             (sType, Self_wClass, Self_twObjectIx, Child_wClass, Child_twObjectIx, wFlags, twEventIz, sJSON_Object, sJSON_Child, sJSON_Change)
                      SELECT 'PROPERTIES',

                             @SBO_CLASS_RMCOBJECT,
                             @twRMCObjectIx,
                             @SBO_CLASS_NULL,
                             0,
                             @SUBSCRIBE_REFRESH_EVENT_EX_FLAG_PARTIAL,
                             @twEventIz,

                             dbo.Format_Change
                             (
                                CONCAT
                                (
                                   dbo.Format_Properties_C (c.Type_bType, @Properties_fMass, @Properties_fGravity, @Properties_fColor),
                                   dbo.Format_Placement_C  (c.Type_bType, c.Orbit_Spin_dttxPeriod, c.Orbit_Spin_dttxOrigin, c.Orbit_Spin_dA, c.Orbit_Spin_dB, c.Transform_Position_dX, c.Transform_Position_dY, c.Transform_Position_dZ, c.Properties_fBrightness, c.Properties_fReflectivity)
                                )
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
