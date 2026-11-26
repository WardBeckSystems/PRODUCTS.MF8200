;**********************************************************************
;                                                                     *
;    Filename:      D8205.asm                                         *
;    Date:          October 6, 1999                                   *
;    File Version:  1.00                                              *
;                                                                     *
;    Author:        Slava Lee                                         *
;    Company:       WBS                                               *
;                                                                     *
;**********************************************************************
;                                                                     *
;    Notes:         Software to support D8205  			      *
;                   (DSP Volume control with Sample rate converter)   *
;**********************************************************************

	list	p=16C73A
	#include "P16C73A.INC"

    __CONFIG   _CP_OFF & _WDT_ON & _BODEN_ON & _PWRTE_ON & _HS_OSC

; '__CONFIG' directive is used to embed configuration data within .asm file.
; The lables following the directive are located in the respective .inc file.
; See respective data sheet for additional information on configuration word.


;******** PORTA Constants ****************
RIGHT_LEVEL	equ	0
LEFT_LEVEL	equ	1
RMT_RIGHT_LEVEL	equ	5
RMT_LEFT_LEVEL	equ	2

;******** PORTB Constants ****************
LED_REF_LOCK	equ	0
LED_PROC	equ	1
LED_ERROR	equ	2
JMP_20_24	equ	7
JMP_DITHER	equ	6
JMP_REMOTE	equ	5
JMP_TRIM_VOL	equ	4
JMP_TEST_TONE	equ	3



;******* MODE register *********************************************************
MODE_20_24    	EQU     7               ; Mode 0=20\1=24 bit audio data	
MODE_DITHER   	EQU     6               ; Mode 0=DITHER on\1=DITHER off		
MODE_REMOTE    	EQU     5               ; Mode 0=Remote control on			
MODE_TRIM_VOL  	EQU     4               ; Mode 0=TRIM\ 1=VOLUME
MODE_TEST_TONE 	EQU     3               ; Mode 0=TEST TONE on

SHR_err_LED_on 	EQU     1               ; 
;SHR_proc_LED_on EQU     0               ; 

;******** PORTC Constants ****************
LED_AUDIO_LOCK	equ	7
RESET		equ	6
SDO		equ	5
SDI		equ	4
SCK		equ	3
CS_8420MN	equ	2
CS_8420REF	equ	1
CS_SHARC	equ	0

;******** Flag  *******************
ad_go		equ	0
ad_go_step1	equ	1
ad_go_step2	equ	2
ad_RL_channel	equ	3
REF_LOCK_YES	equ	4
MN_LOCK_YES	equ	5
debounce_on	equ	6
AUX_MODE	equ	7

;******** Flag1  *******************
INTERNAL_BYPASS	equ	0
LED_FLASH_TGL	equ	1
RED_ERR_ON 	equ	2
HSTRZ_LOCKED	equ	3
MN_DE_YES	EQU	4
REF_DE_YES	EQU	5
AES_OUT_OFF	EQU	6
AES_OFF_IS_GN	EQU	7

;******** Flag2  *******************
SHARC_IN_TESTTONE	equ	0
SHARC_NO_ACCESS		equ	1
SHARC_IN_INIT		equ	2
TESTTONE_AUX_MODE	equ	3

;******** CODE_STATUS2 *******************
;20_24    	EQU     7               ; Mode 0=20\1=24 bit audio data	
;DITHER   	EQU     6               ; Mode 0=DITHER on\1=DITHER off		
;REMOTE   	EQU     5               ; Mode 0=Remote control on			
;TRIM_VOL 	EQU     4               ; Mode 0=TRIM\ 1=VOLUME
;TEST_TONE 	EQU     3               ; Mode 0=TEST TOMNE on
resynhron_SHARC	equ	0

;*****************************************
FRAMECODE	equ	0xe4	
TESTTONECODE	equ	0xe8	

SHRC_ACCESS_NUM	equ	0xff	; Preset  cnt 
BCOUNT_NUM	equ	0x1f	; Preset debounce cnt 
HSTRZ_CNT_NUM	equ	0x0f	; Preset cnt for unlock hestrz mode
AES_OFF_CNT_NUM	equ	0x5f	; Preset cnt for AES off mode
LED_FL_DELAY 	EQU     0x44

WHOLE_RESET		org	0
		call 	init
		goto	main
	
		ORG 	4h
;**********************************************************
interupt	RETFIE

;**********************************
init		clrwdt

		BSF	STATUS,5	; set bank 1
		bcf 	ADCON1,PCFG2	; RA0 = A 	RA1 = A
		bcf 	ADCON1,PCFG1	; RA2 = A 	RA5 = A
		bcf	ADCON1,PCFG0	; RA3 = A ; ref
		movlw	0xff		; 
		movwf	TRISA		; set portA 
		movlw	0xf8		; 
		movwf	TRISB		; set portB 
		movlw	0x10		; SCK, SDO for serial port make output
		movwf	TRISC		; set portB 
		BCF	STATUS,5	; set bank 0

		bsf	PORTC,LED_AUDIO_LOCK
		bsf	PORTB,LED_ERROR
		bsf	PORTB,LED_REF_LOCK
		bsf	PORTB,LED_PROC

		CALL 	delay
		CALL 	delay
		CALL 	delay


		bsf	PORTB,LED_REF_LOCK	; TEST **********************************
		bcf	PORTC,RESET	; turn off all chips
		clrf 	PORTB


		bsf	PORTC,CS_8420MN
		bsf	PORTC,CS_8420REF
		bsf	PORTC,CS_SHARC
		clrf 	FLAG
		clrf 	FLAG1
		clrf 	FLAG2
		clrf 	avrg_R_1
		clrf 	avrg_R_2
		clrf 	avrg_R_3
		clrf 	avrg_R_4
		clrf 	avrg_L_1
		clrf 	avrg_L_2
		clrf 	avrg_L_3
		clrf 	avrg_L_4
		movlw	HSTRZ_CNT_NUM
		movwf	hstrz_cnt2	; preset HSTRZ CNT 2
		clrf	LED_flash_switch
		movlw	LED_FL_DELAY
		movwf	LED_flash_cnt


		CALL 	big_delay

		movf	PORTB,w		; read Jumpers and set up MODE
		andlw 	0xf8
		movwf	MODE
		bsf	MODE, MODE_TEST_TONE	;0=TEST_TONE, 1=REGULAR Always start from regular

		movf	CODE_STATUS2,w	; fill high 5 bit of CODE_STATUS2 by JMP states
		andlw	0x07
		iorwf	MODE,w
		movwf	CODE_STATUS2

		bsf	FLAG2, SHARC_IN_INIT
		CALL 	set_wait_SHRC_rdy


		bsf	PORTC,RESET	; turn on all chips

		bsf	SSPCON,SSPEN	; serial port enable
		bsf	SSPCON,CKP	; clock polarity of SSP

		CALL 	delay
		CALL 	delay
		CALL 	delay

		bsf	PORTB,LED_PROC
		movlw	0x00		; TEST SSP by dummy byte
		movwf 	SSPBUF		;
		call	SSP_RDY_WAIT	; wait until SSP start working
		movlw	0x00		; TEST SSP by dummy byte
		movwf 	SSPBUF		;
		call	SSP_RDY_WAIT	; wait until SSP start working
		movlw	0x00		; TEST SSP by dummy byte
		movwf 	SSPBUF		;
		call	SSP_RDY_WAIT	; wait until SSP start working
		movlw	0x00		; TEST SSP by dummy byte
		movwf 	SSPBUF		;
		call	SSP_RDY_WAIT	; wait until SSP start working

		CALL 	preset_chips
		CALL 	shut_off_AES_output

		btfsc	MODE, MODE_20_24	;0=20bit , 1=24bit
		CALL	set_main8420_24bit
		btfss	MODE, MODE_20_24
		CALL	set_main8420_20bit

		btfsc	MODE, MODE_REMOTE	
		call	remote_off
		btfss	MODE, MODE_REMOTE	
		call	remote_on

		btfsc	MODE, MODE_DITHER	;0=dither_on ,1=dither_off 
		CALL	set_main8420_dither_off
		btfss	MODE, MODE_DITHER
		CALL	set_main8420_dither_on

		bcf	PORTB,LED_PROC

		clrwdt
		movlw	0x02
		movwf	init_rtn_cnt2
		movlw	0xff
		movwf	init_rtn_cnt1

		return


