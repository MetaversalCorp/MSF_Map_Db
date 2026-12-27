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

DROP PROCEDURE IF EXISTS call_RMTObject_Validate_Coord_Geo;

DELIMITER $$

CREATE PROCEDURE call_RMTObject_Validate_Coord_Geo
(
   IN    ObjectHead_Parent_wClass      SMALLINT,
   IN    ObjectHead_Parent_twObjectIx  BIGINT,
   IN    twRMTObjectIx                 BIGINT,
   IN    dLatitude                     DOUBLE,
   IN    dLongitude                    DOUBLE,
   IN    dAltitude                     DOUBLE,
   INOUT nError                        INT
)
BEGIN
       DECLARE SBO_CLASS_RMTOBJECT                       INT DEFAULT 72;

       DECLARE dRadius_X DOUBLE DEFAULT 0;
       DECLARE dRadius_Y DOUBLE DEFAULT 0;
       DECLARE dRadius_Z DOUBLE DEFAULT 0;

            IF dLatitude IS NULL OR dLatitude <> dLatitude
          THEN
                   CALL call_Error (21, 'dLatitude is NULL or NaN',  nError);
        ELSEIF dLatitude NOT BETWEEN -90 AND 90
          THEN
                   CALL call_Error (21, 'dLatitude is invalid',      nError);
        END IF ;

            IF dLongitude IS NULL OR dLongitude <> dLongitude
          THEN
                   CALL call_Error (21, 'dLongitude is NULL or NaN', nError);
        ELSEIF dLongitude NOT BETWEEN -180 AND 180
          THEN
                   CALL call_Error (21, 'dLongitude is invalid',     nError);
        END IF ;

            IF dAltitude IS NULL OR dAltitude <> dAltitude
          THEN
                   CALL call_Error (21, 'dAltitude is NULL or NaN',  nError);
        END IF ;

            -- A Geo place stands on the ellipsoid of the Geo mantle above it

            IF ObjectHead_Parent_wClass = SBO_CLASS_RMTOBJECT
          THEN
                   CALL call_RMTObject_Mantle_Geo (ObjectHead_Parent_twObjectIx, dRadius_X, dRadius_Y, dRadius_Z);
        END IF ;

            IF dRadius_X = 0
          THEN
                   CALL call_Error (21, 'Geo needs a Geo mantle with three radii', nError);
        END IF ;

            IF nError = 0
          THEN
                     -- validate position is inside parent's bound
                    SET nError = nError;
        END IF ;
END$$
  
DELIMITER ;

/* ************************************************************************************************************************** */
