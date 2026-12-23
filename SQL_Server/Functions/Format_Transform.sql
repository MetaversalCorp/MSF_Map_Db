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

DROP FUNCTION IF EXISTS dbo.Format_Transform
GO

DROP FUNCTION IF EXISTS dbo.Format_Precession
GO

CREATE FUNCTION dbo.Format_Precession
(
   @dX                      FLOAT (53),
   @dY                      FLOAT (53),
   @dZ                      FLOAT (53)
)
RETURNS NVARCHAR (256)
AS
BEGIN
      RETURN ', "dv3Precession": ' + dbo.Format_Double3 (@dX, @dY, @dZ)
  END
GO

DROP FUNCTION IF EXISTS dbo.Format_Position
GO

CREATE FUNCTION dbo.Format_Position
(
   @dX                      FLOAT (53),
   @dY                      FLOAT (53),
   @dZ                      FLOAT (53)
)
RETURNS NVARCHAR (256)
AS
BEGIN
      RETURN ', "dp3Position": ' + dbo.Format_Double3 (@dX, @dY, @dZ)
  END
GO

DROP FUNCTION IF EXISTS dbo.Format_Rotation
GO

CREATE FUNCTION dbo.Format_Rotation
(
   @dX                      FLOAT (53),
   @dY                      FLOAT (53),
   @dZ                      FLOAT (53),
   @dW                      FLOAT (53)
)
RETURNS NVARCHAR (256)
AS
BEGIN
      RETURN ', "dq4Rotation": ' + dbo.Format_Double4 (@dX, @dY, @dZ, @dW)
  END
GO

DROP FUNCTION IF EXISTS dbo.Format_Scale
GO

CREATE FUNCTION dbo.Format_Scale
(
   @dX                      FLOAT (53),
   @dY                      FLOAT (53),
   @dZ                      FLOAT (53)
)
RETURNS NVARCHAR (256)
AS
BEGIN
      RETURN ', "dd3Scale": ' + dbo.Format_Double3 (@dX, @dY, @dZ)
  END
GO

DROP FUNCTION IF EXISTS dbo.Format_Placement_C
GO

-- A celestial object's Orbit_Spin columns, Transform_Position, fBrightness and fReflectivity, sent
-- as its form reads them. A change to any of them sends all of them.
CREATE FUNCTION dbo.Format_Placement_C
(
   @bType                    TINYINT,
   @dttxPeriod               BIGINT,
   @dttxOrigin               BIGINT,
   @dA                       FLOAT (53),
   @dB                       FLOAT (53),
   @Position_dX              FLOAT (53),
   @Position_dY              FLOAT (53),
   @Position_dZ              FLOAT (53),
   @fBrightness              FLOAT (24),
   @fReflectivity            FLOAT (24)
)
RETURNS NVARCHAR (1024)
AS
BEGIN
      DECLARE @MVO_RMCOBJECT_TYPE_STAR                   INT = 10
      DECLARE @MVO_RMCOBJECT_TYPE_PLANET                 INT = 12
      DECLARE @MVO_RMCOBJECT_TYPE_MOON                   INT = 14
      DECLARE @MVO_RMCOBJECT_TYPE_DEBRIS                 INT = 16
      DECLARE @MVO_RMCOBJECT_TYPE_SATELLITE              INT = 18

      -- An orbit carries its axis in fBrightness and fReflectivity.
      RETURN CASE
                WHEN @dttxPeriod <> 0  AND  @dA > 0  AND  @dB > 0
                THEN dbo.Format_Orbit (@dttxPeriod, @dttxOrigin, @dA, @dB, @Position_dX, @Position_dY, @Position_dZ, @fBrightness, @fReflectivity)
                ELSE CASE
                        WHEN @dttxPeriod <> 0  AND  @dA = 0  AND  @dB = 0
                        THEN dbo.Format_Spin (@dttxPeriod, @dttxOrigin) + dbo.Format_Position (@Position_dX, @Position_dY, @Position_dZ)
                        WHEN @dttxPeriod  = 0  AND  @dA > 0  AND  @dB > 0
                        THEN dbo.Format_Ring (@dA, @dB)
                        WHEN @bType IN (@MVO_RMCOBJECT_TYPE_STAR, @MVO_RMCOBJECT_TYPE_PLANET, @MVO_RMCOBJECT_TYPE_MOON, @MVO_RMCOBJECT_TYPE_DEBRIS, @MVO_RMCOBJECT_TYPE_SATELLITE)
                        THEN dbo.Format_Precession (@Position_dX, @Position_dY, @Position_dZ)
                        ELSE dbo.Format_Position (@Position_dX, @Position_dY, @Position_dZ)
                     END
                   + IIF (@fBrightness   >= 0, ', "fBrightness": '   + dbo.Format_Float (@fBrightness),   '')
                   + IIF (@fReflectivity >= 0, ', "fReflectivity": ' + dbo.Format_Float (@fReflectivity), '')
             END
  END
GO

/******************************************************************************************************************************/