;--------------------------------------- BIG DELAY --------------------------------
big_delay
		movlw	0x05
		movwf	big_delay_cnt
init_delay		
		clrwdt
		CALL 	delay
		decfsz	big_delay_cnt,f
		goto 	init_delay


		movlw	0xff
		movwf	big_delay_cnt
init_delay1		
		clrwdt
		CALL 	delay
		decfsz	big_delay_cnt,f
		goto 	init_delay1

		movlw	0xff
		movwf	big_delay_cnt
init_delay2		
		clrwdt
		CALL 	delay
		decfsz	big_delay_cnt,f
		goto 	init_delay2

		movlw	0xff
		movwf	big_delay_cnt
init_delay3		
		clrwdt
		CALL 	delay
		decfsz	big_delay_cnt,f
		goto 	init_delay3
		return

;--------------------------------------- PRESET CHIPS -----------------------------------
preset_chips
		;----- preset reference CS8420 --------------------------------

		clrwdt
		movlw	0x00		; default
		movwf	DATAO		; 
		movlw	0x01		; MAP: Miscellaneous Control 1
		movwf	MAP		; 
		call 	WR_REF	 
		movlw	0x02		; MAP: Miscellaneous Control 2
		movwf	MAP		; 
		call 	WR_REF	 
		movlw	0x05		; MAP: Serial audio input port
		movwf	MAP		; 
		call 	WR_REF	 
		movlw	0x0A		; MAP: Int reg 1 mode register
		movwf	MAP		; 
		call 	WR_REF	 
		movlw	0x0B		; MAP: Int reg 1 mode register
		movwf	MAP		; 
		call 	WR_REF	 
		movlw	0x0C		; MAP: Int reg 2 register mask
		movwf	MAP		; 
		call 	WR_REF	 
		movlw	0x0D		; MAP: Int reg 2 mode register
		movwf	MAP		; 
		call 	WR_REF	 
		movlw	0x0E		; MAP: Int reg 2 mode register
		movwf	MAP		; 
		call 	WR_REF	 
		movlw	0x12		; MAP: Channel Status Data buffer Control (18)
		movwf	MAP		; 
		call 	WR_REF	 
		movlw	0x13		; MAP: User Data buffer Control (19)
		movwf	MAP		; 
		call 	WR_REF	 


		clrwdt
		movlw	0x03		; MAP: DATAFLOW CNTRL
		movwf	MAP		; 
		movlw	B'00000001'	; AES input
		movwf	DATAO		; 
		call 	WR_REF	 
		movlw	0x04		; MAP: CLOCKFLOW CNTRL
		movwf	MAP		; 
		movlw	B'01001001'	; AES input
		movwf	DATAO		; 
		call 	WR_REF	 
		movlw	0x06		; MAP: Serial output
		movwf	MAP		; 
		movlw	B'10000000'	; Serial output in master mode
		movwf	DATAO		; 
		call 	WR_REF	 
		movlw	0x09		; MAP: Interrupt 1 Register Mask
		movwf	MAP		; 
		movlw	B'00000110'	; DETCM=1, EFTCM=1
		movwf	DATAO		; 
		call 	WR_REF	 
		movlw	0x11		; MAP: Receive Error Mask (17)
		movwf	MAP		; 
		movlw	B'00011110'	; Unmasking error bits
		movwf	DATAO		; 
		call 	WR_REF	 


		;----- preset main CS8420 ---------------------------------------
		clrwdt
		movlw	0x00		; default
		movwf	DATAO		; 
		movlw	0x01		; MAP: Miscellaneous Control 1
		movwf	MAP		; 
		call 	WR_MN	 
		movlw	0x0A		; MAP: Int reg 1 mode register
		movwf	MAP		; 
		call 	WR_MN	 
		movlw	0x0B		; MAP: Int reg 1 mode register
		movwf	MAP		; 
		call 	WR_MN	 
		movlw	0x0C		; MAP: Int reg 2 register mask
		movwf	MAP		; 
		call 	WR_MN	 
		movlw	0x0D		; MAP: Int reg 2 mode register
		movwf	MAP		; 
		call 	WR_MN	 
		movlw	0x0E		; MAP: Int reg 2 mode register
		movwf	MAP		; 
		call 	WR_MN	 
		movlw	0x12		; MAP: Channel Status Data buffer Control (18)
		movwf	MAP		; 
		call 	WR_MN	 
		movlw	0x13		; MAP: User Data buffer Control (19)
		movwf	MAP		; 
		call 	WR_MN	 

		clrwdt
		movlw	0x02		; MAP: Miscellaneous Control 2
		movwf	MAP		; 
		movlw	B'01000000'	; TRUNC=0, HOLD=10 (not change sampl) 
		movwf	DATAO		; 
		call 	WR_MN	 
		movlw	0x03		; MAP: DATAFLOW CNTRL
		movwf	MAP		; 
		movlw	B'01001101'	; AES OUTPUT OFF, AES-SER, SER-AES, NO SRC
;		movlw	B'01000100'	; AES OUTPUT OFF, AES-SER, SER-SRC-AES
		movwf	DATAO		; 
		call 	WR_MN	 
		movlw	0x04		; MAP: CLOCKFLOW CNTRL
		movwf	MAP		; 
		movlw	B'01001001'	; AES input
;		movlw	B'01001000'	; Serial input
		movwf	DATAO		; 
		call 	WR_MN	 
		movlw	0x05		; MAP: Serial INPUT
		movwf	MAP		; 
		movlw	B'00001000'	; Serial input right justified in slave mode, 24 bit
		movwf	DATAO		; 
		call 	WR_MN	 
		movlw	0x06		; MAP: Serial output
		movwf	MAP		; 
		movlw	B'10001000'	; Serial output right justified in master mode, 24 bit
		movwf	DATAO		; 
		call 	WR_MN	 
		movlw	0x09		; MAP: Interrupt 1 Register Mask
		movwf	MAP		; 
		movlw	B'00000110'	; DETCM=1, EFTCM=1
		movwf	DATAO		; 
		call 	WR_MN	 
		movlw	0x11		; MAP: Receive Error Mask (17)
		movwf	MAP		; 
		movlw	B'00011110'	; Unmasking error bits
		movwf	DATAO		; 
		call 	WR_MN	 
		return

		ORG 20H 	;BANK0 MEMORY 
