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

DROP FUNCTION IF EXISTS IsRing_C;

DELIMITER $$

CREATE FUNCTION IsRing_C
(
   twRMCObjectIx              BIGINT
)
RETURNS INT
DETERMINISTIC
BEGIN
      DECLARE MVO_RMCOBJECT_TYPE_DEBRIS                  INT DEFAULT 16;
      DECLARE MVO_RMCOBJECT_SUBTYPE_DEBRIS_RING          INT DEFAULT 1;

      DECLARE nCount INT;

       -- A ring is a debris body whose subtype is ring.
       SELECT COUNT(*)
         INTO nCount
         FROM RMCObject
        WHERE ObjectHead_Self_twObjectIx = twRMCObjectIx
          AND Type_bType    = MVO_RMCOBJECT_TYPE_DEBRIS
          AND Type_bSubtype = MVO_RMCOBJECT_SUBTYPE_DEBRIS_RING;

       RETURN IF (nCount > 0, 1, 0);
END$$
  
DELIMITER ;

/* ************************************************************************************************************************** */
