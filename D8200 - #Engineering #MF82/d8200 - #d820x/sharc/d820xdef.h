#define		D8205
#define		D8206
//#define		D8208

.PRECISION=40;
.ROUND_NEAREST;

#define float_mem pm			// assign memory for float data
// #define INDREG I8   // used in testtone

#define I_REG_flt_regs	 	I9	// index register for regs
#define I_REG_PC 			I10	// index register for PC jumps
#define I_REG_flt 			I11	// general index register
#define I_REG_flt_trm_lktb	I12	// index register for lookup tables
#define I_REG_flt_vol_lktb	I13	// index register for lookup tables

#define I_REG_flt_D8206_frq_lktb	I14	// index register for lookup tables
#define I_REG_flt_D8206_vol_lktb	I15	// index register for lookup tables

#define M_REG_flt 			M8	// modif register for float mem
#define M_REG_PC 			M10	// modif register for PC jumps
#define M_D8206_frq			M11
#define M_D8206_vol			M12

#define fixed_mem dm	// assign memory for fixed data
#define I_REG_fix_din_CH1 	I0		// index register for input data buffer
#define I_REG_fix_din_CH2 	I1		// index register for input data buffer
#define I_REG_fix_dout_CH1 	I2		// index register for input data buffer
#define I_REG_fix_dout_CH2 	I3		// index register for input data buffer

#define I_REG_fix_DMA_din 	I4	// index register for input data DMA buffer
#define I_REG_fix_DMA_dout 	I5	// index register for output data DMA buffer
#define I_REG_fix_regs	 	I6		// index register for flags and others regs

//#define I_REG_fix I7			// index register for fixed mem
//#define M_REG_fix M7			// modif register for fixed mem

#define M_REG_fix_0 M0	// modif register for fixed mem
#define M_REG_fix_1 M1	// modif register for fixed mem
#define M_REG_fix_2 M2	// modif register for fixed mem
#define M_REG_fix_3 M3	// modif register for fixed mem
#define M_REG_fix_4 M4	// modif register for fixed mem
#define M_REG_fix_5 M5	// modif register for fixed mem
#define M_REG_fix_6 M6	// modif register for fixed mem


//#define SWAP_SPORTS 	// swap SPORTs assign

#ifndef SWAP_SPORTS
#define SPORT0_STCTL       STCTL0
#define SPORT0_SRCTL       SRCTL0
#define SPORT0_TX          TX0
#define SPORT0_RX          RX0
#define SPORT0_TDIV        TDIV0
#define SPORT0_RDIV        RDIV0
#define SPORT0_MTCS        MTCS0
#define SPORT0_MRCS        MRCS0
#define SPORT0_MTCCS       MTCCS0
#define SPORT0_MRCCS       MRCCS0
#define SPORT0_SPTxI       SPT0I
#define SPORT0_SPRxI       SPR0I
#define SPORT0_DMA_IIxT    II2
#define SPORT0_DMA_IMxT    IM2
#define SPORT0_DMA_CxT     C2
#define SPORT0_DMA_CPxT    CP2
#define SPORT0_DMA_GPxT    GP2
#define SPORT0_DMA_DBxT    DB2
#define SPORT0_DMA_DAxT    DA2
#define SPORT0_DMA_IIxR    II0
#define SPORT0_DMA_IMxR    IM0
#define SPORT0_DMA_CxR     C0
#define SPORT0_DMA_CPxR    CP0
#define SPORT0_DMA_GPxR    GP0
#define SPORT0_DMA_DBxR    DB0
#define SPORT0_DMA_DAxR    DA0
#else
#define SPORT0_STCTL       STCTL1
#define SPORT0_SRCTL       SRCTL1
#define SPORT0_TX          TX1
#define SPORT0_RX          RX1
#define SPORT0_TDIV        TDIV1
#define SPORT0_RDIV        RDIV1
#define SPORT0_MTCS        MTCS1
#define SPORT0_MRCS        MRCS1
#define SPORT0_MTCCS       MTCCS1
#define SPORT0_MRCCS       MRCCS1
#define SPORT0_SPTxI       SPT1I
#define SPORT0_SPRxI       SPR1I
#define SPORT0_DMA_IIxT    II3
#define SPORT0_DMA_IMxT    IM3
#define SPORT0_DMA_CxT     C3
#define SPORT0_DMA_CPxT    CP3
#define SPORT0_DMA_GPxT    GP3
#define SPORT0_DMA_DBxT    DB3
#define SPORT0_DMA_DAxT    DA3
#define SPORT0_DMA_IIxR    II1
#define SPORT0_DMA_IMxR    IM1
#define SPORT0_DMA_CxR     C1
#define SPORT0_DMA_CPxR    CP1
#define SPORT0_DMA_GPxR    GP1
#define SPORT0_DMA_DBxR    DB1
#define SPORT0_DMA_DAxR    DA1
#endif

