;***************************************************************************************************************
;	Definitions
;***************************************************************************************************************

;#define D8207
;#define D8205
#define D8206
;#define D8208

;#define		TEST	; if defined LEDs indicate binary number of current mode

#define FRAME_CODE	0xE4

;***************************************************** D8205 ***************************************************
; This is digital audio 2 channel mixer with level control.
;---------------------------------------------------------------------------------------------------------------
; Used modes: 	on startup - f; both ch unlocked - 0;
; 		normal -   3->err->6; 4->err->5; 5->err->6; 6->err->5;
;--------------------------- LEDs ------------------------------------------------------------
; LED_0 - Lock to CH2 (First input)
; LED_1 - Lock to CH1 (Second input)
; LED_2 - Indicate that it is one of the Internal modes
; LED_3 - Errors
;---------------------------------------------------------------------------------------------------------------
#ifdef	D8205
;-------------------------- MODE1 register ----------
#define	CH1_8420_LOCKED	 	MODE1,7	; 1=locked
#define	CH2_8420_LOCKED	 	MODE1,6	; 1=locked
#define	ML6431_LOCKED	 	MODE1,5	; 1=locked
;			 	MODE1,4	; JMP_13: 	0=trim / 1=volume 	level control
;			 	MODE1,3	; JMP_1:	CLK1: 00=fs internal 48 kHz; 01=fs from CH1, CH2 with SRC;
;			 	MODE1,2	; JMP_2:	CLK0: 10=fs from CH2, CH1 with SRC; 11=independent CH1 & CH2 without SRC;
;				MODE1,1	; JMP_3:	CNTRL1: 0=stereo control (CH1,CH2-L,R) / mono control (CH1-L,CH2-R);
;			 	MODE1,0	; JMP_4: 	CNTRL0: 0=internal pots; / 1=remote;
;--------------------------- MODE2 register ----------
#define	W_24bit_20bit	 	MODE2,7	; JMP_5: 	0=24bit  / 1=20bit
;			 	MODE2,6	; JMP_6:	INPUT1: 0=stereo / 1=mono
;			 	MODE2,5	; JMP_7:	INPUT2: 0=stereo / 1=mono
;			 	MODE2,4	; JMP_8:	AUD_TESTTONE0: 0=testtone -20 dBFs	/ 1=testtone -18 dBFs
#define	OUT2_ROUTE1	 	MODE2,3	; JMP_9:  	00=input1 / 01=input2
#define	OUT2_ROUTE0	 	MODE2,2	; JMP_10: 	10=mixed  / 11=test_tone
#define	OUT1_ROUTE1	 	MODE2,1	; JMP_11: 	00=input1 / 01=input2
#define	OUT1_ROUTE0		MODE2,0	; JMP_12: 	10=mixed  / 11=test_tone
;JMP_14:   Choose output for JACK: 0=CH1 / 1=CH2 

;--------------------------- MODE_XOR2 register ----------
#define	W_24bit_20bit_XOR 	MODE_XOR2,7
#define	OUT1_ROUTE1_XOR	 	MODE_XOR2,3
#define	OUT1_ROUTE0_XOR	 	MODE_XOR2,2
#define	OUT2_ROUTE1_XOR	 	MODE_XOR2,1
#define	OUT2_ROUTE0_XOR		MODE_XOR2,0

#define	AUD_OUTPUT_ROUTE	B'010100000'	;OUT1=CS8420 #1, OUT2=CS8420 #2, OUT3=CNT1 frame
#define	PRODUCT_NUMBER		0x05		
#define	REMOTE_CONTROL_EXIST
#define	SHARC_EXIST
#define	TWO_C8420_ONBOARD_EXIST
#endif

