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

DROP FUNCTION IF EXISTS Format_ObjectHead;

DELIMITER $$

CREATE FUNCTION Format_ObjectHead
(
   Parent_wClass           SMALLINT,
   Parent_twObjectIx       BIGINT,
   Self_wClass             SMALLINT,
   Self_twObjectIx         BIGINT,
   wFlags                  SMALLINT,
   twEventIz               BIGINT
)
RETURNS VARCHAR (256)
DETERMINISTIC
BEGIN
      -- The object's first member, so unlike every other format it has no leading comma.
      RETURN CONCAT
             (
                '"ObjectHead": ',
                '{ ',
                   '"Parent": ',
                   '{ ',
                      '"wClass": ',     CAST(Parent_wClass     AS CHAR),
                    ', "twObjectIx": ', CAST(Parent_twObjectIx AS CHAR),
                   ' }',
                 ', "Self": ',
                   '{ ',
                      '"wClass": ',     CAST(Self_wClass       AS CHAR),
                    ', "twObjectIx": ', CAST(Self_twObjectIx   AS CHAR),
                   ' }',
                 ', "twEventIz": ',     CAST(twEventIz         AS CHAR),
                 ', "wFlags": ',        CAST(wFlags            AS CHAR),
                ' }'
             );
END$$
  
DELIMITER ;

/* ************************************************************************************************************************** */
