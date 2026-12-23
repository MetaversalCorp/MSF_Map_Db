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

DROP FUNCTION IF EXISTS Format_Name_C;
DROP FUNCTION IF EXISTS Format_Name_T;
DROP FUNCTION IF EXISTS Format_Name_P;
DROP FUNCTION IF EXISTS Format_Name_R;

DROP FUNCTION IF EXISTS Format_Name;

DELIMITER $$

CREATE FUNCTION Format_Name
(
   wsName                  VARCHAR (48)
)
RETURNS VARCHAR (512)
DETERMINISTIC
BEGIN
      RETURN CONCAT (', "wsName": ', Format_Json_String (wsName));
END$$
  
DELIMITER ;

/* ************************************************************************************************************************** */
