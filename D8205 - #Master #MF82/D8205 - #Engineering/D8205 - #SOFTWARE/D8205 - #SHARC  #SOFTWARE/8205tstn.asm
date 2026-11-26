/*_______________________________________________________________________
D8205         ADSP-21061 Digital audio level control
        Ward-Beck systems   October 14, 1999
        Slava Li
_________________________________________________________________________*/

#define ALT_R_ON  BIT SET MODE1 0x04f8 /*Set altern. R and Ind. regs */
#define ALT_R_OFF BIT CLR MODE1 0x04f8 /*Set altern. R and Ind. regs */


.GLOBAL form_testtone_sampl;
//.GLOBAL tt_max_freq;
//.GLOBAL tt_freq;
.GLOBAL tt_att;
.GLOBAL formed_tone_sampl;
.GLOBAL _float_divide;

/******************************************************************/
.SEGMENT/PM     seg_pmdf;        /* Declare variables in 48 bit data memory */

.VAR tt_max_freq =  24000.;
.VAR tt_freq =  1000.;
.VAR tt_att =  1.;
.VAR formed_tone_sampl;


#define fmem pm
#define INDREG I8

.VAR pi =  3.14159265358979323846;
.VAR tt_cnt =  0.;
.VAR sine_in;
.VAR sine_out;
.VAR sine_data[11] =     0.31830988618379067154,    /*1/PI*/
                         3.14160156250000000000,    /*C1, almost PI*/
                        -8.908910206761537356617E-6,    /*C2, PI=C1+C2*/
                         9.536743164E-7,        /*eps, sin(eps)=eps*/
                        -0.737066277507114174E-12,  /*R7*/
                         0.160478446323816900E-9,   /*R6*/
                        -0.250518708834705760E-7,   /*R5*/
                         0.275573164212926457E-5,   /*R4*/
                        -0.198412698232225068E-3,   /*R3*/
                         0.833333333327592139E-2,   /*R2*/
                        -0.166666666666659653;      /*R1*/

.ENDSEG;

/******************************************************************/
.SEGMENT/PM     seg_pmco;        /* Programm Segment */

form_testtone_sampl:

            f5=fmem(tt_cnt);
            f1=1.0;                // step
            f5=f1+f5;              // c=c+1
            fmem(tt_cnt)=f5;
            f6=fmem(tt_freq);
            f7=f5*f6;              // c=c*tt_freq
            f12=fmem(tt_max_freq);
            call _float_divide;    // f7/f12=f7 (f0-altered)
            f8=f7;                 //f8=c*freq/max_freq
            f1=2.0;
            comp(f8,f1);
            if LT jump ftt_1;

            f7=fmem(tt_max_freq);
            f12=fmem(tt_freq);
            call _float_divide;    // f7/f12=f7 (f0-altered)
            f0=f7*f1;              //  f7*2.0, read tt_cnt
            f1=fmem(tt_cnt);
            f1=f1-f0;
            fmem(tt_cnt)=f1;
ftt_1:
            f1=fmem(pi);
            f1=f1*f8;    //f8=c*freq/max_freq

            fmem(sine_in)=f1;

            call _sinf;
            f2=fmem(tt_att);
            f0=fmem(sine_out);
            f4=f0*f2;
            r10=0x7fffffff;
            f10=float r10;
            f4=f4*f10;   // f4 - result testtone sample
            fmem(formed_tone_sampl)=f4;

            RTS;
/*
{ static float max_freq=24000.0,t, att=1.0;
  static float c=0;
  if (freq>max_freq) return 0;
  c=c+1.0;
  t=c*freq/max_freq;
  if(t>=2.0) c=c-(2*max_freq/freq);
  return (int)((cos(t*pi)*att)*0x7fff);
}
*/
/******************************************************************/
/*  This routine performs a floating point division
    in the current precision mode of the processor.

    Calling Parameters
    F12 contains the Denominator
    F11 contains the value 2.0;
    F7  contains the Numerator

    Return Registers
    F7  contains the Quotient

    Altered Registers
    F0, F7, F12

    Cycle Count
    8 cycles
*/