FLAG		res	1	;Generic flag register
FLAG1		res	1	;Generic flag register
FLAG2		res	1	;Generic flag register
bcount		res	1	;Debounce counter for pushbuttons
shrc_access_cnt	res	1	;
bounce_reg	res	1	;Hold previous push button value for debouncing
input_reg	res	1
delay1		res	1	
delay2		res	1
MAP	    	res     1             ; Memory Address Pointer
MASK		res	1
DATAI   	res     1             ; Stored data input register
DATAO   	res     1             ; Stored data output register
TEMP		res     1		; Temporary storage
MODE		res     1		; MODE 
MODE_XOR	res     1		; MODE XOR register show what bit in MODE was changed
TEST_RESULT	res     1		; storage of test lock result
b0_REF		res	1
b1_REF		res	1
b2_REF		res	1
b3_REF		res	1
b4_REF		res	1
tmp_b_REF	res	1
AD_RES_REG	res	1
ANAL_INPUT	res	1
IN_SW_L		res	1
IN_SW_R		res	1
CODE_STATUS1	res	1
CODE_STATUS2	res	1
CODE_AD_R	res	1
CODE_AD_L	res	1
FROM_SHARC1	res	1
FROM_SHARC2	res	1
FROM_SHARC3	res	1
FROM_SHARC4	res	1
avrg_R_1	res	1
avrg_R_2	res	1
avrg_R_3	res	1
avrg_R_4	res	1
avrg_L_1	res	1
avrg_L_2	res	1
avrg_L_3	res	1
avrg_L_4	res	1
avrg_carry	res	1
hstrz_cnt1	res	1
hstrz_cnt2	res	1
hstrz_R		res	1
hstrz_L		res	1
hstrz_tmp	res	1
cmp_arg1	res	1
cmp_arg2	res	1
cmp_thrsh	res	1
cmp_ret		res	1
cmp_dif		res	1
aoc_cnt		res	1
LED_flash_cnt	res	1
LED_flash_switch res	1
big_delay_cnt	 res	1
init_rtn_cnt1	 res	1
init_rtn_cnt2	 res	1

		ORG 100H 	
;********************************************************************
;MAIN SUBROUTINE
;
;********************************************************************
main		clrwdt
		CALL	switch_A_in	; Choose what analog input convert (Intern or Remote, Right or Left)
		CALL	AtoD		; A to D routine
		CALL	Histerz		; Lock to histerz

		CALL 	Init_monitor
		CALL 	Link_to_SHARC	
		CALL 	SHARC_mode_analize
		CALL 	jmp_input
		CALL 	debounce
		CALL 	test_lock_state
		CALL 	AES_output_control

		CALL 	REF_channel_status
		CALL 	MN_channel_status

		CALL 	RED_LED_processing

		CALL	delay		; Simple Delay routine

		goto	main

;**************************************************************************************
Init_monitor
		btfss  FLAG2, SHARC_IN_INIT	
		return
		decfsz init_rtn_cnt1
		return
		decfsz init_rtn_cnt2
		return
		goto WHOLE_RESET


;**************************************************************************************
; This is routines that processing channel data in MN8420 and REF8420
;**************************************************************************************

REF_channel_status
		btfss	FLAG,AUX_MODE	; check if bypass mode then return
		return
		btfsc	FLAG1,REF_DE_YES
		return

		movlw	0x07		; MAP: INTERRUPT REGISTER
		movwf	MAP		; 
		CALL 	RD_REF
		btfss	DATAI,2		; DETC interruption
		return

		movlw	0x20		; MAP: REF8420 channel buffer byte 0 
		movwf	MAP		; 
		CALL 	RD_REF
		movf	DATAI,w
		movwf 	b0_REF 
		movlw	0x21		; MAP: REF8420 channel buffer byte 1
		movwf	MAP		; 
		CALL 	RD_REF
		movf	DATAI,w
		movwf 	b1_REF 
		movlw	0x22		; MAP: REF8420 channel buffer byte 2
		movwf	MAP		; 
		CALL 	RD_REF
		movf	DATAI,w
		movwf 	b2_REF 
		movlw	0x23		; MAP: REF8420 channel buffer byte 3
		movwf	MAP		; 
		CALL 	RD_REF
		movf	DATAI,w
		movwf 	b3_REF 
		movlw	0x24		; MAP: REF8420 channel buffer byte 4
		movwf	MAP		; 
		CALL 	RD_REF
		movf	DATAI,w
		movwf 	b4_REF 

REF_end
		bsf 	FLAG1,REF_DE_YES

		movlw	0x07		; MAP: INTERRUPT REGISTER
		movwf	MAP		; 
		CALL 	RD_MN		; Clear interruption bits for MN8420
		movlw	0x12		; MAP: Channel Status Data Buffer Control
		movwf	MAP		; 
		movlw	B'00000100'	; DETCI=0, EFTCI=1 
		movwf	DATAO		; 
		CALL 	WR_MN
		return

;-------------------------------------------------------------------------------------		
MN_channel_status
		btfss	FLAG,AUX_MODE	; check if bypass mode then return
		return
		btfss	FLAG1,REF_DE_YES
		return
		btfsc	FLAG1,MN_DE_YES
		goto 	MN_wt_EF_int

		movlw	0x07		; MAP: INTERRUPT REGISTER
		movwf	MAP		; 
		CALL 	RD_MN
		btfss	DATAI,2		; DETC interruption
		return
		
		movlw	0x20		; MAP: MN8420 channel buffer 0 byte 
		movwf	MAP		; 
		CALL 	RD_MN
		btfsc	DATAI,7		;test if in main channel prof mode
		goto 	MN_prof_mode
		movlw	0x12		; MAP: Channel Status Data Buffer Control
		movwf	MAP		; 
		movlw	B'00000000'	; DETCI=0, EFTCI=0 
		movwf	DATAO		; 
		CALL 	WR_MN
		bcf	FLAG1,MN_DE_YES
		bcf	FLAG1,REF_DE_YES
		return

MN_prof_mode	bsf	FLAG1,MN_DE_YES
		movlw	0x12		; MAP: Channel Status Data Buffer Control
		movwf	MAP		; 
		movlw	B'00001100'	; DETCI=1, EFTCI=1 
		movwf	DATAO		; 
		CALL 	WR_MN

		movlw	0x20		; MAP: MN8420 channel buffer byte 0 
		movwf	MAP		; 
		movlw	B'00000011'	; MASK
		movwf 	MASK

		btfss	b0_ref,7	; synh audio: test if it is prof mode or consumer
		goto 	MN_aud_consum
		movf	b0_ref,w 	; PROCESSING PROFESSIONAL BYTES FROM REF
		movwf 	DATAO
		goto 	MN_dto
MN_aud_consum				; PROCESSING CONSUMER BYTES FROM REF
		movf	b3_ref,w
		andlw	0xf0
		movwf	tmp_b_REF
		movlw	B'00000000'	;44k1
		subwf 	tmp_b_REF,w
		btfsc	STATUS,Z
		goto	MN_set_44k
		movlw	B'01000000'	;48k
		subwf 	tmp_b_REF,w
		btfsc	STATUS,Z
		goto	MN_set_48k
		movlw	B'11000000'	;32k
		subwf 	tmp_b_REF,w
		btfsc	STATUS,Z
		goto	MN_set_32k
		movlw	B'00000000'	; Sample rate not indicated
		movwf 	DATAO
		goto 	MN_dto
MN_set_32k
		movlw	B'00000011'	; sample rate 32K
		movwf 	DATAO
		CALL	MDF_MN
		goto 	MN_dto
