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

DROP FUNCTION IF EXISTS dbo.Json_RMTObject
GO

DROP FUNCTION IF EXISTS dbo.Format_RMTObject
GO

-- The object's fields, without its head or child count: an open event's child.
CREATE FUNCTION dbo.Format_RMTObject
(
   @twRMTObjectIx            BIGINT
)
RETURNS NVARCHAR (MAX)
AS
BEGIN
       DECLARE @sObject NVARCHAR (MAX)

        SELECT @sObject = CONCAT
               (
                    dbo.Format_Type_T
                    (
                       t.Type_bType,
                       t.Type_bSubtype,
                       t.Type_bFiction
                    ),
                    dbo.Format_Name
                    (
                       t.Name_wsRMTObjectId
                    ),
                    dbo.Format_Position
                    (
                       t.Transform_Position_dX,
                       t.Transform_Position_dY,
                       t.Transform_Position_dZ
                    ),
                    dbo.Format_Rotation
                    (
                       t.Transform_Rotation_dX,
                       t.Transform_Rotation_dY,
                       t.Transform_Rotation_dZ,
                       t.Transform_Rotation_dW
                    ),
                    dbo.Format_Scale
                    (
                       t.Transform_Scale_dX,
                       t.Transform_Scale_dY,
                       t.Transform_Scale_dZ
                    ),
                    dbo.Format_Bound
                    (
                       t.Bound_dX,
                       t.Bound_dY,
                       t.Bound_dZ
                    ),
                    dbo.Format_Resource
                    (
                       t.Type_bSubtype,
                       t.Resource_qwResource,
                       t.Resource_sName,
                       t.Resource_sReference
                    ),
                    dbo.Format_Properties_T
                    (
                       t.Properties_bLockToGround,
                       t.Properties_bYouth,
                       t.Properties_bAdult,
                       t.Properties_bAvatar
                    )
               )
          FROM dbo.RMTObject AS t
         WHERE t.ObjectHead_Self_twObjectIx = @twRMTObjectIx

        RETURN @sObject
  END
GO

CREATE FUNCTION dbo.Json_RMTObject
(
   @twRMTObjectIx            BIGINT,
   @wFlags                   SMALLINT
)
RETURNS NVARCHAR (MAX)
AS
BEGIN
       DECLARE @SBO_CLASS_RMTOBJECT                       INT = 72

       DECLARE @nChildren INT,
               @sObject   NVARCHAR (MAX)

           SET @nChildren = (SELECT COUNT (*) FROM dbo.RMTObject WHERE ObjectHead_Parent_wClass = @SBO_CLASS_RMTOBJECT AND ObjectHead_Parent_twObjectIx = @twRMTObjectIx)
                          + (SELECT COUNT (*) FROM dbo.RMPObject WHERE ObjectHead_Parent_wClass = @SBO_CLASS_RMTOBJECT AND ObjectHead_Parent_twObjectIx = @twRMTObjectIx)

        SELECT @sObject = CONCAT
               (
                 '{ ',
                    dbo.Format_ObjectHead
                    (
                       t.ObjectHead_Parent_wClass,
                       t.ObjectHead_Parent_twObjectIx,
                       t.ObjectHead_Self_wClass,
                       t.ObjectHead_Self_twObjectIx,
                       @wFlags,
                       t.ObjectHead_twEventIz
                    ),
                    dbo.Format_RMTObject (@twRMTObjectIx),
                 ', "nChildren": ', @nChildren,
                 ' }'
               )
          FROM dbo.RMTObject AS t
         WHERE t.ObjectHead_Self_twObjectIx = @twRMTObjectIx

        RETURN @sObject
  END
GO

/******************************************************************************************************************************/
