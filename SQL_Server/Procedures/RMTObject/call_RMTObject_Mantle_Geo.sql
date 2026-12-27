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

-- The mantle is the topmost terrestrial object of a tree.  A Geo mantle (subtype 3) carries its body's three semi-axes in
-- its bound: the ellipsoid every Geo placement in the tree stands on.  Any other mantle, or a Geo mantle without three
-- radii, gives 0, 0, 0.

DROP PROCEDURE IF EXISTS dbo.call_RMTObject_Mantle_Geo
GO

CREATE PROCEDURE dbo.call_RMTObject_Mantle_Geo
(
   @twRMTObjectIx                BIGINT,
   @dRadius_X                    FLOAT (53) OUTPUT,
   @dRadius_Y                    FLOAT (53) OUTPUT,
   @dRadius_Z                    FLOAT (53) OUTPUT
)
AS
BEGIN
           SET NOCOUNT ON

       DECLARE @SBO_CLASS_RMTOBJECT                       INT = 72
       DECLARE @MVO_RMTOBJECT_TYPE_MANTLE                 INT = 1
       DECLARE @RMTMATRIX_COORD_GEO                       INT = 3

        SELECT @dRadius_X = 0,
               @dRadius_Y = 0,
               @dRadius_Z = 0

       ; WITH Tree AS
              (
                SELECT oa.ObjectHead_Parent_wClass,
                       oa.ObjectHead_Parent_twObjectIx,
                       oa.ObjectHead_Self_wClass,
                       oa.ObjectHead_Self_twObjectIx,
                       oa.Type_bType,
                       oa.Type_bSubtype,
                       oa.Bound_dX,
                       oa.Bound_dY,
                       oa.Bound_dZ
                  FROM dbo.RMTObject AS oa
                 WHERE oa.ObjectHead_Self_twObjectIx = @twRMTObjectIx

                 UNION ALL

                SELECT ob.ObjectHead_Parent_wClass,
                       ob.ObjectHead_Parent_twObjectIx,
                       ob.ObjectHead_Self_wClass,
                       ob.ObjectHead_Self_twObjectIx,
                       ob.Type_bType,
                       ob.Type_bSubtype,
                       ob.Bound_dX,
                       ob.Bound_dY,
                       ob.Bound_dZ
                  FROM dbo.RMTObject AS ob
                  JOIN Tree          AS t  ON t.ObjectHead_Parent_wClass     = ob.ObjectHead_Self_wClass
                                          AND t.ObjectHead_Parent_twObjectIx = ob.ObjectHead_Self_twObjectIx
              )
       SELECT @dRadius_X = Bound_dX,
              @dRadius_Y = Bound_dY,
              @dRadius_Z = Bound_dZ
         FROM Tree
        WHERE ObjectHead_Parent_wClass <> @SBO_CLASS_RMTOBJECT
          AND Type_bType               =  @MVO_RMTOBJECT_TYPE_MANTLE
          AND Type_bSubtype            =  @RMTMATRIX_COORD_GEO
          AND Bound_dX                 >  0
          AND Bound_dY                 >  0
          AND Bound_dZ                 >  0
  END
GO

/******************************************************************************************************************************/
