       >>SOURCE FORMAT IS FREE
IDENTIFICATION DIVISION.
PROGRAM-ID. CustSeq2Idx.
AUTHOR. Antigravity.
*> Converts sequential Customer test data (SEQ-CUST.dat)
*> into the indexed Customer Master file (CUSTMAST.dat).

ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT SeqCustomerFile ASSIGN TO "SEQ-CUST.dat"
           ORGANIZATION IS LINE SEQUENTIAL
           FILE STATUS IS SeqCustStatus.

    SELECT CustomerFile ASSIGN TO "CUSTMAST.dat"
           ORGANIZATION IS INDEXED
           ACCESS MODE IS RANDOM
           RECORD KEY IS Cust-Number
           ALTERNATE RECORD KEY IS Cust-Name
                     WITH DUPLICATES
           ALTERNATE RECORD KEY IS Cust-Country
                     WITH DUPLICATES
           FILE STATUS IS CustStatus.

DATA DIVISION.
FILE SECTION.
FD  SeqCustomerFile.
01  SeqCustomerRecord.
    88 EndOfSeqCust        VALUE HIGH-VALUES.
    02 Seq-Cust-Number     PIC 9(6).
    02 Seq-Cust-Name       PIC X(25).
    02 Seq-Cust-Address    PIC X(40).
    02 Seq-Cust-Country    PIC X(15).
    02 Seq-Cust-Balance    PIC S9(5)V99 SIGN IS LEADING SEPARATE.
    02 Seq-Cust-LastOrder  PIC 9(8).

FD  CustomerFile.
01  CustomerRecord.
    02 Cust-Number         PIC 9(6).
    02 Cust-Name           PIC X(25).
    02 Cust-Address        PIC X(40).
    02 Cust-Country        PIC X(15).
    02 Cust-Balance        PIC S9(5)V99.
    02 Cust-Date-Last-Ord  PIC 9(8).

WORKING-STORAGE SECTION.
01  FileStatusFields.
    02 SeqCustStatus       PIC X(2).
    02 CustStatus          PIC X(2).

01  RecordCount            PIC 9(4) VALUE ZEROS.

PROCEDURE DIVISION.
Begin.
    OPEN INPUT SeqCustomerFile.
    IF SeqCustStatus NOT = "00"
       DISPLAY "Error opening SEQ-CUST.dat, status: " SeqCustStatus
       STOP RUN
    END-IF.

    OPEN OUTPUT CustomerFile.
    IF CustStatus NOT = "00"
       DISPLAY "Error opening CUSTMAST.dat, status: " CustStatus
       CLOSE SeqCustomerFile
       STOP RUN
    END-IF.

    READ SeqCustomerFile
       AT END SET EndOfSeqCust TO TRUE
    END-READ.

    PERFORM UNTIL EndOfSeqCust
       MOVE Seq-Cust-Number    TO Cust-Number
       MOVE Seq-Cust-Name      TO Cust-Name
       MOVE Seq-Cust-Address   TO Cust-Address
       MOVE Seq-Cust-Country   TO Cust-Country
       MOVE Seq-Cust-Balance   TO Cust-Balance
       MOVE Seq-Cust-LastOrder TO Cust-Date-Last-Ord

       WRITE CustomerRecord
          INVALID KEY
             DISPLAY "Error writing customer " Cust-Number
                     " - Status: " CustStatus
          NOT INVALID KEY
             ADD 1 TO RecordCount
       END-WRITE

       READ SeqCustomerFile
          AT END SET EndOfSeqCust TO TRUE
       END-READ
    END-PERFORM.

    CLOSE SeqCustomerFile, CustomerFile.
    DISPLAY "CustSeq2Idx complete. Records written: " RecordCount.
    STOP RUN.
