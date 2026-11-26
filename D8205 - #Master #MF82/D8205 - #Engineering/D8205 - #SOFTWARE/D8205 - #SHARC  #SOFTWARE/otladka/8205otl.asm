/*_______________________________________________________________________
DFT.ASM         ADSP-2106x Discrete Fourier Transform
_________________________________________________________________________*/

#include "def21060.h"           /* Memory Mapped IOP register definitions */
#include "8205def.h"
#define N_input  24
#define N_output  24
#define CALC_MODE UUI
#define CP_PCI 0x20000          /* Program-Controlled Interrupts bit */
#define CP_MAF 0x1ffff          /* Valid memory address field bits   */
#define II_OFFSET 8
#define IM_OFFSET 7
#define C_OFFSET  6
#define CP_OFFSET 5

.GLOBAL     start;
.GLOBAL     timer_lo_pri_int;
.GLOBAL     spt1_asserted;
.GLOBAL     spr1_asserted;
.GLOBAL     irq1_asserted;


.SEGMENT/DM     seg_dmda;        /* Declare variables in data memory */
.VAR input_buf[N_input];
.VAR output_buf[N_output];
//.VAR delay_cnt;


.VAR flag_int;


.ENDSEG;

.SEGMENT/PM     seg_pmda;        /* Declare variables in program memory */
.VAR coef_buf[N_input*N_output];
.ENDSEG;


.SEGMENT/PM     seg_pmco;        /* Programm Segment */

start:
//            CALL _timer_set;
//            CALL _timer_on;
//            bit set IMASK TMZLI;
//            bit set mode1 IRPTEN;

            bit set MODE2 IRQ1E;
            bit set IMASK IRQ1I;

            CALL _synhron_sport;

tss:        nop;

            BIT CLR ASTAT 0x00080000;        /*FLAG0 */
            CALL delay;
            BIT SET ASTAT 0x00080000;        /*FLAG0 */

            CALL delay;

            IF FLAG1_IN jump tss;
            CALL _synhron_sport;

//            idle;
            jump tss;

lp:         r0=DM(flag_int);
            r0=pass r0;
            if EQ jump lp;
            BIT CLR ASTAT 0x00400000;        /* FLAG3 */
            CALL _mul_engine;
            r0=0;
            DM(flag_int)=r0;

            BIT SET ASTAT 0x00400000;        /* FLAG3 */

            jump  lp;


/******************************************************************/
delay:
        r5=0x1ffff;
dl:
        r5=r5-1;
        nop; nop; nop; nop; nop;
        r5=PASS r5;
        if NE jump dl;
        RTS;
/******************************************************************/
timer_lo_pri_int:
        BIT CLR ASTAT 0x00200000;        /* FLAG2 */
        r0=1;
        DM(flag_int)=r0;
        BIT SET ASTAT 0x00200000;        /* FLAG2 */

        RTI;

/******************************************************************/
_timer_on:
        RTS (DB);
        BIT SET MODE2 32;       /*Enable timer*/
        NOP;

_timer_off:
        RTS (DB);
        BIT CLR MODE2 32;       /*Disable timer*/
        NOP;

_timer_set:
        RTS (DB);
        TPERIOD=833;
        TCOUNT=833;

/******************************************************************/
irq1_asserted:
        r1=0x800000; r2=NOT r1;
        r0=dm(SRCTL1);
        r0=r0 AND r2;  dm(SRCTL1)=r0;
        r0=r0 OR r1;  dm(SRCTL1)=r0;
//            BIT SET ASTAT 0x00080000;        /*FLAG0 */

        RTI;
/******************************************************************/
spr1_asserted:
        BIT CLR ASTAT 0x00200000;        /* FLAG2 */

        r0=dm(AUD_DMA_rx_buf);  r0=0xe4;  dm(AUD_DMA_tx_buf)=r0;
        r0=dm(AUD_DMA_rx_buf+1); r0=0x81;  dm(AUD_DMA_tx_buf+1)=r0;
        BIT SET ASTAT 0x00200000;        /* FLAG2 */
        RTI;
/******************************************************************/
spt1_asserted:
        BIT CLR ASTAT 0x00400000;        /* FLAG3 */
        nop; nop; nop; nop;
        BIT SET ASTAT 0x00400000;        /* FLAG3 */
        RTI;

