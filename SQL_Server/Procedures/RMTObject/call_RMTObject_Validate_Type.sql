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

DROP PROCEDURE IF EXISTS dbo.call_RMTObject_Validate_Type
GO

CREATE PROCEDURE dbo.call_RMTObject_Validate_Type
(
   @ObjectHead_Parent_wClass     SMALLINT,
   @ObjectHead_Parent_twObjectIx BIGINT,
   @twRMTObjectIx                BIGINT,
   @Type_bType                   TINYINT,
   @Type_bSubtype                TINYINT,
   @Type_bFiction                TINYINT,
   @nError                       INT = 0         OUTPUT
)
AS
BEGIN
           SET NOCOUNT ON

       DECLARE @SBO_CLASS_RMCOBJECT                       INT = 71
       DECLARE @SBO_CLASS_RMTOBJECT                       INT = 72
       DECLARE @MVO_RMCOBJECT_TYPE_SURFACE                INT = 20

       DECLARE @Parent_bType    TINYINT,
               @Parent_bSubtype TINYINT,
               @Self_bType      TINYINT,
               @Self_bSubtype   TINYINT

            IF @ObjectHead_Parent_wClass = @SBO_CLASS_RMCOBJECT
         BEGIN
                 SELECT @Parent_bType    = Type_bType
                   FROM dbo.RMCObject AS o
                  WHERE ObjectHead_Self_twObjectIx = @ObjectHead_Parent_twObjectIx
           END
       ELSE IF @ObjectHead_Parent_wClass = @SBO_CLASS_RMTOBJECT
         BEGIN
                 SELECT @Parent_bType    = Type_bType,
                        @Parent_bSubtype = Type_bSubtype
                   FROM dbo.RMTObject AS o
                  WHERE ObjectHead_Self_twObjectIx = @ObjectHead_Parent_twObjectIx
           END

            IF @twRMTObjectIx > 0
         BEGIN
                 SELECT @Self_bType    = Type_bType,
                        @Self_bSubtype = Type_bSubtype
                   FROM dbo.RMTObject AS o
                  WHERE ObjectHead_Self_twObjectIx = @twRMTObjectIx
-- get max children's type and subtype

           END

-- attachment points can't have cildren

            IF @Type_bType IS NULL
               EXEC dbo.call_Error 21, 'Type_bType is NULL',       @nError OUTPUT

            -- An attachment point (subtype 255) keeps its reference in the Resource columns.
            IF @Type_bSubtype IS NULL
               EXEC dbo.call_Error 21, 'Type_bSubtype is NULL',    @nError OUTPUT
       ELSE IF @twRMTObjectIx > 0  AND  IIF (@Type_bSubtype = 255, 1, 0) <> IIF (@Self_bSubtype = 255, 1, 0)
               EXEC dbo.call_Error 21, 'Type_bSubtype can''t change to or from 255', @nError OUTPUT

            IF @Type_bFiction IS NULL
               EXEC dbo.call_Error 21, 'Type_bFiction is NULL',    @nError OUTPUT
       ELSE IF @Type_bFiction NOT BETWEEN 0 AND 1
               EXEC dbo.call_Error 21, 'Type_bFiction is invalid', @nError OUTPUT

            IF @ObjectHead_Parent_wClass = @SBO_CLASS_RMCOBJECT  AND  @Parent_bType <> @MVO_RMCOBJECT_TYPE_SURFACE
               EXEC dbo.call_Error 21, 'Parent''s Type_bType must be equal to SURFACE when its parent''s class is RMCOBJECT', @nError OUTPUT
       ELSE IF @ObjectHead_Parent_wClass = @SBO_CLASS_RMTOBJECT  AND  @Type_bType < @Parent_bType
               EXEC dbo.call_Error 21, 'Type_bType must be greater than or equal to its parent''s Type_bType', @nError OUTPUT
       ELSE IF @ObjectHead_Parent_wClass = @SBO_CLASS_RMTOBJECT  AND  @Type_bType = @Parent_bType  AND  @Type_bSubtype <= @Parent_bSubtype
               EXEC dbo.call_Error 21, 'Type_bSubtype must be greater than its parent''s Type_bType', @nError OUTPUT

        RETURN @nError
  END
GO

/******************************************************************************************************************************/
