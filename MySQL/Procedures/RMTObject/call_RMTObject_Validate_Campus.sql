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

DROP PROCEDURE IF EXISTS call_RMTObject_Validate_Campus;

DELIMITER $$

CREATE PROCEDURE call_RMTObject_Validate_Campus
(
   IN    ObjectHead_Parent_wClass      SMALLINT,
   IN    ObjectHead_Parent_twObjectIx  BIGINT,
   IN    twRMTObjectIx                 BIGINT,
   IN    dLatitude_Min                 DOUBLE,
   IN    dLatitude_Max                 DOUBLE,
   IN    dLongitude_Min                DOUBLE,
   IN    dLongitude_Max                DOUBLE,
   INOUT nError                        INT
)
BEGIN
       DECLARE SBO_CLASS_RMTOBJECT                       INT DEFAULT 72;

       DECLARE dRadius_X DOUBLE DEFAULT 0;
       DECLARE dRadius_Y DOUBLE DEFAULT 0;
       DECLARE dRadius_Z DOUBLE DEFAULT 0;

            IF dLatitude_Min IS NULL OR dLatitude_Min <> dLatitude_Min
          THEN
                   CALL call_Error (21, 'dLatitude_Min is NULL or NaN',  nError);
        ELSEIF dLatitude_Min NOT BETWEEN -90 AND 90
          THEN
                   CALL call_Error (21, 'dLatitude_Min is invalid',      nError);
        END IF ;

            IF dLatitude_Max IS NULL OR dLatitude_Max <> dLatitude_Max
          THEN
                   CALL call_Error (21, 'dLatitude_Max is NULL or NaN',  nError);
        ELSEIF dLatitude_Max NOT BETWEEN -90 AND 90
          THEN
                   CALL call_Error (21, 'dLatitude_Max is invalid',      nError);
        END IF ;

            IF dLongitude_Min IS NULL OR dLongitude_Min <> dLongitude_Min
          THEN
                   CALL call_Error (21, 'dLongitude_Min is NULL or NaN', nError);
        ELSEIF dLongitude_Min NOT BETWEEN -180 AND 180
          THEN
                   CALL call_Error (21, 'dLongitude_Min is invalid',     nError);
        END IF ;

            IF dLongitude_Max IS NULL OR dLongitude_Max <> dLongitude_Max
          THEN
                   CALL call_Error (21, 'dLongitude_Max is NULL or NaN', nError);
        ELSEIF dLongitude_Max NOT BETWEEN -180 AND 180
          THEN
                   CALL call_Error (21, 'dLongitude_Max is invalid',     nError);
        END IF ;

            -- A campus stands on the ellipsoid of the Geo mantle above it

            IF ObjectHead_Parent_wClass = SBO_CLASS_RMTOBJECT
          THEN
                   CALL call_RMTObject_Mantle_Geo (ObjectHead_Parent_twObjectIx, dRadius_X, dRadius_Y, dRadius_Z);
        END IF ;

            IF dRadius_X = 0
          THEN
                   CALL call_Error (21, 'A campus needs a Geo mantle with three radii', nError);
        END IF ;
END$$
  
DELIMITER ;

/* ************************************************************************************************************************** */
