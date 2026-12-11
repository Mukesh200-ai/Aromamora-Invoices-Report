       >>SOURCE FORMAT IS FREE
IDENTIFICATION DIVISION.
PROGRAM-ID. AromaInvoicesRpt.
AUTHOR. Antigravity.
*> Produces the Aromamora Outstanding Invoices Report using
*> COBOL Report Writer, sequenced by ascending Customer-Name.

ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT CustomerFile ASSIGN TO "CUSTMAST.dat"
           ORGANIZATION IS INDEXED
           ACCESS MODE IS DYNAMIC
           RECORD KEY IS Cust-Number
           ALTERNATE RECORD KEY IS Cust-Name
                     WITH DUPLICATES
           ALTERNATE RECORD KEY IS Cust-Country
                     WITH DUPLICATES
           FILE STATUS IS CustStatus.

    SELECT InvoiceFile ASSIGN TO "INVOICES.dat"
           ORGANIZATION IS INDEXED
           ACCESS MODE IS DYNAMIC
           RECORD KEY IS Inv-Order-Number
           ALTERNATE RECORD KEY IS Inv-Cust-Number
                     WITH DUPLICATES
           FILE STATUS IS InvStatus.

    SELECT ReportFile ASSIGN TO "INVOICES.rpt".

DATA DIVISION.
FILE SECTION.
FD  CustomerFile.
01  CustomerRecord.
    88 EndOfCustomers      VALUE HIGH-VALUES.
    02 Cust-Number         PIC 9(6).
    02 Cust-Name           PIC X(25).
    02 Cust-Address        PIC X(40).
    02 Cust-Country        PIC X(15).
    02 Cust-Balance        PIC S9(5)V99.
    02 Cust-Date-Last-Ord  PIC 9(8).

FD  InvoiceFile.
01  InvoiceRecord.
    88 EndOfInvoices       VALUE HIGH-VALUES.
    02 Inv-Order-Number    PIC 9(7).
    02 Inv-Cust-Number     PIC 9(6).
    02 Inv-Amount          PIC 9(5)V99.

FD  ReportFile
    REPORT IS OutstandingInvoicesRpt.

WORKING-STORAGE SECTION.
01  FileStatusFields.
    02 CustStatus          PIC X(2).
    02 InvStatus           PIC X(2).

01  InvoiceControlFlags.
    02 HasInvoicesFlag     PIC X VALUE "N".
       88 CustHasInvoices  VALUE "Y".
       88 CustNoInvoices   VALUE "N".

REPORT SECTION.
RD  OutstandingInvoicesRpt
    CONTROLS ARE FINAL
                 Cust-Number
    PAGE LIMIT IS 66
    HEADING 1
    FIRST DETAIL 10
    LAST DETAIL 49
    FOOTING 58.

01  TYPE IS PAGE HEADING.
    02 LINE 1.
       03 COLUMN 1      PIC X(13) VALUE "PROGRAMMER : ".
       03 COLUMN 14     PIC X(15) VALUE "ANTIGRAVITY".
       03 COLUMN 68     PIC X(6)  VALUE "PAGE :".
       03 COLUMN 75     PIC Z9    SOURCE PAGE-COUNTER.
    02 LINE 4.
       03 COLUMN 22     PIC X(27) VALUE "OUTSTANDING INVOICES REPORT".
    02 LINE 5.
       03 COLUMN 20     PIC X(31) VALUE ALL "-".
    02 LINE 8.
       03 COLUMN 2      PIC X(13) VALUE "CUSTOMER NAME".
       03 COLUMN 27     PIC X(8)  VALUE "CUST NO.".
       03 COLUMN 39     PIC X(9)  VALUE "ORDER NO.".
       03 COLUMN 52     PIC X(6)  VALUE "AMOUNT".

01  DetailLine TYPE IS DETAIL.
    02 LINE IS PLUS 2.
       03 COLUMN 1      PIC X(25) SOURCE Cust-Name GROUP INDICATE.
       03 COLUMN 28     PIC 9(6)  SOURCE Cust-Number GROUP INDICATE.
       03 COLUMN 40     PIC 9(7)  SOURCE Inv-Order-Number.
       03 COLUMN 51     PIC $$$,$$9.99 SOURCE Inv-Amount.

01  CustomerBalanceGrp
    TYPE IS CONTROL FOOTING Cust-Number
    NEXT GROUP PLUS 2.
    02 LINE IS PLUS 3.
       03 COLUMN 42     PIC X(18) VALUE "CUSTOMER BALANCE :".
       03 CustBalanceSum
          COLUMN 61     PIC $$$,$$9.99 SUM Inv-Amount.

01  TotalOutstandingGrp
    TYPE IS CONTROL FOOTING FINAL.
    02 LINE IS PLUS 3.
       03 COLUMN 42     PIC X(26) VALUE "TOTAL AMOUNT OUTSTANDING :".
       03 COLUMN 69     PIC $$$$$,$$9.99 SUM CustBalanceSum.
    02 LINE IS PLUS 3.
       03 COLUMN 20     PIC X(21) VALUE "*** END OF REPORT ***".

PROCEDURE DIVISION.
Begin.
    OPEN INPUT CustomerFile
    IF CustStatus NOT = "00"
       DISPLAY "Error opening CUSTMAST.dat, status: " CustStatus
       STOP RUN
    END-IF

    OPEN INPUT InvoiceFile
    IF InvStatus NOT = "00"
       DISPLAY "Error opening INVOICES.dat, status: " InvStatus
       CLOSE CustomerFile
       STOP RUN
    END-IF

    OPEN OUTPUT ReportFile

    INITIATE OutstandingInvoicesRpt

    *> Establish Cust-Name as Key of Reference to process ascending Customer-Name
    MOVE LOW-VALUES TO Cust-Name
    START CustomerFile KEY IS NOT LESS THAN Cust-Name
       INVALID KEY
          SET EndOfCustomers TO TRUE
    END-START

    IF NOT EndOfCustomers
       READ CustomerFile NEXT RECORD
          AT END SET EndOfCustomers TO TRUE
       END-READ
    END-IF

    PERFORM ProcessCustomerInvoices
       UNTIL EndOfCustomers

    TERMINATE OutstandingInvoicesRpt

    CLOSE CustomerFile, InvoiceFile, ReportFile
    DISPLAY "Report generated: INVOICES.rpt"
    STOP RUN.

ProcessCustomerInvoices.
    SET CustHasInvoices TO TRUE
    MOVE Cust-Number TO Inv-Cust-Number

    START InvoiceFile KEY IS EQUAL TO Inv-Cust-Number
       INVALID KEY
          SET CustNoInvoices TO TRUE
    END-START

    IF CustHasInvoices
       READ InvoiceFile NEXT RECORD
          AT END SET EndOfInvoices TO TRUE
       END-READ
       PERFORM UNTIL EndOfInvoices
                  OR Inv-Cust-Number NOT EQUAL TO Cust-Number
          GENERATE DetailLine
          READ InvoiceFile NEXT RECORD
             AT END SET EndOfInvoices TO TRUE
          END-READ
       END-PERFORM
    END-IF

    READ CustomerFile NEXT RECORD
       AT END SET EndOfCustomers TO TRUE
    END-READ.
