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

DROP FUNCTION IF EXISTS dbo.Format_Properties_C
GO

CREATE FUNCTION dbo.Format_Properties_C
(
   @bType                    TINYINT,
   @fMass                    FLOAT (24),
   @fGravity                 FLOAT (24),
   @fColor                   FLOAT (24),
   @fBrightness              FLOAT (24),
   @fReflectivity            FLOAT (24)
)
RETURNS NVARCHAR (256)
AS
BEGIN
      DECLARE @MVO_RMCOBJECT_TYPE_STAR                   INT = 10

      -- A star's fColor holds its temperature in kelvin; everything else holds 0xRRGGBB.
      DECLARE @nColor       INT          = CAST (ROUND (@fColor, 0) AS INT)
      DECLARE @sTemperature VARCHAR (12) =                     CONVERT (VARCHAR (12),       @nColor)
      DECLARE @sColor       VARCHAR (8)  = CONCAT ('"', RIGHT (CONVERT (VARCHAR ( 8), CAST (@nColor AS BINARY (4)), 2), 6), '"')

      RETURN                       ', "fMass": '         + dbo.Format_Float (@fMass)              +
                                   ', "fGravity": '      + dbo.Format_Float (@fGravity)           +
         CASE WHEN @bType = @MVO_RMCOBJECT_TYPE_STAR
              THEN                 ', "fTemperature": '  +                   @sTemperature
              ELSE                 ', "rgbColor": '      +                   @sColor
          END                                                                                     +
         IIF (@fBrightness   >= 0, ', "fBrightness": '   + dbo.Format_Float (@fBrightness),   '') +
         IIF (@fReflectivity >= 0, ', "fReflectivity": ' + dbo.Format_Float (@fReflectivity), '')
  END
GO

/******************************************************************************************************************************/
