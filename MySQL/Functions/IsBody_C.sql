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

DROP FUNCTION IF EXISTS IsBody_C;

DELIMITER $$

CREATE FUNCTION IsBody_C
(
   twRMCObjectIx              BIGINT
)
RETURNS INT
DETERMINISTIC
BEGIN
      DECLARE MVO_RMCOBJECT_TYPE_STAR                    INT DEFAULT 10;
      DECLARE MVO_RMCOBJECT_TYPE_PLANET                  INT DEFAULT 12;
      DECLARE MVO_RMCOBJECT_TYPE_MOON                    INT DEFAULT 14;
      DECLARE MVO_RMCOBJECT_TYPE_DEBRIS                  INT DEFAULT 16;
      DECLARE MVO_RMCOBJECT_TYPE_SATELLITE               INT DEFAULT 18;

      DECLARE nCount INT;

       -- A body is a star, planet, moon, debris or satellite. Its Position columns hold its axial precession.
       SELECT COUNT(*)
         INTO nCount
         FROM RMCObject
        WHERE ObjectHead_Self_twObjectIx = twRMCObjectIx
          AND Type_bType   IN (MVO_RMCOBJECT_TYPE_STAR, MVO_RMCOBJECT_TYPE_PLANET, MVO_RMCOBJECT_TYPE_MOON, MVO_RMCOBJECT_TYPE_DEBRIS, MVO_RMCOBJECT_TYPE_SATELLITE);

       RETURN IF (nCount > 0, 1, 0);
END$$
  
DELIMITER ;

/* ************************************************************************************************************************** */