;******************************************** D8208 ************************************************************
; This is digital audio one channel level control.
;---------------------------------------------------------------------------------------------------------------
; Used modes: 	on startup - f; ch2 unlocked - 0;
;  		normal - 6;
;--------------------------- LEDs ------------------------------------------------------------
; LED_0 - Lock to CH2 (First input)
; LED_1 - 
; LED_2 - Indicate that it is one of the Internal modes
; LED_3 - Errors
;---------------------------------------------------------------------------------------------------------------
#ifdef	D8208
;------------- MODE1 register ----------
#define	CH1_8420_LOCKED	 	MODE1,7	; 1=locked
#define	CH2_8420_LOCKED	 	MODE1,6	; 1=locked
#define	ML6431_LOCKED	 	MODE1,5	; 1=locked
;			 	MODE1,4	; JMP_13:	not in use
#define	AUD_TESTTONE	 	MODE1,3	; JMP_1:	0=AUDIO / 1=testtone 1 kHz,-20 dBFs
;			 	MODE1,2	; JMP_2:	AUD_TESTTONE0: 0=testtone -20 dBFs	/ 1=testtone -18 dBFs
;			 	MODE1,1	; JMP_3:	CNTRL1: 0=stereo control / mono control ;
;			 	MODE1,0	; JMP_4: 	CNTRL0: 0=internal pots; / 1=remote;
;------------- MODE2 register ----------
#define	W_24bit_20bit	 	MODE2,7	; JMP_5: 	0=24bit  / 1=20bit
;			 	MODE2,6	; JMP_6:	0=trim / 1=volume 	level control
;			 	MODE2,5	; JMP_7: 	INPUT: 0=stereo / 1=mono
;			 	MODE2,4	; JMP_8: 	INPUT: 0=normal / 1=invert R channel
;			 	MODE2,3	; JMP_9: 	not in use
;			 	MODE2,2	; JMP_10: 	not in use
;			 	MODE2,1	; JMP_11: 	not in use
;			 	MODE2,0	; JMP_12: 	not in use
;JMP_14:   Choose output for JACK: Should be=1 (CH2)  

;--------------------------- MODE_XOR1 register ----------
#define	AUD_TESTTONE_XOR	MODEXOR1,3
;--------------------------- MODE_XOR2 register ----------
#define	W_24bit_20bit_XOR 	MODE_XOR2,7

#define	AUD_OUTPUT_ROUTE	B'01110000'	; OUT1=CS8420 #2, OUT2=CS8420 #2, OUT3=CNT2 frame
#define	PRODUCT_NUMBER		0x08		
#define	REMOTE_CONTROL_EXIST
#define	SHARC_EXIST
#endif

;********************************************* D8207 ***********************************************************
; This is digital audio sample rate converter, lockable to AES Audio or Video.
;---------------------------------------------------------------------------------------------------------------
; Used modes: 	normal - a->c, b->c;
;--------------------------- LEDs ------------------------------------------------------------
; LED_0 - Lock to CH1 (Second input)
; LED_1 - SRC to Audio
; LED_2 - SRC to Video 
; LED_3 - Errors
;---------------------------------------------------------------------------------------------------------------
#ifdef	D8207
;------------- MODE1 register ----------
#define	CH1_8420_LOCKED		MODE1,7	; 1=locked
#define	CH2_8420_LOCKED		MODE1,6	; 1=locked
#define	ML6431_LOCKED		MODE1,5	; 1=locked
;			 	MODE1,4	; JMP_13: 	not in use
#define	W_24bit_20bit		MODE1,3	; JMP_1: 	0=24bit / 1=20bit
#define	DITH_OFF_ON	 	MODE1,2	; JMP_2: 	0=dither off / 1=dither on
#define	SRC_ON_OFF		MODE1,1	; JMP_3: 	0=SRC off / 1=SRC on
#define	VID_AUD			MODE1,0	; JMP_4: 	0=AUDIO ref/ 1=VIDEO ref
;------------- MODE2 register ----------
#define	FS_48K_44K	 	MODE2,7	; JMP_5: 	0=48kHz / 1=44.1kHz (for video only)
;			 	MODE2,6	; JMP_6: 	not in use
;			 	MODE2,5	; JMP_7: 	not in use
;			 	MODE2,4	; JMP_8: 	not in use
;			 	MODE2,3	; JMP_9: 	not in use
;			 	MODE2,2	; JMP_10: 	not in use
;			 	MODE2,1	; JMP_11: 	not in use
;			 	MODE2,0	; JMP_12: 	not in use
;JMP_14:   Choose output for JACK: Should be=0 (CH1)  

;-------------------------- MODE_XOR1 register ----------
#define	W_24bit_20bit_XOR 	MODE_XOR1,3
#define	DITH_OFF_ON_XOR	 	MODE_XOR1,2
#define	SRC_ON_OFF_XOR 		MODE_XOR1,1
#define	VID_AUD_XOR		MODE_XOR1,0	
;-------------------------- MODE_XOR2 register ----------
#define	FS_48K_44K_XOR	 	MODE_XOR2,7

