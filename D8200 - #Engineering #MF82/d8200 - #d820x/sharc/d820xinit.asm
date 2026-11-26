/*_______________________________________________________________________
D8206         ADSP-21061 Digital audio test tone generator
        Ward-Beck systems   January 17, 2000
        Slava Li
_________________________________________________________________________*/

//#include "def21060.h"
//#include "asm_sprt.h"

//**************************************************************************
//*
//* This segment is the run-time header - where the interrupt vectors go.
//*
//**************************************************************************

.global init_proc_registers;
.global ___lib_RSRV0;
.global ___lib_RSTI;
.global ___lib_SOVFI;
.global ___lib_IRQ2I;
.global ___lib_IRQ1I;
.global ___lib_SPR0I;
.global ___lib_SPT0I;
.global ___lib_TMZHI;
.global ___lib_TMZLI;

.extern start;
.extern SPORT0_r_asserted;
.extern SPORT0_t_asserted;

.extern SPORT1_r_asserted;
.extern SPORT1_t_asserted;
.SEGMENT/PM     seg_rth;


// The kernel begins with the interrupt table.

// Reserved interrupt, IRPTL bit 0, Vector 0x00
___lib_RSRV0:
    NOP;    NOP;    NOP;    NOP;

// Reset vector (read-only, non-maskable):
// This needs to be kept, to start the kernel monitor program.
___lib_RSTI:
    IDLE;                   // Implicit IDLE instruction.
    JUMP start;
    RTI;
    RTI;

// Reserved interrupt, IRPTL bit 2, Vector 0x08
___lib_RSRV1:
    NOP;    NOP;    NOP;    NOP;

// Vector for status stack/loop stack overflow or PC stack full:
// Stack overflow, IRPTL bit 3, Vector 0x0c
___lib_SOVFI:
    RTI;    RTI;    RTI;    RTI;

// High priority timer interrupt, IRPTL bit 4, Vector 0x10
___lib_TMZHI:
    RTI;    RTI;    RTI;    RTI;

// Vector Interrupt, IRPTL bit 5, Vector 0x14
___lib_VIRPTI:
    RTI;    RTI;    RTI;    RTI;

// IRQ2, IRPTL bit 6, Vector 0x18
___lib_IRQ2I:
    RTI;    RTI;    RTI;    RTI;

// IRQ1, IRPTL bit 7, Vector 0x1c
// This vector is connected to the interrupt switch.
// It is not protected from being over-written.
___lib_IRQ1I:
    RTI;    RTI;    RTI;    RTI;

// IRQ0, IRPTL bit 8, Vector 0x20
___lib_IRQ0I:
    RTI;    RTI;    RTI;    RTI;

// Reserved interrupt, IRPTL bit 9, Vector 0x24
___lib_RSRV2:
    NOP;    NOP;    NOP;    NOP;

// DMA  0 (Sport 0 Rcv), IRPTL bit 10, Vector 0x28
___lib_SPR0I:
    jump SPORT0_r_asserted; RTI;    RTI;    RTI;
//    RTI;    RTI;    RTI;    RTI;

// DMA 1 (Sport 1 Rcv / LBUF 0), IRPTL bit 11, Vector 0x2c
___lib_SPR1I:
    jump SPORT1_r_asserted; RTI;    RTI;    RTI;
//    RTI;    RTI;    RTI;    RTI;

// DMA 2 (Sport 0 Xmt), IRPTL bit 12, Vector 0x30
___lib_SPT0I:
    jump SPORT0_t_asserted; RTI;    RTI;    RTI;
//    RTI;    RTI;    RTI;    RTI;

// DMA 3 (Sport 1 Xmt / LBUF 1), IRPTL bit 13, Vector 0x34
___lib_SPT1I:
//    jump SPORT1_t_asserted; RTI;    RTI;    RTI;
    RTI;    RTI;    RTI;    RTI;

// DMA 4 (LBUF 2), IRPTL bit 14, Vector 0x38
___lib_LP2I:
    RTI;    RTI;    RTI;    RTI;

// DMA 5 (LBUF 3), IRPTL bit 15, Vector 0x3c
___lib_LP3I:
    RTI;    RTI;    RTI;    RTI;

// DMA 6 (EPB 0 / LBUF 4), IRPTL bit 16, Vector 0x40
___lib_EP0I:
    RTI;    RTI;    RTI;    RTI;

// DMA 7 (EPB 1 / LBUF 5), IRPTL bit 17, Vector 0x44
___lib_EP1I:
    RTI;    RTI;    RTI;    RTI;

// DMA 8 (EPB 2), IRPTL bit 18, Vector 0x48
___lib_EP2I:
    RTI;    RTI;    RTI;    RTI;

// DMA 9 (EPB 3), IRPTL bit 19, Vector 0x4c
___lib_EP3I:
    RTI;    RTI;    RTI;    RTI;

// Link service request, IRPTL bit 20, Vector 0x50
___lib_LSRQ:
    RTI;    RTI;    RTI;    RTI;

// DAG1 buffer 7 circular buffer overflow, IRPTL bit 21, Vector 0x54
___lib_CB7I:
    RTI;    RTI;    RTI;    RTI;

// DAG2 buffer 15 circular buffer overflow, IRPTL bit 22, Vector 0x58
___lib_CB15I:
    RTI;    RTI;    RTI;    RTI;

// Low priority timer interrupt, IRPTL bit 23, Vector 0x5c
___lib_TMZLI:
    RTI;    RTI;    RTI;    RTI;

// Fixed point overflow exception, IRPTL bit 24, Vector 0x60
___lib_FXOVF:
    RTI;    RTI;    RTI;    RTI;

// Floating point overflow exception, IRPTL bit 25, Vector 0x64
___lib_FPOVF:
    RTI;    RTI;    RTI;    RTI;

// Floating point underflow exception, IRPTL bit 26, Vector 0x68
___lib_FPUNF:
    RTI;    RTI;    RTI;    RTI;

// Floating point invalid exception, IRPTL bit 27, Vector 0x6c
___lib_FPINV:
    RTI;    RTI;    RTI;    RTI;

// User SW interrupt 0, IRPTL bit 28, Vector 0x70
___lib_USW0:
    RTI;    RTI;    RTI;    RTI;

// User SW interrupt 1, IRPTL bit 29, Vector 0x74
___lib_USW1:
    RTI;    RTI;    RTI;    RTI;

// User SW interrupt 2, IRPTL bit 30, Vector 0x78
___lib_USW2:
    RTI;    RTI;    RTI;    RTI;

// User SW interrupt 3, IRPTL bit 31, Vector 0x7c
___lib_USW3:
    RTI;    RTI;    RTI;    RTI;

.ENDSEG;  // End of segment seg_rth.



/******************************************************************/
.SEGMENT/PM     seg_pmco;

init_proc_registers:
            LCNTR=2, do (PC, end_setup) until LCE;
            M5=0; M6=1; M7=-1;              M13=0; M14=1; M15=-1;
            L0=0; L1=0; L2=0; L3=0; L4=0; L5=0; L6=0; L7=0; L8=0; L9=0;
            L10=0; L11=0; L12=0; L13=0; L14=0; L15=0;

end_setup:  BIT SET MODE1 0x78; /* setup secondary dags too*/
            RTS (DB);
            BIT CLR MODE1 0x78; /* reset to primary dags*/
            nop;
.ENDSEG;

