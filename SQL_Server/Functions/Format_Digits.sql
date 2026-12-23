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

DROP FUNCTION IF EXISTS dbo.Format_Digits
GO

-- @d rounded to @nDigit significant digits, as a JSON number: a mantissa from 1 to 10 without trailing zeros, then
-- e+n or e-n unless the exponent is 0 (149598023000 at 9 digits is 1.49598023e+11). The rounding is done in decimal
-- on the 17 digits CONVERT style 3 writes, which read back as exactly @d, so it adds no error of its own.
CREATE FUNCTION dbo.Format_Digits
(
   @d                        FLOAT (53),
   @nDigit                   INT
)
RETURNS NVARCHAR (32)
AS
BEGIN
      DECLARE @sNumber   VARCHAR (32) = CONVERT (VARCHAR (32), ABS (@d), 3),
              @sSign     VARCHAR (1)  = IIF (@d < 0, '-', ''),
              @sDigit    VARCHAR (64),
              @dMantissa DECIMAL (18, 16),
              @sMantissa VARCHAR (64),
              @nE        INT,
              @nPoint    INT,
              @nLead     INT,
              @nExponent INT          = 0,
              @sResult   VARCHAR (32) = '0'

          SET @nE = CHARINDEX ('E', UPPER (@sNumber))
           IF @nE > 0
        BEGIN
              SET @nExponent = CAST (SUBSTRING (@sNumber, @nE + 1, 8) AS INT)
              SET @sNumber   = LEFT (@sNumber, @nE - 1)
          END

          SET @nPoint = CHARINDEX ('.', @sNumber)
           IF @nPoint = 0
              SET @nPoint = LEN (@sNumber) + 1

          -- The significant digits, padded to 17, and the power of ten of the first.
          SET @sDigit = REPLACE (@sNumber, '.', '')
          SET @nLead  = PATINDEX ('%[^0]%', @sDigit) - 1

           IF @nLead >= 0
        BEGIN
              SET @sDigit    = LEFT (SUBSTRING (@sDigit, @nLead + 1, 64) + REPLICATE ('0', 17), 17)
              SET @nExponent = @nExponent + @nPoint - 2 - @nLead

              SET @dMantissa = ROUND (CAST (LEFT (@sDigit, 1) + '.' + SUBSTRING (@sDigit, 2, 16) AS DECIMAL (18, 16)), @nDigit - 1)

               IF @dMantissa >= 10
            BEGIN
                  SET @dMantissa = 1
                  SET @nExponent = @nExponent + 1
              END

              SET @sMantissa = CAST (@dMantissa AS VARCHAR (64))

               IF CHARINDEX ('.', @sMantissa) > 0
            BEGIN
                  SET @sMantissa = REVERSE (@sMantissa)
                  SET @sMantissa = SUBSTRING (@sMantissa, PATINDEX ('%[^0]%', @sMantissa), 64)
                   IF LEFT (@sMantissa, 1) = '.'
                      SET @sMantissa = SUBSTRING (@sMantissa, 2, 64)
                  SET @sMantissa = REVERSE (@sMantissa)
              END

              SET @sResult = CONCAT (@sSign, @sMantissa, IIF (@nExponent = 0, '', CONCAT ('e', IIF (@nExponent > 0, '+', ''), @nExponent)))
          END

       RETURN @sResult
  END
GO

/******************************************************************************************************************************/
