IDENTIFICATION DIVISION.
       PROGRAM-ID. CHECKOUT-ENGINE.

       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-INPUT-ARGS        PIC X(256).
       01 WS-ITEM-PAIR         PIC X(20).
       01 WS-PTR               PIC 9(3) VALUE 1.

       01 WS-PROD-ID           PIC X(10).
       01 WS-QTY-STR           PIC X(5).
       01 WS-QTY               PIC 9(4).

       *> Product Catalog (ID, Price, Available Stock)
       01 WS-CATALOG.
          05 FILLER PIC X(20) VALUE "G00105999015". *> Elden Quest ($59.99, 15 stock)
          05 FILLER PIC X(20) VALUE "G00202999008". *> Cyber Drift ($29.99, 8 stock)
          05 FILLER PIC X(20) VALUE "G00301999025". *> Hollow Knighthood ($19.99, 25 stock)
          05 FILLER PIC X(20) VALUE "G00406999005". *> Starfield Odyssey ($69.99, 5 stock)
       01 WS-CAT-TABLE REDEFINES WS-CATALOG.
          05 WS-ITEM OCCURS 4 TIMES.
             10 CAT-ID         PIC X(4).
             10 CAT-PRICE      PIC 9(4)V99.
             10 CAT-STOCK      PIC 9(3).

       01 WS-IDX               PIC 9(1).
       01 WS-FOUND             PIC X(1) VALUE "N".
       01 WS-LINE-TOTAL        PIC 9(6)V99 VALUE 0.
       01 WS-SUBTOTAL          PIC 9(7)V99 VALUE 0.
       01 WS-DISCOUNT          PIC 9(6)V99 VALUE 0.
       01 WS-TAX               PIC 9(6)V99 VALUE 0.
       01 WS-GRAND-TOTAL       PIC 9(7)V99 VALUE 0.

       01 WS-DISP-SUB          PIC Z(5)9.99.
       01 WS-DISP-DISC         PIC Z(4)9.99.
       01 WS-DISP-TAX          PIC Z(4)9.99.
       01 WS-DISP-TOTAL        PIC Z(5)9.99.

       PROCEDURE DIVISION.
       MAIN-LOGIC.
           ACCEPT WS-INPUT-ARGS FROM COMMAND-LINE.

           IF WS-INPUT-ARGS = SPACES
              DISPLAY "ERROR|Cart is empty."
              STOP RUN
           END-IF.

           PERFORM UNTIL WS-PTR > LENGTH OF FUNCTION TRIM(WS-INPUT-ARGS)
              UNSTRING WS-INPUT-ARGS DELIMITED BY ","
                 INTO WS-ITEM-PAIR
                 WITH POINTER WS-PTR
              END-UNSTRING

              UNSTRING WS-ITEM-PAIR DELIMITED BY ":"
                 INTO WS-PROD-ID, WS-QTY-STR
              END-UNSTRING

              COMPUTE WS-QTY = FUNCTION NUMVAL(WS-QTY-STR)
              PERFORM PROCESS-ITEM
           END-PERFORM.

           *> Business Rule: 10% Gamer Discount if Subtotal >= $100.00
           IF WS-SUBTOTAL >= 100.00
              COMPUTE WS-DISCOUNT ROUNDED = WS-SUBTOTAL * 0.10
           END-IF.

           *> Business Rule: 12% Digital Sales Tax after discount
           COMPUTE WS-TAX ROUNDED = (WS-SUBTOTAL - WS-DISCOUNT) * 0.12.
           COMPUTE WS-GRAND-TOTAL = WS-SUBTOTAL - WS-DISCOUNT + WS-TAX.

           MOVE WS-SUBTOTAL    TO WS-DISP-SUB.
           MOVE WS-DISCOUNT    TO WS-DISP-DISC.
           MOVE WS-TAX         TO WS-DISP-TAX.
           MOVE WS-GRAND-TOTAL TO WS-DISP-TOTAL.

           DISPLAY "SUCCESS|"
               FUNCTION TRIM(WS-DISP-SUB) "|"
               FUNCTION TRIM(WS-DISP-DISC) "|"
               FUNCTION TRIM(WS-DISP-TAX) "|"
               FUNCTION TRIM(WS-DISP-TOTAL).
           STOP RUN.

       PROCESS-ITEM.
           MOVE "N" TO WS-FOUND.
           PERFORM VARYING WS-IDX FROM 1 BY 1 UNTIL WS-IDX > 4
              IF CAT-ID(WS-IDX) = FUNCTION TRIM(WS-PROD-ID)
                 MOVE "Y" TO WS-FOUND
                 IF WS-QTY <= 0
                    DISPLAY "ERROR|Quantity must be greater than zero."
                    STOP RUN
                 END-IF
                 IF WS-QTY > CAT-STOCK(WS-IDX)
                    DISPLAY "ERROR|Insufficient stock for " CAT-ID(WS-IDX)
                    STOP RUN
                 END-IF
                 COMPUTE WS-LINE-TOTAL = CAT-PRICE(WS-IDX) * WS-QTY
                 ADD WS-LINE-TOTAL TO WS-SUBTOTAL
              END-IF
           END-PERFORM.

           IF WS-FOUND = "N"
              DISPLAY "ERROR|Invalid Game ID: " FUNCTION TRIM(WS-PROD-ID)
              STOP RUN
           END-IF.