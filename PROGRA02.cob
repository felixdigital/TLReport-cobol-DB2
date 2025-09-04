       IDENTIFICATION DIVISION.
       PROGRAM-ID. PROGRA02.

       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT DAY-FILE ASSIGN TO FIDAY
           ORGANIZATION IS SEQUENTIAL
           ACCESS MODE IS SEQUENTIAL
           FILE STATUS IS DAY-ST.

       DATA DIVISION.
       FILE SECTION.
       FD DAY-FILE BLOCK CONTAINS 0 RECORDS
                   RECORDING MODE IS F
                   DATA RECORD IS DAY-REG, DAY-INFO-REG.
       01 DAY-INFO-REG.
          05 DAY-INFO PIC X(80).
       01 DAY-REG.
          05 DAY-ID PIC 9(4).
          05 FILLER PIC X.
          05 DAY-TELEFONO PIC X(9).
          05 FILLER PIC X.
          05 DAY-RAZON PIC X(19).
          05 FILLER PIC X.
          05 DAY-IMPORTE PIC 9(4).9(2).
          05 FILLER PIC X.
          05 DAY-FECHA PIC X(10).
          05 FILLER PIC X(27).
       WORKING-STORAGE SECTION.
      * SQLDA,SQLCA Y DCLGEN
           EXEC SQL INCLUDE SQLDA END-EXEC.
           EXEC SQL INCLUDE SQLCA END-EXEC.
           EXEC SQL INCLUDE CONTRATO END-EXEC.

       01 FICHERO.
          05 DAY-ST PIC 9(2).

       PROCEDURE DIVISION.

           EXEC SQL
                DECLARE CSR-CONTRATO CURSOR FOR
                SELECT * FROM CONTRATO
           END-EXEC.

           EXEC SQL OPEN CSR-CONTRATO END-EXEC.
           OPEN OUTPUT DAY-FILE.

           STRING
              'FECHA: ' DELIMITED BY SIZE
              FUNCTION CURRENT-DATE(1:4) DELIMITED BY SIZE
              '-' DELIMITED BY SIZE
              FUNCTION CURRENT-DATE(5:2) DELIMITED BY SIZE
              '-' DELIMITED BY SIZE
              FUNCTION CURRENT-DATE(7:2) DELIMITED BY SIZE
              INTO  DAY-INFO
           END-STRING.

           DISPLAY DAY-INFO-REG.
           DISPLAY SPACE.
           WRITE  DAY-INFO-REG.
           WRITE  DAY-INFO-REG.

           PERFORM UNTIL SQLCODE NOT = 0

                        EXEC SQL
                        FETCH CSR-CONTRATO
                        INTO :CT-ID,
                              :CT-TELEFONO,
                              :CT-RAZON,
                              :CT-IMPORTE,
                              :CT-FECHA
                        END-EXEC

                        IF SQLCODE = 0

                           MOVE ALL LOW-VALUES TO DAY-REG

                           MOVE CT-ID TO DAY-ID
                           MOVE CT-TELEFONO TO DAY-TELEFONO
                           MOVE CT-RAZON-TEXT(1:CT-RAZON-LEN)
                                TO DAY-RAZON
                           MOVE CT-IMPORTE TO DAY-IMPORTE
                           MOVE CT-FECHA TO DAY-FECHA

                           DISPLAY DAY-REG
                           WRITE DAY-REG

                        END-IF
                     END-PERFORM.

           EXEC SQL CLOSE CSR-CONTRATO END-EXEC.
           CLOSE DAY-FILE.

           STOP RUN.

       END PROGRAM PROGRA02.
