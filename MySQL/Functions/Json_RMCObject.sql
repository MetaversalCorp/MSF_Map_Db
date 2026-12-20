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

DROP FUNCTION IF EXISTS Json_RMCObject;

DELIMITER $$

CREATE FUNCTION Json_RMCObject
(
   twRMCObjectIx            BIGINT,
   wFlags                   SMALLINT
)
RETURNS TEXT
READS SQL DATA
BEGIN
       DECLARE SBO_CLASS_RMCOBJECT                        INT DEFAULT 71;

       DECLARE MVO_RMCOBJECT_TYPE_STAR                    INT DEFAULT 10;
       DECLARE MVO_RMCOBJECT_TYPE_PLANET                  INT DEFAULT 12;
       DECLARE MVO_RMCOBJECT_TYPE_MOON                    INT DEFAULT 14;
       DECLARE MVO_RMCOBJECT_TYPE_DEBRIS                  INT DEFAULT 16;
       DECLARE MVO_RMCOBJECT_TYPE_SATELLITE               INT DEFAULT 18;

       -- How the Orbit_Spin columns and Transform_Position are read.
       DECLARE FORM_ORBIT                                 INT DEFAULT 0;
       DECLARE FORM_SPIN                                  INT DEFAULT 1;
       DECLARE FORM_RING                                  INT DEFAULT 2;
       DECLARE FORM_PRECESSION                            INT DEFAULT 3;
       DECLARE FORM_POSITION                              INT DEFAULT 4;

       DECLARE nChildren INT;
       DECLARE nForm     INT;
       DECLARE sObject   TEXT;

           SET nChildren = (SELECT COUNT(*) FROM RMCObject WHERE ObjectHead_Parent_wClass = SBO_CLASS_RMCOBJECT AND ObjectHead_Parent_twObjectIx = twRMCObjectIx)
                         + (SELECT COUNT(*) FROM RMTObject WHERE ObjectHead_Parent_wClass = SBO_CLASS_RMCOBJECT AND ObjectHead_Parent_twObjectIx = twRMCObjectIx);

        SELECT CASE
                  WHEN c.Orbit_Spin_dttxPeriod <> 0  AND  c.Orbit_Spin_dA > 0  AND  c.Orbit_Spin_dB > 0  THEN FORM_ORBIT
                  WHEN c.Orbit_Spin_dttxPeriod <> 0  AND  c.Orbit_Spin_dA = 0  AND  c.Orbit_Spin_dB = 0  THEN FORM_SPIN
                  WHEN c.Orbit_Spin_dttxPeriod  = 0  AND  c.Orbit_Spin_dA > 0  AND  c.Orbit_Spin_dB > 0  THEN FORM_RING
                  WHEN c.Type_bType IN (MVO_RMCOBJECT_TYPE_STAR, MVO_RMCOBJECT_TYPE_PLANET, MVO_RMCOBJECT_TYPE_MOON, MVO_RMCOBJECT_TYPE_DEBRIS, MVO_RMCOBJECT_TYPE_SATELLITE)
                                                                                                         THEN FORM_PRECESSION
                  ELSE                                                                                        FORM_POSITION
               END
          INTO nForm
          FROM RMCObject AS c
         WHERE c.ObjectHead_Self_twObjectIx = twRMCObjectIx;

        SELECT CONCAT
               (
                 '{ ',
                    Format_ObjectHead
                    (
                       c.ObjectHead_Parent_wClass,
                       c.ObjectHead_Parent_twObjectIx,
                       c.ObjectHead_Self_wClass,
                       c.ObjectHead_Self_twObjectIx,
                       wFlags,
                       c.ObjectHead_twEventIz
                    ),
                    Format_Type_C
                    (
                       c.Type_bType,
                       c.Type_bSubtype,
                       c.Type_bFiction
                    ),
                    Format_Name
                    (
                       c.Name_wsRMCObjectId
                    ),
                    CASE nForm
                       WHEN FORM_ORBIT
                       THEN Format_Orbit
                            (
                               c.Orbit_Spin_dttxPeriod,
                               c.Orbit_Spin_dttxOrigin,
                               c.Orbit_Spin_dA,
                               c.Orbit_Spin_dB,
                               c.Transform_Position_dX,
                               c.Transform_Position_dY,
                               c.Transform_Position_dZ,
                               c.Properties_fBrightness,
                               c.Properties_fReflectivity
                            )
                       WHEN FORM_SPIN
                       THEN CONCAT
                            (
                               Format_Spin
                               (
                                  c.Orbit_Spin_dttxPeriod,
                                  c.Orbit_Spin_dttxOrigin
                               ),
                               Format_Position
                               (
                                  c.Transform_Position_dX,
                                  c.Transform_Position_dY,
                                  c.Transform_Position_dZ
                               )
                            )
                       WHEN FORM_RING
                       THEN Format_Ring
                            (
                               c.Orbit_Spin_dA,
                               c.Orbit_Spin_dB
                            )
                       WHEN FORM_PRECESSION
                       THEN Format_Precession
                            (
                               c.Transform_Position_dX,
                               c.Transform_Position_dY,
                               c.Transform_Position_dZ
                            )
                       ELSE Format_Position
                            (
                               c.Transform_Position_dX,
                               c.Transform_Position_dY,
                               c.Transform_Position_dZ
                            )
                    END,
                    Format_Rotation
                    (
                       c.Transform_Rotation_dX,
                       c.Transform_Rotation_dY,
                       c.Transform_Rotation_dZ,
                       c.Transform_Rotation_dW
                    ),
                    Format_Scale
                    (
                       c.Transform_Scale_dX,
                       c.Transform_Scale_dY,
                       c.Transform_Scale_dZ
                    ),
                    Format_Bound
                    (
                       c.Bound_dX,
                       c.Bound_dY,
                       c.Bound_dZ
                    ),
                    CASE WHEN c.Type_bSubtype = 255
                         THEN Format_Attachment
                              (
                                 c.Resource_sReference
                              )
                         ELSE Format_Resource
                              (
                                 c.Resource_qwResource,
                                 c.Resource_sName,
                                 c.Resource_sReference
                              )
                    END,
                    -- An orbit carries its axis in fBrightness and fReflectivity.
                    Format_Properties_C
                    (
                       c.Type_bType,
                       c.Properties_fMass,
                       c.Properties_fGravity,
                       c.Properties_fColor,
                       IF (nForm = FORM_ORBIT, -1.0, c.Properties_fBrightness),
                       IF (nForm = FORM_ORBIT, -1.0, c.Properties_fReflectivity)
                    ),
                 ', "nChildren": ', nChildren,
                 ' }'
               )
          INTO sObject
          FROM RMCObject AS c
         WHERE c.ObjectHead_Self_twObjectIx = twRMCObjectIx;

        RETURN sObject;
END$$
  
DELIMITER ;

/* ************************************************************************************************************************** */
