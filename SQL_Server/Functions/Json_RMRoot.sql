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

DROP FUNCTION IF EXISTS dbo.Json_RMRoot
GO

CREATE FUNCTION dbo.Json_RMRoot
(
   @twRMRootIx               BIGINT,
   @wFlags                   SMALLINT
)
RETURNS NVARCHAR (MAX)
AS
BEGIN
       DECLARE @sObject NVARCHAR (MAX)

        SELECT @sObject = CONCAT
               (
                 '{ ',
                    dbo.Format_ObjectHead
                    (
                       r.ObjectHead_Parent_wClass,
                       r.ObjectHead_Parent_twObjectIx,
                       r.ObjectHead_Self_wClass,
                       r.ObjectHead_Self_twObjectIx,
                       @wFlags,
                       r.ObjectHead_twEventIz
                    ),
                    dbo.Format_Name
                    (
                       r.Name_wsRMRootId
                    ),
                    dbo.Format_Owner
                    (
                       r.Owner_twRPersonaIx
                    ),
                 ' }'
               )
          FROM dbo.RMRoot AS r
         WHERE r.ObjectHead_Self_twObjectIx = @twRMRootIx

        RETURN @sObject
  END
GO

/******************************************************************************************************************************/