MN_set_48k
		movlw	B'00000001'	; sample rate 48K
		movwf 	DATAO
		CALL	MDF_MN
		goto 	MN_dto

MN_set_44k	movlw	B'00000010'	; sample rate 44K
		movwf 	DATAO
		goto 	MN_dto

MN_dto
		CALL	MDF_MN		; refresh sample rate	
		movlw	0x22		; MAP: MN8420 channel buffer (byte 2)
		movwf	MAP		; 
		btfss 	MODE,MODE_20_24	;0=20bit , 1=24bit
		movlw	B'00110000'
		btfsc 	MODE,MODE_20_24	;0=20bit , 1=24bit
		movlw	B'00110100'
		movwf 	DATAO
		movlw	B'11111100'	; MASK
		movwf 	MASK
		CALL	MDF_MN		; refresh data width

		movlw	0x07		; MAP: INTERRUPT REGISTER 
		movwf	MAP		; 
		CALL 	RD_MN		; Clear interrupt status register
		movlw	0x12		; MAP: Channel Status Data Buffer Control
		movwf	MAP		; 
		movlw	B'00001000'	; DETCI=1, EFTCI=0 
		movwf	DATAO		; 
		CALL 	WR_MN		; 

MN_wt_EF_int
		movlw	0x07		; MAP: INTERRUPT REGISTER
		movwf	MAP		; 
		CALL 	RD_MN		;
		btfss	DATAI,1		; EFTC interruption
		return	

		movlw	0x12		; MAP: Channel Status Data Buffer Control
		movwf	MAP		; 
		movlw	B'00000100'	; DETCI=0, EFTCI=1 
		movwf	DATAO		; 
		CALL 	WR_MN		; 
		bcf	FLAG1,MN_DE_YES
		bcf	FLAG1,REF_DE_YES
		return

;*******************************************************************
; This routine control the light of RED LED
;*******************************************************************
RED_LED_processing:
		btfss	MODE, MODE_TEST_TONE
		return

		bcf	PORTB,LED_ERROR
		btfsc	FROM_SHARC4,1		; test for RED_LED bit from SHARC
		bsf	PORTB,LED_ERROR
		btfsc	FLAG1,RED_ERR_ON
		bsf	PORTB,LED_ERROR
		btfsc	FLAG1,INTERNAL_BYPASS
		bsf	PORTB,LED_ERROR

		btfsc 	FLAG2, SHARC_IN_INIT
		return

		btfss	FROM_SHARC4,0		; test for PROC_LED bit from SHARC
		bcf	PORTB,LED_PROC
		btfsc	FROM_SHARC4,0
		bsf	PORTB,LED_PROC
		btfsc 	FLAG1,INTERNAL_BYPASS	
		bcf	PORTB,LED_PROC

		return

;*******************************************************************
; This routine switch ON and OFF AES output
;*******************************************************************
AES_output_control
		btfsc 	FLAG2, SHARC_IN_INIT
		return

		btfss 	FLAG1,AES_OUT_OFF	; test if it was a command to switch off output
		goto 	aoc1
		CALL 	shut_off_AES_output	; switching off output
		bcf 	FLAG1,AES_OUT_OFF
		bsf 	FLAG1,AES_OFF_IS_GN
		movlw	AES_OFF_CNT_NUM
		movwf	aoc_cnt
		return
aoc1
		btfss 	FLAG1,AES_OFF_IS_GN	; test if output already off
		return

		btfsc 	FLAG1,INTERNAL_BYPASS	
		return

		decfsz	aoc_cnt,f
		return		
		
		CALL 	shut_on_AES_output	; switching on output
		bcf 	FLAG1,AES_OFF_IS_GN
		return

;*******************************************************************
; This routine make exchange session to SHARC
;*******************************************************************
Link_to_SHARC
		bcf	PORTC,CS_SHARC 	; Start a FRAME 
		movlw	FRAMECODE
;		movf	CODE_STATUS1,w
		movwf 	SSPBUF
		call	SSP_RDY_WAIT
		movf	SSPBUF,w
		movwf	FROM_SHARC1
		bsf	PORTC,CS_SHARC	; End a FRAME

		movf	CODE_STATUS2,w
		movwf 	SSPBUF
		call	SSP_RDY_WAIT
		movf	SSPBUF,w
		movwf	FROM_SHARC2
		bcf 	CODE_STATUS2,resynhron_SHARC 	; clear flag after transmitting once

		movf	CODE_AD_R,w
		movwf 	SSPBUF
		call	SSP_RDY_WAIT
		movf	SSPBUF,w
		movwf	FROM_SHARC3

		movf	CODE_AD_L,w
		movwf 	SSPBUF
		call	SSP_RDY_WAIT
		movf	SSPBUF,w
		movwf	FROM_SHARC4

		return	
;*******************************************************************
SHARC_mode_analize

		btfss	FLAG2, SHARC_IN_INIT
		goto 	sma1;

		movlw	FRAMECODE
		subwf	FROM_SHARC3,w
		btfss	STATUS,Z
		return
		decfsz 	shrc_access_cnt,f
		return		
		CALL 	shut_on_AES_output	; switching on output
		bcf	FLAG2, SHARC_IN_INIT	

		bcf	PORTC,LED_AUDIO_LOCK
		bcf	PORTB,LED_ERROR
		bcf	PORTB,LED_REF_LOCK
		bcf	PORTB,LED_PROC


sma1:		

		btfsc	MODE,MODE_TEST_TONE		; Mode 0=TEST TONE ON
		goto 	sma_tt_off
		btfsc	FLAG2,SHARC_IN_TESTTONE		; mn8420=ON  test that SHARC already switched to TESTTONE (became master)
		return					; mn8420=ON, SHARC=ON

		movlw	TESTTONECODE			; mn8420=ON, SHARC=OFF  wait until SHARC switch to testtone
		subwf	FROM_SHARC3,w
		btfss	STATUS,Z
		return
		decfsz 	shrc_access_cnt,f
		return		

		bsf	FLAG2,SHARC_IN_TESTTONE 	; SETUP TESTTONE MODE (set flag)
		bcf	FLAG2, SHARC_NO_ACCESS
		return
sma_tt_off
		btfss	FLAG2,SHARC_IN_TESTTONE		; mn8420=OFF test that SHARC already switched from TESTTONE (became slave)
		return					; mn8420=OFF, SHARC=OFF

		movlw	TESTTONECODE			; mn8420=OFF, SHARC=ON  wait until SHARC switch from testtone
		subwf	FROM_SHARC3,w
		btfsc	STATUS,Z
		return
		decfsz 	shrc_access_cnt,f
		return		

		CALL	rst_aux_mode
		CALL 	shut_off_AES_output	; switching off output
		bsf 	CODE_STATUS2,resynhron_SHARC	; set bit to resynhronize SHARC
		CALL	set_main8420_serial_OUT_master	; RESET TESTTONE MODE (make mn8420 master)
		bcf	FLAG2, SHARC_IN_TESTTONE 	; cleart flag
		bcf	FLAG2, SHARC_NO_ACCESS		; clear flag 
		bsf	FLAG2, SHARC_IN_INIT		; set flag
		CALL	set_wait_SHRC_rdy
		return 

set_wait_SHRC_rdy
		movlw	SHRC_ACCESS_NUM	;Set  counter
		movwf	shrc_access_cnt
		return 