/******************************************************************/
_mul_engine:
        /* extern int mul_engine( int indt_num, int dm in_data[],
                       int pm coeff[], int outdt_num, int dm out_data[]);
        */


 //       BIT CLR MODE2 0x80010;  //cache
 //       BIT SET MODE1 0x0078;        /*Set altern. Ind. regs */


        r4=@input_buf;          /*  number of input words */
        L0=r4;
        R1=r4-1;
        B0=input_buf;   /*  pointer to input buffer */

//        L8=0;
        I8=coef_buf;         /*  pointer to coef. buffer */

        L1=@output_buf;      /*  number of output words */
        r2=L1;
        B1=output_buf;       /*  pointer to output buffer */

        MRB=0; //r1=r1-1;
        /* 1 */
        R0=DM(I0,M6), R4=PM(I8,M14);
        MRB=R4*R0 (CALC_MODE)   ,  R0=DM(I0,M6), R4=PM(I8,M14);

        LCNTR=R2, DO lp_out UNTIL LCE;
        nop;
        nop;
        nop;

        LCNTR=R1, DO lp_in UNTIL LCE;

lp_in:  MRB=MRB+R4*R0 (CALC_MODE) , R0=DM(I0,M6), R4=PM(I8,M14);

        R5=MR0B;
        MRB=R4*R0 (CALC_MODE),      DM(I1,M6)=R5;
lp_out: R0=DM(I0,M6), R4=PM(I8,M14);

E_restore_state:

//        BIT CLR MODE1 0x0078;        /*Set altern. Ind. regs */
//        BIT SET ASTAT 0x00400000;        /*Clr FLAG3 */

        RTS;

/******************************************************************/
_synhron_sport:

            r2=dm(SYSCON);
            r4=0x800;
            r2=r2 OR r4;
            dm(SYSCON)=r2;
            BIT CLR mode1 IRPTEN;

            jump otl;

synh_beg:
            r0=0x3f;
            dm(timeout)=r0;
w_beg:

            r0=0; dm(AUD_SRCTL)=r0; dm(AUD_STCTL)=r0;
            r0= 0x00026021; //transmitter
            r1= 0x00022021; //receiver
            dm(AUD_STCTL)=r0; dm(AUD_SRCTL)=r1;

 //           BIT CLR ASTAT 0x00080000;        /*FLAG0 */
 //           NOP; NOP; NOP; NOP; NOP; NOP; NOP; NOP;
 //           BIT SET ASTAT 0x00080000;        /*FLAG0 */
w_r_end:
            r0=dm(timeout);
            r0=PASS r0;
            if eq jump synh_end;
            r0=r0-1;   dm(timeout)=r0;

            r0=dm(AUD_SRCTL); r1=0x40000000;
            r0=r0 AND r1;
            if eq jump  w_r_end;     // wait for first word received

            BIT CLR ASTAT 0x00100000;        /*FLAG1 */
            nop; nop; nop; nop; nop; nop; nop; nop; nop;
            BIT SET ASTAT 0x00100000;        /*FLAG1 */
w_t:
            r0=dm(timeout);
            r0=PASS r0;
            if eq  jump synh_end;
            r0=r0-1;   dm(timeout)=r0;

            r0=dm(AUD_RX); dm(AUD_TX)=r0;
w_t_end:
            r0=dm(timeout);
            r0=PASS r0;
            if eq  jump synh_end;
            r0=r0-1;   dm(timeout)=r0;

            r0=dm(AUD_STCTL); r1=0x80000000; // wait for word transmited
            r0=r0 AND r1;
            if ne jump w_t_end;

            BIT CLR ASTAT 0x00200000;        /*FLAG2 */
            nop; nop; nop; nop; nop; nop; nop; nop; nop;
            BIT SET ASTAT 0x00200000;        /*FLAG2 */

            r0=dm(AUD_SRCTL);  r1=0x40000000;
                                    // check if smth received?
            r0=r0 AND r1;
            if ne jump w_t;

            BIT CLR ASTAT 0x00400000;        /*FLAG3 */
            nop; nop; nop; nop; nop; nop; nop; nop; nop;
            BIT SET ASTAT 0x00400000;        /*FLAG3 */