#ifndef SWAP_SPORTS
#define SPORT1_STCTL       STCTL1
#define SPORT1_SRCTL       SRCTL1
#define SPORT1_TX          TX1
#define SPORT1_RX          RX1
#define SPORT1_TDIV        TDIV1
#define SPORT1_RDIV        RDIV1
#define SPORT1_MTCS        MTCS1
#define SPORT1_MRCS        MRCS1
#define SPORT1_MTCCS       MTCCS1
#define SPORT1_MRCCS       MRCCS1
#define SPORT1_SPTxI       SPT1I
#define SPORT1_SPRxI       SPR1I
#define SPORT1_DMA_IIxT    II3
#define SPORT1_DMA_IMxT    IM3
#define SPORT1_DMA_CxT     C3
#define SPORT1_DMA_CPxT    CP3
#define SPORT1_DMA_GPxT    GP3
#define SPORT1_DMA_DBxT    DB3
#define SPORT1_DMA_DAxT    DA3
#define SPORT1_DMA_IIxR    II1
#define SPORT1_DMA_IMxR    IM1
#define SPORT1_DMA_CxR     C1
#define SPORT1_DMA_CPxR    CP1
#define SPORT1_DMA_GPxR    GP1
#define SPORT1_DMA_DBxR    DB1
#define SPORT1_DMA_DAxR    DA1
#else
#define SPORT1_STCTL       STCTL0
#define SPORT1_SRCTL       SRCTL0
#define SPORT1_TX          TX0
#define SPORT1_RX          RX0
#define SPORT1_TDIV        TDIV0
#define SPORT1_RDIV        RDIV0
#define SPORT1_MTCS        MTCS0
#define SPORT1_MRCS        MRCS0
#define SPORT1_MTCCS       MTCCS0
#define SPORT1_MRCCS       MRCCS0
#define SPORT1_SPTxI       SPT0I
#define SPORT1_SPRxI       SPR0I
#define SPORT1_DMA_IIxT    II2
#define SPORT1_DMA_IMxT    IM2
#define SPORT1_DMA_CxT     C2
#define SPORT1_DMA_CPxT    CP2
#define SPORT1_DMA_GPxT    GP2
#define SPORT1_DMA_DBxT    DB2
#define SPORT1_DMA_DAxT    DA2
#define SPORT1_DMA_IIxR    II0
#define SPORT1_DMA_IMxR    IM0
#define SPORT1_DMA_CxR     C0
#define SPORT1_DMA_CPxR    CP0
#define SPORT1_DMA_GPxR    GP0
#define SPORT1_DMA_DBxR    DB0
#define SPORT1_DMA_DAxR    DA0
#endif



#define CP_PCI 0x20000          /* Program-Controlled Interrupts bit */
#define CP_MAF 0x1ffff          /* Valid memory address field bits   */
#define II_OFFSET 8
#define IM_OFFSET 7
#define C_OFFSET  6
#define CP_OFFSET 5

#define CALC_MODE UUI

// mode_flags bits
#define FLG_IN_0      3
#define FLG_IN_1      2
#define FLG_IN_2      1
#define FLG_IN_3      0


// bits of ji_input register

