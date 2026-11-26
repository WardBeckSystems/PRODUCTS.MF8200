/*_______________________________________________________________________
D8206         ADSP-21061 Digital audio test tone generator
        Ward-Beck systems   January 17, 2000
        Slava Li
_________________________________________________________________________*/

#include "d820xdef.h"

#include "def21060.h"           /* Memory Mapped IOP register definitions */

#define FLG_OUTPUT
//#define DELAY_POWER_ON

#define FRAME_CODE       		0xe4
#define PRODUCT_NUMBER_D8205	0x05
#define PRODUCT_NUMBER_D8206	0x06
#define PRODUCT_NUMBER_D8208	0x08

//#define TIMEOUT         0x0003fff

//******************************************************************/
//                  MAIN
//******************************************************************/
.SEGMENT/PM     seg_pmco;        /* Programm Segment */

start:

#ifdef  FLG_OUTPUT
            bit set MODE2 0x00078000;  // make flags output
            BIT clr ASTAT 0x00080000;        /*FLAG 0*/
            BIT clr ASTAT 0x00100000;        /*FLAG 1*/
            BIT clr ASTAT 0x00200000;        /*FLAG 2*/
            BIT clr ASTAT 0x00400000;        /*FLAG 3*/
#else
            bit clr MODE2 0x00078000;  // make flags input
#endif

            BIT CLR MODE2 0x80010;   // enable cache
            bit set mode1 ALUSAT;    // enable saturation in ALU
            bit clr mode1 TRUNCATE;  // round to nearest
            bit clr mode1 RND32;     // round float to 40 bit
            r0=0x00000100; fixed_mem(SYSCON)=r0; //40 bit internal memory block0

            r2=fixed_mem(SYSCON); r4=0x800; // disable buffer hanging
            r2=r2 OR r4; fixed_mem(SYSCON)=r2;

			I_REG_fix_din_CH1=rx_buf_CH1;
			I_REG_fix_din_CH2=rx_buf_CH2;
			I_REG_fix_dout_CH1=tx_buf_CH1;
			I_REG_fix_dout_CH2=tx_buf_CH2;

			I_REG_fix_DMA_din=SPORT0_DMA_rx_buf;
			I_REG_fix_DMA_dout=SPORT0_DMA_tx_buf;
			I_REG_fix_regs=regs;
			I_REG_flt_regs=regs_flt;
 			M_REG_fix_0=0; M_REG_fix_1=1; M_REG_fix_2=2; M_REG_fix_3=3;
			M_REG_fix_4=4; M_REG_fix_5=5; M_REG_fix_6=6; 
    		I_REG_flt_trm_lktb=D8205_trm_lktb;
    		I_REG_flt_vol_lktb=D8205_vol_lktb;

            CALL _set_SPORT0;
            CALL _set_SPORT1;
			CALL delay;
			CALL testtone_init;

wait_for_FRAMECODE:
			idle; idle; idle; idle; idle; idle; idle; idle; // wait for receiving CNTRL data from PIC
			idle; idle; idle; idle; idle; idle; idle; idle; // wait for receiving CNTRL data from PIC
			r0=0; fixed_mem(temp)=r0;
wait_for_FRAMECODE_1:
		 	CALL ctrl_proc;

			r0=FRAME_CODE; r1=fixed_mem(received_FRAME_CODE); 
 		    comp(r0,r1);
			if ne jump wait_for_FRAMECODE;

			r0=fixed_mem(temp); r0=r0+1; fixed_mem(temp)=r0;
			r1=0xff; comp(r1,r0); if ne jump wait_for_FRAMECODE_1;

            r0=FRAME_CODE; fixed_mem(tx_buf_CTRL)=r0; // change CODE for PIC
            CALL delay;

			r1=fixed_mem(received_PRODUCT_NUMBER); 
			r0=PRODUCT_NUMBER_D8205;  comp(r0,r1); if eq jump D8205_beg;
			r0=PRODUCT_NUMBER_D8208;  comp(r0,r1); if eq jump D8208_beg;
			r0=PRODUCT_NUMBER_D8206;  comp(r0,r1); if eq jump D8206_beg;
			jump wait_for_FRAMECODE;

//------------------------------------------------------------------------------------------------------------------------
D8205_beg:
			CALL	init_D8205;
D8205_main:
			r0=fixed_mem(sampl_gn); r1=0x02; comp(r0,r1); if LT jump D8205_main;
#ifdef  FLG_OUTPUT
            BIT clr ASTAT 0x00400000;        /*FLAG 3*/
#endif
			CALL ctrl_proc;
			CALL jumpers_analize_D8205;
			CALL form_testtone_sampl;
	 		CALL sample_proc_D8205;
#ifdef  FLG_OUTPUT
            BIT set ASTAT 0x00400000;        /*FLAG 3*/
#endif
            jump D8205_main;

//------------------------------------------------------------------------------------------------------------------------
D8208_beg:
			CALL	init_D8208;
D8208_main:
			r0=fixed_mem(sampl_gn); r1=0x02; comp(r0,r1); if LT jump D8208_main;
#ifdef  FLG_OUTPUT
            BIT clr ASTAT 0x00400000;        /*FLAG 3*/
#endif
			CALL ctrl_proc;
			CALL jumpers_analize_D8208;
			CALL form_testtone_sampl;
	 		CALL sample_proc_D8208;
#ifdef  FLG_OUTPUT
            BIT set ASTAT 0x00400000;        /*FLAG 3*/
#endif
            jump D8208_main;

//------------------------------------------------------------------------------------------------------------------------
D8206_beg:
			CALL	init_D8206;
D8206_main:
			r0=fixed_mem(sampl_gn); r1=0x02; comp(r0,r1); if LT jump D8206_main;
#ifdef  FLG_OUTPUT
            BIT clr ASTAT 0x00400000;        /*FLAG 3*/
#endif
		 	CALL ctrl_proc;
			CALL jumpers_analize_D8206;
            CALL sample_proc_D8206;

#ifdef  FLG_OUTPUT
            BIT set ASTAT 0x00400000;        /*FLAG 3*/
#endif
		 	jump D8206_main;

//-----------------------------------------------------------------------
delay:
#ifdef  DELAY_POWER_ON
        r5=0x1fffff;
#else
        r5=0x1fff;
#endif
dl:
        r5=r5-1;
        nop; nop; nop; nop; nop;
        r5=PASS r5;
        if NE jump dl;
        RTS;
.ENDSEG;

//******************************************************************/
//                  INTERUPTIONS
//******************************************************************/

.GLOBAL     SPORT0_r_asserted;
.GLOBAL     SPORT0_t_asserted;
.GLOBAL     SPORT1_r_asserted;
.GLOBAL     SPORT1_t_asserted;

.SEGMENT/PM     seg_pmco;        /* Programm Segment */

