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

DROP PROCEDURE IF EXISTS dbo.call_RMCObject_Validate_Ring
GO

CREATE PROCEDURE dbo.call_RMCObject_Validate_Ring
(
   @ObjectHead_Parent_wClass     SMALLINT,
   @ObjectHead_Parent_twObjectIx BIGINT,
   @twRMCObjectIx                BIGINT,
   @Ring_dInner                  FLOAT (53),
   @Ring_dOuter                  FLOAT (53),
   @nError                       INT = 0         OUTPUT
)
AS
BEGIN
           SET NOCOUNT ON

            -- A ring is a debris body whose subtype is ring.
            IF dbo.IsRing_C (@twRMCObjectIx) = 0
               EXEC dbo.call_Error 21, 'The object isn''t a ring', @nError OUTPUT

            IF @Ring_dInner IS NULL OR @Ring_dInner <> @Ring_dInner
               EXEC dbo.call_Error 21, 'Ring_dInner is NULL or NaN', @nError OUTPUT
       ELSE IF @Ring_dInner <= 0
               EXEC dbo.call_Error 21, 'Ring_dInner is invalid', @nError OUTPUT

            IF @Ring_dOuter IS NULL OR @Ring_dOuter <> @Ring_dOuter
               EXEC dbo.call_Error 21, 'Ring_dOuter is NULL or NaN', @nError OUTPUT
       ELSE IF @Ring_dOuter <= @Ring_dInner
               EXEC dbo.call_Error 21, 'Ring_dOuter is invalid', @nError OUTPUT

        RETURN @nError
  END
GO

/******************************************************************************************************************************/