#define	AUD_OUTPUT_ROUTE	B'00000000'	; OUT1=CS8420 #1, OUT2=CS8420 #1, OUT3=CNT1 frame
#define	PRODUCT_NUMBER		0x07		
#define	ML6431_EXIST
#define	TWO_C8420_ONBOARD_EXIST
#endif

;************************************************ D8206 ********************************************************
; This is digital audio test tone generator, lockable to AES Audio or Video.
; It has 2 outputs, which independently can be set to test tone signal or Audio silence.
; Test tone signal consist of independent Left and Right signals that can be vary in volume and frequency.
;---------------------------------------------------------------------------------------------------------------
; Used modes: 	on startup - f; 
;  		normal - 4->0, 7->0;
;--------------------------- LEDs ------------------------------------------------------------
; LED_0 - Lock to Internal
; LED_1 - Lock to AUD (CH2, First input)
; LED_2 - Locked to Video 
; LED_3 - Errors
;---------------------------------------------------------------------------------------------------------------
#ifdef	D8206
;------------- MODE1 register ----------
#define	CH1_8420_LOCKED	 	MODE1,7	; 1=locked
#define	CH2_8420_LOCKED	 	MODE1,6	; 1=locked
#define	ML6431_LOCKED	 	MODE1,5	; 1=locked
#define	FS_48K_44K	 	MODE1,4	; JMP_13: 	0=48kHz / 1=44.1kHz (for video only)
#define	W_24bit_20bit	 	MODE1,3	; JMP_1: 	0=24bit / 1=20/bit
#define	VID_AUD			MODE1,2	; JMP_2: 	0=AUDIO ref/ 1=VIDEO ref
;			 	MODE1,1	; JMP_3: 	MN OUTPUT: 0=Tone/ 1=Silence
;			 	MODE1,0	; JMP_4: 	REF OUTPUT: 0=Tone/ 1=Silence
;------------- MODE2 register ----------
;			 	MODE2,7	; JMP_5: 	CH A freq: 0=1 kHz/ 1=400 Hz
;			 	MODE2,6	; JMP_6: 	CH A: LVL2
;			 	MODE2,5	; JMP_7: 	CH A: LVL1
;			 	MODE2,4	; JMP_8: 	CH A: LVL0
;			 	MODE2,3	; JMP_9: 	CH B freq: 0=1 kHz/ 1=400 Hz
;			 	MODE2,2	; JMP_10: 	CH B: LVL2
;			 	MODE2,1	; JMP_11: 	CH B: LVL1
;			 	MODE2,0	; JMP_12: 	CH B: LVL0
;JMP_14:   Choose output for JACK: 0=CH1 / 1=CH2 

;-------------------------- MODE_XOR1 register ----------
#define	W_24bit_20bit_XOR 	MODE_XOR1,3
#define	VID_AUD_XOR		MODE_XOR1,2	
#define	FS_48K_44K_XOR		MODE_XOR1,4	

#define	AUD_OUTPUT_ROUTE	B'10100000'	; OUT1=CS8420 #1, OUT2=CS8420 #2, OUT3=CNT1 frame
#define	PRODUCT_NUMBER		0x06		
#define	SHARC_EXIST
#define	ML6431_EXIST
#define	TWO_C8420_ONBOARD_EXIST
#endif

;************* REAL MODE CONSTANTs **********************
REAL_MODE_0	equ	0x00	; fs for CNTs internal 48 kHz (PLLs are plugged to AES);
REAL_MODE_1	equ	0x01	; fs for CNTs internal 96 kHz (PLLs are plugged to AES);
REAL_MODE_2	equ	0x02	; fs for CNTs internal 32 kHz (PLLs are plugged to AES); 
REAL_MODE_3	equ	0x03	; D8205,8: fs for CNTs from CH1, CH2 with SRC, data across SHARC;
REAL_MODE_4	equ	0x04	; D8205,8: fs for CNTs from CH2, CH1 with SRC, data across SHARC; 
REAL_MODE_5	equ	0x05	; D8205,8: fs for CNTs from CH1, CH2 without SRC, data across SHARC;
REAL_MODE_6	equ	0x06	; D8205,8: fs for CNTs from CH2, CH1 without SRC, data across SHARC; 
REAL_MODE_7	equ	0x07	; D8206: video reference, data across SHARC;
REAL_MODE_8	equ	0x08	; independent 2 channels, data across SHARC; 
REAL_MODE_9	equ	0x09	; fs from CH1, CH2 with SRC, data from AESin to AESout;
REAL_MODE_a	equ	0x0a	; D8207: fs from CH2, CH1 with SRC, data from AESin to AESout;
REAL_MODE_b	equ	0x0b	; D8207: video reference, data from AESin to AESout;
REAL_MODE_c	equ	0x0c	; D8207: independent 2 channels, data from AESin to AESout;
REAL_MODE_d	equ	0x0d	; D8206: fs internal 48 kHz, CH2 & CH1 with SRC, data across SHARC;
REAL_MODE_e	equ	0x0e	; reserved
REAL_MODE_f	equ	0x0f	; D8205,8,6: internal 48 kHz. PLLs are plugged to Serial Port (not to AES). Startup mode.