;*******************************************************************
; This routine choose what analog input to use
;*******************************************************************
switch_A_in	btfsc	FLAG,ad_go
		return

		btfsc	FLAG,ad_RL_channel	;0=right, 1=left	
		goto 	sw_L_ch
		movf	ad_res_reg,w
		movwf	CODE_AD_R		; store code for right ch
		CALL 	Average_AtoD_R		; smoothing the value
		movf	IN_SW_L,w		; preparing for left ch AD 
		movwf	ANAL_INPUT
		bsf	FLAG,ad_RL_channel
		bsf	FLAG,ad_go
		return
sw_L_ch		
		movf	ad_res_reg,w
		movwf	CODE_AD_L		; store code for left ch	
		CALL 	Average_AtoD_L		; smoothing the value
		movf	IN_SW_R,w		; preparing for right chan AD 
		movwf	ANAL_INPUT
		bcf	FLAG,ad_RL_channel
		bsf	FLAG,ad_go
		return

;---------------------------------------------------------------------
Average_AtoD_R:
		; RIGHT CHANNEL
		clrf	avrg_carry
		movf	avrg_R_3,w	; store new value in registers
		movwf	avrg_R_4
		movf	avrg_R_2,w
		movwf	avrg_R_3
		movf	avrg_R_1,w
		movwf	avrg_R_2
		movf	CODE_AD_R,w
		movwf	avrg_R_1
		addwf	avrg_R_2,w	; summ 4 value with carry
		addcf 	avrg_carry,f
		addwf	avrg_R_3,w	
		addcf 	avrg_carry,f
		addwf	avrg_R_4,w	
		addcf 	avrg_carry,f
		movwf	CODE_AD_R	; forming new smooth value
		rrf	CODE_AD_R
		rrf	CODE_AD_R
		movlw	0x3f
		andwf	CODE_AD_R,f
		rlf 	avrg_carry,f
		rlf 	avrg_carry,f
		rlf 	avrg_carry,f
		rlf 	avrg_carry,f
		rlf 	avrg_carry,f
		rlf 	avrg_carry,f
		movlw	0xc0
		andwf	avrg_carry,w
		iorwf	CODE_AD_R,f
		return
Average_AtoD_L:
		; LEFT CHANNEL
		clrf	avrg_carry
		movf	avrg_L_3,w	; store new value in registers
		movwf	avrg_L_4
		movf	avrg_L_2,w
		movwf	avrg_L_3
		movf	avrg_L_1,w
		movwf	avrg_L_2
		movf	CODE_AD_L,w
		movwf	avrg_L_1
		addwf	avrg_L_2,w	; summ 4 value with carry
		addcf 	avrg_carry,f
		addwf	avrg_L_3,w	
		addcf 	avrg_carry,f
		addwf	avrg_L_4,w	
		addcf 	avrg_carry,f
		movwf	CODE_AD_L	; forming new smooth value
		rrf	CODE_AD_L
		rrf	CODE_AD_L
		movlw	0x3f
		andwf	CODE_AD_L,f
		rlf 	avrg_carry,f
		rlf 	avrg_carry,f
		rlf 	avrg_carry,f
		rlf 	avrg_carry,f
		rlf 	avrg_carry,f
		rlf 	avrg_carry,f
		movlw	0xc0
		andwf	avrg_carry,w
		iorwf	CODE_AD_L,f
		return

;*******************************************************************
; This routine make  histerezeese
;*******************************************************************
Histerz:	btfss	FLAG1,HSTRZ_LOCKED
		goto	hsz_unlock	 	 

		movlw	0x01		
		movwf	cmp_thrsh	; cmp_thrsh=1, so ignoring changes if input differ on -1, 0 ,+1 

		movf	CODE_AD_R,w	; (H_R==Input_R) ? 
		movwf	cmp_arg1
		movf	hstrz_R,w	
		movwf	cmp_arg2
		CALL	comp_with_thrsh
		movf	cmp_ret,w	; cmp_ret=0  if  H_R=Input_R
		btfss	STATUS,Z
		goto 	hsz_unlock_set

		movf	CODE_AD_L,w	; (H_L==Input_L) ? 
		movwf	cmp_arg1
		movf	hstrz_L,w	
		movwf	cmp_arg2
		CALL	comp_with_thrsh
		movf	cmp_ret,w	; cmp_ret=0  if  H_L=Input_L
		btfss	STATUS,Z
		goto 	hsz_unlock_set

		movf	hstrz_R,w	; Output=H
		movwf	CODE_AD_R
		movf	hstrz_L,w
		movwf	CODE_AD_L
		return
hsz_unlock:
		movf	CODE_AD_R,w	; (H_R==Input_R) ? 
		movwf	cmp_arg1
		movf	hstrz_R,w	
		movwf	cmp_arg2
		CALL	comp_with_thrsh
		movf	cmp_ret,w	; cmp_ret=0  if  H_R=Input_R
		btfsc	STATUS,Z
		goto 	hsz_lock_set

		movf	CODE_AD_L,w	; (H_L==Input_L) ? 
		movwf	cmp_arg1
		movf	hstrz_L,w	
		movwf	cmp_arg2
		CALL	comp_with_thrsh
		movf	cmp_ret,w	; cmp_ret=0  if  H_L=Input_L
		btfsc	STATUS,Z
		goto 	hsz_lock_set

hsz_unlock_set:
		clrf	hstrz_cnt1	; preset HSTRZ CNT 1
		movlw	HSTRZ_CNT_NUM
		movwf	hstrz_cnt2	; preset HSTRZ CNT 2
		movf	CODE_AD_R,w	; H=Input
		movwf	hstrz_R
		movf	CODE_AD_L,w	; H=Input
		movwf	hstrz_L
		bcf	FLAG1,HSTRZ_LOCKED
		return
hsz_lock_set:
		movf	CODE_AD_R,w	; H=Input
		movwf	hstrz_R
		movf	CODE_AD_L,w	; H=Input
		movwf	hstrz_L

		decfsz	hstrz_cnt1,f	; test counter 1
		return		
		decfsz	hstrz_cnt2,f	; test counter 2
		return		
		bsf	FLAG1,HSTRZ_LOCKED
		return

;--------------------------------------------------------------------
; Compare difference of 2 values
;        RETURN:  if ( abs(cmp_arg1-cmp_arg2)>cmp_thrsh) cmp_ret=1; else cmp_ret=0;
;--------------------------------------------------------------------
comp_with_thrsh: 
		clrf	cmp_ret
		movf	cmp_arg1,w	
		subwf	cmp_arg2,w
		btfss	STATUS,C
		goto 	cwthr_neg
		movwf	cmp_dif
		goto 	cwthr_next
cwthr_neg:
		movf	cmp_arg2,w	
		subwf	cmp_arg1,w
		movwf	cmp_dif
cwthr_next:
		movf	cmp_dif,w
		subwf	cmp_thrsh,w
		btfss	STATUS,C
		incf	cmp_ret		 
		return