//-----------------------------------------------------------------------
SPORT0_r_asserted:
		// interruption coming during word_0 slot 
		// So receiving for all 4 words is OK
		// Transmiting require delay for 1 sample word_1, word_2 and word_3 
		// becouse during interruptions word_0 already gone.

		// DMA_buf[0]=AUD CH Left
		// DMA_buf[1]=unused
		// DMA_buf[2]=AUD CH Right
		// DMA_buf[3]=CNTROL data from PIC in LSB

#ifdef  FLG_OUTPUT
		BIT clr ASTAT 0x00100000;        //FLAG 1
#endif
		fixed_mem(R0_R_save_sport0)=r0;
        fixed_mem(R1_R_save_sport0)=r1;
        fixed_mem(R4_R_save_sport0)=r4;
		fixed_mem(ASTAT_R_save_sport0)=ASTAT;
        fixed_mem(MODE1_R_save_sport0)=MODE1;
		fixed_mem(USTAT1_R_save_sport0)=USTAT1;	// save USTAT's  necessary if loading SHARC under emulator
		fixed_mem(USTAT2_R_save_sport0)=USTAT2;

		I_REG_fix_DMA_din=SPORT0_DMA_rx_buf;
		I_REG_fix_DMA_dout=SPORT0_DMA_tx_buf;

	 	r4=fixed_mem(shift_left_num);	// shift_left_num
        r0=fixed_mem(DMA_rx_word_0); 
        r1=LSHIFT r0 by r4, r0=fixed_mem(DMA_rx_word_2);  	fixed_mem(rx_buf_CH1)=r1;
		r1=LSHIFT r0 by r4,	r0=fixed_mem(M_REG_fix_0,I_REG_fix_dout_CH1);	fixed_mem(rx_buf_CH1+1)=r1;

		r4=fixed_mem(shift_right_num);	// shift_right_num
		r1=LSHIFT r0 by r4, r0=fixed_mem(M_REG_fix_1,I_REG_fix_dout_CH1);	fixed_mem(DMA_tx_word_0)=r1;
		r1=LSHIFT r0 by r4, r0=fixed_mem(DMA_tx_delay_word_2);	fixed_mem(DMA_tx_delay_word_2)=r1; // shift, extract CTRL data, save tx data
		fixed_mem(DMA_tx_word_2)=r0;

		r0=fixed_mem(DMA_rx_word_3); fixed_mem(rx_buf_CTRL)=r0;	// save CTRL data

     	r1=fixed_mem(DMA_tx_delay_word_3);	// load and send CTRL data
 		r0=fixed_mem(tx_buf_CTRL);	fixed_mem(DMA_tx_delay_word_3)=r0;
		fixed_mem(DMA_tx_word_3)=r1;


		USTAT2=fixed_mem(USTAT2_R_save_sport0);
		USTAT1=fixed_mem(USTAT1_R_save_sport0);
        MODE1=fixed_mem(MODE1_R_save_sport0);
        ASTAT=fixed_mem(ASTAT_R_save_sport0);
	  	r4=fixed_mem(R4_R_save_sport0);
	  	r1=fixed_mem(R1_R_save_sport0);

#ifdef  FLG_OUTPUT
   		BIT set ASTAT 0x00100000;        //FLAG 1
#endif
	  	r0=fixed_mem(sampl_gn);
        RTI (DB),r0=r0+1;		
		fixed_mem(sampl_gn)=r0;     // set flag sampl_gn
	  	r0=fixed_mem(R0_R_save_sport0);
//-----------------------------------------------------------------------
SPORT0_t_asserted:
		RTI;
//-----------------------------------------------------------------------
SPORT1_r_asserted:
		// interruption coming during word_0 slot 
		// So receiving for all 4 words is OK
		// Transmiting require delay for 1 sample word_1, word_2 and word_3 
		// becouse during interruptions word_0 already gone.

		// DMA_buf[0]=AUD CH Left
		// DMA_buf[1]=unused
		// DMA_buf[2]=AUD CH Right
		// DMA_buf[3]=unused

#ifdef  FLG_OUTPUT
        BIT clr ASTAT 0x00200000;        /*FLAG 2*/
#endif
		fixed_mem(R0_R_save_sport1)=r0;
        fixed_mem(R1_R_save_sport1)=r1;
        fixed_mem(R4_R_save_sport1)=r4;
		fixed_mem(ASTAT_R_save_sport1)=ASTAT;
        fixed_mem(MODE1_R_save_sport1)=MODE1;
		fixed_mem(USTAT1_R_save_sport1)=USTAT1;	// save USTAT's  necessary if loading SHARC under emulator
		fixed_mem(USTAT2_R_save_sport1)=USTAT2;

		I_REG_fix_DMA_din=SPORT1_DMA_rx_buf;
		I_REG_fix_DMA_dout=SPORT1_DMA_tx_buf;

	 	r4=fixed_mem(shift_left_num);	// shift_left_num
        r0=fixed_mem(DMA_rx_word_0); 
        r1=LSHIFT r0 by r4, r0=fixed_mem(DMA_rx_word_2);  	fixed_mem(rx_buf_CH2)=r1;
		r1=LSHIFT r0 by r4,	r0=fixed_mem(M_REG_fix_0,I_REG_fix_dout_CH2);	fixed_mem(rx_buf_CH2+1)=r1;

		r4=fixed_mem(shift_right_num);	// shift_right_num
		r1=LSHIFT r0 by r4, r0=fixed_mem(M_REG_fix_1,I_REG_fix_dout_CH2);	fixed_mem(DMA_tx_word_0)=r1;
		r1=LSHIFT r0 by r4, r0=fixed_mem(DMA_tx_delay_word_2);	fixed_mem(DMA_tx_delay_word_2)=r1; // shift, extract CTRL data, save tx data
		fixed_mem(DMA_tx_word_2)=r0;

		USTAT2=fixed_mem(USTAT2_R_save_sport1);
		USTAT1=fixed_mem(USTAT1_R_save_sport1);
        MODE1=fixed_mem(MODE1_R_save_sport1);
        ASTAT=fixed_mem(ASTAT_R_save_sport1);
	  	r4=fixed_mem(R4_R_save_sport1);
	  	r1=fixed_mem(R1_R_save_sport1);

#ifdef  FLG_OUTPUT
        BIT set ASTAT 0x00200000;        /*FLAG 2*/
#endif
		r0=fixed_mem(sampl_gn);
    	RTI (DB),r0=r0+1;		
		fixed_mem(sampl_gn)=r0;     // set flag sampl_gn
	  	r0=fixed_mem(R0_R_save_sport1);

//-----------------------------------------------------------------------
SPORT1_t_asserted:
		RTI;
		
