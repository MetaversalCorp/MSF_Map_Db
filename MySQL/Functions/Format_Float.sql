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

DROP FUNCTION IF EXISTS Format_Float;

DELIMITER $$

-- d with the fewest significant digits (6 to 9) that read back as exactly d.
CREATE FUNCTION Format_Float
(
   d   FLOAT
)
RETURNS VARCHAR (32)
DETERMINISTIC
BEGIN
       DECLARE nDigit  INT          DEFAULT 6;
       DECLARE sResult VARCHAR (32) DEFAULT Format_Digits (d, 6);
       DECLARE fCheck  FLOAT;

           SET fCheck = sResult + 0;

         WHILE nDigit < 9  AND  fCheck <> d
            DO
                    SET nDigit  = nDigit + 1;
                    SET sResult = Format_Digits (d, nDigit);
                    SET fCheck  = sResult + 0;
     END WHILE ;

        RETURN sResult;
END$$
  
DELIMITER ;

/* ************************************************************************************************************************** */