;*******************************************************************
; This routine the ANALOG TO DIGITAL converter routine.  This 
; requires three steps for a to d conversion.  The first step is the
; SET UP.  In the SET UP PORTA is initiated and the converter is 
; turned on.  A wait period for acquisition is required after step one
; STEP sets the A to D to convert the analog voltage this also 
; requires a time period.  Step three retrieves the result out of the 
; A to D converter register and resets the process.
; ANAL_INPUT - contains CHS2, CHS1, CHS0 
;*******************************************************************
AtoD		btfss	FLAG,ad_go	; if ad_go is set then start AtoD
		return
		btfsc	FLAG,ad_go_step1
		goto	start_AtoD	; conversion
		btfsc	FLAG,ad_go_step2; if flag is set then retrieve
		goto	AtoD_results	; A to D value.
		BSF	STATUS,5	; set bank 1
		bcf 	ADCON1,PCFG2	; RA0 = A 	RA1 = A
		bcf 	ADCON1,PCFG1	; RA2 = A 	RA5 = A
		bcf	ADCON1,PCFG0	; RA3 = A ; ref
		movlw	0xff		; 
		movwf	TRISA		; set portA 
		bcf	STATUS,5
		movf	ANAL_INPUT,w	; initialize A to D converter
		andlw	B'00111000'
		iorlw	B'10000001'	; ADCS1=1, ADCS0=0, ADON=1
		movwf	ADCON0		; 
		bsf	FLAG,ad_go_step1
		return
start_AtoD	bsf	ADCON0,2	
		bcf	FLAG,ad_go_step1
		bsf	FLAG,ad_go_step2
		return
AtoD_results	btfsc	ADCON0,2
		return
		bcf	FLAG,ad_go
		bcf	FLAG,ad_go_step1
		bcf	FLAG,ad_go_step2
		movf	ADRES,w
		movwf	ad_res_reg
		return

;**************************************************************************************
; This is routine that check LOCK state and switch main 8420 to bypass or aux mode 
;**************************************************************************************
test_lock_state
		btfsc 	FLAG2, SHARC_IN_INIT
		return

		movlw	0x10		; MAP: Receive Error (16)
		movwf	MAP		; 
		call 	RD_REF

		bcf	FLAG,REF_LOCK_YES
		btfss	DATAI,4 
		bsf	FLAG,REF_LOCK_YES

		btfss	MODE, MODE_TEST_TONE
		goto 	tlt_testtone

;---------------------- REGULAR MODE -------------------------------------------------
tst_mn_lck	movlw	0x10		; MAP: Receive Error (16)
		movwf	MAP		; 
		call 	RD_MN

		bcf	FLAG1,RED_ERR_ON
		btfsc	DATAI,2 	; confidence
		bsf	FLAG1,RED_ERR_ON
		btfsc	DATAI,1 	; biphase error
		bsf	FLAG1,RED_ERR_ON

		bcf	FLAG,MN_LOCK_YES
		btfss	DATAI,4 
		bsf	FLAG,MN_LOCK_YES

		movlw	0x01		; MAP: Miscellaneous Control 1 (1)
		movwf	MAP		; 
		btfss	DATAI,3 
		movlw	B'00000000'
		btfsc	DATAI,3 
		movlw	B'01000000'
		movwf 	DATAO
		movlw	B'01000000'	; MASK
		movwf 	MASK
		call	MDF_MN		; refresh Validity bit

		btfss	FLAG,REF_LOCK_YES
		bcf	PORTB,LED_REF_LOCK
		btfsc	FLAG,REF_LOCK_YES
		bsf	PORTB,LED_REF_LOCK

		; PROCESSING MN LOCK		;  If no MN lock so switch to internal bypass
		btfsc	FLAG,MN_LOCK_YES	; 
		goto 	tls_mnlock
		bcf	PORTC,LED_AUDIO_LOCK	; MN_LOCK_YES=0 (No lock)
		btfsc 	FLAG1,INTERNAL_BYPASS	
		return				; MN_LOCK_YES=0,INTERNAL_BYPASS=1 (continue internal bypass)
		bcf 	FLAG,AUX_MODE		; MN_LOCK_YES=0,INTERNAL_BYPASS=0 (internal bypass setup)
		bcf	PORTC,LED_AUDIO_LOCK
		bsf 	FLAG1,AES_OUT_OFF
		CALL 	set_internal_8420_bypass
		bsf 	FLAG1,INTERNAL_BYPASS
		return
tls_mnlock:	
		btfsc 	FLAG1,INTERNAL_BYPASS	; MN_LOCK_YES=1 
		goto 	rst_aux_mode		; MN_LOCK_YES=1,INTERNAL_BYPASS=1 (reset to bypass via SHARC)
		bsf	PORTC,LED_AUDIO_LOCK	; MN_LOCK_YES=1,INTERNAL_BYPASS=0 

						; PROCESSING REF LOCK		
		btfsc	FLAG,REF_LOCK_YES
		goto 	ref_lck_yes

		btfss 	FLAG,AUX_MODE 		; REFLOCK=No 
		return				; REFLOCK=No & AUX MODE=0 
rst_aux_mode	bcf 	FLAG,AUX_MODE		; REFLOCK=No & AUX MODE=1 	(reset AUX mode)
		bsf 	FLAG1,AES_OUT_OFF
		bcf 	FLAG1,INTERNAL_BYPASS	; clear flag internal bypass
		CALL 	set_main8420_bypass 	
		bsf 	CODE_STATUS2,resynhron_SHARC	; set flag to resynhroniza SHARC 		
		return
ref_lck_yes	btfsc 	FLAG,AUX_MODE 		; REFLOCK=Yes 
		return				; REFLOCK=Yes & AUX MODE=1 
set_aux_mode	bsf 	FLAG,AUX_MODE		; REFLOCK=Yes & AUX MODE=0 	(set AUX mode)
		bsf 	FLAG1,AES_OUT_OFF
		CALL 	set_main8420_aux_synh
		bsf 	CODE_STATUS2,resynhron_SHARC	; set flag to resynhroniza SHARC
		return


;---------------------- TESTTONE MODE -------------------------------------------------
tlt_testtone
		CALL 	tlt_mk_LED_flash			; This is for make ref LED flash

		bcf	PORTB,LED_REF_LOCK

		btfsc	FLAG,REF_LOCK_YES
		goto 	tt_ref_lck_yes

		btfss 	FLAG2,TESTTONE_AUX_MODE ; REFLOCK=No 
		return				; REFLOCK=No & AUX MODE=0 

		bcf 	FLAG2,TESTTONE_AUX_MODE	; REFLOCK=No & AUX MODE=1 	(reset AUX mode)
		CALL 	set_testtone_bypass 	
		return

tt_ref_lck_yes	bsf	PORTB,LED_REF_LOCK	; REFLOCK=Yes 
		btfsc 	FLAG2,TESTTONE_AUX_MODE	; REFLOCK=Yes 
		return				; REFLOCK=Yes & AUX MODE=1 

		bsf 	FLAG2,TESTTONE_AUX_MODE	; REFLOCK=Yes & AUX MODE=0 	(set AUX mode)
		CALL 	set_testtone_aux_synh
		return

;---------------------- MAKE AUDIO LED FLASHING -------------------------------------------------
tlt_mk_LED_flash
		bcf	PORTB,LED_PROC
		bcf	PORTB,LED_ERROR

		btfsc	FLAG1, LED_FLASH_TGL
		goto	mk_ref_fl_on

		bcf	PORTC,LED_AUDIO_LOCK
		decfsz	LED_flash_cnt,f
		return
		bsf	FLAG1, LED_FLASH_TGL
		movlw	LED_FL_DELAY
		movwf	LED_flash_cnt

		return
