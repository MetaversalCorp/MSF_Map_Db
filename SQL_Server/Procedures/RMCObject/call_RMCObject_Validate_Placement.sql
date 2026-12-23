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

DROP PROCEDURE IF EXISTS dbo.call_RMCObject_Validate_Placement
GO

CREATE PROCEDURE dbo.call_RMCObject_Validate_Placement
(
   @Type_bType                   TINYINT,
   @Type_bSubtype                TINYINT,
   @Transform_Position_dX        FLOAT (53),
   @Transform_Position_dY        FLOAT (53),
   @Transform_Position_dZ        FLOAT (53),
   @Orbit_Spin_dttxPeriod        BIGINT,
   @Orbit_Spin_dA                FLOAT (53),
   @Orbit_Spin_dB                FLOAT (53),
   @Properties_fBrightness       FLOAT (24),
   @Properties_fReflectivity     FLOAT (24),
   @nError                       INT = 0         OUTPUT
)
AS
BEGIN
           SET NOCOUNT ON

       DECLARE @MVO_RMCOBJECT_TYPE_STAR                   INT = 10
       DECLARE @MVO_RMCOBJECT_TYPE_PLANET                 INT = 12
       DECLARE @MVO_RMCOBJECT_TYPE_MOON                   INT = 14
       DECLARE @MVO_RMCOBJECT_TYPE_DEBRIS                 INT = 16
       DECLARE @MVO_RMCOBJECT_TYPE_SATELLITE              INT = 18
       DECLARE @MVO_RMCOBJECT_SUBTYPE_DEBRIS_RING         INT = 1

            -- A new object's placement columns must hold one of the five forms, the one set_RMCObject_Ring, _Precession,
            -- _Orbit, _Spin or _Position would write. Its type and subtype decide which. The columns' own values were
            -- checked by call_RMCObject_Validate_Transform and call_RMCObject_Validate_Orbit_Spin.
            IF @nError = 0
         BEGIN
                    IF @Type_bType = @MVO_RMCOBJECT_TYPE_DEBRIS  AND  @Type_bSubtype = @MVO_RMCOBJECT_SUBTYPE_DEBRIS_RING
                 BEGIN
                         IF @Orbit_Spin_dttxPeriod <> 0  OR  @Transform_Position_dX <> 0  OR  @Transform_Position_dY <> 0  OR  @Transform_Position_dZ <> 0
                            EXEC dbo.call_Error 21, 'A ring has no orbit, spin or position', @nError OUTPUT
                    ELSE IF @Orbit_Spin_dB <= 0  OR  @Orbit_Spin_dA <= @Orbit_Spin_dB
                            EXEC dbo.call_Error 21, 'A ring needs 0 < Orbit_Spin_dB < Orbit_Spin_dA', @nError OUTPUT
                   END
               ELSE IF @Type_bType IN (@MVO_RMCOBJECT_TYPE_STAR, @MVO_RMCOBJECT_TYPE_PLANET, @MVO_RMCOBJECT_TYPE_MOON, @MVO_RMCOBJECT_TYPE_DEBRIS, @MVO_RMCOBJECT_TYPE_SATELLITE)
                 BEGIN
                         IF @Orbit_Spin_dttxPeriod <> 0  OR  @Orbit_Spin_dA <> 0  OR  @Orbit_Spin_dB <> 0
                            EXEC dbo.call_Error 21, 'A body has no orbit or spin', @nError OUTPUT
                   END
               ELSE IF @Orbit_Spin_dttxPeriod <> 0  AND  @Orbit_Spin_dA > 0  AND  @Orbit_Spin_dB > 0
                 BEGIN
                         -- The axis is a unit vector whose z is implied, so x and y can't reach past the unit circle.
                         IF @Properties_fBrightness * @Properties_fBrightness + @Properties_fReflectivity * @Properties_fReflectivity > 1
                            EXEC dbo.call_Error 21, 'An orbit''s axis (Properties_fBrightness, Properties_fReflectivity) is invalid', @nError OUTPUT
                   END
               ELSE IF @Orbit_Spin_dttxPeriod <> 0
                 BEGIN
                         IF @Orbit_Spin_dA <> 0  OR  @Orbit_Spin_dB <> 0
                            EXEC dbo.call_Error 21, 'An orbit needs Orbit_Spin_dA and Orbit_Spin_dB, a spin neither', @nError OUTPUT
                   END
               ELSE IF @Orbit_Spin_dA <> 0  OR  @Orbit_Spin_dB <> 0
                       EXEC dbo.call_Error 21, 'A position has no Orbit_Spin_dA or Orbit_Spin_dB', @nError OUTPUT
           END

        RETURN @nError
  END
GO

/******************************************************************************************************************************/
