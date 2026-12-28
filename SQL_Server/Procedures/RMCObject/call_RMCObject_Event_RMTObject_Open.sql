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

DROP PROCEDURE IF EXISTS dbo.call_RMCObject_Event_RMTObject_Open
GO

CREATE PROCEDURE dbo.call_RMCObject_Event_RMTObject_Open
(
   @twRMCObjectIx                BIGINT,
   @Name_wsRMTObjectId           NVARCHAR (48),
   @Type_bType                   TINYINT,
   @Type_bSubtype                TINYINT,
   @Type_bFiction                TINYINT,
   @Owner_twRPersonaIx           BIGINT,
   @Resource_qwResource          BIGINT,
   @Resource_sName               NVARCHAR (48),
   @Resource_sReference          NVARCHAR (128),
   @Transform_Position_dX        FLOAT (53),
   @Transform_Position_dY        FLOAT (53),
   @Transform_Position_dZ        FLOAT (53),
   @Transform_Rotation_dX        FLOAT (53),
   @Transform_Rotation_dY        FLOAT (53),
   @Transform_Rotation_dZ        FLOAT (53),
   @Transform_Rotation_dW        FLOAT (53),
   @Transform_Scale_dX           FLOAT (53),
   @Transform_Scale_dY           FLOAT (53),
   @Transform_Scale_dZ           FLOAT (53),
   @Bound_dX                     FLOAT (53),
   @Bound_dY                     FLOAT (53),
   @Bound_dZ                     FLOAT (53),
   @Properties_bLockToGround     TINYINT,
   @Properties_bYouth            TINYINT,
   @Properties_bAdult            TINYINT,
   @Properties_bAvatar           TINYINT,
   @bCoord                       TINYINT,
   @dA                           FLOAT (53),
   @dB                           FLOAT (53),
   @dC                           FLOAT (53),
   @twRMTObjectIx                BIGINT OUTPUT
)
AS
BEGIN
           SET NOCOUNT ON

       DECLARE @SBO_CLASS_RMCOBJECT                       INT = 71
       DECLARE @SBO_CLASS_RMTOBJECT                       INT = 72
       DECLARE @SUBSCRIBE_REFRESH_EVENT_EX_FLAG_OPEN      INT = 0x01
       DECLARE @RMTMATRIX_COORD_NUL                       INT = 0
       DECLARE @RMTMATRIX_COORD_CAR                       INT = 1
       DECLARE @RMTMATRIX_COORD_CYL                       INT = 2
       DECLARE @RMTMATRIX_COORD_GEO                       INT = 3

       DECLARE @bError    INT,
               @twEventIz BIGINT

          EXEC @bError = dbo.call_RMCObject_Event @twRMCObjectIx, @twEventIz OUTPUT

            IF @bError = 0
         BEGIN
               INSERT dbo.RMTObject
                      ( ObjectHead_Parent_wClass,  ObjectHead_Parent_twObjectIx,  ObjectHead_Self_wClass,  ObjectHead_twEventIz,  ObjectHead_wFlags,  Name_wsRMTObjectId,  Type_bType,  Type_bSubtype,  Type_bFiction,  Owner_twRPersonaIx,  Resource_qwResource,  Resource_sName,  Resource_sReference,  Transform_Position_dX,  Transform_Position_dY,  Transform_Position_dZ,  Transform_Rotation_dX,  Transform_Rotation_dY,  Transform_Rotation_dZ,  Transform_Rotation_dW,  Transform_Scale_dX,  Transform_Scale_dY,  Transform_Scale_dZ,  Bound_dX,  Bound_dY,  Bound_dZ,  Properties_bLockToGround,  Properties_bYouth,  Properties_bAdult,  Properties_bAvatar)
               VALUES (@SBO_CLASS_RMCOBJECT,      @twRMCObjectIx,                @SBO_CLASS_RMTOBJECT,     0,                     32,                @Name_wsRMTObjectId, @Type_bType, @Type_bSubtype, @Type_bFiction, @Owner_twRPersonaIx, @Resource_qwResource, @Resource_sName, @Resource_sReference, @Transform_Position_dX, @Transform_Position_dY, @Transform_Position_dZ, @Transform_Rotation_dX, @Transform_Rotation_dY, @Transform_Rotation_dZ, @Transform_Rotation_dW, @Transform_Scale_dX, @Transform_Scale_dY, @Transform_Scale_dZ, @Bound_dX, @Bound_dY, @Bound_dZ, @Properties_bLockToGround, @Properties_bYouth, @Properties_bAdult, @Properties_bAvatar)

                  SET @bError = IIF (@@ROWCOUNT = 1, @@ERROR, 1)

                   IF @bError = 0
                BEGIN
                         SET @twRMTObjectIx = SCOPE_IDENTITY ()

                      -- assume these succeeded for now

                          IF @bCoord = @RMTMATRIX_COORD_NUL
                             EXEC dbo.call_RMTMatrix_Nul @SBO_CLASS_RMCOBJECT, @twRMCObjectIx, @twRMTObjectIx, @Transform_Position_dX, @Transform_Position_dY, @Transform_Position_dZ, @Transform_Rotation_dX, @Transform_Rotation_dY, @Transform_Rotation_dZ, @Transform_Rotation_dW, @Transform_Scale_dX, @Transform_Scale_dY, @Transform_Scale_dZ
                     ELSE IF @bCoord = @RMTMATRIX_COORD_CAR
                             EXEC dbo.call_RMTMatrix_Car                                       @twRMTObjectIx, @dA, @dB, @dC
                     ELSE IF @bCoord = @RMTMATRIX_COORD_CYL
                             EXEC dbo.call_RMTMatrix_Cyl                                       @twRMTObjectIx, @dA, @dB, @dC
                     ELSE IF @bCoord = @RMTMATRIX_COORD_GEO
                             EXEC dbo.call_RMTMatrix_Geo @SBO_CLASS_RMCOBJECT, @twRMCObjectIx, @twRMTObjectIx, @dA, @dB, @dC

                        EXEC dbo.call_RMTMatrix_Relative @SBO_CLASS_RMCOBJECT, @twRMCObjectIx, @twRMTObjectIx

                      -- The event carries the object as its matrices place it (call_RMTMatrix_Relative set its transform)

                      INSERT #Event
                             (sType, Self_wClass, Self_twObjectIx, Child_wClass, Child_twObjectIx, wFlags, twEventIz, sJSON_Object, sJSON_Child, sJSON_Change)
                      SELECT 'RMTOBJECT_OPEN',

                             @SBO_CLASS_RMCOBJECT,
                             @twRMCObjectIx,
                             @SBO_CLASS_RMTOBJECT,
                             @twRMTObjectIx,
                             @SUBSCRIBE_REFRESH_EVENT_EX_FLAG_OPEN,
                             @twEventIz,

                             '{ }',

                             dbo.Format_Change (dbo.Format_RMTObject (@twRMTObjectIx)),

                             '{ }'

                         SET @bError = IIF (@@ROWCOUNT = 1, @@ERROR, 1)
                  END
           END

        RETURN @bError
  END
GO

/******************************************************************************************************************************/
