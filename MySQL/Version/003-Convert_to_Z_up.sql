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

-- Converts every object from Y-up to Z-up, renames the celestial orbit/spin times to dttx, renumbers the celestial types
-- and renames terrestrial type 1 to Mantle.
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
-- MySQL evaluates the assignments of an UPDATE from left to right, each seeing the ones before it, so every UPDATE here
-- reads the old values from a temporary copy.  The column rename is DDL, which commits on its own, so it runs first and
-- only if the old names are still there; everything after it runs in one transaction.  Negations are written 0e0 - x
-- so a zero never becomes -0.

DELIMITER $$

CREATE PROCEDURE temp_Version_3
(
)
BEGIN
       DECLARE SBO_CLASS_RMTOBJECT                       INT    DEFAULT 72;
       DECLARE RMTMATRIX_COORD_NUL                       INT    DEFAULT 0;
       DECLARE RMTMATRIX_COORD_CAR                       INT    DEFAULT 1;

       DECLARE dHalf                                     DOUBLE DEFAULT SQRT (0.5e0);

       DECLARE bDone                                     INT    DEFAULT 0;
       DECLARE nResult                                   INT;

       DECLARE nNulIx                                    BIGINT;
       DECLARE wParent_Class                             SMALLINT;
       DECLARE nParentIx                                 BIGINT;
       DECLARE dTX, dTY, dTZ                             DOUBLE;
       DECLARE dQX, dQY, dQZ, dQW                        DOUBLE;
       DECLARE dSX, dSY, dSZ                             DOUBLE;

       DECLARE p00, p01, p02, p03                        DOUBLE;
       DECLARE p10, p11, p12, p13                        DOUBLE;
       DECLARE p20, p21, p22, p23                        DOUBLE;
       DECLARE p30, p31, p32, p33                        DOUBLE;

       DECLARE a00, a01, a02                             DOUBLE;
       DECLARE a10, a11, a12                             DOUBLE;
       DECLARE a20, a21, a22                             DOUBLE;

       DECLARE cNul CURSOR FOR
        SELECT o.ObjectHead_Self_twObjectIx, o.ObjectHead_Parent_wClass, o.ObjectHead_Parent_twObjectIx,
               o.Transform_Position_dX, o.Transform_Position_dY, o.Transform_Position_dZ,
               o.Transform_Rotation_dX, o.Transform_Rotation_dY, o.Transform_Rotation_dZ, o.Transform_Rotation_dW,
               o.Transform_Scale_dX,    o.Transform_Scale_dY,    o.Transform_Scale_dZ
          FROM tmpNul    AS n
          JOIN RMTObject AS o ON o.ObjectHead_Self_twObjectIx = n.nIx
      ORDER BY n.nDepth, n.nIx;

       DECLARE CONTINUE HANDLER FOR NOT FOUND SET bDone = 1;

       DECLARE EXIT HANDLER FOR SQLEXCEPTION
         BEGIN
               ROLLBACK;
               RESIGNAL;
           END;

            IF NOT EXISTS (SELECT 1 FROM Version WHERE nVersion = 3)
          THEN
                     -- Celestial types: 5 Black Hole -> 8, 13 Moon -> 14, 14 Debris -> 16, 15 Satellite -> 18,
                     -- 16 Transport -> 19, 17 Surface -> 20.  8 Constellation has no new type.

                     IF EXISTS (SELECT 1 FROM RMCObject WHERE Type_bType = 8 OR Type_bType > 17)
                   THEN
                         SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Version 3: an RMCObject has type 8 (Constellation) or a type above 17, which have no new type.';
                 END IF ;

                     IF EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE () AND TABLE_NAME = 'RMCObject' AND COLUMN_NAME = 'Orbit_Spin_tmPeriod')
                   THEN
                         ALTER TABLE RMCObject
                               RENAME COLUMN Orbit_Spin_tmPeriod TO Orbit_Spin_dttxPeriod,
                               RENAME COLUMN Orbit_Spin_tmOrigin TO Orbit_Spin_dttxOrigin;
                 END IF ;

                  START TRANSACTION;

                 DELETE FROM RMCType;

                 INSERT INTO RMCType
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
                        (20, 'Surface'         );

                 UPDATE RMTType
                    SET sType = 'Mantle'
                  WHERE bType = 1;

                     -- Celestial objects

                 CREATE TEMPORARY TABLE tmpOld (PRIMARY KEY (nIx))
                 SELECT ObjectHead_Self_twObjectIx AS nIx,
                        Transform_Position_dY      AS dTY, Transform_Position_dZ AS dTZ,
                        Transform_Rotation_dY      AS dQY, Transform_Rotation_dZ AS dQZ,
                        Transform_Scale_dY         AS dSY, Transform_Scale_dZ    AS dSZ,
                        Bound_dY                   AS dBY, Bound_dZ              AS dBZ
                   FROM RMCObject;

                 UPDATE RMCObject AS o
                   JOIN tmpOld    AS t ON t.nIx = o.ObjectHead_Self_twObjectIx
                    SET o.Type_bType            = CASE o.Type_bType
                                                     WHEN  5 THEN  8
                                                     WHEN 13 THEN 14
                                                     WHEN 14 THEN 16
                                                     WHEN 15 THEN 18
                                                     WHEN 16 THEN 19
                                                     WHEN 17 THEN 20
                                                     ELSE         o.Type_bType
                                                  END,
                        o.Transform_Position_dY = 0e0 - t.dTZ,
                        o.Transform_Position_dZ =       t.dTY,
                        o.Transform_Rotation_dY = 0e0 - t.dQZ,
                        o.Transform_Rotation_dZ =       t.dQY,
                        o.Transform_Scale_dY    =       t.dSZ,
                        o.Transform_Scale_dZ    =       t.dSY,
                        o.Bound_dY              =       t.dBZ,
                        o.Bound_dZ              =       t.dBY;

                   DROP TEMPORARY TABLE tmpOld;

                     -- Physical objects

                 CREATE TEMPORARY TABLE tmpOld (PRIMARY KEY (nIx))
                 SELECT ObjectHead_Self_twObjectIx AS nIx,
                        Transform_Position_dY      AS dTY, Transform_Position_dZ AS dTZ,
                        Transform_Rotation_dY      AS dQY, Transform_Rotation_dZ AS dQZ,
                        Transform_Scale_dY         AS dSY, Transform_Scale_dZ    AS dSZ,
                        Bound_dY                   AS dBY, Bound_dZ              AS dBZ
                   FROM RMPObject;

                 UPDATE RMPObject AS o
                   JOIN tmpOld    AS t ON t.nIx = o.ObjectHead_Self_twObjectIx
                    SET o.Transform_Position_dY = 0e0 - t.dTZ,
                        o.Transform_Position_dZ =       t.dTY,
                        o.Transform_Rotation_dY = 0e0 - t.dQZ,
                        o.Transform_Rotation_dZ =       t.dQY,
                        o.Transform_Scale_dY    =       t.dSZ,
                        o.Transform_Scale_dZ    =       t.dSY,
                        o.Bound_dY              =       t.dBZ,
                        o.Bound_dZ              =       t.dBY;

                   DROP TEMPORARY TABLE tmpOld;

                     -- Terrestrial objects: roots, the Nul/Cyl/Geo directly under a root, and every other Nul
                     -- (parents first), all taken before anything changes

                 CREATE TEMPORARY TABLE tmpRoot      (nIx BIGINT NOT NULL PRIMARY KEY);
                 CREATE TEMPORARY TABLE tmpRootChild (nIx BIGINT NOT NULL PRIMARY KEY);
                 CREATE TEMPORARY TABLE tmpNul       (nIx BIGINT NOT NULL PRIMARY KEY, nDepth INT NOT NULL);

                 INSERT INTO tmpRoot
                        ( nIx )
                 SELECT o.ObjectHead_Self_twObjectIx
                   FROM RMTObject AS o
                  WHERE o.ObjectHead_Parent_wClass <> SBO_CLASS_RMTOBJECT;

                 INSERT INTO tmpRootChild
                        ( nIx )
                 SELECT o.ObjectHead_Self_twObjectIx
                   FROM tmpRoot       AS r
                   JOIN RMTObject     AS o ON o.ObjectHead_Parent_twObjectIx = r.nIx
                                          AND o.ObjectHead_Parent_wClass     = SBO_CLASS_RMTOBJECT
                   JOIN RMTSubsurface AS s ON s.twRMTObjectIx                = o.ObjectHead_Self_twObjectIx
                  WHERE s.tnGeometry IN (0, 2, 3);

                 INSERT INTO tmpNul
                        ( nIx, nDepth )
                   WITH RECURSIVE Up (nIx, nAncestorIx, nDepth) AS
                        (
                            SELECT o.ObjectHead_Self_twObjectIx,
                                   o.ObjectHead_Parent_twObjectIx,
                                   1
                              FROM RMTSubsurface AS s
                              JOIN RMTObject     AS o ON o.ObjectHead_Self_twObjectIx = s.twRMTObjectIx
                             WHERE s.tnGeometry               = RMTMATRIX_COORD_NUL
                               AND o.ObjectHead_Parent_wClass = SBO_CLASS_RMTOBJECT

                             UNION ALL

                            SELECT u.nIx,
                                   a.ObjectHead_Parent_twObjectIx,
                                   u.nDepth + 1
                              FROM Up        AS u
                              JOIN RMTObject AS a ON a.ObjectHead_Self_twObjectIx = u.nAncestorIx
                             WHERE a.ObjectHead_Parent_wClass = SBO_CLASS_RMTOBJECT
                        )
                 SELECT nIx, MAX (nDepth)
                   FROM Up
               GROUP BY nIx;

                     -- Matrices of Geo, Cyl and Car (roots and Nul excluded).
                     -- Geo, Cyl matrix:  row0 = ( d20, -d22,  d21,  d23)   row1 = ( d00, -d02,  d01,  d03)   row2 = ( d10, -d12,  d11,  d13)
                     -- Geo, Cyl inverse: row0 = ( d02,  d00,  d01,  d03)   row1 = (-d22, -d20, -d21, -d23)   row2 = ( d12,  d10,  d11,  d13)
                     -- Car, both:        row0 = ( d00, -d02,  d01,  d03)   row1 = (-d20,  d22, -d21, -d23)   row2 = ( d10, -d12,  d11,  d13)

                 CREATE TEMPORARY TABLE tmpOld (PRIMARY KEY (bnMatrix))
                 SELECT m.bnMatrix, s.tnGeometry,
                        m.d00, m.d01, m.d02, m.d03,
                        m.d10, m.d11, m.d12, m.d13,
                        m.d20, m.d21, m.d22, m.d23
                   FROM RMTMatrix     AS m
                   JOIN RMTSubsurface AS s ON s.twRMTObjectIx = ABS (m.bnMatrix)
                  WHERE s.tnGeometry <> RMTMATRIX_COORD_NUL
                    AND NOT EXISTS (SELECT 1 FROM tmpRoot AS r WHERE r.nIx = s.twRMTObjectIx);

                 UPDATE RMTMatrix AS m
                   JOIN tmpOld    AS t ON t.bnMatrix = m.bnMatrix
                    SET m.d00 = IF (t.tnGeometry = RMTMATRIX_COORD_CAR,       t.d00,       t.d20),
                        m.d01 = IF (t.tnGeometry = RMTMATRIX_COORD_CAR, 0e0 - t.d02, 0e0 - t.d22),
                        m.d02 = IF (t.tnGeometry = RMTMATRIX_COORD_CAR,       t.d01,       t.d21),
                        m.d03 = IF (t.tnGeometry = RMTMATRIX_COORD_CAR,       t.d03,       t.d23),

                        m.d10 = IF (t.tnGeometry = RMTMATRIX_COORD_CAR, 0e0 - t.d20,       t.d00),
                        m.d11 = IF (t.tnGeometry = RMTMATRIX_COORD_CAR,       t.d22, 0e0 - t.d02),
                        m.d12 = IF (t.tnGeometry = RMTMATRIX_COORD_CAR, 0e0 - t.d21,       t.d01),
                        m.d13 = IF (t.tnGeometry = RMTMATRIX_COORD_CAR, 0e0 - t.d23,       t.d03),

                        m.d20 =                                               t.d10,
                        m.d21 =                                         0e0 - t.d12,
                        m.d22 =                                               t.d11,
                        m.d23 =                                               t.d13
                  WHERE m.bnMatrix > 0;

                 UPDATE RMTMatrix AS m
                   JOIN tmpOld    AS t ON t.bnMatrix = m.bnMatrix
                    SET m.d00 = IF (t.tnGeometry = RMTMATRIX_COORD_CAR,       t.d00,       t.d02),
                        m.d01 = IF (t.tnGeometry = RMTMATRIX_COORD_CAR, 0e0 - t.d02,       t.d00),
                        m.d02 = IF (t.tnGeometry = RMTMATRIX_COORD_CAR,       t.d01,       t.d01),
                        m.d03 = IF (t.tnGeometry = RMTMATRIX_COORD_CAR,       t.d03,       t.d03),

                        m.d10 = IF (t.tnGeometry = RMTMATRIX_COORD_CAR, 0e0 - t.d20, 0e0 - t.d22),
                        m.d11 = IF (t.tnGeometry = RMTMATRIX_COORD_CAR,       t.d22, 0e0 - t.d20),
                        m.d12 = IF (t.tnGeometry = RMTMATRIX_COORD_CAR, 0e0 - t.d21, 0e0 - t.d21),
                        m.d13 = IF (t.tnGeometry = RMTMATRIX_COORD_CAR, 0e0 - t.d23, 0e0 - t.d23),

                        m.d20 = IF (t.tnGeometry = RMTMATRIX_COORD_CAR,       t.d10,       t.d12),
                        m.d21 = IF (t.tnGeometry = RMTMATRIX_COORD_CAR, 0e0 - t.d12,       t.d10),
                        m.d22 =                                               t.d11,
                        m.d23 =                                               t.d13
                  WHERE m.bnMatrix < 0;

                   DROP TEMPORARY TABLE tmpOld;

                     -- Car parameters

                 CREATE TEMPORARY TABLE tmpOld (PRIMARY KEY (nIx))
                 SELECT twRMTObjectIx AS nIx, dB, dC
                   FROM RMTSubsurface
                  WHERE tnGeometry = RMTMATRIX_COORD_CAR;

                 UPDATE RMTSubsurface AS s
                   JOIN tmpOld        AS t ON t.nIx = s.twRMTObjectIx
                    SET s.dB = 0e0 - t.dC,
                        s.dC =       t.dB;

                   DROP TEMPORARY TABLE tmpOld;

                     -- Transforms and bounds.  Under the global rule a rotation becomes
                     -- sqrt (1/2) * (qx + qz, qx - qz, qy + qw, qw - qy).

                 CREATE TEMPORARY TABLE tmpOld (PRIMARY KEY (nIx))
                 SELECT o.ObjectHead_Self_twObjectIx AS nIx,
                        IF (c.nIx IS NULL, 0, 1)     AS bRootChild,
                        o.Transform_Position_dX      AS dTX, o.Transform_Position_dY AS dTY, o.Transform_Position_dZ AS dTZ,
                        o.Transform_Rotation_dX      AS dQX, o.Transform_Rotation_dY AS dQY, o.Transform_Rotation_dZ AS dQZ, o.Transform_Rotation_dW AS dQW,
                        o.Transform_Scale_dY         AS dSY, o.Transform_Scale_dZ    AS dSZ,
                        o.Bound_dY                   AS dBY, o.Bound_dZ              AS dBZ
                   FROM RMTObject         AS o
              LEFT JOIN tmpRootChild      AS c ON c.nIx = o.ObjectHead_Self_twObjectIx;

                 UPDATE RMTObject AS o
                   JOIN tmpOld    AS t ON t.nIx = o.ObjectHead_Self_twObjectIx
                    SET o.Transform_Position_dX = IF (t.bRootChild = 0,       t.dTX,                    t.dTZ ),
                        o.Transform_Position_dY = IF (t.bRootChild = 0, 0e0 - t.dTZ,                    t.dTX ),
                        o.Transform_Position_dZ =                             t.dTY,
                        o.Transform_Rotation_dX = IF (t.bRootChild = 0,       t.dQX, dHalf * (t.dQX + t.dQZ)),
                        o.Transform_Rotation_dY = IF (t.bRootChild = 0, 0e0 - t.dQZ, dHalf * (t.dQX - t.dQZ)),
                        o.Transform_Rotation_dZ = IF (t.bRootChild = 0,       t.dQY, dHalf * (t.dQY + t.dQW)),
                        o.Transform_Rotation_dW = IF (t.bRootChild = 0,       t.dQW, dHalf * (t.dQW - t.dQY)),
                        o.Transform_Scale_dY    =                             t.dSZ,
                        o.Transform_Scale_dZ    =                             t.dSY,
                        o.Bound_dY              =                             t.dBZ,
                        o.Bound_dZ              =                             t.dBY;

                   DROP TEMPORARY TABLE tmpOld;

                     -- Nul matrices, rebuilt from their converted transforms, parents first:
                     -- matrix = parent * translate * rotate * scale, as call_RMTMatrix_Nul builds it

                   OPEN cNul;

                  FETCH cNul INTO nNulIx, wParent_Class, nParentIx, dTX, dTY, dTZ, dQX, dQY, dQZ, dQW, dSX, dSY, dSZ;

                  WHILE bDone = 0
                     DO
                            SET p00 = 1, p01 = 0, p02 = 0, p03 = 0,
                                p10 = 0, p11 = 1, p12 = 0, p13 = 0,
                                p20 = 0, p21 = 0, p22 = 1, p23 = 0,
                                p30 = 0, p31 = 0, p32 = 0, p33 = 1;

                             IF wParent_Class = SBO_CLASS_RMTOBJECT AND nParentIx <> 0
                           THEN
                                 SELECT m.d00, m.d01, m.d02, m.d03,
                                        m.d10, m.d11, m.d12, m.d13,
                                        m.d20, m.d21, m.d22, m.d23,
                                        m.d30, m.d31, m.d32, m.d33
                                   INTO p00,   p01,   p02,   p03,
                                        p10,   p11,   p12,   p13,
                                        p20,   p21,   p22,   p23,
                                        p30,   p31,   p32,   p33
                                   FROM RMTMatrix AS m
                                  WHERE m.bnMatrix = nParentIx;

                                     IF bDone = 1
                                   THEN
                                         SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Version 3: a Nul subsurface''s parent has no matrix.';
                                 END IF ;
                         END IF ;

                            SET a00 = (1 - 2 * dQY * dQY - 2 * dQZ * dQZ) * dSX,
                                a01 = (    2 * dQX * dQY - 2 * dQZ * dQW) * dSY,
                                a02 = (    2 * dQX * dQZ + 2 * dQY * dQW) * dSZ,
                                a10 = (    2 * dQX * dQY + 2 * dQZ * dQW) * dSX,
                                a11 = (1 - 2 * dQX * dQX - 2 * dQZ * dQZ) * dSY,
                                a12 = (    2 * dQY * dQZ - 2 * dQX * dQW) * dSZ,
                                a20 = (    2 * dQX * dQZ - 2 * dQY * dQW) * dSX,
                                a21 = (    2 * dQY * dQZ + 2 * dQX * dQW) * dSY,
                                a22 = (1 - 2 * dQX * dQX - 2 * dQY * dQY) * dSZ;

                         DELETE FROM RMTMatrix     WHERE bnMatrix IN (nNulIx, 0 - nNulIx);
                         DELETE FROM RMTSubsurface WHERE twRMTObjectIx = nNulIx;

                         INSERT INTO RMTSubsurface
                                ( twRMTObjectIx, tnGeometry,          dA, dB, dC )
                         VALUES ( nNulIx,        RMTMATRIX_COORD_NUL, 0,  0,  0  );

                         INSERT INTO RMTMatrix
                                ( bnMatrix,
                                  d00, d01, d02, d03,
                                  d10, d11, d12, d13,
                                  d20, d21, d22, d23,
                                  d30, d31, d32, d33
                                )
                         VALUES ( nNulIx,
                                  p00 * a00 + p01 * a10 + p02 * a20,   p00 * a01 + p01 * a11 + p02 * a21,   p00 * a02 + p01 * a12 + p02 * a22,   p00 * dTX + p01 * dTY + p02 * dTZ + p03,
                                  p10 * a00 + p11 * a10 + p12 * a20,   p10 * a01 + p11 * a11 + p12 * a21,   p10 * a02 + p11 * a12 + p12 * a22,   p10 * dTX + p11 * dTY + p12 * dTZ + p13,
                                  p20 * a00 + p21 * a10 + p22 * a20,   p20 * a01 + p21 * a11 + p22 * a21,   p20 * a02 + p21 * a12 + p22 * a22,   p20 * dTX + p21 * dTY + p22 * dTZ + p23,
                                  p30 * a00 + p31 * a10 + p32 * a20,   p30 * a01 + p31 * a11 + p32 * a21,   p30 * a02 + p31 * a12 + p32 * a22,   p30 * dTX + p31 * dTY + p32 * dTZ + p33
                                );

                         INSERT INTO RMTMatrix
                                ( bnMatrix  )
                         VALUES ( 0 - nNulIx );

                           CALL call_RMTMatrix_Inverse (nNulIx, nResult);

                          FETCH cNul INTO nNulIx, wParent_Class, nParentIx, dTX, dTY, dTZ, dQX, dQY, dQZ, dQW, dSX, dSY, dSZ;
              END WHILE ;

                  CLOSE cNul;

                   DROP TEMPORARY TABLE tmpRoot, tmpRootChild, tmpNul;

                 INSERT INTO Version
                        ( nVersion, sDescription )
                 VALUES ( 3,        'Convert to Z-up, rename tm to dttx, renumber celestial types');

                 COMMIT;
        END IF ;
END$$

DELIMITER ;

CALL temp_Version_3 ();

DROP PROCEDURE temp_Version_3;

/* ************************************************************************************************************************** */