//-----------------------------------------------------------------------
ctrl_proc:

		r0=fixed_mem(rx_buf_CTRL); r0=fext r0 by 0:8; 
		r8=fixed_mem(rx_buf_CTRL_old); 
		comp(r8,r0), r2=M_REG_fix_3;	// r2=3 ; 
		if eq RTS; 

 		fixed_mem(rx_buf_CTRL_old)=r0;
		r7=r7-r7, r3=fixed_mem(CTRL_decod_stp);
		r5=fixed_mem(CTRL_decod_data1);
		r6=fixed_mem(CTRL_decod_data2);
		r1=fext r0 by 4:4;
		r4=M_REG_fix_2;
		r2=r1*r2 (SSI);  			// Correct PC on offset+address*3 instructions.	
		r2=r2+r4;
		comp(r1,r3), M_REG_PC=r2; 
		if ne RTS (DB); 
		fixed_mem(CTRL_decod_stp)=r7;	// clrf 	CTRL_decod_stp
		r3=r3+1, I_REG_PC=PC;
		JUMP (M_REG_PC,I_REG_PC);
		
		JUMP cpr_end (DB); 	fixed_mem(CTRL_decod_stp)=r3;	r5=r5 or fdep r0 by 28:4;	// bits 4..7 of frame code
		JUMP cpr_end (DB); 	fixed_mem(CTRL_decod_stp)=r3;	r5=r5 or fdep r0 by 24:4;	// bits 0..3 of frame code
		JUMP cpr_end (DB); 	fixed_mem(CTRL_decod_stp)=r3;	r5=r5 or fdep r0 by 20:4;	// bits 4..7 of reserved
		JUMP cpr_end (DB); 	fixed_mem(CTRL_decod_stp)=r3;	r5=r5 or fdep r0 by 16:4;	// bits 0..4 of PRODUCT_NUMBER
		JUMP cpr_end (DB); 	fixed_mem(CTRL_decod_stp)=r3;	r5=r5 or fdep r0 by 12:4;	// bits 4..7 of MODE1 reg
		JUMP cpr_end (DB); 	fixed_mem(CTRL_decod_stp)=r3;	r5=r5 or fdep r0 by 8:4;	// bits 0..3 of MODE1 reg
		JUMP cpr_end (DB); 	fixed_mem(CTRL_decod_stp)=r3;	r5=r5 or fdep r0 by 4:4;	// bits 4..7 of MODE2 reg
		JUMP cpr_end (DB); 	fixed_mem(CTRL_decod_stp)=r3;	r5=r5 or fdep r0 by 0:4; 	// bits 0..4 of MODE2 reg

		JUMP cpr_end (DB); 	fixed_mem(CTRL_decod_stp)=r3;	r6=r6 or fdep r0 by 28:4;	// bits 4..7 of CODE1 reg
		JUMP cpr_end (DB); 	fixed_mem(CTRL_decod_stp)=r3;	r6=r6 or fdep r0 by 24:4;	// bits 0..3 of CODE1 reg
		JUMP cpr_end (DB); 	fixed_mem(CTRL_decod_stp)=r3;	r6=r6 or fdep r0 by 20:4;	// bits 4..7 of CODE2 reg
		JUMP cpr_end (DB); 	fixed_mem(CTRL_decod_stp)=r3;	r6=r6 or fdep r0 by 16:4;	// bits 0..4 of CODE2 reg
		JUMP cpr_end (DB); 	fixed_mem(CTRL_decod_stp)=r3;	r6=r6 or fdep r0 by 12:4;	// bits 4..7 of CODE3 reg
		JUMP cpr_end (DB); 	fixed_mem(CTRL_decod_stp)=r3;	r6=r6 or fdep r0 by 8:4;	// bits 0..3 of CODE3 reg
		JUMP cpr_end (DB); 	fixed_mem(CTRL_decod_stp)=r3;	r6=r6 or fdep r0 by 4:4;	// bits 4..7 of CODE4 reg
		fixed_mem(CTRL_decod_stp)=r7; 				r6=r6 or fdep r0 by 0:4; 	// bits 0..4 of CODE4 reg
			r1=fext r5 by 24:8; 			fixed_mem(received_FRAME_CODE)=r1;  	// extract FRAME_CODE	
			r1=fext r5 by 16:4;				fixed_mem(received_PRODUCT_NUMBER)=r1;	// extract PRODUCT_NAME
			r1=fext r5 by 0:16;  r5=r5-r5,  fixed_mem(ji_input)=r1;  		// extract JMP	

			r1=fext r6 by 24:8;				fixed_mem(code1)=r1;			// extract CODE 1	LEFT CHANNEL (A)	
			r1=fext r6 by 16:8; 			fixed_mem(code2)=r1;   			// extract CODE 2	RIGHT CHANNEL (B)
			r1=fext r6 by 8:8;				fixed_mem(code3)=r1;			// extract CODE 3	LEFT CHANNEL (A)remote	
			r1=fext r6 by 0:8; 	 r6=r6-r6,  fixed_mem(code4)=r1;   			// extract CODE 4	RIGHT CHANNEL (B) remote

cpr_end:	
		RTS (DB); fixed_mem(CTRL_decod_data1)=r5; fixed_mem(CTRL_decod_data2)=r6;

 
//******************************************************************/
//                  SPORT
//******************************************************************/
_set_SPORT0:
			r0=0;  fixed_mem(SPORT0_MTCCS)=r0; fixed_mem(SPORT0_MRCCS)=r0; // no packing
            r0=0xf; fixed_mem(SPORT0_MTCS)=r0; fixed_mem(SPORT0_MRCS)=r0;  // 4 channels

            r0=0; fixed_mem(SPORT0_SRCTL)=r0; fixed_mem(SPORT0_STCTL)=r0; // stop sport

            r0= 0x000c01f0; //transmitter multichannel with DMA
            r1= 0x038c01f0; //receiver  multichannel  with DMA
            fixed_mem(SPORT0_STCTL)=r0;  // setup MC mode
            fixed_mem(SPORT0_SRCTL)=r1; // setup MC mode

            r0=SPORT0_DMA_tx_buf;   fixed_mem(SPORT0_tx_tcb+II_OFFSET)=r0;
            r1=SPORT0_DMA_rx_buf;   fixed_mem(SPORT0_rx_tcb+II_OFFSET)=r1;
            r0=SPORT0_tx_tcb+II_OFFSET; fixed_mem(SPORT0_tx_tcb+CP_OFFSET)=r0;
            r1=SPORT0_rx_tcb+II_OFFSET; fixed_mem(SPORT0_rx_tcb+CP_OFFSET)=r1;
            r2=CP_MAF; r3=CP_PCI;
            r0=r0 AND r2; r0=r0 OR r3;
            fixed_mem(SPORT0_DMA_CPxT)=r0;  // set DMA tx count (start DMA)
            r1=r1 AND r2; r1=r1 OR r3;
            fixed_mem(SPORT0_DMA_CPxR)=r1;  // set DMA rx count (start DMA)

            BIT SET imask SPORT0_SPRxI;
            BIT SET imask SPORT0_SPTxI;
            BIT SET mode1 IRPTEN;
            RTS;