//-------------	D8208 ----------------------------------
#define		D8208_JMP_CH2_LOCKED				14
#define		D8208_JMP_AUD_TESTTONE				11
#define		D8208_JMP_TESTTONE_20dB_18dB		10
#define		D8208_JMP_CNTRL_STEREO_MONO			9
#define		D8208_JMP_24bit_20bit				7
#define		D8208_JMP_TRIM_VOLUME				6
#define		D8208_JMP_AUD_STEREO_MONO_CH2		5
#define		D8208_JMP_INVERT_RIGHT_CHANNEL		4
//-------------	D8206 ----------------------------------
#define		D8206_JMP_CH1_LOCKED				15
#define		D8206_JMP_CH2_LOCKED				14
#define		D8206_JMP_ML6431_LOCKED				13
#define		D8206_JMP_48k_44k					12
#define		D8206_JMP_24bit_20bit				11
#define		D8206_JMP_AUD_VID					10
#define		D8206_JMP_CH1_SILENCE				9
#define		D8206_JMP_CH2_SILENCE				8
#define		D8206_JMP_CHA_FRQ					7
#define		D8206_JMP_CHB_FRQ					3

//-------------	D8205 ----------------------------------
#define		D8205_JMP_CH1_LOCKED				15
#define		D8205_JMP_CH2_LOCKED				14
#define		D8205_JMP_TRIM_VOLUME			12
#define		D8205_JMP_CNTRL_STEREO_MONO		9
#define		D8205_JMP_24bit_20bit				7
#define		D8205_JMP_AUD_STEREO_MONO_CH1		6
#define		D8205_JMP_AUD_STEREO_MONO_CH2		5
#define		D8205_JMP_TESTTONE_20dB_18dB		4


.GLOBAL     start;

.SEGMENT/DM     seg_dmda;        /* Declare variables in data memory */

.VAR SPORT0_DMA_tx_buf[8]=0,0,0,0,0,0,0,0;
.VAR SPORT0_DMA_rx_buf[8]=0,0,0,0,0,0,0,0;
.VAR SPORT1_DMA_tx_buf[8]=0,0,0,0,0,0,0,0;
.VAR SPORT1_DMA_rx_buf[8]=0,0,0,0,0,0,0,0;

#define	DMA_tx_word_0				0,I_REG_fix_DMA_dout
#define	DMA_tx_word_1				1,I_REG_fix_DMA_dout
#define	DMA_tx_word_2				2,I_REG_fix_DMA_dout
#define	DMA_tx_word_3				3,I_REG_fix_DMA_dout
#define	DMA_tx_delay_word_0			4,I_REG_fix_DMA_dout
#define	DMA_tx_delay_word_1			5,I_REG_fix_DMA_dout
#define	DMA_tx_delay_word_2			6,I_REG_fix_DMA_dout
#define	DMA_tx_delay_word_3			7,I_REG_fix_DMA_dout

#define	DMA_rx_word_0				0,I_REG_fix_DMA_din
#define	DMA_rx_word_1				1,I_REG_fix_DMA_din
#define	DMA_rx_word_2				2,I_REG_fix_DMA_din
#define	DMA_rx_word_3				3,I_REG_fix_DMA_din
#define	DMA_rx_delay_word_0			4,I_REG_fix_DMA_din
#define	DMA_rx_delay_word_1			5,I_REG_fix_DMA_din
#define	DMA_rx_delay_word_2			6,I_REG_fix_DMA_din
#define	DMA_rx_delay_word_3			7,I_REG_fix_DMA_din


.VAR SPORT0_rx_tcb[9] = 0, 0, 0, 0, 0, 0, 4, 1, 0;      /* receive tcb */
.VAR SPORT0_tx_tcb[9] = 0, 0, 0, 0, 0, 0, 4, 1, 0;      /* transmit tcb */

.VAR SPORT1_rx_tcb[9] = 0, 0, 0, 0, 0, 0, 4, 1, 0;      /* receive tcb */
.VAR SPORT1_tx_tcb[9] = 0, 0, 0, 0, 0, 0, 4, 1, 0;      /* transmit tcb */

.VAR rx_buf_CH1[2];
.VAR tx_buf_CH1[2];

.VAR rx_buf_CH2[2];
.VAR tx_buf_CH2[2];

.VAR rx_buf_silence[2]=0,0;


.VAR delay_cnt;
.VAR timeout;

