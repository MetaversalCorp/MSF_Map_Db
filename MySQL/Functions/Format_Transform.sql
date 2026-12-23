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

DROP FUNCTION IF EXISTS Format_Transform;

DROP FUNCTION IF EXISTS Format_Precession;

DELIMITER $$

CREATE FUNCTION Format_Precession
(
   dX                       DOUBLE,
   dY                       DOUBLE,
   dZ                       DOUBLE
)
RETURNS VARCHAR (256)
DETERMINISTIC
BEGIN
      RETURN CONCAT (', "dv3Precession": ', Format_Double3 (dX, dY, dZ));
END$$
  
DELIMITER ;

DROP FUNCTION IF EXISTS Format_Position;

DELIMITER $$

CREATE FUNCTION Format_Position
(
   dX                       DOUBLE,
   dY                       DOUBLE,
   dZ                       DOUBLE
)
RETURNS VARCHAR (256)
DETERMINISTIC
BEGIN
      RETURN CONCAT (', "dp3Position": ', Format_Double3 (dX, dY, dZ));
END$$
  
DELIMITER ;

DROP FUNCTION IF EXISTS Format_Rotation;

DELIMITER $$

CREATE FUNCTION Format_Rotation
(
   dX                       DOUBLE,
   dY                       DOUBLE,
   dZ                       DOUBLE,
   dW                       DOUBLE
)
RETURNS VARCHAR (256)
DETERMINISTIC
BEGIN
      RETURN CONCAT (', "dq4Rotation": ', Format_Double4 (dX, dY, dZ, dW));
END$$
  
DELIMITER ;

DROP FUNCTION IF EXISTS Format_Scale;

DELIMITER $$

CREATE FUNCTION Format_Scale
(
   dX                       DOUBLE,
   dY                       DOUBLE,
   dZ                       DOUBLE
)
RETURNS VARCHAR (256)
DETERMINISTIC
BEGIN
      RETURN CONCAT (', "dd3Scale": ', Format_Double3 (dX, dY, dZ));
END$$
  
DELIMITER ;

DROP FUNCTION IF EXISTS Format_Placement_C;

DELIMITER $$

-- A celestial object's Orbit_Spin columns, Transform_Position, fBrightness and fReflectivity, sent
-- as its form reads them. A change to any of them sends all of them.
CREATE FUNCTION Format_Placement_C
(
   bType                    TINYINT UNSIGNED,
   dttxPeriod               BIGINT,
   dttxOrigin               BIGINT,
   dA                       DOUBLE,
   dB                       DOUBLE,
   Position_dX              DOUBLE,
   Position_dY              DOUBLE,
   Position_dZ              DOUBLE,
   fBrightness              FLOAT,
   fReflectivity            FLOAT
)
RETURNS VARCHAR (1024)
DETERMINISTIC
BEGIN
       DECLARE MVO_RMCOBJECT_TYPE_STAR                    INT DEFAULT 10;
       DECLARE MVO_RMCOBJECT_TYPE_PLANET                  INT DEFAULT 12;
       DECLARE MVO_RMCOBJECT_TYPE_MOON                    INT DEFAULT 14;
       DECLARE MVO_RMCOBJECT_TYPE_DEBRIS                  INT DEFAULT 16;
       DECLARE MVO_RMCOBJECT_TYPE_SATELLITE               INT DEFAULT 18;

        -- An orbit carries its axis in fBrightness and fReflectivity.
        RETURN CASE
                  WHEN dttxPeriod <> 0  AND  dA > 0  AND  dB > 0
                  THEN Format_Orbit (dttxPeriod, dttxOrigin, dA, dB, Position_dX, Position_dY, Position_dZ, fBrightness, fReflectivity)
                  ELSE CONCAT
                       (
                          CASE
                             WHEN dttxPeriod <> 0  AND  dA = 0  AND  dB = 0
                             THEN CONCAT (Format_Spin (dttxPeriod, dttxOrigin), Format_Position (Position_dX, Position_dY, Position_dZ))
                             WHEN dttxPeriod  = 0  AND  dA > 0  AND  dB > 0
                             THEN Format_Ring (dA, dB)
                             WHEN bType IN (MVO_RMCOBJECT_TYPE_STAR, MVO_RMCOBJECT_TYPE_PLANET, MVO_RMCOBJECT_TYPE_MOON, MVO_RMCOBJECT_TYPE_DEBRIS, MVO_RMCOBJECT_TYPE_SATELLITE)
                             THEN Format_Precession (Position_dX, Position_dY, Position_dZ)
                             ELSE Format_Position (Position_dX, Position_dY, Position_dZ)
                          END,
                          IF (fBrightness   >= 0, CONCAT (', "fBrightness": ',   Format_Float (fBrightness)),   ''),
                          IF (fReflectivity >= 0, CONCAT (', "fReflectivity": ', Format_Float (fReflectivity)), '')
                       )
               END;
END$$
  
DELIMITER ;

/* ************************************************************************************************************************** */