//-----------------------------------------------------------------------
_set_SPORT1:
			r0=0;  fixed_mem(SPORT1_MTCCS)=r0; fixed_mem(SPORT1_MRCCS)=r0; // no packing
            r0=0xf; fixed_mem(SPORT1_MTCS)=r0; fixed_mem(SPORT1_MRCS)=r0;  // 4 channels

            r0=0; fixed_mem(SPORT1_SRCTL)=r0; fixed_mem(SPORT1_STCTL)=r0; // stop sport

            r0= 0x000c01f0; //transmitter multichannel with DMA
            r1= 0x038c01f0; //receiver  multichannel  with DMA
            fixed_mem(SPORT1_STCTL)=r0;  // setup MC mode
            fixed_mem(SPORT1_SRCTL)=r1; // setup MC mode

            r0=SPORT1_DMA_tx_buf;   fixed_mem(SPORT1_tx_tcb+II_OFFSET)=r0;
            r1=SPORT1_DMA_rx_buf;   fixed_mem(SPORT1_rx_tcb+II_OFFSET)=r1;
            r0=SPORT1_tx_tcb+II_OFFSET; fixed_mem(SPORT1_tx_tcb+CP_OFFSET)=r0;
            r1=SPORT1_rx_tcb+II_OFFSET; fixed_mem(SPORT1_rx_tcb+CP_OFFSET)=r1;
            r2=CP_MAF; r3=CP_PCI;
            r0=r0 AND r2; r0=r0 OR r3;
            fixed_mem(SPORT1_DMA_CPxT)=r0;  // set DMA tx count (start DMA)
            r1=r1 AND r2; r1=r1 OR r3;
            fixed_mem(SPORT1_DMA_CPxR)=r1;  // set DMA rx count (start DMA)

            BIT SET imask SPORT1_SPRxI;
            BIT SET imask SPORT1_SPTxI;
            BIT SET mode1 IRPTEN;
            RTS;
.ENDSEG;

//****************************************************************************************************************/
//	-- D8205 -- D8205 -- D8205 -- D8205 -- D8205 -- D8205 -- D8205 -- D8205 -- D8205 -- D8205 -- D8205 -- D8205 -- 
//****************************************************************************************************************/
.SEGMENT/PM     seg_pmdf;        /* Declare variables in progr memory */
.VAR D8205_vol_lktb[256]="D8205_vol.dat";
.VAR D8205_trm_lktb[256]="D8205_trm.dat";

.ENDSEG;

//******************************************************************/
//                  AUDIO DATA PROCESSING AND TESTTONE
//******************************************************************/

//****************************************************************************************************************/
.SEGMENT/PM     seg_pmco;        /* Programm Segment */
//-----------------------------------------------------------------------------------------------------------------
init_D8205:
    		I_REG_flt_trm_lktb=D8205_trm_lktb;
    		I_REG_flt_vol_lktb=D8205_vol_lktb;
		   	RTS;

jumpers_analize_D8205:
			r4=fixed_mem(ji_input_old);
			r5=fixed_mem(ji_input);     // r5 - ji_input
			comp(r4,r5);
			if eq RTS;
			fixed_mem(ji_input_old)=r5;

			r4=rx_buf_CH1; r2=rx_buf_silence; // test if CH1 unlocked so switch to silence buf
			btst r5 by D8205_JMP_CH1_LOCKED;
            if sz r4=r2;
			I_REG_fix_din_CH1=r4;

			r4=rx_buf_CH2; r2=rx_buf_silence; // test if CH2 unlocked so switch to silence buf
			btst r5 by D8205_JMP_CH2_LOCKED;
            if sz r4=r2;
			I_REG_fix_din_CH2=r4;
		   			
   			r4=8; r2=4;				// r5 - jumpers
			btst r5 by D8205_JMP_24bit_20bit; 
            if not sz r4=r4+r2;
	 		fixed_mem(shift_left_num)=r4;	// shift_left_num

            r4=-8; r2=-4;			// r5 - jumpers
			btst r5 by D8205_JMP_24bit_20bit;       		// test 20 24 bit
            if not sz r4=r4+r2;
	 		fixed_mem(shift_right_num)=r4;	// shift_right_num
			
            r4=0;					// r5 - jumpers
			btst r5 by D8205_JMP_AUD_STEREO_MONO_CH1;     // test for mono CH1
            if not sz r4=r4+1;
			fixed_mem(CH1_mono_flag)=r4;     // save CH1 mono flag

    		r4=0;					// r5 - jumpers
			btst r5 by D8205_JMP_AUD_STEREO_MONO_CH2;     // test for mono CH2
            if not sz r4=r4+1;
			fixed_mem(CH2_mono_flag)=r4;     // save CH2 mono flag

			f4=float_mem(att_20dB);	f2=float_mem(att_18dB);
			btst r5 by D8205_JMP_TESTTONE_20dB_18dB;     	// testtone level
            if not sz f4=f2;
		 	float_mem(tt_att)=f4; 

   			f0=float_mem(freq_1000); float_mem(tt_freq)=f0;
			f0=f0-f0; float_mem(tt_cnt)=f0; 
   			CALL testtone_init;

   			RTS; 


//-----------------------------------------------------------------------------------------------------------------
//-----------------------------------------------------------------------------------------------------------------
// f0,f1 input samples of CH1;  f2,f3 input samples of CH2 

// f10,f11 output samples of CH1; f12,f13 output samples of CH2
// f6,f7 level coeff for CH1; f8,f9 level coeff for CH2;
// f4,f5 common registers 
// f5=1; f15=0;

sample_proc_D8205:
// --------------------- LEVEL CONTROL PREPARING-------------------------------------------------- 
//                                                   (f6-L,f7-R CH1; f8-L,f9-R CH2)
			f6=1.0; 
			f7=pass f6, r4=fixed_mem(ji_input);  // level control CH2, r4 - ji_input
			r5=fext	r4 by 8:1;					// extract internal-remote jmp  
			r4=fext	r4 by 12:1;					// extract trim-vol jmp  
			r4=r4 or fdep r5 by 1:1;	 			// combine two jmp in r4
			r14=M_REG_fix_5; 							// r14=increment PC step (=5 instructions)

			r4=r4*r14 (SSI), r14=M_REG_fix_3; 			// r14=offset to 1st instruction. 
			r4=r4+r14, I_REG_PC=PC;
			M_REG_PC=r4;								// Correct PC on address*3+3 instructions.	
			JUMP (M_REG_PC,I_REG_PC), r4=r4-r4;			// clear r4
