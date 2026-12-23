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

DROP PROCEDURE IF EXISTS dbo.call_RMCObject_Validate_Spin
GO

CREATE PROCEDURE dbo.call_RMCObject_Validate_Spin
(
   @ObjectHead_Parent_wClass     SMALLINT,
   @ObjectHead_Parent_twObjectIx BIGINT,
   @twRMCObjectIx                BIGINT,
   @Spin_dttxPeriod              BIGINT,
   @Spin_dttxOrigin              BIGINT,
   @Transform_Position_dX        FLOAT (53),
   @Transform_Position_dY        FLOAT (53),
   @Transform_Position_dZ        FLOAT (53),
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
            IF @Spin_dttxPeriod IS NULL
               EXEC dbo.call_Error 21, 'Spin_dttxPeriod is NULL', @nError OUTPUT
       ELSE IF @Spin_dttxPeriod = 0
               EXEC dbo.call_Error 21, 'Spin_dttxPeriod is invalid', @nError OUTPUT

            IF @Spin_dttxOrigin IS NULL
               EXEC dbo.call_Error 21, 'Spin_dttxOrigin is NULL', @nError OUTPUT
       ELSE IF @Spin_dttxOrigin NOT BETWEEN 0 AND ABS (@Spin_dttxPeriod)
               EXEC dbo.call_Error 21, 'Spin_dttxOrigin is invalid', @nError OUTPUT

            IF @Transform_Position_dX IS NULL OR @Transform_Position_dX <> @Transform_Position_dX
               EXEC dbo.call_Error 21, 'Transform_Position_dX is NULL or NaN', @nError OUTPUT

            IF @Transform_Position_dY IS NULL OR @Transform_Position_dY <> @Transform_Position_dY
               EXEC dbo.call_Error 21, 'Transform_Position_dY is NULL or NaN', @nError OUTPUT

            IF @Transform_Position_dZ IS NULL OR @Transform_Position_dZ <> @Transform_Position_dZ
               EXEC dbo.call_Error 21, 'Transform_Position_dZ is NULL or NaN', @nError OUTPUT

        RETURN @nError
  END
GO

/******************************************************************************************************************************/
