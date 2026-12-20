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

DROP FUNCTION IF EXISTS dbo.Format_Orbit_Spin
GO

DROP FUNCTION IF EXISTS dbo.Format_Orbit
GO

CREATE FUNCTION dbo.Format_Orbit
(
   @dttxPeriod               BIGINT,
   @dttxOrigin               BIGINT,
   @dA                       FLOAT (53),
   @dB                       FLOAT (53),
   @Precession_dX            FLOAT (53),
   @Precession_dY            FLOAT (53),
   @Precession_dZ            FLOAT (53),
   @Axis_dX                  FLOAT (53),
   @Axis_dY                  FLOAT (53)
)
RETURNS NVARCHAR (512)
AS
BEGIN
      DECLARE @Axis_dZ FLOAT (53) = SQRT (IIF (1 - @Axis_dX * @Axis_dX - @Axis_dY * @Axis_dY > 0, 1 - @Axis_dX * @Axis_dX - @Axis_dY * @Axis_dY, 0))

      RETURN ', "Orbit": ' +
                '{ ' +
                   '"dttxPeriod": '   + CAST (@dttxPeriod AS NVARCHAR (32))                                 +
                 ', "dttxOrigin": '   + CAST (@dttxOrigin AS NVARCHAR (32))                                 +
                 ', "dA": '           + dbo.Format_Double  (@dA)                                            +
                 ', "dB": '           + dbo.Format_Double  (@dB)                                            +
                 ', "d3Precession": ' + dbo.Format_Double3 (@Precession_dX, @Precession_dY, @Precession_dZ) +
                 ', "dv3Axis": '      + dbo.Format_Double3 (@Axis_dX,       @Axis_dY,       @Axis_dZ      ) +
               ' }'
  END
GO

DROP FUNCTION IF EXISTS dbo.Format_Spin
GO

CREATE FUNCTION dbo.Format_Spin
(
   @dttxPeriod               BIGINT,
   @dttxOrigin               BIGINT
)
RETURNS NVARCHAR (256)
AS
BEGIN
      RETURN ', "Spin": ' +
                '{ ' +
                   '"dttxPeriod": ' + CAST (@dttxPeriod AS NVARCHAR (32)) +
                 ', "dttxOrigin": ' + CAST (@dttxOrigin AS NVARCHAR (32)) +
               ' }'
  END
GO

DROP FUNCTION IF EXISTS dbo.Format_Ring
GO

CREATE FUNCTION dbo.Format_Ring
(
   @dA                       FLOAT (53),
   @dB                       FLOAT (53)
)
RETURNS NVARCHAR (256)
AS
BEGIN
      RETURN ', "Ring": ' +
                '{ ' +
                   '"dInner": ' + dbo.Format_Double (@dB) +
                 ', "dOuter": ' + dbo.Format_Double (@dA) +
               ' }'
  END
GO

/******************************************************************************************************************************/
