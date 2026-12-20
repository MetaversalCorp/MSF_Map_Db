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

-- Converts every object from Y-up to Z-up, renames the celestial orbit/spin times to dttx, renumbers the celestial types
-- and renames terrestrial type 1 to Mantle.  Runs in one transaction: any error rolls everything back.
--
-- Local frame  (x, y, z) -> (x, -z, y)    up +Y -> +Z, north -Z -> +Y, east +X stays +X
-- Global frame (x, y, z) -> (z, x, y)    pole +Y -> +Z, lat 0 / lon 0 +Z -> +X, lat 0 / lon 90E +X -> +Y
--
-- Every terrestrial root is taken to be a planet.  Roots stay identity.
--
-- Transform   local rule: position (x, -z, y), rotation (qx, -qz, qy, qw), scale (x, z, y).
--             A Nul, Cyl or Geo directly under a terrestrial root takes the global rule on its left instead: position
--             (z, x, y), rotation = local rule then Rz (+90).
-- Bound       (x, y, z) -> (x, z, y) everywhere.
-- RMTMatrix   Geo and Cyl: matrix C * M * R^-1, inverse R * M^-1 * C^-1.  Car: R * M * R^-1, both.  Each is a move of
--             cells with sign changes; no trigonometry.  Nul: rebuilt from its converted transform, parents first.
-- Subsurface  Car (x, y, z) -> (x, -z, y).  Geo and Cyl parameters do not change.
--
-- Negations are written 0e0 - x so a zero never becomes -0.

            IF NOT EXISTS (SELECT 1 FROM dbo.Version WHERE nVersion = 3)
         BEGIN
                    SET NOCOUNT ON

                DECLARE @SBO_CLASS_RMTOBJECT                       INT = 72
                DECLARE @RMTMATRIX_COORD_NUL                       INT = 0
                DECLARE @RMTMATRIX_COORD_CAR                       INT = 1

                DECLARE @dHalf                                     FLOAT (53) = SQRT (0.5e0)

                DECLARE @twRMTObjectIx                             BIGINT,
                        @ObjectHead_Parent_wClass                  SMALLINT,
                        @ObjectHead_Parent_twObjectIx              BIGINT,
                        @Transform_Position_dX                     FLOAT (53),
                        @Transform_Position_dY                     FLOAT (53),
                        @Transform_Position_dZ                     FLOAT (53),
                        @Transform_Rotation_dX                     FLOAT (53),
                        @Transform_Rotation_dY                     FLOAT (53),
                        @Transform_Rotation_dZ                     FLOAT (53),
                        @Transform_Rotation_dW                     FLOAT (53),
                        @Transform_Scale_dX                        FLOAT (53),
                        @Transform_Scale_dY                        FLOAT (53),
                        @Transform_Scale_dZ                        FLOAT (53)

                  BEGIN TRY
                        BEGIN TRANSACTION

                            -- Celestial types: 5 Black Hole -> 8, 13 Moon -> 14, 14 Debris -> 16, 15 Satellite -> 18,
                            -- 16 Transport -> 19, 17 Surface -> 20.  8 Constellation has no new type.

                             IF EXISTS (SELECT 1 FROM dbo.RMCObject WHERE Type_bType = 8 OR Type_bType > 17)
                                THROW 50003, 'Version 3: an RMCObject has type 8 (Constellation) or a type above 17, which have no new type.', 1;

                         DELETE dbo.RMCType

                         INSERT dbo.RMCType
                                (bType, sType)
                         VALUES ( 0, ''                ),
                                ( 1, 'Universe'        ),
                                ( 2, 'Supercluster'    ),
                                ( 3, 'Galaxy Cluster'  ),
                                ( 4, 'Galaxy'          ),
                                ( 5, 'Galaxy Sector'   ),
                                ( 6, 'Nebula'          ),
                                ( 7, 'Star Cluster'    ),
                                ( 8, 'Black Hole'      ),
                                ( 9, 'Star System'     ),
                                (10, 'Star'            ),
                                (11, 'Planet System'   ),
                                (12, 'Planet'          ),
                                (13, 'Moon System'     ),
                                (14, 'Moon'            ),
                                (15, 'Debris System'   ),
                                (16, 'Debris'          ),
                                (17, 'Satellite System'),
                                (18, 'Satellite'       ),
                                (19, 'Transport'       ),
                                (20, 'Surface'         )

                         UPDATE dbo.RMTType
                            SET sType = 'Mantle'
                          WHERE bType = 1

                            -- Celestial objects

                           EXEC sp_rename 'dbo.RMCObject.Orbit_Spin_tmPeriod', 'Orbit_Spin_dttxPeriod', 'COLUMN';
                           EXEC sp_rename 'dbo.RMCObject.Orbit_Spin_tmOrigin', 'Orbit_Spin_dttxOrigin', 'COLUMN';

                         UPDATE dbo.RMCObject
                            SET Type_bType            = CASE Type_bType
                                                           WHEN  5 THEN  8
                                                           WHEN 13 THEN 14
                                                           WHEN 14 THEN 16
                                                           WHEN 15 THEN 18
                                                           WHEN 16 THEN 19
                                                           WHEN 17 THEN 20
                                                           ELSE         Type_bType
                                                        END,
                                Transform_Position_dY = 0e0 - Transform_Position_dZ,
                                Transform_Position_dZ =       Transform_Position_dY,
                                Transform_Rotation_dY = 0e0 - Transform_Rotation_dZ,
                                Transform_Rotation_dZ =       Transform_Rotation_dY,
                                Transform_Scale_dY    =       Transform_Scale_dZ,
                                Transform_Scale_dZ    =       Transform_Scale_dY,
                                Bound_dY              =       Bound_dZ,
                                Bound_dZ              =       Bound_dY

                            -- Physical objects

                         UPDATE dbo.RMPObject
                            SET Transform_Position_dY = 0e0 - Transform_Position_dZ,
                                Transform_Position_dZ =       Transform_Position_dY,
                                Transform_Rotation_dY = 0e0 - Transform_Rotation_dZ,
                                Transform_Rotation_dZ =       Transform_Rotation_dY,
                                Transform_Scale_dY    =       Transform_Scale_dZ,
                                Transform_Scale_dZ    =       Transform_Scale_dY,
                                Bound_dY              =       Bound_dZ,
                                Bound_dZ              =       Bound_dY

                            -- Terrestrial objects: roots, the Nul/Cyl/Geo directly under a root, and every other Nul
                            -- (parents first), all taken before anything changes

                         CREATE TABLE #Root      (twRMTObjectIx BIGINT NOT NULL PRIMARY KEY)
                         CREATE TABLE #RootChild (twRMTObjectIx BIGINT NOT NULL PRIMARY KEY)
                         CREATE TABLE #Nul       (twRMTObjectIx BIGINT NOT NULL PRIMARY KEY, nDepth INT NOT NULL)

                         INSERT #Root
                                ( twRMTObjectIx )
                         SELECT o.ObjectHead_Self_twObjectIx
                           FROM dbo.RMTObject AS o
                          WHERE o.ObjectHead_Parent_wClass <> @SBO_CLASS_RMTOBJECT

                         INSERT #RootChild
                                ( twRMTObjectIx )
                         SELECT o.ObjectHead_Self_twObjectIx
                           FROM #Root                 AS r
                           JOIN dbo.RMTObject         AS o ON o.ObjectHead_Parent_twObjectIx = r.twRMTObjectIx
                                                          AND o.ObjectHead_Parent_wClass     = @SBO_CLASS_RMTOBJECT
                           JOIN dbo.RMTSubsurface     AS s ON s.twRMTObjectIx                = o.ObjectHead_Self_twObjectIx
                          WHERE s.tnGeometry IN (0, 2, 3)

                              ; WITH Up AS
                                (
                                    SELECT o.ObjectHead_Self_twObjectIx   AS twRMTObjectIx,
                                           o.ObjectHead_Parent_twObjectIx AS twAncestorIx,
                                           1                              AS nDepth
                                      FROM dbo.RMTSubsurface AS s
                                      JOIN dbo.RMTObject     AS o ON o.ObjectHead_Self_twObjectIx = s.twRMTObjectIx
                                     WHERE s.tnGeometry               = @RMTMATRIX_COORD_NUL
                                       AND o.ObjectHead_Parent_wClass = @SBO_CLASS_RMTOBJECT

                                     UNION ALL

                                    SELECT u.twRMTObjectIx,
                                           a.ObjectHead_Parent_twObjectIx,
                                           u.nDepth + 1
                                      FROM Up            AS u
                                      JOIN dbo.RMTObject AS a ON a.ObjectHead_Self_twObjectIx = u.twAncestorIx
                                     WHERE a.ObjectHead_Parent_wClass = @SBO_CLASS_RMTOBJECT
                                )
                         INSERT #Nul
                                ( twRMTObjectIx, nDepth )
                         SELECT twRMTObjectIx, MAX (nDepth)
                           FROM Up
                       GROUP BY twRMTObjectIx
                         OPTION (MAXRECURSION 1000)

                            -- Matrices of Geo, Cyl and Car (roots and Nul excluded).
                            -- Geo, Cyl matrix:  row0 = ( d20, -d22,  d21,  d23)   row1 = ( d00, -d02,  d01,  d03)   row2 = ( d10, -d12,  d11,  d13)
                            -- Geo, Cyl inverse: row0 = ( d02,  d00,  d01,  d03)   row1 = (-d22, -d20, -d21, -d23)   row2 = ( d12,  d10,  d11,  d13)
                            -- Car, both:        row0 = ( d00, -d02,  d01,  d03)   row1 = (-d20,  d22, -d21, -d23)   row2 = ( d10, -d12,  d11,  d13)

                         UPDATE m
                            SET m.d00 = IIF (s.tnGeometry = @RMTMATRIX_COORD_CAR,       m.d00,       m.d20),
                                m.d01 = IIF (s.tnGeometry = @RMTMATRIX_COORD_CAR, 0e0 - m.d02, 0e0 - m.d22),
                                m.d02 = IIF (s.tnGeometry = @RMTMATRIX_COORD_CAR,       m.d01,       m.d21),
                                m.d03 = IIF (s.tnGeometry = @RMTMATRIX_COORD_CAR,       m.d03,       m.d23),

                                m.d10 = IIF (s.tnGeometry = @RMTMATRIX_COORD_CAR, 0e0 - m.d20,       m.d00),
                                m.d11 = IIF (s.tnGeometry = @RMTMATRIX_COORD_CAR,       m.d22, 0e0 - m.d02),
                                m.d12 = IIF (s.tnGeometry = @RMTMATRIX_COORD_CAR, 0e0 - m.d21,       m.d01),
                                m.d13 = IIF (s.tnGeometry = @RMTMATRIX_COORD_CAR, 0e0 - m.d23,       m.d03),

                                m.d20 =                                                 m.d10,
                                m.d21 =                                           0e0 - m.d12,
                                m.d22 =                                                 m.d11,
                                m.d23 =                                                 m.d13
                           FROM dbo.RMTMatrix     AS m
                           JOIN dbo.RMTSubsurface AS s ON s.twRMTObjectIx = m.bnMatrix
                          WHERE m.bnMatrix > 0
                            AND s.tnGeometry <> @RMTMATRIX_COORD_NUL
                            AND NOT EXISTS (SELECT 1 FROM #Root AS r WHERE r.twRMTObjectIx = s.twRMTObjectIx)

                         UPDATE m
                            SET m.d00 = IIF (s.tnGeometry = @RMTMATRIX_COORD_CAR,       m.d00,       m.d02),
                                m.d01 = IIF (s.tnGeometry = @RMTMATRIX_COORD_CAR, 0e0 - m.d02,       m.d00),
                                m.d02 = IIF (s.tnGeometry = @RMTMATRIX_COORD_CAR,       m.d01,       m.d01),
                                m.d03 = IIF (s.tnGeometry = @RMTMATRIX_COORD_CAR,       m.d03,       m.d03),

                                m.d10 = IIF (s.tnGeometry = @RMTMATRIX_COORD_CAR, 0e0 - m.d20, 0e0 - m.d22),
                                m.d11 = IIF (s.tnGeometry = @RMTMATRIX_COORD_CAR,       m.d22, 0e0 - m.d20),
                                m.d12 = IIF (s.tnGeometry = @RMTMATRIX_COORD_CAR, 0e0 - m.d21, 0e0 - m.d21),
                                m.d13 = IIF (s.tnGeometry = @RMTMATRIX_COORD_CAR, 0e0 - m.d23, 0e0 - m.d23),

                                m.d20 = IIF (s.tnGeometry = @RMTMATRIX_COORD_CAR,       m.d10,       m.d12),
                                m.d21 = IIF (s.tnGeometry = @RMTMATRIX_COORD_CAR, 0e0 - m.d12,       m.d10),
                                m.d22 =                                                 m.d11,
                                m.d23 =                                                 m.d13
                           FROM dbo.RMTMatrix     AS m
                           JOIN dbo.RMTSubsurface AS s ON s.twRMTObjectIx = 0 - m.bnMatrix
                          WHERE m.bnMatrix < 0
                            AND s.tnGeometry <> @RMTMATRIX_COORD_NUL
                            AND NOT EXISTS (SELECT 1 FROM #Root AS r WHERE r.twRMTObjectIx = s.twRMTObjectIx)

                            -- Car parameters

                         UPDATE dbo.RMTSubsurface
                            SET dB = 0e0 - dC,
                                dC =       dB
                          WHERE tnGeometry = @RMTMATRIX_COORD_CAR

                            -- Transforms and bounds.  Under the global rule a rotation becomes
                            -- sqrt (1/2) * (qx + qz, qx - qz, qy + qw, qw - qy).

                         UPDATE o
                            SET o.Transform_Position_dX = IIF (c.twRMTObjectIx IS NULL,       o.Transform_Position_dX,                                  o.Transform_Position_dZ ),
                                o.Transform_Position_dY = IIF (c.twRMTObjectIx IS NULL, 0e0 - o.Transform_Position_dZ,                                  o.Transform_Position_dX ),
                                o.Transform_Position_dZ =                                     o.Transform_Position_dY,
                                o.Transform_Rotation_dX = IIF (c.twRMTObjectIx IS NULL,       o.Transform_Rotation_dX, @dHalf * (o.Transform_Rotation_dX + o.Transform_Rotation_dZ)),
                                o.Transform_Rotation_dY = IIF (c.twRMTObjectIx IS NULL, 0e0 - o.Transform_Rotation_dZ, @dHalf * (o.Transform_Rotation_dX - o.Transform_Rotation_dZ)),
                                o.Transform_Rotation_dZ = IIF (c.twRMTObjectIx IS NULL,       o.Transform_Rotation_dY, @dHalf * (o.Transform_Rotation_dY + o.Transform_Rotation_dW)),
                                o.Transform_Rotation_dW = IIF (c.twRMTObjectIx IS NULL,       o.Transform_Rotation_dW, @dHalf * (o.Transform_Rotation_dW - o.Transform_Rotation_dY)),
                                o.Transform_Scale_dY    =                                     o.Transform_Scale_dZ,
                                o.Transform_Scale_dZ    =                                     o.Transform_Scale_dY,
                                o.Bound_dY              =                                     o.Bound_dZ,
                                o.Bound_dZ              =                                     o.Bound_dY
                           FROM dbo.RMTObject AS o
                      LEFT JOIN #RootChild    AS c ON c.twRMTObjectIx = o.ObjectHead_Self_twObjectIx

                            -- Nul matrices, rebuilt from their converted transforms, parents first

                        DECLARE cNul CURSOR LOCAL FAST_FORWARD FOR
                         SELECT o.ObjectHead_Self_twObjectIx, o.ObjectHead_Parent_wClass, o.ObjectHead_Parent_twObjectIx,
                                o.Transform_Position_dX, o.Transform_Position_dY, o.Transform_Position_dZ,
                                o.Transform_Rotation_dX, o.Transform_Rotation_dY, o.Transform_Rotation_dZ, o.Transform_Rotation_dW,
                                o.Transform_Scale_dX,    o.Transform_Scale_dY,    o.Transform_Scale_dZ
                           FROM #Nul          AS n
                           JOIN dbo.RMTObject AS o ON o.ObjectHead_Self_twObjectIx = n.twRMTObjectIx
                       ORDER BY n.nDepth, n.twRMTObjectIx

                           OPEN cNul

                          FETCH NEXT FROM cNul INTO @twRMTObjectIx, @ObjectHead_Parent_wClass, @ObjectHead_Parent_twObjectIx,
                                                    @Transform_Position_dX, @Transform_Position_dY, @Transform_Position_dZ,
                                                    @Transform_Rotation_dX, @Transform_Rotation_dY, @Transform_Rotation_dZ, @Transform_Rotation_dW,
                                                    @Transform_Scale_dX,    @Transform_Scale_dY,    @Transform_Scale_dZ

                          WHILE @@FETCH_STATUS = 0
                          BEGIN
                                 DELETE dbo.RMTMatrix     WHERE bnMatrix IN (@twRMTObjectIx, 0 - @twRMTObjectIx)
                                 DELETE dbo.RMTSubsurface WHERE twRMTObjectIx = @twRMTObjectIx

                                   EXEC dbo.call_RMTMatrix_Nul @ObjectHead_Parent_wClass, @ObjectHead_Parent_twObjectIx, @twRMTObjectIx,
                                                               @Transform_Position_dX, @Transform_Position_dY, @Transform_Position_dZ,
                                                               @Transform_Rotation_dX, @Transform_Rotation_dY, @Transform_Rotation_dZ, @Transform_Rotation_dW,
                                                               @Transform_Scale_dX,    @Transform_Scale_dY,    @Transform_Scale_dZ

                                  FETCH NEXT FROM cNul INTO @twRMTObjectIx, @ObjectHead_Parent_wClass, @ObjectHead_Parent_twObjectIx,
                                                            @Transform_Position_dX, @Transform_Position_dY, @Transform_Position_dZ,
                                                            @Transform_Rotation_dX, @Transform_Rotation_dY, @Transform_Rotation_dZ, @Transform_Rotation_dW,
                                                            @Transform_Scale_dX,    @Transform_Scale_dY,    @Transform_Scale_dZ
                            END

                          CLOSE cNul
                     DEALLOCATE cNul

                           DROP TABLE #Root, #RootChild, #Nul

                         INSERT dbo.Version
                                ( nVersion, sDescription )
                         VALUES ( 3,        'Convert to Z-up, rename tm to dttx, renumber celestial types');

                         COMMIT TRANSACTION
                    END TRY
                  BEGIN CATCH
                             IF @@TRANCOUNT > 0
                                ROLLBACK TRANSACTION;

                          THROW;
                    END CATCH
           END
GO

/******************************************************************************************************************************/