otl:
            r0=0;  dm(AUD_MTCCS)=r0; dm(AUD_MRCCS)=r0; // no packing
            r0=0x3; dm(AUD_MTCS)=r0; dm(AUD_MRCS)=r0;  // 2 channels

            r0=0; dm(AUD_SRCTL)=r0; dm(AUD_STCTL)=r0; // stop sport


            r0= 0x003f0007; dm(AUD_RDIV)=r0;
            r0= 0x003f0007; dm(AUD_TDIV)=r0;

               // byte mode
//            r0= 0x000c31f1; //transmitter
//            r1= 0x004e75f1; //receiver

otl1:
            r0=0x000e51f1; dm(AUD_STCTL)=r0; //transmitter  ITFS=1, TFSR=0, ICLK=0
            r1=0x000e75f1; dm(AUD_SRCTL)=r1;  //receiver
            dm(AUD_TX)=r0;
/*

            r2=0xffff0000; r3=0xff00ff00;
            r0=dm(AUD_RX); r0=0x81818181; dm(AUD_TX)=r0;

            r1=0x40000000;
otl_wr1:    r0=dm(AUD_SRCTL);    // check if whole word was received?
            r0=r0 AND r1;
            if eq jump otl_wr1;


            BIT CLR ASTAT 0x00200000;
            nop;
            BIT SET ASTAT 0x00200000;


            r0=dm(AUD_RX); dm(AUD_TX)=r2; dm(AUD_TX)=r3;

            r1=0x40000000;
otl_wr2:    r0=dm(AUD_SRCTL);    // check if whole word was received?
            r0=r0 AND r1;
            if eq jump otl_wr2;
            BIT CLR ASTAT 0x00200000;
            nop;
            BIT SET ASTAT 0x00200000;

            r0=dm(AUD_RX); dm(AUD_TX)=r2; dm(AUD_TX)=r3;

            r1=0x40000000;
otl_wr3:    r0=dm(AUD_SRCTL);    // check if whole word was received?
            r0=r0 AND r1;
            if eq jump otl_wr3;
            BIT CLR ASTAT 0x00200000;
            nop;
            BIT SET ASTAT 0x00200000;

            nop; nop; nop; nop; nop; nop; nop; nop; nop;
            nop; nop; nop; nop; nop; nop; nop; nop; nop;

            r0=0; dm(AUD_STCTL)=r0;  dm(AUD_SRCTL)=r0;

            BIT CLR ASTAT 0x00400000;        // FLAG3
            nop; nop; nop; nop; nop; nop; nop; nop; nop;
            nop; nop; nop; nop; nop; nop; nop; nop; nop;
            nop; nop; nop; nop; nop; nop; nop; nop; nop;
            nop; nop; nop; nop; nop; nop; nop; nop; nop;
            nop; nop; nop; nop; nop; nop; nop; nop; nop;
            BIT SET ASTAT 0x00400000;        // FLAG3

             jump otl1;
*/

//            r1= 0x000e75f1; //receiver

//            r0=dm(AUD_SRCTL);  r1=0x40000000;
                                    // check if smth received?
//            r0=r0 AND r1;
//            if ne jump w_t;




//            r0= 0x000c11f0; //transmitter multichannel with DMA
//            r1= 0x018c31f0; //receiver  multichannel  with DMA
//            dm(AUD_STCTL)=r0;  // setup MC mode
//            dm(AUD_SRCTL)=r1; // setup MC mode

            r0=AUD_DMA_tx_buf;   dm(AUD_tx_tcb+II_OFFSET)=r0;
            r1=AUD_DMA_rx_buf;   dm(AUD_rx_tcb+II_OFFSET)=r1;
            r0=AUD_tx_tcb+II_OFFSET; dm(AUD_tx_tcb+CP_OFFSET)=r0;
            r1=AUD_rx_tcb+II_OFFSET; dm(AUD_rx_tcb+CP_OFFSET)=r1;
            r2=CP_MAF; r3=CP_PCI;
            r0=r0 AND r2; r0=r0 OR r3;
            dm(AUD_DMA_CPxT)=r0;  // set DMA tx count (start DMA)
            r1=r1 AND r2; r1=r1 OR r3;
            dm(AUD_DMA_CPxR)=r1;  // set DMA rx count (start DMA)

            BIT SET imask AUD_SPRxI;
            BIT SET imask AUD_SPTxI;

            BIT SET mode1 IRPTEN;
            RTS;
synh_end:    jump synh_beg;

.ENDSEG;