D8205_case_0:													// remote disable, trim 							 
			M_REG_flt=fixed_mem(code1);     	// code1 (f8-L,f9-R)
			f8=float_mem(M_REG_flt,I_REG_flt_trm_lktb); 
			jump (PC, D8205_case_next) (DB);	
			M_REG_flt=fixed_mem(code2);     	// code2 (f8-L,f9-R)
			f9=float_mem(M_REG_flt,I_REG_flt_trm_lktb); 
D8205_case_1:													// remote disable, vol
			M_REG_flt=fixed_mem(code1);     	// code1 (f8-L,f9-R)
			f8=float_mem(M_REG_flt,I_REG_flt_vol_lktb); 
			jump (PC, D8205_case_next) (DB);	
			M_REG_flt=fixed_mem(code2);     	// code2 (f8-L,f9-R)
			f9=float_mem(M_REG_flt,I_REG_flt_vol_lktb); 
D8205_case_2:													// remote enable, trim
			M_REG_flt=fixed_mem(code3);     	// code3 (f6-L,f7-R)
			f6=float_mem(M_REG_flt,I_REG_flt_trm_lktb); 
			jump (PC, D8205_case_0) (DB);					// goto -  make trim for internal pots
			M_REG_flt=fixed_mem(code4);     	// code4 (f6-L,f7-R)
			f7=float_mem(M_REG_flt,I_REG_flt_trm_lktb); 
D8205_case_3:													// remote enable, vol	
			M_REG_flt=fixed_mem(code3);     	// code3 (f6-L,f7-R)
			f6=float_mem(M_REG_flt,I_REG_flt_vol_lktb); 
			jump (PC, D8205_case_0) (DB);					// goto -  make trim for internal pots
			M_REG_flt=fixed_mem(code4);     	// code4 (f6-L,f7-R)
			f7=float_mem(M_REG_flt,I_REG_flt_vol_lktb); 
D8205_case_next:
			r4=fixed_mem(ji_input);
			btst r4 by D8205_JMP_CNTRL_STEREO_MONO;   				//test stereo-mono control
            if not sz jump D8205_mono_control;
			f6=f8*f6; 	f7=f9*f7; 				// stereo control 
			jump D8205_float_samples (DB);
			f8=pass f6; f9=pass f7;
D8205_mono_control:
			f8=f8*f6; 	f6=f9*f7; 				// mono control
			f9=pass f8; f7=pass f6;


// --------------------- RECEIVE AND FLOAT SAMPLES --------------------------------------------------- 
D8205_float_samples:
		  				 r0=fixed_mem(M_REG_fix_0,I_REG_fix_din_CH1);
			f0=float r0, r1=fixed_mem(M_REG_fix_1,I_REG_fix_din_CH1); 	// load 2-st sample
            f1=float r1, r2=fixed_mem(M_REG_fix_0,I_REG_fix_din_CH2); 	// load 3-st sample
            f2=float r2, r3=fixed_mem(M_REG_fix_1,I_REG_fix_din_CH2); 	// load 4-st sample
			f3=float r3, r4=fixed_mem(CH1_mono_flag); 				// load mono flag of CH1
			r4=pass r4; 											//check if CH1 mono?
			if eq jump (PC, D8205_ap_ms_1) (DB);
			nop; r14=0.5;

			f0=f0+f1; f0=f0*f14; f1=f0;								// make mono CH1
D8205_ap_ms_1:
			r4=fixed_mem(CH2_mono_flag);     		  				// load mono flag of CH2	
			r4=pass r4; 											// check if CH2 mono?
			if eq  jump (PC, D8205_ap_ms_2) (DB);				
			f0=f0*f6; f1=f1*f7;										// level control CH1

			f2=f2+f3; f2=f2*f14; f3=f2;								// make mono CH2
D8205_ap_ms_2:
  			f2=f2*f8;												// level control CH2

// --------------------- OUT 1 ROUTING ------------------------------------------- 

			f3=f3*f9, r4=fixed_mem(ji_input);  // level control CH2, r4 - ji_input
			r4=fext	r4 by 0:2;
			r14=M_REG_fix_3; 
			r4=r4*r14 (SSI), r14=M_REG_fix_3; // Extract address. Correct PC on address*3+3 instructions.	
			r4=r4+r14, I_REG_PC=PC;
			M_REG_PC=r4;
			JUMP (M_REG_PC,I_REG_PC), r4=r4-r4;
D8205_ch_1_case_0:												
            jump (PC, D8205_ch_1_case_next) (DB);				// INPUT 1
            f10=f0; f11=f1;
D8205_ch_1_case_1:												
            jump (PC, D8205_ch_1_case_next) (DB);				// INPUT 2
			f10=f2; f11=f3;
D8205_ch_1_case_2:												// MIXED 
            jump (PC, D8205_ch_1_case_next) (DB);
            f10=f0+f2; f11=f1+f3; 
D8205_ch_1_case_3:												// TEST TONE
            f10=float_mem(formed_tone_sampl); f11=f10;
D8205_ch_1_case_next:

// --------------------- OUT 2 ROUTING ------------------------------------------- 

			r4=fixed_mem(ji_input);  // level control CH2, r4 - ji_input
			r4=fext	r4 by 2:2;
			r14=M_REG_fix_3; 							// r14=increment PC step (=3 instructions)

			r4=r4*r14 (SSI), r14=M_REG_fix_3; 			// r14=offset to 1st instruction. 
			r4=r4+r14, I_REG_PC=PC;
			M_REG_PC=r4;								// Correct PC on address*3+3 instructions.	
			JUMP (M_REG_PC,I_REG_PC), r4=r4-r4;			// clear r4
D8205_ch_2_case_0:													 
            jump (PC, D8205_ch_2_case_next) (DB);				// INPUT 1
            f12=f0; f13=f1;					
D8205_ch_2_case_1:												// INPUT 2 
            jump (PC, D8205_ch_2_case_next) (DB);
            f12=f2; f13=f3;
D8205_ch_2_case_2:												// MIXED
            jump (PC, D8205_ch_2_case_next) (DB);
            f12=f0+f2; f13=f1+f3; 
D8205_ch_2_case_3:												// TEST TONE	
			f12=float_mem(formed_tone_sampl); f13=f12;
D8205_ch_2_case_next:


// --------------------- FIXING SAMPLES AND STORE--------------------------------------------------- 
			r10=fix f10, fixed_mem(sampl_gn)=r4;			// clr flag sampl_gn
			r11=fix f11, fixed_mem(M_REG_fix_0,I_REG_fix_dout_CH1)=r10;	 
			r12=fix f12, fixed_mem(M_REG_fix_1,I_REG_fix_dout_CH1)=r11;
            RTS (DB);
			r13=fix f13, fixed_mem(M_REG_fix_0,I_REG_fix_dout_CH2)=r12;
            			 fixed_mem(M_REG_fix_1,I_REG_fix_dout_CH2)=r13;

