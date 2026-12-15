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

DROP FUNCTION IF EXISTS Format_Properties_C;

DELIMITER $$

CREATE FUNCTION Format_Properties_C
(
   bType                    TINYINT UNSIGNED,
   fMass                    FLOAT,
   fGravity                 FLOAT,
   fColor                   FLOAT,
   fBrightness              FLOAT,
   fReflectivity            FLOAT
)
RETURNS VARCHAR (256)
DETERMINISTIC
BEGIN
       DECLARE MVO_RMCOBJECT_TYPE_STAR                    INT DEFAULT 10;

       -- A star's fColor holds its temperature in kelvin; everything else holds 0xRRGGBB.
       DECLARE nColor INT DEFAULT CAST(ROUND (fColor) AS SIGNED);

        RETURN CONCAT
               (
                  ', "fMass": ',    Format_Float (fMass),
                  ', "fGravity": ', Format_Float (fGravity),
                  IF (bType = MVO_RMCOBJECT_TYPE_STAR, CONCAT (', "fTemperature": ', nColor), CONCAT (', "rgbColor": "', LPAD (HEX (nColor & 0xFFFFFF), 6, '0'), '"')),
                  IF (fBrightness   >= 0, CONCAT (', "fBrightness": ',   Format_Float (fBrightness)),   ''),
                  IF (fReflectivity >= 0, CONCAT (', "fReflectivity": ', Format_Float (fReflectivity)), '')
               );
END$$
  
DELIMITER ;

/* ************************************************************************************************************************** */
