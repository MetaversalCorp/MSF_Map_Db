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

DROP PROCEDURE IF EXISTS dbo.call_RMCObject_Validate_Orbit
GO

CREATE PROCEDURE dbo.call_RMCObject_Validate_Orbit
(
   @ObjectHead_Parent_wClass     SMALLINT,
   @ObjectHead_Parent_twObjectIx BIGINT,
   @twRMCObjectIx                BIGINT,
   @Orbit_dttxPeriod             BIGINT,
   @Orbit_dttxOrigin             BIGINT,
   @Orbit_dA                     FLOAT (53),
   @Orbit_dB                     FLOAT (53),
   @Orbit_Precession_dX          FLOAT (53),
   @Orbit_Precession_dY          FLOAT (53),
   @Orbit_Precession_dZ          FLOAT (53),
   @Orbit_Axis_dX                FLOAT (53),
   @Orbit_Axis_dY                FLOAT (53),
   @nError                       INT = 0         OUTPUT
)
AS
BEGIN
           SET NOCOUNT ON

            -- A ring is placed only by set_RMCObject_Ring, any other body only by set_RMCObject_Precession.
            IF dbo.IsRing_C (@twRMCObjectIx) = 1
               EXEC dbo.call_Error 21, 'A ring''s placement is set by set_RMCObject_Ring', @nError OUTPUT
       ELSE IF dbo.IsBody_C (@twRMCObjectIx) = 1
               EXEC dbo.call_Error 21, 'A body''s placement is set by set_RMCObject_Precession', @nError OUTPUT

            -- a negative period turns the other way (retrograde)
            IF @Orbit_dttxPeriod IS NULL
               EXEC dbo.call_Error 21, 'Orbit_dttxPeriod is NULL', @nError OUTPUT
       ELSE IF @Orbit_dttxPeriod = 0
               EXEC dbo.call_Error 21, 'Orbit_dttxPeriod is invalid', @nError OUTPUT

            IF @Orbit_dttxOrigin IS NULL
               EXEC dbo.call_Error 21, 'Orbit_dttxOrigin is NULL', @nError OUTPUT
       ELSE IF @Orbit_dttxOrigin NOT BETWEEN 0 AND ABS (@Orbit_dttxPeriod)
               EXEC dbo.call_Error 21, 'Orbit_dttxOrigin is invalid', @nError OUTPUT

            IF @Orbit_dA IS NULL OR @Orbit_dA <> @Orbit_dA
               EXEC dbo.call_Error 21, 'Orbit_dA is NULL or NaN', @nError OUTPUT
       ELSE IF @Orbit_dA <= 0
               EXEC dbo.call_Error 21, 'Orbit_dA is invalid', @nError OUTPUT

            IF @Orbit_dB IS NULL OR @Orbit_dB <> @Orbit_dB
               EXEC dbo.call_Error 21, 'Orbit_dB is NULL or NaN', @nError OUTPUT
       ELSE IF @Orbit_dB <= 0
               EXEC dbo.call_Error 21, 'Orbit_dB is invalid', @nError OUTPUT

            IF @Orbit_Precession_dX IS NULL OR @Orbit_Precession_dX <> @Orbit_Precession_dX
               EXEC dbo.call_Error 21, 'Orbit_Precession_dX is NULL or NaN', @nError OUTPUT

            IF @Orbit_Precession_dY IS NULL OR @Orbit_Precession_dY <> @Orbit_Precession_dY
               EXEC dbo.call_Error 21, 'Orbit_Precession_dY is NULL or NaN', @nError OUTPUT

            IF @Orbit_Precession_dZ IS NULL OR @Orbit_Precession_dZ <> @Orbit_Precession_dZ
               EXEC dbo.call_Error 21, 'Orbit_Precession_dZ is NULL or NaN', @nError OUTPUT

            IF @Orbit_Axis_dX IS NULL OR @Orbit_Axis_dX <> @Orbit_Axis_dX
               EXEC dbo.call_Error 21, 'Orbit_Axis_dX is NULL or NaN', @nError OUTPUT

            IF @Orbit_Axis_dY IS NULL OR @Orbit_Axis_dY <> @Orbit_Axis_dY
               EXEC dbo.call_Error 21, 'Orbit_Axis_dY is NULL or NaN', @nError OUTPUT

            -- The axis is a unit vector whose z is implied, so x and y can't reach past the unit circle.
            IF @nError = 0  AND  @Orbit_Axis_dX * @Orbit_Axis_dX + @Orbit_Axis_dY * @Orbit_Axis_dY > 1
               EXEC dbo.call_Error 21, 'Orbit_Axis is invalid', @nError OUTPUT

        RETURN @nError
  END
GO

/******************************************************************************************************************************/
