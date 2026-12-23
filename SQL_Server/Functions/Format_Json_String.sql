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

DROP FUNCTION IF EXISTS dbo.Format_Json_String
GO

-- @s as a JSON string: in quotes, with quotes, backslashes and control characters escaped.
CREATE FUNCTION dbo.Format_Json_String
(
   @s                        NVARCHAR (MAX)
)
RETURNS NVARCHAR (MAX)
AS
BEGIN
      -- STRING_ESCAPE also escapes /, which JSON doesn't need. Every / it writes follows its own \, so dropping that \
      -- is exact.
      RETURN '"' + REPLACE (STRING_ESCAPE (@s, 'json'), '\/', '/') + '"'
  END
GO

/******************************************************************************************************************************/
