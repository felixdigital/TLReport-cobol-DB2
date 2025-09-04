       IDENTIFICATION DIVISION.
       PROGRAM-ID. PROGRA01.

       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT CONT-FILE ASSIGN TO FICONT
           ORGANIZATION IS SEQUENTIAL
           ACCESS MODE IS SEQUENTIAL
           FILE STATUS IS CONT-ST.

       DATA DIVISION.
       FILE SECTION.
       FD CONT-FILE BLOCK CONTAINS 0 RECORDS
                           RECORDING MODE IS F
                           DATA RECORD IS CONT-REG.
       01 CONT-REG.
          05 CONT-ID PIC 9(4).
          05 FILLER PIC X.
          05 CONT-TEL PIC X(9).
          05 FILLER PIC X.
          05 CONT-RAZON PIC X(19).
          05 FILLER PIC X.
          05 CONT-IMPORTE PIC 9(4).9(2).
          05 FILLER PIC X.
          05 CONT-FECHA.
             10 ANIO PIC 9(4).
             10 FILLER PIC X.
             10 MES PIC 9(2).
             10 FILLER PIC X.
             10 DIA PIC 9(2).
          05 FILLER PIC X(27).
       WORKING-STORAGE SECTION.
      *SQLDA,SQLCA Y DCLGEN
           EXEC SQL INCLUDE SQLDA END-EXEC.
           EXEC SQL INCLUDE SQLCA END-EXEC.
           EXEC SQL INCLUDE CONTRATO END-EXEC.

       01 FICHERO.
          05 CONT-ST PIC 9(2).
          05 FIN-FICHERO PIC 9(2) VALUE 10.
          05 WS-ERROR PIC 9(1) VALUE 0.

       01 BISIESTO.
          05 MOD4 PIC 9(4).
          05 MOD100 PIC 9(4).
          05 MOD400  PIC 9(4).
          05 RESULT  PIC 9(4).

       01 BDATOS.
          05 WS-ROLLBACK PIC 9(1) VALUE 0.

       PROCEDURE DIVISION.

           OPEN INPUT CONT-FILE.

           PERFORM UNTIL CONT-ST = FIN-FICHERO
              READ CONT-FILE NEXT RECORD
              IF CONT-ST = 0
                 DISPLAY CONT-REG
                 PERFORM VALIDAR-ID
                 PERFORM VALIDAR-TEL
                 PERFORM VALIDAR-IMPORTE
                 PERFORM VALIDAR-FECHA
              END-IF
           END-PERFORM.

           CLOSE CONT-FILE.

           IF WS-ERROR = 0
              DISPLAY SPACE
              DISPLAY "--------------------------"
              DISPLAY "FICHERO VALIDADO"
              PERFORM GRABAR-REG-BD
           ELSE
              DISPLAY SPACE
              DISPLAY "ERROR: FICHERO NO VALIDADO"
              DISPLAY "OPERACION NO COMPLETADA"
           END-IF.

           STOP RUN.

      *------------------------------------------
       VALIDAR-ID.
      *------------------------------------------
           IF CONT-ID IS NUMERIC
                      CONTINUE
           ELSE
              MOVE 1 TO WS-ERROR
              MOVE FIN-FICHERO TO CONT-ST
              DISPLAY SPACE
              DISPLAY "--------------------------"
              DISPLAY "ERROR: ID NO VALIDO =>" CONT-ID
           END-IF.

      *------------------------------------------
       VALIDAR-TEL.
      *------------------------------------------
           IF CONT-TEL IS NUMERIC
              CONTINUE
           ELSE
              MOVE 1 TO WS-ERROR
              MOVE FIN-FICHERO TO CONT-ST
              DISPLAY SPACE
              DISPLAY "--------------------------"
              DISPLAY "ERROR: TELEFONO NO VALIDO =>"  CONT-TEL
           END-IF.

      *------------------------------------------
       VALIDAR-IMPORTE.
      *------------------------------------------
           IF CONT-IMPORTE(1:4) IS NUMERIC AND
              CONT-IMPORTE(5:1) = "." AND
              CONT-IMPORTE(6:2) IS NUMERIC
                CONTINUE
           ELSE
               MOVE 1 TO WS-ERROR
               MOVE FIN-FICHERO TO CONT-ST
               DISPLAY SPACE
               DISPLAY "--------------------------"
               DISPLAY "ERROR: IMPORTE NO VALIDO =>"  CONT-IMPORTE
           END-IF.

      *------------------------------------------
       VALIDAR-FECHA.
      *------------------------------------------
           IF ANIO IS NUMERIC AND MES IS NUMERIC AND DIA IS NUMERIC
              PERFORM VALIDAR-FECHA-LOGICA
           ELSE
              PERFORM ERROR-FECHA
           END-IF.

      *------------------------------------------
       VALIDAR-FECHA-LOGICA.
      *------------------------------------------
           EVALUATE TRUE
               WHEN (MES = 1 OR MES = 3 OR MES = 5 OR MES = 7 OR MES = 8
                   OR MES = 10 OR MES = 12) AND (DIA >= 1 AND DIA <= 31)
                       CONTINUE
               WHEN (MES = 4 OR MES = 6 OR MES = 9 OR MES = 11)
                    AND (DIA >= 1 AND DIA <= 30)
                       CONTINUE
               WHEN (MES = 2)
                    DIVIDE ANIO BY 4 GIVING RESULT REMAINDER MOD4
                    DIVIDE ANIO BY 100 GIVING RESULT REMAINDER MOD100
                    DIVIDE ANIO BY 400 GIVING RESULT REMAINDER MOD400
                    IF DIA >= 1 AND DIA <= 28
                      CONTINUE
                    ELSE
                       IF DIA = 29 AND MOD4 = 0 AND
                          (MOD100 NOT = 0 OR MOD400 = 0)
                          CONTINUE
                       ELSE
                          PERFORM ERROR-FECHA
                       END-IF
                    END-IF
               WHEN OTHER
                    PERFORM ERROR-FECHA
           END-EVALUATE.

      *------------------------------------------
       ERROR-FECHA.
      *------------------------------------------
           MOVE 1 TO WS-ERROR.
           MOVE FIN-FICHERO TO CONT-ST.
           DISPLAY SPACE.
           DISPLAY "--------------------------".
           DISPLAY "ERROR: FECHA NO VALIDA =>" CONT-FECHA.

      *------------------------------------------
       GRABAR-REG-BD.
      *------------------------------------------

           DISPLAY "GRABANDO...".

           OPEN INPUT CONT-FILE.

           PERFORM UNTIL CONT-ST = FIN-FICHERO
              READ CONT-FILE NEXT RECORD
              IF CONT-ST = 0

                 MOVE CONT-ID TO CT-ID
                 MOVE CONT-TEL TO CT-TELEFONO
                 MOVE 19 TO CT-RAZON-LEN
                 MOVE CONT-RAZON TO CT-RAZON-TEXT
                 MOVE CONT-IMPORTE TO CT-IMPORTE
                 MOVE CONT-FECHA TO CT-FECHA

                 EXEC SQL
                       INSERT INTO CONTRATO (
                                   ID,TELEFONO,RAZON,IMPORTE,FECHA
                                   )
                                   VALUES (
                                        :CT-ID,
                                        :CT-TELEFONO,
                                        :CT-RAZON,
                                        :CT-IMPORTE,
                                        :CT-FECHA
                                   )
                 END-EXEC

                 IF SQLCODE = 0
                    CONTINUE
                 ELSE
                   EXEC SQL ROLLBACK END-EXEC
                   DISPLAY "ERROR: OPERACION ABORTADA"
                   MOVE FIN-FICHERO TO CONT-ST
                   MOVE 1 TO WS-ROLLBACK
                 END-IF

              END-IF
           END-PERFORM.

           CLOSE CONT-FILE.

           IF WS-ROLLBACK = 0
              DISPLAY "FICHERO GRABADO EN BASE DE DATOS"
           END-IF.

       END PROGRAM PROGRA01.
