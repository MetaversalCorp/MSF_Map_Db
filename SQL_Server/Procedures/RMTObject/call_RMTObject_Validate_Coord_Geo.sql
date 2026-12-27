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

DROP PROCEDURE IF EXISTS dbo.call_RMTObject_Validate_Coord_Geo
GO

CREATE PROCEDURE dbo.call_RMTObject_Validate_Coord_Geo
(
   @ObjectHead_Parent_wClass     SMALLINT,
   @ObjectHead_Parent_twObjectIx BIGINT,
   @twRMTObjectIx                BIGINT,
   @dLatitude                    FLOAT (53),
   @dLongitude                   FLOAT (53),
   @dAltitude                    FLOAT (53),
   @nError                       INT = 0         OUTPUT
)
AS
BEGIN
           SET NOCOUNT ON

       DECLARE @SBO_CLASS_RMROOT                          INT = 70
       DECLARE @SBO_CLASS_RMCOBJECT                       INT = 71
       DECLARE @SBO_CLASS_RMTOBJECT                       INT = 72

       DECLARE @dRadius_X FLOAT (53) = 0,
               @dRadius_Y FLOAT (53) = 0,
               @dRadius_Z FLOAT (53) = 0

            IF @dLatitude IS NULL OR @dLatitude <> @dLatitude
               EXEC dbo.call_Error 21, 'dLatitude is NULL or NaN',  @nError OUTPUT
       ELSE IF @dLatitude NOT BETWEEN -90 AND 90
               EXEC dbo.call_Error 21, 'dLatitude is invalid',      @nError OUTPUT

            IF @dLongitude IS NULL OR @dLongitude <> @dLongitude
               EXEC dbo.call_Error 21, 'dLongitude is NULL or NaN', @nError OUTPUT
       ELSE IF @dLongitude NOT BETWEEN -180 AND 180
               EXEC dbo.call_Error 21, 'dLongitude is invalid',     @nError OUTPUT

            IF @dAltitude IS NULL OR @dAltitude <> @dAltitude
               EXEC dbo.call_Error 21, 'dAltitude is NULL or NaN',  @nError OUTPUT

            -- A Geo place stands on the ellipsoid of the Geo mantle above it

            IF @ObjectHead_Parent_wClass = @SBO_CLASS_RMTOBJECT
               EXEC dbo.call_RMTObject_Mantle_Geo @ObjectHead_Parent_twObjectIx, @dRadius_X OUTPUT, @dRadius_Y OUTPUT, @dRadius_Z OUTPUT

            IF @dRadius_X = 0
               EXEC dbo.call_Error 21, 'Geo needs a Geo mantle with three radii', @nError OUTPUT

            IF @nError = 0
         BEGIN
               -- validate position is inside parent's bound
                  SET @nError = @nError
           END

        RETURN @nError
  END
GO

/******************************************************************************************************************************/
