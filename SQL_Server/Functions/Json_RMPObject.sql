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

DROP FUNCTION IF EXISTS dbo.Json_RMPObject
GO

DROP FUNCTION IF EXISTS dbo.Format_RMPObject
GO

-- The object's fields, without its head or child count: an open event's child.
CREATE FUNCTION dbo.Format_RMPObject
(
   @twRMPObjectIx            BIGINT
)
RETURNS NVARCHAR (MAX)
AS
BEGIN
       DECLARE @sObject NVARCHAR (MAX)

        SELECT @sObject = CONCAT
               (
                    dbo.Format_Type_P
                    (
                       p.Type_bType,
                       p.Type_bSubtype,
                       p.Type_bFiction,
                       p.Type_bMovable
                    ),
                    dbo.Format_Name
                    (
                       p.Name_wsRMPObjectId
                    ),
                    dbo.Format_Position
                    (
                       p.Transform_Position_dX,
                       p.Transform_Position_dY,
                       p.Transform_Position_dZ
                    ),
                    dbo.Format_Rotation
                    (
                       p.Transform_Rotation_dX,
                       p.Transform_Rotation_dY,
                       p.Transform_Rotation_dZ,
                       p.Transform_Rotation_dW
                    ),
                    dbo.Format_Scale
                    (
                       p.Transform_Scale_dX,
                       p.Transform_Scale_dY,
                       p.Transform_Scale_dZ
                    ),
                    dbo.Format_Bound
                    (
                       p.Bound_dX,
                       p.Bound_dY,
                       p.Bound_dZ
                    ),
                    dbo.Format_Resource
                    (
                       p.Type_bSubtype,
                       p.Resource_qwResource,
                       p.Resource_sName,
                       p.Resource_sReference
                    )
               )
          FROM dbo.RMPObject AS p
         WHERE p.ObjectHead_Self_twObjectIx = @twRMPObjectIx

        RETURN @sObject
  END
GO

CREATE FUNCTION dbo.Json_RMPObject
(
   @twRMPObjectIx            BIGINT,
   @wFlags                   SMALLINT
)
RETURNS NVARCHAR (MAX)
AS
BEGIN
       DECLARE @SBO_CLASS_RMPOBJECT                       INT = 73

       DECLARE @nChildren INT,
               @sObject   NVARCHAR (MAX)

           SET @nChildren = (SELECT COUNT (*) FROM dbo.RMPObject WHERE ObjectHead_Parent_wClass = @SBO_CLASS_RMPOBJECT AND ObjectHead_Parent_twObjectIx = @twRMPObjectIx)

        SELECT @sObject = CONCAT
               (
                 '{ ',
                    dbo.Format_ObjectHead
                    (
                       p.ObjectHead_Parent_wClass,
                       p.ObjectHead_Parent_twObjectIx,
                       p.ObjectHead_Self_wClass,
                       p.ObjectHead_Self_twObjectIx,
                       @wFlags,
                       p.ObjectHead_twEventIz
                    ),
                    dbo.Format_RMPObject (@twRMPObjectIx),
                 ', "nChildren": ', @nChildren,
                 ' }'
               )
          FROM dbo.RMPObject AS p
         WHERE p.ObjectHead_Self_twObjectIx = @twRMPObjectIx

        RETURN @sObject
  END
GO

/******************************************************************************************************************************/
