       >>SOURCE FORMAT IS FREE
IDENTIFICATION DIVISION.
PROGRAM-ID. InvSeq2Idx.
AUTHOR. Antigravity.
*> Converts sequential Invoice test data (SEQ-INV.dat)
*> into the indexed Invoice file (INVOICES.dat).

ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT SeqInvoiceFile ASSIGN TO "SEQ-INV.dat"
           ORGANIZATION IS LINE SEQUENTIAL
           FILE STATUS IS SeqInvStatus.

    SELECT InvoiceFile ASSIGN TO "INVOICES.dat"
           ORGANIZATION IS INDEXED
           ACCESS MODE IS RANDOM
           RECORD KEY IS Inv-Order-Number
           ALTERNATE RECORD KEY IS Inv-Cust-Number
                     WITH DUPLICATES
           FILE STATUS IS InvStatus.

DATA DIVISION.
FILE SECTION.
FD  SeqInvoiceFile.
01  SeqInvoiceRecord.
    88 EndOfSeqInv         VALUE HIGH-VALUES.
    02 Seq-Order-Number    PIC 9(7).
    02 Seq-Cust-Number     PIC 9(6).
    02 Seq-Invoice-Amount  PIC 9(5)V99.

FD  InvoiceFile.
01  InvoiceRecord.
    02 Inv-Order-Number    PIC 9(7).
    02 Inv-Cust-Number     PIC 9(6).
    02 Inv-Amount          PIC 9(5)V99.

WORKING-STORAGE SECTION.
01  FileStatusFields.
    02 SeqInvStatus        PIC X(2).
    02 InvStatus           PIC X(2).

01  RecordCount            PIC 9(4) VALUE ZEROS.

PROCEDURE DIVISION.
Begin.
    OPEN INPUT SeqInvoiceFile.
    IF SeqInvStatus NOT = "00"
       DISPLAY "Error opening SEQ-INV.dat, status: " SeqInvStatus
       STOP RUN
    END-IF.

    OPEN OUTPUT InvoiceFile.
    IF InvStatus NOT = "00"
       DISPLAY "Error opening INVOICES.dat, status: " InvStatus
       CLOSE SeqInvoiceFile
       STOP RUN
    END-IF.

    READ SeqInvoiceFile
       AT END SET EndOfSeqInv TO TRUE
    END-READ.

    PERFORM UNTIL EndOfSeqInv
       MOVE Seq-Order-Number   TO Inv-Order-Number
       MOVE Seq-Cust-Number    TO Inv-Cust-Number
       MOVE Seq-Invoice-Amount TO Inv-Amount

       WRITE InvoiceRecord
          INVALID KEY
             DISPLAY "Error writing invoice " Inv-Order-Number
                     " - Status: " InvStatus
          NOT INVALID KEY
             ADD 1 TO RecordCount
       END-WRITE

       READ SeqInvoiceFile
          AT END SET EndOfSeqInv TO TRUE
       END-READ
    END-PERFORM.

    CLOSE SeqInvoiceFile, InvoiceFile.
    DISPLAY "InvSeq2Idx complete. Records written: " RecordCount.
    STOP RUN.