.VAR regs[30]=	0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0;
#define	ji_input				0,I_REG_fix_regs
#define	ji_input_old			1,I_REG_fix_regs
#define	shift_left_num			2,I_REG_fix_regs
#define	shift_right_num			3,I_REG_fix_regs
#define	code1					4,I_REG_fix_regs
#define	code2					5,I_REG_fix_regs
#define	code3					6,I_REG_fix_regs
#define	code4					7,I_REG_fix_regs
#define	CH1_mono_flag			8,I_REG_fix_regs
#define	CH2_mono_flag			9,I_REG_fix_regs
#define	sampl_gn				10,I_REG_fix_regs
#define	received_FRAME_CODE		11,I_REG_fix_regs
#define	received_PRODUCT_NUMBER	12,I_REG_fix_regs
#define	CTRL_decod_stp			13,I_REG_fix_regs
#define	CTRL_decod_data1		14,I_REG_fix_regs
#define	CTRL_decod_data2		15,I_REG_fix_regs
#define	rx_buf_CTRL				16,I_REG_fix_regs
#define	rx_buf_CTRL_old			17,I_REG_fix_regs
#define	tx_buf_CTRL				18,I_REG_fix_regs
#define	D8206_variable_mode_CHA	19,I_REG_fix_regs
#define	D8206_variable_mode_CHB	20,I_REG_fix_regs
#define	temp					21,I_REG_fix_regs

.VAR ASTAT_R_save_sport0;
.VAR MODE1_R_save_sport0;
.VAR USTAT1_R_save_sport0;
.VAR USTAT2_R_save_sport0;
.VAR R0_R_save_sport0;
.VAR R1_R_save_sport0;
.VAR R4_R_save_sport0;

.VAR ASTAT_R_save_sport1;
.VAR MODE1_R_save_sport1;
.VAR USTAT1_R_save_sport1;
.VAR USTAT2_R_save_sport1;
.VAR R0_R_save_sport1;
.VAR R1_R_save_sport1;
.VAR R4_R_save_sport1;

//.VAR test_buf[50];
.ENDSEG;


.SEGMENT/PM     seg_pmdf;        /* Declare variables in 48 bit data memory */
// ************** TEST TONE **************************************/
.VAR 	tt_freq_val[2]=	1000.0, 
						400.0;		
#define	freq_1000	tt_freq_val
#define	freq_400	tt_freq_val+1
.VAR 	tt_att_val[8]=	1.0,						// 	 0 dB
						0.251188643150958,  		// -12 dB
						0.19952623149688796,  		// -14 dB
						0.158489319246,  			// -16 dB
						0.125892541179,  			// -18 dB
						0.1,  						// -20 dB
						0.001,  					// -60 dB
						0;
#define	att_0dB		tt_att_val
#define	att_12dB	tt_att_val+1
#define	att_14dB	tt_att_val+2
#define	att_16dB	tt_att_val+3
#define	att_18dB	tt_att_val+4
#define	att_20dB	tt_att_val+5
#define	att_60dB	tt_att_val+6
#define	att_INF_dB	tt_att_val+7

.VAR regs_flt[30]=	3.14159265358979323846,		// PI
					0.,							// tt_cnt
					0.,							// arg
					0.,							// delta_arg
					0.,		 					// att
					24000.0,					// tt_max_freq
					1000.,						// tt_freq
					1.0,						// tt_att
					0.,		  					// formed_tone_sample
					0.,							// tt_freq_L
					0.,							// tt_freq_R
					1.0,						// tt_att_L
					1.0,						// tt_att_R
					0.,							// tt_cnt_L
					0.,							// tt_cnt_R
					1.0,						// const value 1.0
					2.0,						// const value 2.0
					0,0,0,0,0,0,0,0,0,0,0,0,0;

#define	pi 			0,I_REG_flt_regs
#define	tt_cnt 		1,I_REG_flt_regs
#define	arg			2,I_REG_flt_regs
#define	delta_arg	3,I_REG_flt_regs
#define	att			4,I_REG_flt_regs
#define	tt_max_freq	5,I_REG_flt_regs
#define	tt_freq		6,I_REG_flt_regs
#define	tt_att		7,I_REG_flt_regs
#define	formed_tone_sampl	8,I_REG_flt_regs
		
#define	tt_freq_L	9,I_REG_flt_regs
#define	tt_freq_R	10,I_REG_flt_regs
#define	tt_att_L	11,I_REG_flt_regs
#define	tt_att_R	12,I_REG_flt_regs
#define	tt_cnt_L	13,I_REG_flt_regs
#define	tt_cnt_R	14,I_REG_flt_regs

#define	const_1		15,I_REG_flt_regs
#define	const_2		16,I_REG_flt_regs

.ENDSEG;




