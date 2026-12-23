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

DROP FUNCTION IF EXISTS dbo.Format_Name_C
GO

DROP FUNCTION IF EXISTS dbo.Format_Name_T
GO

DROP FUNCTION IF EXISTS dbo.Format_Name_P
GO

DROP FUNCTION IF EXISTS dbo.Format_Name_R
GO

DROP FUNCTION IF EXISTS dbo.Format_Name
GO

CREATE FUNCTION dbo.Format_Name
(
   @wsName                  NVARCHAR (48)
)
RETURNS NVARCHAR (512)
AS
BEGIN
      RETURN ', "wsName": ' + dbo.Format_Json_String (@wsName)
  END
GO

/******************************************************************************************************************************/
