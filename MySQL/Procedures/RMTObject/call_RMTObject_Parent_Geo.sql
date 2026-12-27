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

DROP PROCEDURE IF EXISTS call_RMTObject_Parent_Geo;

DELIMITER $$

CREATE PROCEDURE call_RMTObject_Parent_Geo
(
   IN    twRMTObjectIx_Root            BIGINT,
   IN    bType_Min                     TINYINT UNSIGNED, -- least acceptable type for a parent subsurface (typically 6 = STATE)
   IN    dLatitude                     DOUBLE,
   IN    dLongitude                    DOUBLE,
   IN    dAltitude                     DOUBLE,
   OUT   twRMTObjectIx_Parent          BIGINT
)
BEGIN
            -- The place is geodetic, on the ellipsoid of the root's Geo mantle (see call_RMTMatrix_Geo).  Without a Geo
            -- mantle no parent is found.

       DECLARE dRadius_X   DOUBLE DEFAULT 0;
       DECLARE dRadius_Y   DOUBLE DEFAULT 0;
       DECLARE dRadius_Z   DOUBLE DEFAULT 0;

       DECLARE dLat        DOUBLE;
       DECLARE dLon        DOUBLE;

       DECLARE dNX         DOUBLE;
       DECLARE dNY         DOUBLE;
       DECLARE dNZ         DOUBLE;
       DECLARE dA2         DOUBLE;
       DECLARE dB2         DOUBLE;
       DECLARE dC2         DOUBLE;
       DECLARE dD          DOUBLE;
       DECLARE dK          DOUBLE;

       DECLARE dPoint_X    DOUBLE;
       DECLARE dPoint_Y    DOUBLE;
       DECLARE dPoint_Z    DOUBLE;

       DECLARE nCount      INT DEFAULT 0;
       DECLARE bType_Max   TINYINT UNSIGNED;
       DECLARE bSubtype    TINYINT UNSIGNED;
       DECLARE bSafe       INT;

          CALL call_RMTObject_Mantle_Geo (twRMTObjectIx_Root, dRadius_X, dRadius_Y, dRadius_Z);

           SET dLat     = RADIANS(dLatitude),
               dLon     = RADIANS(dLongitude);

           SET dNX      = COS(dLat) * COS(dLon),
               dNY      = COS(dLat) * SIN(dLon),
               dNZ      = SIN(dLat),
               dA2      = dRadius_X * dRadius_X,
               dB2      = dRadius_Y * dRadius_Y,
               dC2      = dRadius_Z * dRadius_Z;

           SET dD       = SQRT((dA2 * dNX * dNX) + (dB2 * dNY * dNY) + (dC2 * dNZ * dNZ));

           SET dK       = IF (dD > 0, 1 / dD, 0);

           SET dPoint_X = (dA2 * dNX * dK) + (dAltitude * dNX),
               dPoint_Y = (dB2 * dNY * dK) + (dAltitude * dNY),
               dPoint_Z = (dC2 * dNZ * dK) + (dAltitude * dNZ);

-- SELECT dPoint_X, dPoint_Y, dPoint_Z

            -- MATCH is reserved in MySQL, hence the Parent_ prefix on these scratch tables
            -- A bound box's corners are transformed into separate columns (dX_, dY_, dZ_), because MySQL applies an UPDATE's
            -- assignments in sequence rather than from the original row

        CREATE TEMPORARY TABLE Parent_Match
               (
                  nStep                         INT             NOT NULL,
                  twRMTObjectIx                 BIGINT          NOT NULL
               );

        CREATE TEMPORARY TABLE Parent_Child
               (
                  twRMTObjectIx                 BIGINT          NOT NULL,
                  dX                            DOUBLE,
                  dY                            DOUBLE,
                  dZ                            DOUBLE
               );

        CREATE TEMPORARY TABLE Parent_Bound
               (
                  twRMTObjectIx                 BIGINT          NOT NULL,
                  dX                            DOUBLE,
                  dY                            DOUBLE,
                  dZ                            DOUBLE,
                  dX_                           DOUBLE,
                  dY_                           DOUBLE,
                  dZ_                           DOUBLE
               );