mk_ref_fl_on
		bsf	PORTC,LED_AUDIO_LOCK
		decfsz	LED_flash_cnt,f
		return
		bcf	FLAG1, LED_FLASH_TGL
		movlw	LED_FL_DELAY
		movwf	LED_flash_cnt
		return

;**************************************************************************************
; This is routine preparing input register
;**************************************************************************************
jmp_input
		movf	PORTB,w
		andlw 	0xf8
		movwf	input_reg
;		movf	FROM_SHARC4,w
;		andlw 	0x07
;		iorwf	input_reg,f
		return

;**************************************************************************************
; This is routine that check JMP state, debounce and change mode 
;**************************************************************************************
debounce
		btfsc	FLAG2, SHARC_NO_ACCESS
		goto 	outside
		btfsc	FLAG2, SHARC_IN_INIT
		goto 	outside

		btfsc	FLAG,debounce_on	;Test if waiting for closure or releas
		goto	processing

		movf	input_reg,w
		subwf	MODE,w
		btfsc	STATUS,Z
		return	

		bsf	FLAG,debounce_on
bounceset	
		movf	input_reg,w
		movwf	bounce_reg
reset_bcount	movlw	BCOUNT_NUM	;Set bounce counter
		movwf	bcount
		return	

processing	
		movf	input_reg,w
		subwf	bounce_reg,w
		btfss	STATUS,Z
		goto 	outside

		decfsz	bcount,f
		return		

		movf	bounce_reg,w
		xorwf	MODE,w
		movwf 	MODE_XOR 	; bits=1 indicate what JMP were changed
		movf	bounce_reg,w
		movwf 	MODE

		movf	CODE_STATUS2,w	; fill high 5 bit of CODE_STATUS2 by JMP states
		andlw	0x07
		iorwf	MODE,w
		movwf	CODE_STATUS2

		btfss	MODE_XOR,MODE_TEST_TONE
		goto 	sw_next0

		bsf	FLAG2, SHARC_NO_ACCESS		; switch on to testtone
		CALL 	set_wait_SHRC_rdy

		btfsc	MODE, MODE_TEST_TONE		;0=TEST_TONE, 1=REGULAR
		goto 	sw_next0			; switch off from testtone

		CALL	set_main8420_serial_OUT_slave	; switch on to testtone
		btfss 	FLAG,REF_LOCK_YES		; ref lock=yes
		CALL 	set_testtone_bypass 		; ref lock=yes
		btfss 	FLAG,REF_LOCK_YES		; ref lock=yes
		bcf	FLAG2,TESTTONE_AUX_MODE		; ref lock=yes
		btfsc 	FLAG,REF_LOCK_YES		; ref lock=no
		CALL 	set_testtone_aux_synh		; ref lock=no
		btfsc 	FLAG,REF_LOCK_YES		; ref lock=no
		bsf	FLAG2,TESTTONE_AUX_MODE		; ref lock=no
sw_next0
		btfss	MODE_XOR,MODE_20_24 	
		goto 	sw_next1
		btfsc	MODE, MODE_20_24	;0=20bit , 1=24bit
		CALL	set_main8420_24bit
		btfss	MODE, MODE_20_24
		CALL	set_main8420_20bit
sw_next1
		btfss	MODE_XOR,MODE_REMOTE
		goto 	sw_next2
		btfsc	MODE, MODE_REMOTE	
		call	remote_off
		btfss	MODE, MODE_REMOTE	
		call	remote_on
sw_next2
		btfss	MODE_XOR,MODE_DITHER
		goto 	outside
		btfsc	MODE, MODE_DITHER	;0=dither_on ,1=dither_off 
		CALL	set_main8420_dither_off
		btfss	MODE, MODE_DITHER
		CALL	set_main8420_dither_on

outside 	bcf	FLAG,debounce_on
		return

;*******************************************************************
; set CHIPS routines
;******************************************************************* 
remote_off
		movlw	B'00000000'
		movwf	IN_SW_L
		movlw	B'00001000'
		movwf	IN_SW_R
		return
remote_on
		movlw	B'00100000'
		movwf	IN_SW_R
		movlw	B'00010000'
		movwf	IN_SW_L
		return
		;----- set main CS8420 ---------------------------------------

set_testtone_bypass
		movlw	0x03		; MAP: DATAFLOW CNTRL
		movwf	MAP		; 
		movlw	B'00001101'	; AES-SER, SER-AES, NO SRC
		movwf	DATAO		; 
		call 	WR_MN
		movlw	0x04		; MAP: CLOCKFLOW CNTRL
		movwf	MAP		; 
		movlw	B'01001000'	; Serial input, recovered clk
		movwf	DATAO		; 
		call 	WR_MN
		return

set_testtone_aux_synh
		movlw	0x03		; MAP: DATAFLOW CNTRL
		movwf	MAP		; 
		movlw	B'00000100'	; AES-SER, SER-SRC-AES
		movwf	DATAO		; 
		call 	WR_MN
		movlw	0x04		; MAP: CLOCKFLOW CNTRL
		movwf	MAP		; 
		movlw	B'01000000'	; Serial input, recovered clk
		movwf	DATAO		; 
		call 	WR_MN
		return

set_main8420_serial_OUT_slave
		movlw	0x06		; MAP: Serial Audio Output (6)
		movwf	MAP		; 
		movlw	B'00000000'	; SOMS=0
		movwf 	DATAO
		movlw	B'10000000'	; MASK
		movwf 	MASK
		call	MDF_MN		
		return

set_main8420_serial_OUT_master
		movlw	0x06		; MAP: Serial Audio Output (6)
		movwf	MAP		; 
		movlw	B'10000000'	; SOMS=0
		movwf 	DATAO
		movlw	B'10000000'	; MASK
		movwf 	MASK
		call	MDF_MN		
		return

shut_off_AES_output			; AES transmitter of MN 8420 switch off
		movlw	0x03		; MAP: Data Flow Control (3)
		movwf	MAP		; 
		movlw	B'01000000'	; TXOFF=1
		movwf 	DATAO
		movlw	B'01000000'	; MASK
		movwf 	MASK
		call	MDF_MN		
		return

shut_on_AES_output			; AES transmitter of MN 8420 switch on
		movlw	0x03		; MAP: Data Flow Control (3)
		movwf	MAP		; 
		movlw	B'00000000'	; TXOFF=0
		movwf 	DATAO
		movlw	B'01000000'	; MASK
		movwf 	MASK
		call	MDF_MN		
		return

set_internal_8420_bypass	;	BYPASS MODE INSIDE 8420
		movlw	0x03		; MAP: DATAFLOW CNTRL
		movwf	MAP		; 
		movlw	B'00010101'	; AES-AES, NO SRC
		movwf	DATAO		; 
		call 	WR_MN
		movlw	0x04		; MAP: CLOCKFLOW CNTRL
		movwf	MAP		; 
		movlw	B'01001001'	; AES input, recovered clk
		movwf	DATAO		; 
		call 	WR_MN
		return

set_main8420_bypass	;	BYPASS MODE ACROSS SHARC
		movlw	0x03		; MAP: DATAFLOW CNTRL
		movwf	MAP		; 
		movlw	B'00001101'	; AES-SER, SER-AES, NO SRC
		movwf	DATAO		; 
		call 	WR_MN
		movlw	0x04		; MAP: CLOCKFLOW CNTRL
		movwf	MAP		; 
		movlw	B'01001001'	; AES input, recovered clk
		movwf	DATAO		; 
		call 	WR_MN
		movlw	0x12		; MAP: Channel Status Data Buffer Control
		movwf	MAP		; 
		movlw	B'00000000'	; DETCI=0, EFTCI=0 
		movwf	DATAO		; 
		call 	WR_MN
		return