.ENDSEG;


//****************************************************************************************************************/
//	-- D8208 -- D8208 -- D8208 -- D8208 -- D8208 -- D8208 -- D8208 -- D8208 -- D8208 -- D8208 -- D8208 -- D8208 -- 
//****************************************************************************************************************/
//****************************************************************************************************************/
.SEGMENT/PM     seg_pmco;        /* Programm Segment */
//-----------------------------------------------------------------------------------------------------------------
init_D8208:
    		I_REG_flt_trm_lktb=D8205_trm_lktb;
    		I_REG_flt_vol_lktb=D8205_vol_lktb;
		   	RTS;

jumpers_analize_D8208:
			r4=fixed_mem(ji_input_old);
			r5=fixed_mem(ji_input);     // r5 - ji_input
			comp(r4,r5);
			if eq RTS;
			fixed_mem(ji_input_old)=r5;

			r4=rx_buf_CH2; r2=rx_buf_silence; // test if CH2 unlocked so switch to silence buf
			btst r5 by D8208_JMP_CH2_LOCKED;
            if sz r4=r2;
			I_REG_fix_din_CH2=r4;
		   			
   			r4=8; r2=4;				// r5 - jumpers
			btst r5 by D8208_JMP_24bit_20bit; 
            if not sz r4=r4+r2;
	 		fixed_mem(shift_left_num)=r4;	// shift_left_num

            r4=-8; r2=-4;			// r5 - jumpers
			btst r5 by D8208_JMP_24bit_20bit;       		// test 20 24 bit
            if not sz r4=r4+r2;
	 		fixed_mem(shift_right_num)=r4;	// shift_right_num

			f4=float_mem(att_20dB);	f2=float_mem(att_18dB);
			btst r5 by D8208_JMP_TESTTONE_20dB_18dB;     	// testtone level
            if not sz f4=f2;
		 	float_mem(tt_att)=f4; 

 			f0=float_mem(freq_1000); float_mem(tt_freq)=f0;
			f0=f0-f0; float_mem(tt_cnt)=f0; 
			CALL testtone_init;

   			RTS; 


//-----------------------------------------------------------------------------------------------------------------
//-----------------------------------------------------------------------------------------------------------------
// f2,f3 input samples of CH2 
// f12,f13 output samples of CH2
// f8,f9 level coeff for CH2;
// f4,f5 common registers 

sample_proc_D8208:
// --------------------- CHECK TESTONE ------------------------------------------- 
			r4=fixed_mem(ji_input);  // level control CH2, r4 - ji_input
			btst r4 by D8208_JMP_AUD_TESTTONE;     
            if sz jump D8208_sp_skip_tstn (DB);
			r5=r5-r5; fixed_mem(sampl_gn)=r5; 		// clr flag sampl_gn

			jump D8208_sp_end (DB);
		 	f2=float_mem(formed_tone_sampl); f3=f2;
D8208_sp_skip_tstn:


// --------------------- RECEIVE AND FLOAT SAMPLES --------------------------------------------------- 
            			 r2=fixed_mem(M_REG_fix_0,I_REG_fix_din_CH2); 	// load 3-st sample
            f2=float r2, r3=fixed_mem(M_REG_fix_1,I_REG_fix_din_CH2); 	// load 4-st sample
			f3=float r3;
// --------------------- INVERT CHANNEL R --------------------------------------------------- 
			btst r4 by D8208_JMP_INVERT_RIGHT_CHANNEL;     // test for invert 
            if sz jump D8208_sp_skip_invert;
			f14=-1.0; f3=f3*f14;		
D8208_sp_skip_invert:
// --------------------- AUDIO STEREO-MONO --------------------------------------------------- 
			btst r4 by D8208_JMP_AUD_STEREO_MONO_CH2;     // test for mono CH2
            if sz jump D8208_sp_skip_mono;

			f14=0.5; f2=f2+f3; f2=f2*f14; f3=f2;								// make mono CH2
D8208_sp_skip_mono:

// --------------------- LEVEL CONTROL --------------------------------------------------- 
			f10=1.0; 
			f11=pass f10, r4=fixed_mem(ji_input);  // level control CH2, r4 - ji_input
			r5=fext	r4 by 8:1;					// extract internal-remote jmp  
			r4=fext	r4 by 6:1;					// extract trim-vol jmp  
			r4=r4 or fdep r5 by 1:1;	 			// combine two jmp in r4
			r14=M_REG_fix_5; 							// r14=increment PC step (=5 instructions)

			r4=r4*r14 (SSI), r14=M_REG_fix_3; 			// r14=offset to 1st instruction. 
			r4=r4+r14, I_REG_PC=PC;
			M_REG_PC=r4;								// Correct PC on address*3+3 instructions.	
			JUMP (M_REG_PC,I_REG_PC), r4=r4-r4;			// clear r4
D8208_case_0:													// remote disable, trim 							 
			M_REG_flt=fixed_mem(code1);     	// code1 (f8-L,f9-R)
			f8=float_mem(M_REG_flt,I_REG_flt_trm_lktb); 
			jump (PC, D8208_case_next) (DB);	
			M_REG_flt=fixed_mem(code2);     	// code2 (f8-L,f9-R)
			f9=float_mem(M_REG_flt,I_REG_flt_trm_lktb); 
D8208_case_1:													// remote disable, vol
			M_REG_flt=fixed_mem(code1);     	// code1 (f8-L,f9-R)
			f8=float_mem(M_REG_flt,I_REG_flt_vol_lktb); 
			jump (PC, D8208_case_next) (DB);	
			M_REG_flt=fixed_mem(code2);     	// code2 (f8-L,f9-R)
			f9=float_mem(M_REG_flt,I_REG_flt_vol_lktb); 
D8208_case_2:													// remote enable, trim
			M_REG_flt=fixed_mem(code3);     	// code3 (f10-L,f11-R)
			f10=float_mem(M_REG_flt,I_REG_flt_trm_lktb); 
			jump (PC, D8208_case_0) (DB);					// goto -  make trim for internal pots
			M_REG_flt=fixed_mem(code4);     	// code4 (f10-L,f11-R)
			f11=float_mem(M_REG_flt,I_REG_flt_trm_lktb); 
D8208_case_3:													// remote enable, vol	
			M_REG_flt=fixed_mem(code3);     	// code3 (f10-L,f11-R)
			f10=float_mem(M_REG_flt,I_REG_flt_vol_lktb); 
			jump (PC, D8208_case_0) (DB);					// goto -  make trim for internal pots
			M_REG_flt=fixed_mem(code4);     	// code4 (f10-L,f11-R)
			f11=float_mem(M_REG_flt,I_REG_flt_vol_lktb); 