;******** PORTB Constants ****************
#define		LED_1		PORTB,0
#define		LED_2		PORTB,1
#define		LED_3		PORTB,2
#define		ALTERA_A1	PORTB,3
#define		ALTERA_A0	PORTB,4
#define		ALTERA_CS	PORTB,5
#define		I2C_SCL		PORTB,6
#define		I2C_SDA		PORTB,7


;******** PORTC Constants ****************
#define		LED_0		PORTC,7
#define		RESET		PORTC,6
#define		SDO		PORTC,5
#define		SDI		PORTC,4
#define		SCK		PORTC,3
#define		CS_8420_CH1	PORTC,2
#define		CS_8420_CH2	PORTC,1
#define		CS_SHARC	PORTC,0

;******** PORTA Constants ****************
#define		TEST_PIN	PORTA,4


;******** Flag  *******************
#define		DEBOUNCE_ON		flag,0
#define		SHARC_IN_INIT		flag,1
#define		TESTTONE_CH1		flag,2
#define		TESTTONE_CH2		flag,3
#define		AES_ON_DELAY_CH1	flag,4
#define		AES_ON_DELAY_CH2	flag,5
#define		UNLOCKED_MODE		flag,6

;******** Flag1  *******************
#define		FLG_ERROR_CH1		flag1,0
#define		FLG_ERROR_CH2		flag1,1

;******** FLAG_I2C  *******************
#define		ERR_1			FLAG_I2C,0

;******** FLAG_AD  *******************
#define		AD_GO			FLAG_AD,0
#define		AD_GO_STEP1		FLAG_AD,1
#define		AD_GO_STEP2		FLAG_AD,2
#define		AD_INP_CH_STEP1		FLAG_AD,3
#define		AD_INP_CH_STEP2		FLAG_AD,4

;*****************************************
FRAMECODE	equ	0xe4	
ANAL_PIN1	equ	B'00001000'	; internal left channel for AtoD
ANAL_PIN2	equ	B'00000000'	; internal right channel for AtoD
ANAL_PIN3	equ	B'00010000'	; remote left channel for AtoD
ANAL_PIN4	equ	B'00100000'	; remote right channel for AtoD

BCOUNT_NUM		equ	0x1f	; Preset debounce cnt 
HSTRZ_CNT_NUM1		equ	0x00	; Preset cnt1 for unlock hestrz mode
HSTRZ_CNT_NUM2		equ	0x01	; Preset cnt2 for unlock hestrz mode
AES_OUTPUT_CONTROL_NUM	equ	0x55	; Preset cnt for delay switch on AES outputs when mode changing
SHARC_TIMEOUT_NUM1	equ	0x00	; Preset cnt1 for SHARC timeout
SHARC_TIMEOUT_NUM2	equ	0x01	; Preset cnt2 for SHARC timeout


;---------------------------------------------------------------------------------------------------------------
; This MACROS realize switch op like in C
; Its automaticaly insert NOPs if table beging not in 256 boundary
;---------------------------------------------------------------------------------------------------------------
variable	table_length
variable	table_beg_offset
variable	delta=$

;	arg1=reg with switch parameter; arg2=label of table begining; arg3=table length 	
switch		macro	arg1,arg2,arg3
		table_length=arg3
		table_beg_offset=0x3		
		delta=0xff-low($)
		if	delta<(table_beg_offset+table_length)
			while 	delta>(table_beg_offset)
				nop
				delta-=1
			endw		
		endif
		movlw	high (arg2)	; load start address of code because op with PCL update PCLATH
		movwf	PCLATH
		movf	arg1,w
		andlw	table_length
		endm

