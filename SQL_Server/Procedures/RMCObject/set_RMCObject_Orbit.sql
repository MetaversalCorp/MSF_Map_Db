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

DROP PROCEDURE IF EXISTS dbo.set_RMCObject_Orbit_Spin
GO

DROP PROCEDURE IF EXISTS dbo.set_RMCObject_Orbit
GO

CREATE PROCEDURE dbo.set_RMCObject_Orbit
(
   @sIPAddress                   NVARCHAR (16),
   @twRPersonaIx                 BIGINT,
   @twRMCObjectIx                BIGINT,
   @Orbit_dttxPeriod             BIGINT,
   @Orbit_dttxOrigin             BIGINT,
   @Orbit_dA                     FLOAT (53),
   @Orbit_dB                     FLOAT (53),
   @Orbit_Precession_dX          FLOAT (53),
   @Orbit_Precession_dY          FLOAT (53),
   @Orbit_Precession_dZ          FLOAT (53),
   @Orbit_Axis_dX                FLOAT (53),
   @Orbit_Axis_dY                FLOAT (53)
)
AS
BEGIN
           SET NOCOUNT ON

           SET @twRPersonaIx  = ISNULL (@twRPersonaIx,  0)
           SET @twRMCObjectIx = ISNULL (@twRMCObjectIx, 0)

       DECLARE @RMCOBJECT_OP_ORBIT                        INT = 18

            -- Create the temp Error table
        SELECT * INTO #Error FROM dbo.Table_Error ()

       DECLARE @nError  INT = 0,
               @bCommit INT = 0,
               @bError  INT

       DECLARE @ObjectHead_Parent_wClass     SMALLINT,
               @ObjectHead_Parent_twObjectIx BIGINT

            -- Create the temp Event table
        SELECT * INTO #Event FROM dbo.Table_Event ()

         BEGIN TRANSACTION

          EXEC dbo.call_RMCObject_Validate @twRPersonaIx, @twRMCObjectIx, @ObjectHead_Parent_wClass OUTPUT, @ObjectHead_Parent_twObjectIx OUTPUT, @nError OUTPUT

            IF @nError = 0
         BEGIN
                   EXEC dbo.call_RMCObject_Validate_Orbit @ObjectHead_Parent_wClass, @ObjectHead_Parent_twObjectIx, @twRMCObjectIx, @Orbit_dttxPeriod, @Orbit_dttxOrigin, @Orbit_dA, @Orbit_dB, @Orbit_Precession_dX, @Orbit_Precession_dY, @Orbit_Precession_dZ, @Orbit_Axis_dX, @Orbit_Axis_dY, @nError OUTPUT
           END

            IF @nError = 0
         BEGIN
                   EXEC @bError = dbo.call_RMCObject_Event_Orbit @twRMCObjectIx, @Orbit_dttxPeriod, @Orbit_dttxOrigin, @Orbit_dA, @Orbit_dB, @Orbit_Precession_dX, @Orbit_Precession_dY, @Orbit_Precession_dZ, @Orbit_Axis_dX, @Orbit_Axis_dY
                     IF @bError = 0
                  BEGIN
                        SET @bCommit = 1
                    END
                   ELSE EXEC dbo.call_Error -1, 'Failed to update RMCObject'
           END
       
            IF @bCommit = 1
         BEGIN
                    SET @bCommit = 0
                 
                   EXEC @bError = dbo.call_RMCObject_Log @RMCOBJECT_OP_ORBIT, @sIPAddress, @twRPersonaIx, @twRMCObjectIx
                     IF @bError = 0
                  BEGIN
                         EXEC @bError = dbo.call_Event_Push
                           IF @bError = 0
                        BEGIN
                              SET @bCommit = 1
                          END
                         ELSE EXEC dbo.call_Error -9, 'Failed to push events'
                    END
                   ELSE EXEC dbo.call_Error -8, 'Failed to log action'
           END
       
            IF @bCommit = 0
         BEGIN
                 SELECT dwError, sError FROM #Error

               ROLLBACK TRANSACTION
           END
          ELSE COMMIT TRANSACTION

        RETURN @bCommit - 1 - @nError
  END
GO

GRANT EXECUTE ON dbo.set_RMCObject_Orbit TO WebService
GO

/******************************************************************************************************************************/