set_main8420_aux_synh
		movlw	0x03		; MAP: DATAFLOW CNTRL
		movwf	MAP		; 
		movlw	B'00001001'	; AES-SRC-SER, SER-AES
;		movlw	B'00000100'	; AES-SER, SER-SRC-AES
		movwf	DATAO		; 
		call 	WR_MN
		movlw	0x04		; MAP: CLOCKFLOW CNTRL
		movwf	MAP		; 
		movlw	B'01000001'	; AES input, OMCK input
;		movlw	B'01000001'	;
		movwf	DATAO		; 
		call 	WR_MN
		movlw	0x12		; MAP: Channel Status Data Buffer Control
		movwf	MAP		; 
		movlw	B'00000000'	; DETCI=0, EFTCI=0 
		movwf	DATAO		; 
		call 	WR_MN
		return
set_main8420_dither_on
		movlw	0x01		; MAP: Misc CNTRL1 
		movwf	MAP		; 
		movlw	B'00000000'	; Dither on
		movwf	DATAO		; 
		call 	WR_MN
		return
set_main8420_dither_off
		movlw	0x01		; MAP: Misc CNTRL1 
		movwf	MAP		; 
		movlw	B'00001000'	; Dither off
		movwf	DATAO		; 
		call 	WR_MN
		return
set_main8420_20bit
		movlw	0x05		; MAP: Serial INPUT
		movwf	MAP		; 
		movlw	B'00010000'	; Serial input right justified in slave mode, 20 bit
		movwf	DATAO		; 
		movlw	B'00110000'	; MASK
		movwf 	MASK
		call	MDF_MN		
		movlw	0x06		; MAP: Serial Output Data format 
		movwf	MAP		; 
		movlw	B'00010000'	; Serial Output right justified in Master mode, 20 bit  
		movwf	DATAO		; 
		movlw	B'00110000'	; MASK
		movwf 	MASK
		call	MDF_MN		
		return
set_main8420_24bit
		movlw	0x05		; MAP: Serial INPUT
		movwf	MAP		; 
		movlw	B'00000000'	; Serial input right justified in slave mode, 24 bit
		movwf	DATAO		; 
		movlw	B'00110000'	; MASK
		movwf 	MASK
		call	MDF_MN		
		movlw	0x06		; MAP: Serial Output Data format 
		movwf	MAP		; 
		movlw	B'00000000'	; Serial Output right justified in Master mode, 24 bit
		movwf	DATAO		; 
		movlw	B'00110000'	; MASK
		movwf 	MASK
		call	MDF_MN		
		return

;-----------------------------------------------------------------------------
;       MODIFY BYTE (READ-WRITE), 
;-----------------------------------------------------------------------------
;       Input   :       MAP	    	= destination address
;                       MASK	    	= mask for modifying bits
;			DATAO		= data to be written
;			DATAI		= temporary used for read data
;       Output  :       Modify byte
;-----------------------------------------------------------------------------
MDF_MN
		CALL 	RD_MN	
		comf 	MASK,w
		andwf	DATAI,f
		movf	MASK,w		
		andwf	DATAO,w
		iorwf	DATAI,w
		movwf	DATAO
		CALL 	WR_MN	
		return
MDF_REF
		CALL 	RD_REF	
		comf 	MASK,w
		andwf	DATAI,f
		movf	MASK,w		
		andwf	DATAO,w
		iorwf	DATAI,w
		movwf	DATAO
		CALL 	WR_REF	
		return

;-----------------------------------------------------------------------------
;       BYTE-WRITE, write MAP byte and one DATA byte to 8420 via SSP
;-----------------------------------------------------------------------------
;       Input   :       MAP	    	= destination address
;			DATAO		= data to be written
;       Output  :       Data written to SSP
;-----------------------------------------------------------------------------
WR_MN
		bcf	PORTC,CS_8420MN 
		movlw	B'00100000'	; address + write bit	
		movwf 	SSPBUF
		call	SSP_RDY_WAIT
		movf	MAP,w		; MAP destination address
		movwf 	SSPBUF
		call	SSP_RDY_WAIT
		movf	DATAO,w		; MAP destination address
		movwf 	SSPBUF
		call	SSP_RDY_WAIT
		bsf	PORTC,CS_8420MN 
		return
WR_REF
		bcf	PORTC,CS_8420REF 
		movlw	B'00100000'	; address + write bit	
		movwf 	SSPBUF
		call	SSP_RDY_WAIT
		movf	MAP,w		; MAP destination address
		movwf 	SSPBUF
		call	SSP_RDY_WAIT
		movf	DATAO,w		; MAP destination address
		movwf 	SSPBUF
		call	SSP_RDY_WAIT
		bsf	PORTC,CS_8420REF 
		return

;-----------------------------------------------------------------------------
;       BYTE-READ, write MAP byte and read one DATA byte from 8420 via SSP
;-----------------------------------------------------------------------------
;       Input   :       MAP	    	= destination address
;       Output  :       DATAI		= input data
;-----------------------------------------------------------------------------
RD_MN
		bcf	PORTC,CS_8420MN 
		movlw	B'00100000'	; address + write bit	
		movwf 	SSPBUF
		call	SSP_RDY_WAIT
		movf	MAP,w		; MAP destination address
		movwf 	SSPBUF
		call	SSP_RDY_WAIT
		bsf	PORTC,CS_8420MN 
		movlw	B'00100001'	; address + read bit	
		bcf	PORTC,CS_8420MN 
		movwf 	SSPBUF
		call	SSP_RDY_WAIT
		movlw	0x00		; dummy byte
		movwf 	SSPBUF
		call	SSP_RDY_WAIT
		movf	SSPBUF,w
		movwf	DATAI
		bsf	PORTC,CS_8420MN 
		return
RD_REF
		bcf	PORTC,CS_8420REF 
		movlw	B'00100000'	; address + write bit	
		movwf 	SSPBUF
		call	SSP_RDY_WAIT
		movf	MAP,w		; MAP destination address
		movwf 	SSPBUF
		call	SSP_RDY_WAIT
		bsf	PORTC,CS_8420REF 
		movlw	B'00100001'	; address + read bit	
		bcf	PORTC,CS_8420REF 
		movwf 	SSPBUF
		call	SSP_RDY_WAIT
		movlw	0x00		; dummy byte
		movwf 	SSPBUF
		call	SSP_RDY_WAIT
		movf	SSPBUF,w
		movwf	DATAI
		bsf	PORTC,CS_8420REF
		return

;-----------------------------------------------------------------------------
;       WAIT FOR SSP BUFFER READY
;-----------------------------------------------------------------------------
SSP_RDY_WAIT	bsf	STATUS,5	; wait for READY
ssp_st_lp	clrwdt
		btfss 	SSPSTAT,BF
		goto 	ssp_st_lp
		bcf	STATUS,5
		return

;-----------------------------------------------------------------------------
;       DELAY, Provide a 1.54mS delay
;-----------------------------------------------------------------------------
delay
    		bcf STATUS,RP0
    		clrf    TEMP            ;clear last location
dly1
    		nop
    		nop
    		nop
    		decfsz  TEMP, F         ;reduce count
    		goto    dly1            ;loop
    		retlw   0


		END