;*************************************************************************************************************************
;	Registers in RAM (BANK0)
;*************************************************************************************************************************
		ORG 20H 	;BANK0 MEMORY 
	; General
AES_output_control_cnt_CH1	res	1
AES_output_control_cnt_CH2	res	1
FLAG			res	1	;Generic flag register
FLAG1			res	1	;Generic flag register
delay1			res	1	
delay2			res	1
jmp_mode		res	1	; storage of CLK mode (routing between cs8420s) that is setup by JMP
real_mode		res	1	; storage of CLK mode that is changing depending on LOCK states of  cs8420s
CH_sel			res	1	; select channel to WR or RD operation
TEMP			res     1	; Temporary storage
TEMP1			res     1	; Temporary storage
temp2			res	1	;dsb temp for v1.01
lock			res	1	;tc lock for v1.02

video_lock_counter	res	1
video_mode		res 	1

	; Debounce
bcount			res	1	;Debounce counter for pushbuttons
bounce_reg1		res	1	;Hold previous push button value for debouncing
bounce_reg2		res	1	;Hold previous push button value for debouncing
input_reg1		res	1
input_reg2		res	1
MODE1			res     1		; MODE 
MODE2			res     1		; MODE 
MODE_XOR1		res     1		; MODE XOR register show what bit in MODE was changed
MODE_XOR2		res     1		; MODE XOR register show what bit in MODE was changed
	; SPI
MAP	    		res     1             ; Memory Address Pointer
MASK			res	1
DATAI   		res     1             ; Stored data input register
DATAO   		res     1             ; Stored data output register

	; Channel status
chan_status_tmp_b_CH2	res	1
chan_status_stp		res	1

	; AtoD conversion, histerz
FLAG_AD			res	1	
AD_RES_REG		res	1
ANAL_INPUT		res	1

	; Link to SHARK
SHARC_timeout_cnt1	res	1
SHARC_timeout_cnt2	res	1
sharc_adr_xmit		res	1
sharc_data_xmit		res	1

	; I2C registers
FLAG_I2C		res	1	
DEV_ADDR   		res     1             ; Stored data output register
BIT_BUF  		res     1             ; Bit buffer
ERCODE  		res     1             ; Error code (to indicate bus status)
SLAVE   		res     1             ; Device address (1010xxx0)
TXBUF   		res     1             ; TX buffer
RXBUF   		res     1             ; RX buffer
COUNT   		res     1             ; Bit counter
	; ALTERA
TO_ALTERA0		res	1
TO_ALTERA1		res	1
TO_ALTERA2		res	1
TO_ALTERA3		res	1
FROM_ALTERA0		res	1
FROM_ALTERA1		res	1
FROM_ALTERA2		res	1
FROM_ALTERA3		res	1

code1			res 	1
code2			res 	1
code3			res 	1
code4			res 	1

CH1_8420reg1		res	1		; Miscellaneous Control 1 (1)
CH1_8420reg2		res	1		; Miscellaneous Control 2 (2)
CH1_8420reg3		res	1		; Data Flow Control (3)
CH1_8420reg4		res	1		; Clock Flow Control (4)
CH1_8420reg5		res	1		; Serial Audio Input Port Data Format (5)
CH1_8420reg6		res	1		; Serial Audio Output Port Data Format (6)
CH1_8420reg9		res	1		; Interupt 1 Register Mask (9)
CH1_8420reg17		res	1		; Receive Error Mask (17)
CH1_8420reg18		res	1		; Channel Status Data Buffer Control (18)

CH2_8420reg1		res	1		; Miscellaneous Control 1 (1)
CH2_8420reg2		res	1		; Miscellaneous Control 2 (2)
CH2_8420reg3		res	1		; Data Flow Control (3)
CH2_8420reg4		res	1		; Clock Flow Control (4)
CH2_8420reg5		res	1		; Serial Audio Input Port Data Format (5)
CH2_8420reg6		res	1		; Serial Audio Output Port Data Format (6)
CH2_8420reg9		res	1		; Interupt 1 Register Mask (9)
CH2_8420reg17		res	1		; Receive Error Mask (17)
CH2_8420reg18		res	1		; Channel Status Data Buffer Control (18)

