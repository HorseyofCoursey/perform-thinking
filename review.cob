      * Licensed under the MIT License.
      *
      * A shorter training run, reported to management each quarter.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. REVIEW.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       COPY "logic.cpy".
       01  NETWORK.
           COPY "network.cpy".
       01  STAFF-DATA              PIC X(24)
                                   VALUE "XOR XNOROR  AND NOR NAND".
       01  STAFF REDEFINES STAFF-DATA.
           05  STAFF-NAME          PIC X(4) OCCURS 6 TIMES.
       01  RAND-NAME               PIC X(30) VALUE "SIMPLE-RAND".
       01  LEARNING-RATE           PIC S99V9(16) COMP-5 VALUE 1.
       01  INPUTS.
           05  INPUT-VAL           PIC S99V9(16) COMP-5
                                   OCCURS 256 TIMES.
       01  TARGETS.
           05  TARGET-VAL          PIC S99V9(16) COMP-5 OCCURS 32 TIMES.
       01  ERROR-TOTAL             COMP-2 OCCURS 6 TIMES.
       01  QUARTER                 PIC 9.
       01  I                       BINARY-LONG UNSIGNED.
       01  K                       BINARY-LONG UNSIGNED.
       01  C                       BINARY-LONG UNSIGNED.
       01  SCORE                   PIC 999V9.
       01  SHOW-SCORE              PIC ZZ9.9.
       01  REMARK                  PIC X(40).

       PROCEDURE DIVISION.
       MAIN-PARAGRAPH.
           MOVE 2 TO N-INPUTS
           MOVE 2 TO N-HIDDEN
           MOVE 6 TO N-OUTPUTS
           CALL "NETWORK-INIT" USING NETWORK RAND-NAME
           DISPLAY "LOGIC GATE DIVISION - ANNUAL PERFORMANCE REVIEW"
           DISPLAY "HEADCOUNT: 2 HIDDEN NEURONS (HIRING FREEZE)"
           PERFORM VARYING QUARTER FROM 1 BY 1 UNTIL QUARTER > 4
               PERFORM VARYING I FROM 0 BY 1 UNTIL I = 200
                   COMPUTE K = FUNCTION MOD(I, 4) + 1
                   PERFORM LOAD-CASE
                   CALL "NETWORK-TRAIN" USING NETWORK INPUTS TARGETS
                       LEARNING-RATE
               END-PERFORM
               PERFORM PRINT-REVIEW
           END-PERFORM
           DISPLAY " "
           DISPLAY "RAISES THIS YEAR: NONE. THANK YOU FOR YOUR SERVICE."
           STOP RUN.

       LOAD-CASE.
           PERFORM VARYING C FROM 1 BY 1 UNTIL C > N-INPUTS
               MOVE CASE-IN(K, C) TO INPUT-VAL(C)
           END-PERFORM
           PERFORM VARYING C FROM 1 BY 1 UNTIL C > N-OUTPUTS
               MOVE CASE-OUT(K, C) TO TARGET-VAL(C)
           END-PERFORM.

       PRINT-REVIEW.
           PERFORM VARYING C FROM 1 BY 1 UNTIL C > 6
               MOVE 0 TO ERROR-TOTAL(C)
           END-PERFORM
           PERFORM VARYING K FROM 1 BY 1 UNTIL K > 4
               PERFORM LOAD-CASE
               CALL "NETWORK-PREDICT" USING NETWORK INPUTS
               PERFORM VARYING C FROM 1 BY 1 UNTIL C > 6
                   COMPUTE ERROR-TOTAL(C) = ERROR-TOTAL(C)
                       + FUNCTION ABS(OUTPUT-VAL(C) - TARGET-VAL(C))
               END-PERFORM
           END-PERFORM
           DISPLAY " "
           DISPLAY "Q" QUARTER "  EMPLOYEE  SCORE  MANAGER REMARKS"
           PERFORM VARYING C FROM 1 BY 1 UNTIL C > 6
               COMPUTE SCORE ROUNDED = 100 - 25 * ERROR-TOTAL(C)
               MOVE SCORE TO SHOW-SCORE
               EVALUATE TRUE
                   WHEN SCORE < 60
                       MOVE "COULD BE REPLACED BY A COIN" TO REMARK
                   WHEN SCORE < 75
                       MOVE "PLACED ON IMPROVEMENT PLAN" TO REMARK
                   WHEN SCORE < 85
                       MOVE "MEETS EXPECTATIONS, RELUCTANTLY"
                           TO REMARK
                   WHEN SCORE < 90
                       MOVE "A TRUE TEAM PLAYER" TO REMARK
                   WHEN OTHER
                       MOVE "PROMOTED TO MIDDLE MANAGEMENT" TO REMARK
               END-EVALUATE
               DISPLAY "    " STAFF-NAME(C) "      " SHOW-SCORE "  "
                   FUNCTION TRIM(REMARK)
           END-PERFORM.
       END PROGRAM REVIEW.