D8208_case_next:
			f8=f8*f10; 	f9=f9*f11; 
			f2=f2*f8, r4=fixed_mem(ji_input);
			btst r4 by D8208_JMP_CNTRL_STEREO_MONO;   				//test stereo-mono control
            if not sz f9=pass f8;
		 	f3=f3*f9;										    	// level control Right CH2

// --------------------- FIXING SAMPLES AND STORE--------------------------------------------------- 
D8208_sp_end:
            RTS (DB), r2=fix f2;
			r3=fix f3,  fixed_mem(M_REG_fix_0,I_REG_fix_dout_CH2)=r2;
            			fixed_mem(M_REG_fix_1,I_REG_fix_dout_CH2)=r3;

.ENDSEG;

//****************************************************************************************************************/
//	-- D8206 -- D8206 -- D8206 -- D8206 -- D8206 -- D8206 -- D8206 -- D8206 -- D8206 -- D8206 -- D8206 -- D8206 -- 
//****************************************************************************************************************/
.SEGMENT/PM     seg_pmdf;        /* Declare variables in progr memory */
.VAR D8206_frq_lktb[256]="D8206_frq.dat";
.VAR D8206_vol_lktb[256]="D8206_vol.dat";
.ENDSEG;


.SEGMENT/PM     seg_pmco;        /* Programm Segment */
//-----------------------------------------------------------------------
init_D8206:
			I_REG_flt_D8206_vol_lktb=D8206_vol_lktb; 
			I_REG_flt_D8206_frq_lktb=D8206_frq_lktb; 
		   	RTS;
//-----------------------------------------------------------------------
jumpers_analize_D8206:

			r4=fixed_mem(ji_input_old);
			r5=fixed_mem(ji_input);     // r5 - ji_input
			comp(r4,r5);
			if eq RTS;
			fixed_mem(ji_input_old)=r5;

			f4=24000.0; f2=24000.0;//f2=22050.0;Sept 6 2005 make both 48k Bugs ??		
			btst r5 by D8206_JMP_48k_44k; 			if not sz f1=f2;
			btst r5 by D8206_JMP_AUD_VID;			if sz f1=f4;	// if AUD ref so make 24000.0 
			btst r5 by D8206_JMP_ML6431_LOCKED;		if sz f1=f4;	// if no LOCK to VID so make 24000.0 
	 		float_mem(tt_max_freq)=f1;

			r4=8; r2=4;				// r5 - jumpers
			btst r5 by D8206_JMP_24bit_20bit; 
            if not sz r4=r4+r2;
	 		fixed_mem(shift_left_num)=r4;	// shift_left_num

            r4=-8; r2=-4;			// r5 - jumpers
			btst r5 by D8206_JMP_24bit_20bit;       		// test 20 24 bit
            if not sz r4=r4+r2;
	 		fixed_mem(shift_right_num)=r4;	// shift_right_num

			//-----------------------------------------------------------------------------------------
			r0=r0-r0,r4=fixed_mem(ji_input);  // level control CHB, r4 - ji_input
			r4=fext	r4 by 0:3;
			r1=0x07; comp(r4,r1); if eq r0=r0+1;
			fixed_mem(D8206_variable_mode_CHB)=r0;

			I_REG_flt=tt_att_val; M_REG_flt=r4; 
			f0=float_mem(M_REG_flt,I_REG_flt);
			float_mem(tt_att_R)=f0;

            r0=r0-r0; btst r5 by D8206_JMP_CHB_FRQ;       					// test freq 
            if not sz r0=r0+1;
			I_REG_flt=tt_freq_val; M_REG_flt=r0; 
			f0=float_mem(M_REG_flt,I_REG_flt);
			float_mem(tt_freq_R)=f0;
			//-----------------------------------------------------------------------------------------
			r0=r0-r0, r4=fixed_mem(ji_input);  // level control CHA, r4 - ji_input
			r4=fext	r4 by 4:3;
			r1=0x07; comp(r4,r1); if eq r0=r0+1;
			fixed_mem(D8206_variable_mode_CHA)=r0;

			I_REG_flt=tt_att_val; M_REG_flt=r4; 
			f0=float_mem(M_REG_flt,I_REG_flt);
			float_mem(tt_att_L)=f0;

            r0=r0-r0; btst r5 by D8206_JMP_CHA_FRQ;       					// test freq 
            if not sz r0=r0+1;
			I_REG_flt=tt_freq_val; M_REG_flt=r0; 
			f0=float_mem(M_REG_flt,I_REG_flt);
			float_mem(tt_freq_L)=f0;

		 	RTS (DB), f0=f0-f0; 
			float_mem(tt_cnt_R)=f0; float_mem(tt_cnt_L)=f0;  //synphase channels

.ENDSEG;

//******************************************************************/
//                  TEST TONE GENERATION
//******************************************************************/

.SEGMENT/PM     seg_pmco;        /* Programm Segment */

//-----------------------------------------------------------------------
sample_proc_D8206:
			M_D8206_frq=fixed_mem(code2); M_D8206_vol=fixed_mem(code1); 

			r0=fixed_mem(D8206_variable_mode_CHB); r0=pass r0; if eq jump sp_stp_0 (DB);
		 	f3=float_mem(tt_cnt_R); float_mem(tt_cnt)=f3;  // RIGHT channel
			jump sp_stp_1 (DB);
   			f1=float_mem(M_D8206_frq,I_REG_flt_D8206_frq_lktb);  f2=float_mem(M_D8206_vol,I_REG_flt_D8206_vol_lktb); 
sp_stp_0:
			f1=float_mem(tt_freq_R); f2=float_mem(tt_att_R);
sp_stp_1:
			float_mem(tt_freq)=f1; float_mem(tt_att)=f2; 
   			CALL testtone_init;
   			CALL form_testtone_sampl;
            f1=float_mem(formed_tone_sampl); 
            r1=fix f1, f0=float_mem(tt_cnt);
			float_mem(tt_cnt_R)=f0; // save cnt for next cycle
			fixed_mem(M_REG_fix_1,I_REG_fix_dout_CH1)=r1; fixed_mem(M_REG_fix_1,I_REG_fix_dout_CH2)=r1;

			r0=fixed_mem(D8206_variable_mode_CHA); r0=pass r0; if eq jump sp_stp_2 (DB);
		  	f0=float_mem(tt_cnt_L); float_mem(tt_cnt)=f0; // Left channel
			jump sp_stp_3 (DB);
			f1=float_mem(M_D8206_frq,I_REG_flt_D8206_frq_lktb); f2=float_mem(M_D8206_vol,I_REG_flt_D8206_vol_lktb);
sp_stp_2:
			f1=float_mem(tt_freq_L); f2=float_mem(tt_att_L);