chan_status_fs		res	1
chan_status_b0_inp_CH1	res	1		; this regs storage the first 5 byte of each channel for
chan_status_b1_inp_CH1	res	1		; extract FS rate 
chan_status_b2_inp_CH1	res	1
chan_status_b3_inp_CH1	res	1
chan_status_b4_inp_CH1	res	1
chan_status_b0_inp_CH2	res	1
chan_status_b1_inp_CH2	res	1
chan_status_b2_inp_CH2	res	1
chan_status_b3_inp_CH2	res	1
chan_status_b4_inp_CH2	res	1


;*************************************************************************************************************************
;	Registers in RAM (BANK1)
;*************************************************************************************************************************
		ORG 0xA0 	;BANK1 MEMORY 
CHAN_STAT_BUF_BEG_CH1	equ	0xa0
chan_status_b0_CH1	res	1
chan_status_b1_CH1	res	1
chan_status_b2_CH1	res	1
chan_status_b3_CH1	res	1
chan_status_b4_CH1	res	1
chan_status_b5_CH1	res	1
chan_status_b6_CH1	res	1
chan_status_b7_CH1	res	1
chan_status_b8_CH1	res	1
chan_status_b9_CH1	res	1
chan_status_b10_CH1	res	1
chan_status_b11_CH1	res	1
chan_status_b12_CH1	res	1
chan_status_b13_CH1	res	1
chan_status_b14_CH1	res	1
chan_status_b15_CH1	res	1
chan_status_b16_CH1	res	1
chan_status_b17_CH1	res	1
chan_status_b18_CH1	res	1
chan_status_b19_CH1	res	1
chan_status_b20_CH1	res	1
chan_status_b21_CH1	res	1
chan_status_b22_CH1	res	1

CHAN_STAT_BUF_BEG_CH2	equ	0xb7
chan_status_b0_CH2	res	1
chan_status_b1_CH2	res	1
chan_status_b2_CH2	res	1
chan_status_b3_CH2	res	1
chan_status_b4_CH2	res	1
chan_status_b5_CH2	res	1
chan_status_b6_CH2	res	1
chan_status_b7_CH2	res	1
chan_status_b8_CH2	res	1
chan_status_b9_CH2	res	1
chan_status_b10_CH2	res	1
chan_status_b11_CH2	res	1
chan_status_b12_CH2	res	1
chan_status_b13_CH2	res	1
chan_status_b14_CH2	res	1
chan_status_b15_CH2	res	1
chan_status_b16_CH2	res	1
chan_status_b17_CH2	res	1
chan_status_b18_CH2	res	1
chan_status_b19_CH2	res	1
chan_status_b20_CH2	res	1
chan_status_b21_CH2	res	1
chan_status_b22_CH2	res	1


code1_avr1		res 	1
code1_avr2		res 	1
code1_avr3		res 	1
code1_avr4		res 	1
code1_hst_storage	res 	1
code1_hst_cnt1		res 	1
code1_hst_cnt2		res 	1
code1_hst_flg		res 	1
code2_avr1		res 	1
code2_avr2		res 	1
code2_avr3		res 	1
code2_avr4		res 	1
code2_hst_storage	res 	1
code2_hst_cnt1		res 	1
code2_hst_cnt2		res 	1
code2_hst_flg		res 	1
code3_avr1		res 	1
code3_avr2		res 	1
code3_avr3		res 	1
code3_avr4		res 	1
code3_hst_storage	res 	1
code3_hst_cnt1		res 	1
code3_hst_cnt2		res 	1
code3_hst_flg		res 	1
code4_avr1		res 	1
code4_avr2		res 	1
code4_avr3		res 	1
code4_avr4		res 	1
code4_hst_storage	res 	1
code4_hst_cnt1		res 	1
code4_hst_cnt2		res 	1
code4_hst_flg		res 	1

avrg_1			res	1
avrg_2			res	1
avrg_3			res	1
avrg_4			res	1
avrg_carry		res	1
avrg_code		res	1

hstrz_code		res	1
hstrz_storage		res	1
hstrz_cnt1		res	1
hstrz_cnt2		res	1
hstrz_flg		res	1

cmp_arg1		res	1
cmp_arg2		res	1
cmp_thrsh		res	1
cmp_ret			res	1
cmp_dif			res	1

temp1_in_bank1		res	1
temp2_in_bank1		res	1
