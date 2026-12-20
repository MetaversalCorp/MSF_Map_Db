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

DROP FUNCTION IF EXISTS Format_Orbit_Spin;

DROP FUNCTION IF EXISTS Format_Orbit;

DELIMITER $$

CREATE FUNCTION Format_Orbit
(
   dttxPeriod               BIGINT,
   dttxOrigin               BIGINT,
   dA                       DOUBLE,
   dB                       DOUBLE,
   Precession_dX            DOUBLE,
   Precession_dY            DOUBLE,
   Precession_dZ            DOUBLE,
   Axis_dX                  DOUBLE,
   Axis_dY                  DOUBLE
)
RETURNS VARCHAR (512)
DETERMINISTIC
BEGIN
      DECLARE Axis_dZ DOUBLE DEFAULT SQRT (GREATEST (1 - Axis_dX * Axis_dX - Axis_dY * Axis_dY, 0));

      RETURN CONCAT
             (
                ', "Orbit": ',
                '{ ',
                   '"dttxPeriod": ',   CAST(dttxPeriod AS CHAR),
                 ', "dttxOrigin": ',   CAST(dttxOrigin AS CHAR),
                 ', "dA": ',           Format_Double  (dA),
                 ', "dB": ',           Format_Double  (dB),
                 ', "d3Precession": ', Format_Double3 (Precession_dX, Precession_dY, Precession_dZ),
                 ', "dv3Axis": ',      Format_Double3 (Axis_dX,       Axis_dY,       Axis_dZ      ),
                ' }'
             );
END$$
  
DELIMITER ;

DROP FUNCTION IF EXISTS Format_Spin;

DELIMITER $$

CREATE FUNCTION Format_Spin
(
   dttxPeriod               BIGINT,
   dttxOrigin               BIGINT
)
RETURNS VARCHAR (256)
DETERMINISTIC
BEGIN
      RETURN CONCAT (', "Spin": { "dttxPeriod": ', CAST(dttxPeriod AS CHAR), ', "dttxOrigin": ', CAST(dttxOrigin AS CHAR), ' }');
END$$
  
DELIMITER ;

DROP FUNCTION IF EXISTS Format_Ring;

DELIMITER $$

CREATE FUNCTION Format_Ring
(
   dA                       DOUBLE,
   dB                       DOUBLE
)
RETURNS VARCHAR (256)
DETERMINISTIC
BEGIN
      RETURN CONCAT (', "Ring": { "dInner": ', Format_Double (dB), ', "dOuter": ', Format_Double (dA), ' }');
END$$
  
DELIMITER ;

/* ************************************************************************************************************************** */
