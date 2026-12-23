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

DROP FUNCTION IF EXISTS dbo.Format_Double
GO

-- @d with the fewest significant digits (15 to 17) that read back as exactly @d.
CREATE FUNCTION dbo.Format_Double
(
   @d   FLOAT (53)
)
RETURNS NVARCHAR (32)
AS
BEGIN
      DECLARE @nDigit  INT           = 15,
              @sResult NVARCHAR (32) = dbo.Format_Digits (@d, 15)

        WHILE @nDigit < 17  AND  CAST (@sResult AS FLOAT (53)) <> @d
        BEGIN
              SET @nDigit  = @nDigit + 1
              SET @sResult = dbo.Format_Digits (@d, @nDigit)
          END

       RETURN @sResult
  END
GO

/******************************************************************************************************************************/
