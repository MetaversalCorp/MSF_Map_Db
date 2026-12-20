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

/******************************************************************************************************************************/

DROP FUNCTION IF EXISTS dbo.Json_RMCObject
GO

CREATE FUNCTION dbo.Json_RMCObject
(
   @twRMCObjectIx            BIGINT,
   @wFlags                   SMALLINT
)
RETURNS NVARCHAR (MAX)
AS
BEGIN
       DECLARE @SBO_CLASS_RMCOBJECT                       INT = 71

       DECLARE @MVO_RMCOBJECT_TYPE_STAR                   INT = 10
       DECLARE @MVO_RMCOBJECT_TYPE_PLANET                 INT = 12
       DECLARE @MVO_RMCOBJECT_TYPE_MOON                   INT = 14
       DECLARE @MVO_RMCOBJECT_TYPE_DEBRIS                 INT = 16
       DECLARE @MVO_RMCOBJECT_TYPE_SATELLITE              INT = 18

       -- How the Orbit_Spin columns and Transform_Position are read.
       DECLARE @FORM_ORBIT                                INT = 0
       DECLARE @FORM_SPIN                                 INT = 1
       DECLARE @FORM_RING                                 INT = 2
       DECLARE @FORM_PRECESSION                           INT = 3
       DECLARE @FORM_POSITION                             INT = 4

       DECLARE @nChildren INT,
               @nForm     INT,
               @sObject   NVARCHAR (MAX)

           SET @nChildren = (SELECT COUNT (*) FROM dbo.RMCObject WHERE ObjectHead_Parent_wClass = @SBO_CLASS_RMCOBJECT AND ObjectHead_Parent_twObjectIx = @twRMCObjectIx)
                          + (SELECT COUNT (*) FROM dbo.RMTObject WHERE ObjectHead_Parent_wClass = @SBO_CLASS_RMCOBJECT AND ObjectHead_Parent_twObjectIx = @twRMCObjectIx)

        SELECT @nForm = CASE
                           WHEN c.Orbit_Spin_dttxPeriod <> 0  AND  c.Orbit_Spin_dA > 0  AND  c.Orbit_Spin_dB > 0  THEN @FORM_ORBIT
                           WHEN c.Orbit_Spin_dttxPeriod <> 0  AND  c.Orbit_Spin_dA = 0  AND  c.Orbit_Spin_dB = 0  THEN @FORM_SPIN
                           WHEN c.Orbit_Spin_dttxPeriod  = 0  AND  c.Orbit_Spin_dA > 0  AND  c.Orbit_Spin_dB > 0  THEN @FORM_RING
                           WHEN c.Type_bType IN (@MVO_RMCOBJECT_TYPE_STAR, @MVO_RMCOBJECT_TYPE_PLANET, @MVO_RMCOBJECT_TYPE_MOON, @MVO_RMCOBJECT_TYPE_DEBRIS, @MVO_RMCOBJECT_TYPE_SATELLITE)
                                                                                                                  THEN @FORM_PRECESSION
                           ELSE                                                                                        @FORM_POSITION
                        END
          FROM dbo.RMCObject AS c
         WHERE c.ObjectHead_Self_twObjectIx = @twRMCObjectIx

        SELECT @sObject = CONCAT
               (
                 '{ ',
                    dbo.Format_ObjectHead
                    (
                       c.ObjectHead_Parent_wClass,
                       c.ObjectHead_Parent_twObjectIx,
                       c.ObjectHead_Self_wClass,
                       c.ObjectHead_Self_twObjectIx,
                       @wFlags,
                       c.ObjectHead_twEventIz
                    ),
                    dbo.Format_Type_C
                    (
                       c.Type_bType,
                       c.Type_bSubtype,
                       c.Type_bFiction
                    ),
                    dbo.Format_Name
                    (
                       c.Name_wsRMCObjectId
                    ),
                    CASE @nForm
                       WHEN @FORM_ORBIT
                       THEN dbo.Format_Orbit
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
                       WHEN @FORM_SPIN
                       THEN dbo.Format_Spin
                            (
                               c.Orbit_Spin_dttxPeriod,
                               c.Orbit_Spin_dttxOrigin
                            )
                          + dbo.Format_Position
                            (
                               c.Transform_Position_dX,
                               c.Transform_Position_dY,
                               c.Transform_Position_dZ
                            )
                       WHEN @FORM_RING
                       THEN dbo.Format_Ring
                            (
                               c.Orbit_Spin_dA,
                               c.Orbit_Spin_dB
                            )
                       WHEN @FORM_PRECESSION
                       THEN dbo.Format_Precession
                            (
                               c.Transform_Position_dX,
                               c.Transform_Position_dY,
                               c.Transform_Position_dZ
                            )
                       ELSE dbo.Format_Position
                            (
                               c.Transform_Position_dX,
                               c.Transform_Position_dY,
                               c.Transform_Position_dZ
                            )
                    END,
                    dbo.Format_Rotation
                    (
                       c.Transform_Rotation_dX,
                       c.Transform_Rotation_dY,
                       c.Transform_Rotation_dZ,
                       c.Transform_Rotation_dW
                    ),
                    dbo.Format_Scale
                    (
                       c.Transform_Scale_dX,
                       c.Transform_Scale_dY,
                       c.Transform_Scale_dZ
                    ),
                    dbo.Format_Bound
                    (
                       c.Bound_dX,
                       c.Bound_dY,
                       c.Bound_dZ
                    ),
                    CASE WHEN c.Type_bSubtype = 255
                         THEN dbo.Format_Attachment
                              (
                                 c.Resource_sReference
                              )
                         ELSE dbo.Format_Resource
                              (
                                 c.Resource_qwResource,
                                 c.Resource_sName,
                                 c.Resource_sReference
                              )
                    END,
                    -- An orbit carries its axis in fBrightness and fReflectivity.
                    dbo.Format_Properties_C
                    (
                       c.Type_bType,
                       c.Properties_fMass,
                       c.Properties_fGravity,
                       c.Properties_fColor,
                       IIF (@nForm = @FORM_ORBIT, -1.0, c.Properties_fBrightness),
                       IIF (@nForm = @FORM_ORBIT, -1.0, c.Properties_fReflectivity)
                    ),
                 ', "nChildren": ', @nChildren,
                 ' }'
               )
          FROM dbo.RMCObject AS c
         WHERE c.ObjectHead_Self_twObjectIx = @twRMCObjectIx

        RETURN @sObject
  END
GO

/******************************************************************************************************************************/
