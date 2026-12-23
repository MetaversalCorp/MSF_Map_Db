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

DROP PROCEDURE IF EXISTS dbo.call_RMCObject_Validate_Precession
GO

CREATE PROCEDURE dbo.call_RMCObject_Validate_Precession
(
   @ObjectHead_Parent_wClass     SMALLINT,
   @ObjectHead_Parent_twObjectIx BIGINT,
   @twRMCObjectIx                BIGINT,
   @Precession_dX                FLOAT (53),
   @Precession_dY                FLOAT (53),
   @Precession_dZ                FLOAT (53),
   @nError                       INT = 0         OUTPUT
)
AS
BEGIN
           SET NOCOUNT ON

            -- A ring is placed only by set_RMCObject_Ring.
            IF dbo.IsRing_C (@twRMCObjectIx) = 1
               EXEC dbo.call_Error 21, 'A ring''s placement is set by set_RMCObject_Ring', @nError OUTPUT
       ELSE IF dbo.IsBody_C (@twRMCObjectIx) = 0
               EXEC dbo.call_Error 21, 'The object isn''t a body', @nError OUTPUT

            IF @Precession_dX IS NULL OR @Precession_dX <> @Precession_dX
               EXEC dbo.call_Error 21, 'Precession_dX is NULL or NaN', @nError OUTPUT

            IF @Precession_dY IS NULL OR @Precession_dY <> @Precession_dY
               EXEC dbo.call_Error 21, 'Precession_dY is NULL or NaN', @nError OUTPUT

            IF @Precession_dZ IS NULL OR @Precession_dZ <> @Precession_dZ
               EXEC dbo.call_Error 21, 'Precession_dZ is NULL or NaN', @nError OUTPUT

        RETURN @nError
  END
GO

/******************************************************************************************************************************/
