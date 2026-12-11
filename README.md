 # Aromamora Outstanding Invoices Report (GnuCOBOL)                                                                
                                                                                                                      
    A COBOL batch processing and reporting pipeline written in free-format GnuCOBOL. It converts raw line-sequential  
    customer and invoice datasets into indexed files and generates a formatted **Outstanding Invoices Report** using  
    the COBOL **Report Writer** module.                                                                               
                                                                                                                      
    ## Overview                                                                                                       
                                                                                                                      
    The project consists of three sequential steps:                                                                   
                                                                                                                      
    1. **`CustSeq2Idx.cbl`** — Loads sequential customer master test data (`SEQ-CUST.dat`) into an indexed file       
    (`CUSTMAST.dat`) keyed by customer number, customer name, and country.                                            
    2. **`InvSeq2Idx.cbl`** — Loads sequential invoice test data (`SEQ-INV.dat`) into an indexed file (`INVOICES.dat`)
    keyed by order number and customer number.                                                                        
    3. **`AromaInvoicesRpt.cbl`** — Reads `CUSTMAST.dat` in ascending `Cust-Name` order, joins matching records from  
    `INVOICES.dat` by customer number, and generates `INVOICES.rpt` using COBOL Report Writer (`REPORT SECTION`).     
                                                                                                                      
    ## Project Structure                                                                                              
                                                                                                                      
    | File | Purpose |                                                                                                
    | --- | --- |                                                                                                     
    | `CustSeq2Idx.cbl` | Converts `SEQ-CUST.dat` (`LINE SEQUENTIAL`) to `CUSTMAST.dat` (`INDEXED`) |                 
    | `InvSeq2Idx.cbl` | Converts `SEQ-INV.dat` (`LINE SEQUENTIAL`) to `INVOICES.dat` (`INDEXED`) |                   
    | `AromaInvoicesRpt.cbl` | Generates `INVOICES.rpt` ordered by `Cust-Name` using Report Writer |                  
    | `SEQ-CUST.dat` | Sample sequential input: 14 customer records |                                                 
    | `SEQ-INV.dat` | Sample sequential input: 36 invoice records |                                                   
    | `CUSTMAST.dat` (+ `.1`, `.2`) | Generated indexed customer master file and alternate key index files |          
    | `INVOICES.dat` (+ `.1`) | Generated indexed invoice file and alternate key index file |                         
    | `INVOICES.rpt` | Generated 4-page Outstanding Invoices Report |                                                 
    | `*.exe` | Precompiled Windows executables (built with GnuCOBOL) |                                               
                                                                                                                      
    ## Data Layouts & Keys                                                                                            
                                                                                                                      
    ### Customer File (`SEQ-CUST.dat` → `CUSTMAST.dat`)                                                               
    - **Primary Key:** `Cust-Number` (`PIC 9(6)`)                                                                     
    - **Alternate Keys (with duplicates):** `Cust-Name` (`PIC X(25)`), `Cust-Country` (`PIC X(15)`)                   
    - **Other Fields:** `Cust-Address` (`PIC X(40)`), `Cust-Balance` (`PIC S9(5)V99` — `SIGN IS LEADING SEPARATE` in  
    `SEQ-CUST.dat`), `Cust-Date-Last-Ord` (`PIC 9(8)`)                                                                
                                                                                                                      
    ### Invoice File (`SEQ-INV.dat` → `INVOICES.dat`)                                                                 
    - **Primary Key:** `Inv-Order-Number` (`PIC 9(7)`)                                                                
    - **Alternate Key (with duplicates):** `Inv-Cust-Number` (`PIC 9(6)`)                                             
    - **Other Fields:** `Inv-Amount` (`PIC 9(5)V99`)                                                                  
                                                                                                                      
    ## Prerequisites                                                                                                  
                                                                                                                      
    - [GnuCOBOL](https://gnucobol.sourceforge.io/) (`cobc` 3.2+ tested) with indexed file support (e.g., VBISAM /     
    Berkeley DB)                                                                                                      
                                                                                                                      
    ## Build & Run                                                                                                    
                                                                                                                      
    Compile the three programs:                                                                                       
                                                                                                                      
    ```bash                                                                                                           
    cobc -x CustSeq2Idx.cbl                                                                                           
    cobc -x InvSeq2Idx.cbl                                                                                            
    cobc -x AromaInvoicesRpt.cbl                                                                                      
                                                                                                                      
  Run the pipeline in order:                                                                                          
                                                                                                                      
    ./CustSeq2Idx                                                                                                     
    ./InvSeq2Idx                                                                                                      
    ./AromaInvoicesRpt                                                                                                
                                                                                                                      
  │ On Windows PowerShell/CMD, run .\CustSeq2Idx.exe, .\InvSeq2Idx.exe, and .\AromaInvoicesRpt.exe.                   
                                                                                                                      
  Expected Console Output                                                                                             
                                                                                                                      
    CustSeq2Idx complete. Records written: 0014                                                                       
    InvSeq2Idx complete. Records written: 0036                                                                        
    Report generated: INVOICES.rpt                                                                                    
                                                                                                                      
  Report Highlights (INVOICES.rpt)                                                                                    
                                                                                                                      
  • Ordered by Customer Name: Uses START CustomerFile KEY IS NOT LESS THAN Cust-Name to traverse customers            
  alphabetically.                                                                                                     
  • Control Breaks & Totals: Groups invoices by Cust-Number (CUSTOMER BALANCE :) and computes the grand total (TOTAL  
  AMOUNT OUTSTANDING : $61,178.28) across all 36 invoices.                                                            
  • Duplicate Name Handling: Customers sharing the same name (e.g., EMERALD BOTANICALS LTD — 100104 and 100114) are   
  reported as separate customer groups because the control break is on Cust-Number.                                   
  • Customers Without Invoices: Customers with no matching records in INVOICES.dat (e.g., 100111 OLIVE GROVE EXTRACTS,
  100112 PACIFIC SCENTS PTY) are omitted from the report.                                                             
  • Pagination: 66-line page limit (HEADING 1, FIRST DETAIL 10, LAST DETAIL 49, FOOTING 58) with GROUP INDICATE       
  automatically re-printing customer names/numbers across page breaks.  