SET bSafe = @@SQL_SAFE_UPDATES;  -- this is necessary to prevent error 1175 in the UPDATE and DELETE statements below
SET SQL_SAFE_UPDATES = 0;        -- this is necessary to prevent error 1175 in the UPDATE and DELETE statements below

           SET twRMTObjectIx_Parent = 0;

            IF dRadius_X > 0
          THEN
                 INSERT INTO Parent_Match
                        ( nStep, twRMTObjectIx      )
                 SELECT   0,     twRMTObjectIx_Root;

                    SET nCount = ROW_COUNT();
        END IF ;

         WHILE nCount > 0
            DO
                 DELETE FROM Parent_Child;

                 INSERT INTO Parent_Child
                        ( twRMTObjectIx, dX, dY, dZ )
                 SELECT o.ObjectHead_Self_twObjectIx, o.Bound_dX / 2, o.Bound_dY / 2, o.Bound_dZ
                   FROM Parent_Match AS m
                   JOIN RMTObject    AS o  ON m.nStep                        = 0
                                          AND o.ObjectHead_Parent_wClass     = 72
                                          AND o.ObjectHead_Parent_twObjectIx = m.twRMTObjectIx
                                          AND o.Type_bType                   < 10; -- SECTOR
                                       -- AND o.Type_bType                   < 11; -- PARCEL

                    SET nCount = ROW_COUNT();

                 DELETE FROM Parent_Bound;

                 INSERT INTO Parent_Bound (twRMTObjectIx, dX, dY, dZ) SELECT c.twRMTObjectIx,  c.dX,  c.dY,     0 FROM Parent_Child AS c;
                 INSERT INTO Parent_Bound (twRMTObjectIx, dX, dY, dZ) SELECT c.twRMTObjectIx,  c.dX, -c.dY,     0 FROM Parent_Child AS c;
                 INSERT INTO Parent_Bound (twRMTObjectIx, dX, dY, dZ) SELECT c.twRMTObjectIx, -c.dX,  c.dY,     0 FROM Parent_Child AS c;
                 INSERT INTO Parent_Bound (twRMTObjectIx, dX, dY, dZ) SELECT c.twRMTObjectIx, -c.dX, -c.dY,     0 FROM Parent_Child AS c;
                 INSERT INTO Parent_Bound (twRMTObjectIx, dX, dY, dZ) SELECT c.twRMTObjectIx,  c.dX,  c.dY,  c.dZ FROM Parent_Child AS c;
                 INSERT INTO Parent_Bound (twRMTObjectIx, dX, dY, dZ) SELECT c.twRMTObjectIx,  c.dX, -c.dY,  c.dZ FROM Parent_Child AS c;
                 INSERT INTO Parent_Bound (twRMTObjectIx, dX, dY, dZ) SELECT c.twRMTObjectIx, -c.dX,  c.dY,  c.dZ FROM Parent_Child AS c;
                 INSERT INTO Parent_Bound (twRMTObjectIx, dX, dY, dZ) SELECT c.twRMTObjectIx, -c.dX, -c.dY,  c.dZ FROM Parent_Child AS c;

                 UPDATE Parent_Bound AS b
                   JOIN RMTMatrix    AS m ON m.bnMatrix = b.twRMTObjectIx
                    SET b.dX_ = (m.d00 * b.dX) + (m.d01 * b.dY) + (m.d02 * b.dZ) + (m.d03 * 1),
                        b.dY_ = (m.d10 * b.dX) + (m.d11 * b.dY) + (m.d12 * b.dZ) + (m.d13 * 1),
                        b.dZ_ = (m.d20 * b.dX) + (m.d21 * b.dY) + (m.d22 * b.dZ) + (m.d23 * 1);

                 UPDATE Parent_Match
                    SET nStep = 1;

                 INSERT INTO Parent_Match
                        ( nStep, twRMTObjectIx )
                 SELECT 0,       b.twRMTObjectIx
                   FROM
                      (
                          SELECT x.twRMTObjectIx, MIN(x.dX_) AS dX_Min, MAX(x.dX_) AS dX_Max, MIN(x.dY_) AS dY_Min, MAX(x.dY_) AS dY_Max, MIN(x.dZ_) AS dZ_Min, MAX(x.dZ_) AS dZ_Max
                            FROM Parent_Bound AS x
                        GROUP BY x.twRMTObjectIx
                      ) AS b
                  WHERE dPoint_X BETWEEN b.dX_Min AND b.dX_Max
                    AND dPoint_Y BETWEEN b.dY_Min AND b.dY_Max
                    AND dPoint_Z BETWEEN b.dZ_Min AND b.dZ_Max;
     END WHILE ;

        SELECT MAX(o.Type_bType)
          INTO bType_Max
          FROM Parent_Match AS m
          JOIN RMTObject    AS o ON o.ObjectHead_Self_twObjectIx = m.twRMTObjectIx;
        
        SELECT MAX(o.Type_bSubtype)
          INTO bSubtype
          FROM Parent_Match AS m
          JOIN RMTObject    AS o ON o.ObjectHead_Self_twObjectIx = m.twRMTObjectIx AND o.Type_bType = bType_Max;

            IF bType_Max >= bType_Min
          THEN
                 SELECT a.twRMTObjectIx
                   INTO twRMTObjectIx_Parent
                   FROM
                      (
                          SELECT m.twRMTObjectIx,
                                 x.d03           AS dX,
                                 x.d13           AS dY,
                                 x.d23           AS dZ
                            FROM Parent_Match AS m
                            JOIN RMTMatrix    AS x ON x.bnMatrix                   = m.twRMTObjectIx
                            JOIN RMTObject    AS o ON o.ObjectHead_Self_twObjectIx = m.twRMTObjectIx
                                                  AND o.Type_bType                 = bType_Max
                                                  AND o.Type_bSubtype              = bSubtype
                      ) AS a
               ORDER BY ((dPoint_X - a.dX) * (dPoint_X - a.dX)) + ((dPoint_Y - a.dY) * (dPoint_Y - a.dY)) + ((dPoint_Z - a.dZ) * (dPoint_Z - a.dZ))
                  LIMIT 1;
        END IF ;

SET SQL_SAFE_UPDATES = bSafe;    -- this is necessary to prevent error 1175 in the UPDATE and DELETE statements above

          DROP TEMPORARY TABLE Parent_Match;
          DROP TEMPORARY TABLE Parent_Child;
          DROP TEMPORARY TABLE Parent_Bound;
END$$
  
DELIMITER ;

/* ************************************************************************************************************************** */