_float_divide:
        f11=2.0;
        F0=RECIPS F12;          /*Get 4 bit seed R0=1/D*/
        F12=F0*F12;         /*D' = D*R0*/
        F7=F0*F7, F0=F11-F12;       /*F0=R1=2-D', F7=N*R0*/
        F12=F0*F12;         /*F12=D'=D'*R1*/
        F7=F0*F7, F0=F11-F12;       /*F7=N*R0*R1, F0=R2=2-D'*/
        RTS (DB), F12=F0*F12;       /*F12=D'=D'*R2*/
        F7=F0*F7, F0=F11-F12;       /*F7=N*R0*R1*R2, F0=R3=2-D'*/
        F7=F0*F7;           /*F12=N*R0*R1*R2*R3*/
        RTS;

/******************************************************************/
_cosf:
//            ALT_R_ON;
            JUMP (PC, reg_save) (DB);
            R0=R0-R0;          /*Clear flag*/
            INDREG=sine_data;

_sinf:  //    ALT_R_ON;
            F0=1.0;                 /*Set flag*/
            R12=R12-R12;       /*Used later after modulo*/

reg_save:   F1=fmem(sine_in);

            F0=PASS F0;       /*Read input value*/
//            F0=PASS F0, R5=MODE1;       /*Read input value*/

            F7=1.0;                 /*Sign flag is set to 1*/

            IF NE JUMP (PC, ___sin_path) (DB); /*Sine requested*/
//            BIT CLR MODE1 65536;            /*Set to 40-bit mode*/
            F8=ABS F1;              /*Use absolute value of input*/

            F2=1.57079632679489661923;  /* and add PI/2*/
            JUMP (PC, compute_modulo) (DB); /*Follow sin code from here!*/
            F4=F8+F2, F2=fmem(INDREG,1);
            F12=0.5;                /*Used later after modulo for cos*/

___sin_path:    INDREG=sine_data;
            F8=ABS F1, F2=fmem(INDREG,1);
            F1=PASS F1, F4=F8;
            IF LT F7=-F7;           /*If input was negative, invert sign*/

compute_modulo: F4=F4*F2;               /*Compute fp modulo value*/
            R2=FIX F4;          /*Round nearest fractional portion*/
            BTST R2 BY 0;           /*Test for odd number*/
            IF not sz F7=-F7;       /*Invert sign if odd modulo*/
            F4=FLOAT R2;            /*Return to fp*/
            F4=F4-F12, F2=fmem(INDREG,1); /*Add cos adjust if necessary, F3=XN*/

compute_f:  F12=F2*F4, F2=fmem(INDREG,1); /*Compute XN*C1*/
            F2=F2*F4, F12=F8-F12;       /*Compute |X|-XN*C1, and XN*C2*/
            F8=F12-F2, F4=fmem(INDREG,1); /*Compute f=(|X|-XN*C1)-XN*C2*/
            F12=ABS F8;         /*Need magnitude for test*/
            F4=F12-F4, F12=F8;      /*Check for sin(x)=x*/
            IF LT JUMP (PC, compute_sign); /*Return with result in F1*/

compute_R:  F12=F12*F12, F4=fmem(INDREG,1);
            LCNTR=6, DO compute_poly UNTIL LCE;
            F4=F12*F4, F2=fmem(INDREG,1); /*Compute sum*g*/
compute_poly:       F4=F2+F4;           /*Compute sum=sum+next r*/
            F4=F12*F4;          /*Final multiply by g*/
            F4=F4*F8;           /*Compute f*R*/
            F12=F4+F8;          /*Compute Result=f+f*R*/
compute_sign:   F0=F12*F7;     /*Restore sign of result*/

restore_state:  F0=RND F0; // F0=RND F0, MODE1=R5;
            fmem(sine_out)=F0;
//            ALT_R_OFF;
            RTS;

.ENDSEG;






