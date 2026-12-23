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

DROP FUNCTION IF EXISTS Format_Attachment;

DROP FUNCTION IF EXISTS Format_Resource;

DELIMITER $$

-- An attachment point (subtype 255) sends its reference as sAttachment; everything else sends a Resource.
CREATE FUNCTION Format_Resource
(
   bSubtype                 TINYINT UNSIGNED,
   qwResource               BIGINT,
   sName                    VARCHAR (48),
   sReference               VARCHAR (128)
)
RETURNS VARCHAR (2048)
DETERMINISTIC
BEGIN
       DECLARE n        INT;
       DECLARE sName_   VARCHAR (128);

           SET sName_ = sName;

            IF SUBSTRING(sName, 1, 1) = '~'
          THEN
                    SET n = LOCATE (':', sName);
                     IF n > 0 AND LENGTH (sName) = n + 10
                   THEN
                             SET sName_ = CONCAT ('https://', SUBSTRING(sName, 2, n - 2), '-cdn.rp1.com/sector/', SUBSTRING(sName, n + 1, 1), '/', SUBSTRING(sName, n + 2, 3), '/', SUBSTRING(sName, n + 5, 3), '/', SUBSTRING(sName, n + 1, 10), '.json');
                 END IF ;
        END IF ;

        RETURN IF
               (
                  bSubtype = 255,
                  CONCAT (', "sAttachment": ', Format_Json_String (sReference)),
                  CONCAT
                  (
                     ', "Resource": ',
                     '{ ',
                        '"qwResource": ',  CAST(qwResource AS CHAR),
                      ', "sName": ',       Format_Json_String (sName_),
                      ', "sReference": ',  Format_Json_String (sReference),
                     ' }'
                  )
               );
END$$
  
DELIMITER ;

/* ************************************************************************************************************************** */