sp_stp_3:
			float_mem(tt_freq)=f1;  float_mem(tt_att)=f2;
   			CALL testtone_init;
            CALL form_testtone_sampl;
            f1=float_mem(formed_tone_sampl); 
            r1=fix f1, f0=float_mem(tt_cnt); 	
			float_mem(tt_cnt_L)=f0; // save cnt for next cycle
			fixed_mem(M_REG_fix_0,I_REG_fix_dout_CH1)=r1; fixed_mem(M_REG_fix_0,I_REG_fix_dout_CH2)=r1;

sp_stp_4:
			r0=r0-r0,	r5=fixed_mem(ji_input); 		// test silence jumpers
			btst r5 by D8206_JMP_CH2_SILENCE;       					// CH2
            if sz jump gtt_1;
		 	fixed_mem(M_REG_fix_0,I_REG_fix_dout_CH2)  =r0;
			fixed_mem(M_REG_fix_1,I_REG_fix_dout_CH2)  =r0;
gtt_1:
			btst r5 by D8206_JMP_CH1_SILENCE;       					// CH1
            if sz jump gtt_2;
		 	fixed_mem(M_REG_fix_0,I_REG_fix_dout_CH1)  =r0;
			fixed_mem(M_REG_fix_1,I_REG_fix_dout_CH1)  =r0;
gtt_2:

			RTS (DB);
            r0=0; fixed_mem(sampl_gn)=r0;
			

			
.ENDSEG;


/***************************************************************************************************************************************/
/********************************* TEST TONE GENERATOR *********************************************************************************/
/***************************************************************************************************************************************/

//#define ALT_R_ON  BIT SET MODE1 0x04f8 /*Set altern. R and Ind. regs */
//#define ALT_R_OFF BIT CLR MODE1 0x04f8 /*Set altern. R and Ind. regs */

/******************************************************************/
.SEGMENT/PM     seg_pmdf;        /* Declare variables in 48 bit data memory */

#define INDREG I8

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

testtone_init:
			// input: tt_freq, tt_max_freq, tt_att
			// output: arg, delta_arg, att

   			f7=float_mem(tt_freq);	
            f12=float_mem(tt_max_freq);
            call _float_divide;    // f7/f12=f7 (f0-altered)
            float_mem(arg)=f7;                 //arg=freq/max_freq
            
            r12=0x7fffffff;
            f12=float r12, f7=float_mem(tt_att);
            f7=f7*f12, f12=float_mem(tt_freq);   
            float_mem(att)=f7;	// att = 0x7fffffff * tt_att
            f7=float_mem(tt_max_freq);
            call _float_divide;    // f7/f12=f7 (f0-altered)
            f0=float_mem(const_2);  //2.0; 
            RTS (DB);
			f7=f7*f0;              //  f7*2.0
            float_mem(delta_arg)=f7;


form_testtone_sampl:
			// input: tt_cnt, arg, delta_arg, att
			// output: tt_cnt, formed_tone_sampl

            f5=float_mem(tt_cnt);
            f1=float_mem(const_1);  		//1.0 - step
            f5=f1+f5,f8=float_mem(arg);     // c=c+1
			f8=f8*f5, f1=float_mem(const_2);  //2.0; 
            comp(f8,f1);
            if LT jump ftt_1 (DB);
            f1=float_mem(pi);
            f1=f1*f8;    //f8=c*freq/max_freq

            f0=float_mem(delta_arg); // make correction of tt_cnt
            f5=f5-f0;
ftt_1:
            float_mem(tt_cnt)=f5;
            call _sinf; 		// input- f1; output-f0;

	        f2=float_mem(att);
            RTS (DB);
            f0=f0*f2; float_mem(formed_tone_sampl)=f0;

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

/******************************************************************/
_cosf:
//            ALT_R_ON;
            JUMP (PC, reg_save) (DB);
            R0=R0-R0;          /*Clear flag*/
            INDREG=sine_data;

_sinf:  //    ALT_R_ON;
            F0=1.0;                 /*Set flag*/
            R12=R12-R12;       /*Used later after modulo*/

reg_save:   //F1=float_mem(sine_in);

            F0=PASS F0;       /*Read input value*/
//            F0=PASS F0, R5=MODE1;       /*Read input value*/

            F7=1.0;                 /*Sign flag is set to 1*/

            IF NE JUMP (PC, ___sin_path) (DB); /*Sine requested*/
//            BIT CLR MODE1 65536;            /*Set to 40-bit mode*/
            F8=ABS F1;              /*Use absolute value of input*/

            F2=1.57079632679489661923;  /* and add PI/2*/
            JUMP (PC, compute_modulo) (DB); /*Follow sin code from here!*/
            F4=F8+F2, F2=float_mem(INDREG,1);
            F12=0.5;                /*Used later after modulo for cos*/

___sin_path:    INDREG=sine_data;
            F8=ABS F1, F2=float_mem(INDREG,1);
            F1=PASS F1, F4=F8;
            IF LT F7=-F7;           /*If input was negative, invert sign*/

compute_modulo: F4=F4*F2;               /*Compute fp modulo value*/
            R2=FIX F4;          /*Round nearest fractional portion*/
            BTST R2 BY 0;           /*Test for odd number*/
            IF not sz F7=-F7;       /*Invert sign if odd modulo*/
            F4=FLOAT R2;            /*Return to fp*/
            F4=F4-F12, F2=float_mem(INDREG,1); /*Add cos adjust if necessary, F3=XN*/

compute_f:  F12=F2*F4, F2=float_mem(INDREG,1); /*Compute XN*C1*/
            F2=F2*F4, F12=F8-F12;       /*Compute |X|-XN*C1, and XN*C2*/
            F8=F12-F2, F4=float_mem(INDREG,1); /*Compute f=(|X|-XN*C1)-XN*C2*/
            F12=ABS F8;         /*Need magnitude for test*/
            F4=F12-F4, F12=F8;      /*Check for sin(x)=x*/
            IF LT JUMP (PC, compute_sign); /*Return with result in F1*/

compute_R:  F12=F12*F12, F4=float_mem(INDREG,1);
            LCNTR=6, DO compute_poly UNTIL LCE;
            F4=F12*F4, F2=float_mem(INDREG,1); /*Compute sum*g*/
compute_poly:       F4=F2+F4;           /*Compute sum=sum+next r*/
            F4=F12*F4;          /*Final multiply by g*/
            F4=F4*F8;           /*Compute f*R*/
            F12=F4+F8;          /*Compute Result=f+f*R*/

compute_sign:
			RTS (DB);   
			F0=F12*F7;     //Restore sign of result
			F0=RND F0; 		

/*
compute_sign:   F0=F12*F7;     //Restore sign of result

restore_state:  F0=RND F0; // F0=RND F0, MODE1=R5;
            //float_mem(sine_out)=F0;
            RTS;
*/
.ENDSEG;


