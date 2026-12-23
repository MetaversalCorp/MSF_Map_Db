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

/* ************************************************************************************************************************** */

DROP FUNCTION IF EXISTS Format_Digits;

DELIMITER $$

-- d rounded to nDigit significant digits, as a JSON number: a mantissa from 1 to 10 without trailing zeros, then
-- e+n or e-n unless the exponent is 0 (149598023000 at 9 digits is 1.49598023e+11). The rounding is done in decimal
-- on the digits CAST writes, which read back as exactly d, so it adds no error of its own.
CREATE FUNCTION Format_Digits
(
   d                        DOUBLE,
   nDigit                   INT
)
RETURNS VARCHAR (32)
DETERMINISTIC
BEGIN
       DECLARE sNumber   VARCHAR (64)     DEFAULT LOWER (CAST (ABS (d) AS CHAR));
       DECLARE sSign     VARCHAR (1)      DEFAULT IF (d < 0, '-', '');
       DECLARE sDigit    VARCHAR (64);
       DECLARE dMantissa DECIMAL (18, 16);
       DECLARE sMantissa VARCHAR (64);
       DECLARE nE        INT;
       DECLARE nPoint    INT;
       DECLARE nLead     INT;
       DECLARE nExponent INT              DEFAULT 0;
       DECLARE sResult   VARCHAR (32)     DEFAULT '0';

           SET nE = LOCATE ('e', sNumber);
            IF nE > 0
          THEN
                    SET nExponent = CAST (SUBSTRING (sNumber, nE + 1) AS SIGNED);
                    SET sNumber   = LEFT (sNumber, nE - 1);
        END IF ;

           SET nPoint = LOCATE ('.', sNumber);
            IF nPoint = 0
          THEN
                    SET nPoint = LENGTH (sNumber) + 1;
        END IF ;

           -- The significant digits, padded to 17, and the power of ten of the first.
           SET sDigit = REPLACE (sNumber, '.', '');
           SET nLead  = LENGTH (sDigit) - LENGTH (TRIM(LEADING '0' FROM sDigit));

            IF nLead < LENGTH (sDigit)
          THEN
                    SET sDigit    = LEFT (CONCAT (SUBSTRING (sDigit, nLead + 1), REPEAT ('0', 17)), 17);
                    SET nExponent = nExponent + nPoint - 2 - nLead;

                    SET dMantissa = ROUND (CAST (CONCAT (LEFT (sDigit, 1), '.', SUBSTRING (sDigit, 2, 16)) AS DECIMAL (18, 16)), nDigit - 1);

                     IF dMantissa >= 10
                   THEN
                             SET dMantissa = 1;
                             SET nExponent = nExponent + 1;
                 END IF ;

                    SET sMantissa = TRIM(TRAILING '.' FROM TRIM(TRAILING '0' FROM CAST (dMantissa AS CHAR)));

                    SET sResult = CONCAT (sSign, sMantissa, IF (nExponent = 0, '', CONCAT ('e', IF (nExponent > 0, '+', ''), nExponent)));
        END IF ;

        RETURN sResult;
END$$
  
DELIMITER ;

/* ************************************************************************************************************************** */
