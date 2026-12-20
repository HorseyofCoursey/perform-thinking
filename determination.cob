      * Licensed under the MIT License.
      *
      * DIGIT DETERMINATION REPORT
      * Trains on most of the Semeion digits, then rules on the rest.
      * Usage: determination <file>
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DETERMINATION.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SEMEION-FILE ASSIGN TO DYNAMIC FILE-PATH
               ORGANIZATION IS LINE SEQUENTIAL
               FILE STATUS IS SEMEION-STATUS.
       DATA DIVISION.
       FILE SECTION.
       FD  SEMEION-FILE.
       01  SEMEION-RECORD.
           05  OCCURS 256 TIMES.
               10  FILE-PIXEL      PIC 9.
               10  FILLER          PIC X(6).
           05  OCCURS 10 TIMES.
               10  FILE-LABEL      PIC 9.
               10  FILLER          PIC X.
           05  FILLER              PIC X(10).
       WORKING-STORAGE SECTION.
       78  MAX-ITEMS               VALUE 2000.
       78  N-UNSEEN                VALUE 193.
       78  EPOCHS                  VALUE 10.
       01  FILE-PATH               PIC X(255).
       01  SEMEION-STATUS          PIC XX.
       01  LEARNING-RATE           PIC S99V9(16) COMP-5 VALUE 0.5.
       01  RAND-NAME               PIC X(30) VALUE "SIMPLE-RAND".
       01  RANDOM-VALUE            PIC S99V9(16) COMP-5.
       01  NETWORK.
           COPY "network.cpy".
       01  ITEMS.
           05  ITEM                OCCURS MAX-ITEMS TIMES.
               10  ITEM-INPUTS.
                   15  PIXEL       PIC S99V9(16) COMP-5
                                   OCCURS 256 TIMES.
               10  ITEM-TARGETS.
                   15  TARGET      PIC S99V9(16) COMP-5 OCCURS 32 TIMES.
               10  ITEM-DIGIT      BINARY-LONG UNSIGNED.
       01  SHUFFLED.
           05  PICK                BINARY-LONG UNSIGNED
                                   OCCURS MAX-ITEMS TIMES.
       01  N-ITEMS                 BINARY-LONG UNSIGNED VALUE 0.
       01  N-TRAINING              BINARY-LONG UNSIGNED.
       01  EPOCH                   BINARY-LONG UNSIGNED.
       01  I                       BINARY-LONG UNSIGNED.
       01  J                       BINARY-LONG UNSIGNED.
       01  K                       BINARY-LONG UNSIGNED.
       01  N                       BINARY-LONG UNSIGNED.
       01  BEST                    BINARY-LONG UNSIGNED.
       01  NOTICES-ISSUED          PIC 9 VALUE 0.
       01  GRIEVANCES-ISSUED       PIC 9 VALUE 0.
       01  DEPARTMENTS.
           05  DEPARTMENT          OCCURS 10 TIMES.
               10  CASES           PIC 9(4).
               10  UPHELD          PIC 9(4).
       01  TOTAL-CASES             PIC 9(4) VALUE 0.
       01  TOTAL-UPHELD            PIC 9(4) VALUE 0.
       01  DIGIT-NAMES.
           05  PIC X(25) VALUE "ZERO ONE  TWO  THREEFOUR ".
           05  PIC X(25) VALUE "FIVE SIX  SEVENEIGHTNINE ".
       01  REDEFINES DIGIT-NAMES.
           05  DIGIT-NAME          PIC X(5) OCCURS 10 TIMES.
       01  TODAY                   PIC X(8).
       01  PAGE-NO                 PIC 999 VALUE 0.
       01  CASE-NO                 PIC 9(6).
       01  SHOW-COUNT              PIC ZZZ9.
       01  SHOW-PERCENT            PIC ZZ9.9.
       01  PICTURE-LINE            PIC X(16).
       01  SUMMARY-LINE.
           05  FILLER              PIC X(4).
           05  SUM-NAME            PIC X(12).
           05  SUM-CASES           PIC ZZZ9.
           05  FILLER              PIC X(5).
           05  SUM-UPHELD          PIC ZZZ9.
           05  FILLER              PIC X(5).
           05  SUM-ERRORS          PIC ZZZ9.
           05  FILLER              PIC X(5).
           05  SUM-PERCENT         PIC ZZ9.9.

       PROCEDURE DIVISION.
       MAIN-PARAGRAPH.
           ACCEPT FILE-PATH FROM COMMAND-LINE
           ACCEPT TODAY FROM DATE YYYYMMDD
           INITIALIZE DEPARTMENTS
           PERFORM READ-ITEMS
           PERFORM TRAIN-THE-NETWORK
           PERFORM COVER-PAGE
           PERFORM HEAR-ALL-CASES
           PERFORM SUMMARY-PAGE
           STOP RUN.

       READ-ITEMS.
           OPEN INPUT SEMEION-FILE
           IF SEMEION-STATUS NOT = "00"
               DISPLAY "CANNOT OPEN FILE. USAGE: determination <file>"
               STOP RUN RETURNING 1
           END-IF
           PERFORM UNTIL N-ITEMS = MAX-ITEMS
               READ SEMEION-FILE
                   AT END EXIT PERFORM
               END-READ
               ADD 1 TO N-ITEMS
               MOVE N-ITEMS TO PICK(N-ITEMS)
               PERFORM VARYING J FROM 1 BY 1 UNTIL J > 256
                   MOVE FILE-PIXEL(J) TO PIXEL(N-ITEMS, J)
               END-PERFORM
               PERFORM VARYING J FROM 1 BY 1 UNTIL J > 10
                   MOVE FILE-LABEL(J) TO TARGET(N-ITEMS, J)
                   IF FILE-LABEL(J) = 1
                       MOVE J TO ITEM-DIGIT(N-ITEMS)
                   END-IF
               END-PERFORM
           END-PERFORM
           CLOSE SEMEION-FILE
           IF N-ITEMS NOT > N-UNSEEN
               DISPLAY "INSUFFICIENT PAPERWORK"
               STOP RUN RETURNING 1
           END-IF
           COMPUTE N-TRAINING = N-ITEMS - N-UNSEEN.

      * The first shuffle covers every item and decides who is held
      * back. Later ones only touch the training items.
       TRAIN-THE-NETWORK.
           MOVE 256 TO N-INPUTS
           MOVE 14 TO N-HIDDEN
           MOVE 10 TO N-OUTPUTS
           CALL "NETWORK-INIT" USING NETWORK RAND-NAME
           MOVE N-ITEMS TO N
           PERFORM SHUFFLE-ITEMS
           MOVE N-TRAINING TO N
           PERFORM VARYING EPOCH FROM 1 BY 1 UNTIL EPOCH > EPOCHS
               PERFORM SHUFFLE-ITEMS
               PERFORM VARYING I FROM 1 BY 1 UNTIL I > N-TRAINING
                   MOVE PICK(I) TO K
                   CALL "NETWORK-TRAIN" USING NETWORK ITEM-INPUTS(K)
                       ITEM-TARGETS(K) LEARNING-RATE
               END-PERFORM
           END-PERFORM.

       SHUFFLE-ITEMS.
           PERFORM VARYING I FROM 1 BY 1 UNTIL I > N
               CALL RAND-NAME USING RANDOM-VALUE
               COMPUTE J = RANDOM-VALUE * N
               ADD 1 TO J
               MOVE PICK(I) TO K
               MOVE PICK(J) TO PICK(I)
               MOVE K TO PICK(J)
           END-PERFORM.

       PAGE-HEADER.
           ADD 1 TO PAGE-NO
           IF PAGE-NO > 1
               DISPLAY " "
           END-IF
           DISPLAY "=================================================="
           DISPLAY "BUREAU OF NUMERALS                        PAGE "
               PAGE-NO
           DISPLAY "DIGIT DETERMINATION REPORT       RUN DATE "
               TODAY(5:2) "/" TODAY(7:2) "/" TODAY(3:2)
           DISPLAY "=================================================="
           DISPLAY " ".

       COVER-PAGE.
           PERFORM PAGE-HEADER
           MOVE N-TRAINING TO SHOW-COUNT
           DISPLAY "DIGITS STUDIED:        " SHOW-COUNT
           MOVE EPOCHS TO SHOW-COUNT
           DISPLAY "TIMES STUDIED:         " SHOW-COUNT
           MOVE N-UNSEEN TO SHOW-COUNT
           DISPLAY "UNSEEN CASES TO HEAR:  " SHOW-COUNT
           MOVE N-HIDDEN TO SHOW-COUNT
           DISPLAY "NEURONS ON STAFF:      " SHOW-COUNT
           DISPLAY "NEURONS ON BREAK:      UNKNOWN".

       HEAR-ALL-CASES.
           PERFORM VARYING I FROM 1 BY 1 UNTIL I > N-UNSEEN
               MOVE PICK(N-TRAINING + I) TO K
               CALL "NETWORK-PREDICT" USING NETWORK ITEM-INPUTS(K)
               PERFORM FIND-BEST
               MOVE ITEM-DIGIT(K) TO N
               ADD 1 TO CASES(N) TOTAL-CASES
               IF BEST = N
                   ADD 1 TO UPHELD(N) TOTAL-UPHELD
                   IF NOTICES-ISSUED < 1
                       ADD 1 TO NOTICES-ISSUED
                       PERFORM ISSUE-NOTICE
                   END-IF
               ELSE
                   IF GRIEVANCES-ISSUED < 1
                       ADD 1 TO GRIEVANCES-ISSUED
                       PERFORM ISSUE-NOTICE
                   END-IF
               END-IF
           END-PERFORM.

       FIND-BEST.
           MOVE 1 TO BEST
           PERFORM VARYING J FROM 2 BY 1 UNTIL J > N-OUTPUTS
               IF OUTPUT-VAL(J) >= OUTPUT-VAL(BEST)
                   MOVE J TO BEST
               END-IF
           END-PERFORM.

       ISSUE-NOTICE.
           PERFORM PAGE-HEADER
           MOVE K TO CASE-NO
           DISPLAY "IN THE MATTER OF CASE NO. " CASE-NO
           DISPLAY "EXHIBIT A:"
           DISPLAY " "
           PERFORM VARYING EPOCH FROM 0 BY 16 UNTIL EPOCH = 256
               MOVE SPACES TO PICTURE-LINE
               PERFORM VARYING J FROM 1 BY 1 UNTIL J > 16
                   IF PIXEL(K, EPOCH + J) = 1
                       MOVE "*" TO PICTURE-LINE(J:1)
                   END-IF
               END-PERFORM
               DISPLAY "          " PICTURE-LINE
           END-PERFORM
           COMPUTE SHOW-PERCENT ROUNDED = 100 * OUTPUT-VAL(BEST)
           DISPLAY " "
           DISPLAY "THE BUREAU FINDS THIS TO BE A: "
               FUNCTION TRIM(DIGIT-NAME(BEST))
           DISPLAY "CONFIDENCE: " FUNCTION TRIM(SHOW-PERCENT) "%"
           IF BEST = N
               DISPLAY "STATUS:     CORRECT. CASE CLOSED."
           ELSE
               DISPLAY "STATUS:     GRIEVANCE FILED"
               DISPLAY " "
               DISPLAY "THE DIGIT MAINTAINS THAT IT IS A "
                   FUNCTION TRIM(DIGIT-NAME(N)) "."
               DISPLAY "THE BUREAU REGRETS NOTHING."
           END-IF.

       SUMMARY-PAGE.
           PERFORM PAGE-HEADER
           DISPLAY "SUMMARY BY DEPARTMENT"
           DISPLAY " "
           DISPLAY "    DIGIT      CASES  CORRECT   ERRORS  PERCENT"
           PERFORM VARYING J FROM 1 BY 1 UNTIL J > 10
               MOVE SPACES TO SUMMARY-LINE
               MOVE DIGIT-NAME(J) TO SUM-NAME
               MOVE CASES(J) TO SUM-CASES
               MOVE UPHELD(J) TO SUM-UPHELD
               COMPUTE SUM-ERRORS = CASES(J) - UPHELD(J)
               IF CASES(J) > 0
                   COMPUTE SUM-PERCENT ROUNDED =
                       100 * UPHELD(J) / CASES(J)
               END-IF
               DISPLAY SUMMARY-LINE
           END-PERFORM
           MOVE SPACES TO SUMMARY-LINE
           MOVE "TOTAL" TO SUM-NAME
           MOVE TOTAL-CASES TO SUM-CASES
           MOVE TOTAL-UPHELD TO SUM-UPHELD
           COMPUTE SUM-ERRORS = TOTAL-CASES - TOTAL-UPHELD
           COMPUTE SUM-PERCENT ROUNDED =
               100 * TOTAL-UPHELD / TOTAL-CASES
           DISPLAY "    -------------------------------------------"
           DISPLAY SUMMARY-LINE
           DISPLAY " "
           DISPLAY "*** END OF REPORT. PLEASE FILE IN TRIPLICATE. ***".
       END PROGRAM DETERMINATION.
