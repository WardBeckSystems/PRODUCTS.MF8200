;*********************************************************************************************
;	INPUT, DEBOUNCE, MODE SWITCH ROUTINES
;*********************************************************************************************

#ifdef	SHARC_EXIST
SHARC_link_control
		movlw	FRAMECODE
		subwf	FROM_ALTERA3,w
		btfsc	STATUS,Z
		goto	shlc

		decfsz 	SHARC_timeout_cnt1,f
		return
		decfsz 	SHARC_timeout_cnt2,f
		return
		goto 	WHOLE_RESET
		return
shlc
		movlw	SHARC_TIMEOUT_NUM2
		movwf	SHARC_timeout_cnt2
		movlw	SHARC_TIMEOUT_NUM1
		movwf	SHARC_timeout_cnt1

		btfss	SHARC_IN_INIT	
		return

		bcf	LED_0
		bcf	LED_1
		bcf	LED_2
		bcf	LED_3

		CALL	delay
		CALL	delay
		CALL	delay
		bcf	SHARC_IN_INIT	
		CALL	init_modes_after_SHARC_respond
		CALL	flush8420reg
		return

#endif

;**************************************************************************************
; This routine control AES outputs
;**************************************************************************************
AES_output_control

		btfsc	SHARC_IN_INIT	
		return

		btfss	AES_on_delay_CH1
		goto	aoc_CH2

		decfsz	AES_output_control_cnt_CH1,f
		goto	aoc_CH2
		CALL 	shut_on_AES_output_CH1
		CALL	flush8420reg
		bcf	AES_on_delay_CH1
aoc_CH2
		btfss	AES_on_delay_CH2
		return
		decfsz	AES_output_control_cnt_CH2,f
		return
		CALL 	shut_on_AES_output_CH2
		CALL	flush8420reg
		bcf	AES_on_delay_CH2
		return

shut_off_AES_output_CH1			
		bsf	CH1_8420reg3, 6
		movlw	AES_OUTPUT_CONTROL_NUM
		movwf 	AES_output_control_cnt_CH1
		bsf	AES_on_delay_CH1
		return
shut_off_AES_output_CH2
		bsf	CH2_8420reg3, 6
		movlw	AES_OUTPUT_CONTROL_NUM
		movwf 	AES_output_control_cnt_CH2
		bsf	AES_on_delay_CH2
		return
shut_on_AES_output_CH1
		bcf	CH1_8420reg3, 6
		return
shut_on_AES_output_CH2
		bcf	CH2_8420reg3, 6
		return

;**************************************************************************************
; This routine preparing input register
;**************************************************************************************
jmp_input
		clrf	input_reg1
		clrf	input_reg2
		clrf 	temp2
		#ifdef	D8207		; clear unused jmpers
		movlw	0xc0	
		andwf	FROM_ALTERA1,f
		movlw	0x1f	
		andwf	FROM_ALTERA0,f
		#endif

		#ifdef	D8208		; clear unused jmpers
		movlw	0xc0	
		andwf	FROM_ALTERA1,f
		movlw	0xff	
		andwf	FROM_ALTERA0,f
		#endif

		; load input_reg2	"J5, J6, J7, J8, J9, J10, J11, J12"
		btfsc	FROM_ALTERA1,3 	; check JMP12?
		bsf 	input_reg2,0 
		btfsc	FROM_ALTERA1,2 	; check JMP11?
		bsf 	input_reg2,1 
		btfsc	FROM_ALTERA1,1 	; check JMP10?
		bsf 	input_reg2,2 
		btfsc	FROM_ALTERA1,0 	; check JMP9?
		bsf 	input_reg2,3 
		btfsc	FROM_ALTERA0,7 	; check JMP8?
		bsf 	input_reg2,4 
		btfsc	FROM_ALTERA0,6 	; check JMP7?
		bsf 	input_reg2,5 
		btfsc	FROM_ALTERA0,5 	; check JMP6?
		bsf 	input_reg2,6 
		btfsc	FROM_ALTERA0,4 	; check JMP5?
		bsf 	input_reg2,7 

		; load input_reg1	"LockCH1, LockCH2, LockVideo, J13, J1, J2, J3, J4"
		btfsc	FROM_ALTERA0,3 	; check JMP4?	out2
		bsf 	input_reg1,0 
		btfsc	FROM_ALTERA0,2 	; check JMP3?	out1
		bsf 	input_reg1,1 
		btfsc	FROM_ALTERA0,3 	; check JMP4?	out2
		bsf 	temp2,0 
		btfsc	FROM_ALTERA0,2 	; check JMP3?	out1
		bsf 	temp2,1 


		btfsc	FROM_ALTERA0,1 	; check JMP2?
		bsf 	input_reg1,2 
		btfsc	FROM_ALTERA0,0 	; check JMP1?
		bsf 	input_reg1,3 
		btfsc	FROM_ALTERA1,4 	; check JMP13?
		bsf 	input_reg1,4 

		#ifdef	ML6431_EXIST
		btfsc	FROM_ALTERA1,7 	; check if VIDEO locked?
		bsf 	input_reg1,5	; ML6431_LOCKED (bit05)
		#endif

		; test 8420's states
		movlw	0x10		;  Receive Error (16)
		movwf	MAP		; 

		bcf	FLG_ERROR_CH1
		call 	RD_CH1
		btfss	DATAI,4 	; check if AUD lock?
		bsf 	input_reg1,7	; CH1_8420_LOCKED (bit07)
		btfsc	DATAI,2 	; confidence
		bsf	FLG_ERROR_CH1
		btfsc	DATAI,1 	; biphase error
		bsf	FLG_ERROR_CH1
		
		#ifdef	D8207
		btfss	DATAI,3 		; refresh Validity bit
		bcf	CH1_8420reg1, 6		; will physicaly refresh in flush proc.
		btfsc	DATAI,3 
		bsf	CH1_8420reg1, 6
		#endif

		#ifdef	D8208
		btfss	DATAI,3 		; refresh Validity bit
		bcf	CH2_8420reg1, 6		; will physicaly refresh in flush proc.
		btfsc	DATAI,3 
		bsf	CH2_8420reg1, 6
		#endif


		bcf	FLG_ERROR_CH2
		call 	RD_CH2
		btfss	DATAI,4 	; check if AUD lock?
		bsf 	input_reg1,6	; CH2_8420_LOCKED (bit06)
		btfsc	DATAI,2 	; confidence
		bsf	FLG_ERROR_CH2
		btfsc	DATAI,1 	; biphase error
		bsf	FLG_ERROR_CH2

		return

;**************************************************************************************
; This is routine that check JMP state, debounce and change mode 
;**************************************************************************************
debounce
		#ifdef	SHARC_EXIST
		btfsc	SHARC_IN_INIT
		goto 	outside
		#endif

		btfsc	DEBOUNCE_ON	; Test if waiting for closure or release
		goto	processing

		movf	input_reg1,w		; check if smth changed in 1 input register 
		subwf	MODE1,w
		btfss	STATUS,Z
		goto 	bounceset
		movf	input_reg2,w		; check if smth changed in 2 input register 
		subwf	MODE2,w
		btfss	STATUS,Z
		goto 	bounceset
		return	
bounceset	
		bsf	DEBOUNCE_ON
		movf	input_reg1,w
		movwf	bounce_reg1
		movf	input_reg2,w
		movwf	bounce_reg2
reset_bcount	movlw	BCOUNT_NUM		;Set bounce counter
		movwf	bcount
		return	
processing	
		movf	input_reg1,w		; check if new value in input reg1 is stable for several times  
		subwf	bounce_reg1,w
		btfss	STATUS,Z
		goto 	outside
		movf	input_reg2,w		; check if new value in input reg1 is stable for several times  
		subwf	bounce_reg2,w
		btfss	STATUS,Z
		goto 	outside

		decfsz	bcount,f
		return		

		movf	bounce_reg1,w		; changing value in MODE's registers
		xorwf	MODE1,w
		movwf 	MODE_XOR1 	; bits=1 indicate where the altering occured
		movf	bounce_reg1,w
		movwf 	MODE1
		movf	bounce_reg2,w		
		xorwf	MODE2,w
		movwf 	MODE_XOR2 	; bits=1 indicate where the altering occured
		movf	bounce_reg2,w
		movwf 	MODE2

		CALL	MODE_change_analize 
		clrf 	MODE_XOR1
		clrf 	MODE_XOR2
outside 	bcf	DEBOUNCE_ON
		return

;*******************************************************************
; set CHIPS routines
;******************************************************************* 
;----- set ML6431 ---------------------------------------
#ifdef	ML6431_EXIST
ML6431_ADR	EQU     B'10110010'     ; I2C Address "10110010" of ML6431
set_ML6431_48 
		movlw	ML6431_ADR	; Address and  READ mode
		movwf	DEV_ADDR		

		movlw	0x00		; ----
		movwf	DATAO		; 
		call 	WRBYTE		; 
		movlw	0x10		; ----
		movwf	DATAO		; 
		call 	WRBYTE		; 
		movlw	0x20		; ----
		movwf	DATAO		; 
		call 	WRBYTE		; 
		movlw	0x30		; ----
		movwf	DATAO		; 
		call 	WRBYTE		; 
		movlw	0x40		; ----
		movwf	DATAO		; 
		call 	WRBYTE		; 
		movlw	0x50		; ----
		movwf	DATAO		; 
		call 	WRBYTE		; 
		movlw	0x64		; ----
		movwf	DATAO		; 
		call 	WRBYTE		; 
		movlw	0x70		; ---- Enable Audio on pin 16
		movwf	DATAO		; 
		call 	WRBYTE		; 
		movlw	0x80		; ---- 48K
		movwf	DATAO		; 
		call 	WRBYTE		; 
		movlw	0x93		; ----
		movwf	DATAO		; 
		call 	WRBYTE		; 
		movlw	0xA2		; ---- NTSC 601 Standard
		movwf	DATAO		; 
		call 	WRBYTE		; 
		return
set_ML6431_44
		movlw	ML6431_ADR	; Address and  READ mode
		movwf	DEV_ADDR		

		movlw	0x00		; ----
		movwf	DATAO		; 
		call 	WRBYTE		; 
		movlw	0x10		; ----
		movwf	DATAO		; 
		call 	WRBYTE		; 
		movlw	0x20		; ----
		movwf	DATAO		; 
		call 	WRBYTE		; 
		movlw	0x30		; ----
		movwf	DATAO		; 
		call 	WRBYTE		; 
		movlw	0x40		; ----
		movwf	DATAO		; 
		call 	WRBYTE		; 
		movlw	0x50		; ----
		movwf	DATAO		; 
		call 	WRBYTE		; 
		movlw	0x64		; ----
		movwf	DATAO		; 
		call 	WRBYTE		; 
		movlw	0x70		; ---- Enable Audio on pin 16
		movwf	DATAO		; 
		call 	WRBYTE		; 
		movlw	0x80		; ---- 48Kshould be 80 for 48k just testing
		movwf	DATAO		; 
		call 	WRBYTE		; 
		movlw	0x93		; ---- 
		movwf	DATAO		; 
		call 	WRBYTE		; 
		movlw	0xA2		; ---- NTSC 601 Standard
		movwf	DATAO		; 
		call 	WRBYTE		; 
		return

#endif		

;--------------------------------------------------------------------------------------------------------
set_MODE_0	; internal 48 kHz  mode
		; --------- CH1 -----------------------
		movlw	B'00011111'	; update reg3
		movwf	MASK
		comf 	MASK,w
		andwf	CH1_8420reg3,f
		movlw	B'00001001'	; DATAFLOW CNTRL
		andwf	MASK,w
		iorwf	CH1_8420reg3,f

		movlw	B'00111111'	; update reg4
		movwf	MASK
		comf 	MASK,w
		andwf	CH1_8420reg4,f
		movlw	B'00000001'	; CLOCKFLOW CNTRL
		andwf	MASK,w
		iorwf	CH1_8420reg4,f

		; --------- CH2 -----------------------
		movlw	B'00011111'	; update reg3
		movwf	MASK
		comf 	MASK,w
		andwf	CH2_8420reg3,f
		movlw	B'00001001'	; DATAFLOW CNTRL
		andwf	MASK,w
		iorwf	CH2_8420reg3,f

		movlw	B'00111111'	; update reg4
		movwf	MASK
		comf 	MASK,w
		andwf	CH2_8420reg4,f
		movlw	B'00000001'	; CLOCKFLOW CNTRL
		andwf	MASK,w
		iorwf	CH2_8420reg4,f

		; --------- ALTERA -----------------------
		movlw	B'00000010'	; clk source - 12 MHz, CNT2 tied to CNT1
		movwf	TO_ALTERA2	; 
		movlw	B'01000100'	; intrn 12 MHz->OMCK1,OMCK2,CNT1,CNT2 ; 
		movwf	TO_ALTERA1	; 
		movlw	B'00000000'	; CNT1_frame->ILRCLK1,OLRCLK1; CNT2_frame->ILRCLK2,OLRCLK2
		movwf	TO_ALTERA0	
		movlw	REAL_MODE_0
		movwf	real_mode
		return

;--------------------------------------------------------------------------------------------------------
set_MODE_1	; internal 96 kHz  mode
		; --------- CH1 -----------------------
		movlw	B'00011111'	; update reg3
		movwf	MASK
		comf 	MASK,w
		andwf	CH1_8420reg3,f
		movlw	B'00001001'	; DATAFLOW CNTRL
		andwf	MASK,w
		iorwf	CH1_8420reg3,f

		movlw	B'00111111'	; update reg4
		movwf	MASK
		comf 	MASK,w
		andwf	CH1_8420reg4,f
		movlw	B'00000001'	; CLOCKFLOW CNTRL
		andwf	MASK,w
		iorwf	CH1_8420reg4,f

		; --------- CH2 -----------------------
		movlw	B'00011111'	; update reg3
		movwf	MASK
		comf 	MASK,w
		andwf	CH2_8420reg3,f
		movlw	B'00001001'	; DATAFLOW CNTRL
		andwf	MASK,w
		iorwf	CH2_8420reg3,f

		movlw	B'00111111'	; update reg4
		movwf	MASK
		comf 	MASK,w
		andwf	CH2_8420reg4,f
		movlw	B'00000001'	; CLOCKFLOW CNTRL
		andwf	MASK,w
		iorwf	CH2_8420reg4,f

		; --------- ALTERA -----------------------
		movlw	B'00001010'	; clk source - 24 MHz, CNT2 tied to CNT1
		movwf	TO_ALTERA2	; 
		movlw	B'01000100'	; intrn 24 MHz->OMCK1,OMCK2,CNT1,CNT2 ; 
		movwf	TO_ALTERA1	; 
		movlw	B'00000000'	; CNT1_frame->ILRCLK1,OLRCLK1; CNT2_frame->ILRCLK2,OLRCLK2
		movwf	TO_ALTERA0	
		movlw	REAL_MODE_1
		movwf	real_mode
		return
;--------------------------------------------------------------------------------------------------------
set_MODE_2	; internal 32 kHz  mode
		; --------- CH1 -----------------------
		movlw	B'00011111'	; update reg3
		movwf	MASK
		comf 	MASK,w
		andwf	CH1_8420reg3,f
		movlw	B'00001001'	; DATAFLOW CNTRL
		andwf	MASK,w
		iorwf	CH1_8420reg3,f

		movlw	B'00111111'	; update reg4
		movwf	MASK
		comf 	MASK,w
		andwf	CH1_8420reg4,f
		movlw	B'00000001'	; CLOCKFLOW CNTRL
		andwf	MASK,w
		iorwf	CH1_8420reg4,f

		; --------- CH2 -----------------------
		movlw	B'00011111'	; update reg3
		movwf	MASK
		comf 	MASK,w
		andwf	CH2_8420reg3,f
		movlw	B'00001001'	; DATAFLOW CNTRL
		andwf	MASK,w
		iorwf	CH2_8420reg3,f

		movlw	B'00111111'	; update reg4
		movwf	MASK
		comf 	MASK,w
		andwf	CH2_8420reg4,f
		movlw	B'00000001'	; CLOCKFLOW CNTRL
		andwf	MASK,w
		iorwf	CH2_8420reg4,f

		; --------- ALTERA -----------------------
		movlw	B'00000010'	; clk source - 12 MHz, CNT2 tied to CNT1
		movwf	TO_ALTERA2	; 
		movlw	B'01000100'	; intrn 8MHz->OMCK1,OMCK2,CNT1,CNT2 ; 
		movwf	TO_ALTERA1	; 
		movlw	B'00001111'	; CNT1_frame->ILRCLK1,OLRCLK1; CNT2_frame->ILRCLK2,OLRCLK2
		movwf	TO_ALTERA0	
		movlw	REAL_MODE_2
		movwf	real_mode
		return
;--------------------------------------------------------------------------------------------------------
#ifdef	SHARC_EXIST
set_MODE_3	; ref from CH1, CH2 with SRC;
		; --------- CH1 -----------------------
		movlw	B'00011111'	; update reg3
		movwf	MASK
		comf 	MASK,w
		andwf	CH1_8420reg3,f
		movlw	B'00001100'	; DATAFLOW CNTRL
		andwf	MASK,w
		iorwf	CH1_8420reg3,f

		movlw	B'00111111'	; update reg4
		movwf	MASK
		comf 	MASK,w
		andwf	CH1_8420reg4,f
		movlw	B'00000001'	; CLOCKFLOW CNTRL
		andwf	MASK,w
		iorwf	CH1_8420reg4,f

		; --------- CH2 -----------------------
		movlw	B'00011111'	; update reg3
		movwf	MASK
		comf 	MASK,w
		andwf	CH2_8420reg3,f
		movlw	B'00001001'	; DATAFLOW CNTRL
		andwf	MASK,w
		iorwf	CH2_8420reg3,f

		movlw	B'00111111'	; update reg4
		movwf	MASK
		comf 	MASK,w
		andwf	CH2_8420reg4,f
		movlw	B'00000001'	; CLOCKFLOW CNTRL
		andwf	MASK,w
		iorwf	CH2_8420reg4,f

		; --------- ALTERA -----------------------
		movlw	B'00000010'	; clk source - 12 MHz, CNT2 tied to CNT1
		movwf	TO_ALTERA2	; 
		movlw	B'01000100'	; CNT1_frame->ILRCLK1,OLRCLK1; CNT2_frame->ILRCLK2,OLRCLK2
		movwf	TO_ALTERA1	; 
		movlw	B'01010101'	; RMCK1->CNT1,CNT2,OMCK1,OMCK2; 
		movwf	TO_ALTERA0	
		movlw	REAL_MODE_3
		movwf	real_mode
		return
#endif
;--------------------------------------------------------------------------------------------------------
#ifdef	SHARC_EXIST
set_MODE_4	; ref from CH2, CH1 with SRC;
		; --------- CH1 -----------------------

	;	bsf portb,1		;testing

		movlw	B'00011111'	; update reg3
		movwf	MASK
		comf 	MASK,w
		andwf	CH1_8420reg3,f
		movlw	B'00001001'	; DATAFLOW CNTRL
		andwf	MASK,w
		iorwf	CH1_8420reg3,f

;v1.01	turn off aes if no lock

		bcf	CH1_8420reg3, 6
		btfss 	CH1_8420_LOCKED 
		bsf	CH1_8420reg3, 6
;v1.01

		movlw	B'00111111'	; update reg4
		movwf	MASK
		comf 	MASK,w
		andwf	CH1_8420reg4,f
		movlw	B'00000001'	; CLOCKFLOW CNTRL
		andwf	MASK,w
		iorwf	CH1_8420reg4,f

		; --------- CH2 -----------------------
		movlw	B'00011111'	; update reg3
		movwf	MASK
		comf 	MASK,w
		andwf	CH2_8420reg3,f
		movlw	B'00001100'	; DATAFLOW CNTRL
		andwf	MASK,w
		iorwf	CH2_8420reg3,f

		movlw	B'00111111'	; update reg4
		movwf	MASK
		comf 	MASK,w
		andwf	CH2_8420reg4,f
		movlw	B'00000001'	; CLOCKFLOW CNTRL
		andwf	MASK,w
		iorwf	CH2_8420reg4,f

		; --------- ALTERA -----------------------
		movlw	B'00000010'	; clk source - 12 MHz, CNT2 tied to CNT1
		movwf	TO_ALTERA2	; 
		movlw	B'01000100'	; CNT1_frame->ILRCLK1,OLRCLK1; CNT2_frame->ILRCLK2,OLRCLK2
		movwf	TO_ALTERA1	; 
		movlw	B'10101010'	; RMCK2->CNT1,CNT2,OMCK1,OMCK2; 
		movwf	TO_ALTERA0	
		movlw	REAL_MODE_4
		movwf	real_mode
		return
#endif
;--------------------------------------------------------------------------------------------------------
#ifdef	SHARC_EXIST
set_MODE_5	; ref from CH1, CH2 without SRC;
		; --------- CH1 -----------------------

;	bcf portb,1		;testing

		movlw	B'00011111'	; update reg3
		movwf	MASK
		comf 	MASK,w
		andwf	CH1_8420reg3,f
		movlw	B'00001100'	; DATAFLOW CNTRL
		andwf	MASK,w
		iorwf	CH1_8420reg3,f

		movlw	B'00111111'	; update reg4
		movwf	MASK
		comf 	MASK,w
		andwf	CH1_8420reg4,f
		movlw	B'00000001'	; CLOCKFLOW CNTRL
		andwf	MASK,w
		iorwf	CH1_8420reg4,f

		; --------- CH2 -----------------------
		movlw	B'00011111'	; update reg3
		movwf	MASK
		comf 	MASK,w
		andwf	CH2_8420reg3,f
		movlw	B'00001100'	; DATAFLOW CNTRL
		andwf	MASK,w
		iorwf	CH2_8420reg3,f

		movlw	B'00111111'	; update reg4
		movwf	MASK
		comf 	MASK,w
		andwf	CH2_8420reg4,f
		movlw	B'00000001'	; CLOCKFLOW CNTRL
		andwf	MASK,w
		iorwf	CH2_8420reg4,f

		; --------- ALTERA -----------------------
		movlw	B'00000010'	; clk source - 12 MHz, CNT2 tied to CNT1
		movwf	TO_ALTERA2	; 
		movlw	B'01000100'	; CNT1_frame->ILRCLK1,OLRCLK1; CNT2_frame->ILRCLK2,OLRCLK2
		movwf	TO_ALTERA1	; 
		movlw	B'01010101'	; RMCK1->CNT1,CNT2,OMCK1,OMCK2; 
		movwf	TO_ALTERA0	
		movlw	REAL_MODE_5
		movwf	real_mode
		return
#endif
;--------------------------------------------------------------------------------------------------------
#ifdef	SHARC_EXIST
set_MODE_6	; ref from CH2, CH1 without SRC;
		; --------- CH1 -----------------------
		movlw	B'00011111'	; update reg3
		movwf	MASK
		comf 	MASK,w
		andwf	CH1_8420reg3,f
		movlw	B'00001100'	; DATAFLOW CNTRL
		andwf	MASK,w
		iorwf	CH1_8420reg3,f

		movlw	B'00111111'	; update reg4
		movwf	MASK
		comf 	MASK,w
		andwf	CH1_8420reg4,f
		movlw	B'00000001'	; CLOCKFLOW CNTRL
		andwf	MASK,w
		iorwf	CH1_8420reg4,f

		; --------- CH2 -----------------------
		movlw	B'00011111'	; update reg3
		movwf	MASK
		comf 	MASK,w
		andwf	CH2_8420reg3,f
		movlw	B'00001100'	; DATAFLOW CNTRL
		andwf	MASK,w
		iorwf	CH2_8420reg3,f

		movlw	B'00111111'	; update reg4
		movwf	MASK
		comf 	MASK,w
		andwf	CH2_8420reg4,f
		movlw	B'00000001'	; CLOCKFLOW CNTRL
		andwf	MASK,w
		iorwf	CH2_8420reg4,f

		; --------- ALTERA -----------------------
		movlw	B'00000010'	; clk source - 12 MHz, CNT2 tied to CNT1
		movwf	TO_ALTERA2	; 
		movlw	B'01000100'	; CNT1_frame->ILRCLK1,OLRCLK1; CNT2_frame->ILRCLK2,OLRCLK2
		movwf	TO_ALTERA1	; 
		movlw	B'10101010'	; RMCK2->CNT1,CNT2,OMCK1,OMCK2; 
		movwf	TO_ALTERA0	
		movlw	REAL_MODE_6
		movwf	real_mode
		return
#endif
;--------------------------------------------------------------------------------------------------------
#ifdef	ML6431_EXIST
set_MODE_7	; ref from video chip, audio data via SEROUT-SHARC-SERIN 
		; --------- CH1 -----------------------
		movlw	B'00011111'	; update reg3
		movwf	MASK
		comf 	MASK,w
		andwf	CH1_8420reg3,f
		movlw	B'00000000'	; DATAFLOW CNTRL was 00001010 may15/2006
		andwf	MASK,w
		iorwf	CH1_8420reg3,f

		movlw	B'00111111'	; update reg4
		movwf	MASK
		comf 	MASK,w
		andwf	CH1_8420reg4,f
		movlw	B'00000000'	; CLOCKFLOW CNTRL
		andwf	MASK,w
		iorwf	CH1_8420reg4,f

		; --------- CH2 -----------------------

		movlw	B'00011111'	; update reg3
		movwf	MASK
		comf 	MASK,w
		andwf	CH2_8420reg3,f
		movlw	B'00001010'	; DATAFLOW CNTRL
		andwf	MASK,w
		iorwf	CH2_8420reg3,f

		movlw	B'00111111'	; update reg4
		movwf	MASK
		comf 	MASK,w
		andwf	CH2_8420reg4,f
		movlw	B'00000000'	; CLOCKFLOW CNTRL
		andwf	MASK,w
		iorwf	CH2_8420reg4,f

		movlw	B'00000011'	; clk source - 12 MHz, CNT1 & CNT2 tied to VIDEOFS
		movwf	TO_ALTERA2	; 
		movlw	B'01001000'	; VIDEO->ILRCLK2; CNT1_frame->ILRCLK1,OLRCLK1; CNT2_frame->OLRCLK2
		movwf	TO_ALTERA1	; 
		movlw	B'10101010'	; RMCK2->CNT1,CNT2,OMCK1,OMCK2; 
		movwf	TO_ALTERA0	
		movlw	REAL_MODE_7
		movwf	real_mode
		return
#endif
;--------------------------------------------------------------------------------------------------------
#ifdef	SHARC_EXIST
set_MODE_8	; independent 2 channels
		; --------- CH1 -----------------------
		movlw	B'00011111'	; update reg3
		movwf	MASK
		comf 	MASK,w
		andwf	CH1_8420reg3,f
		movlw	B'00001100'	; DATAFLOW CNTRL
		andwf	MASK,w
		iorwf	CH1_8420reg3,f

		movlw	B'00111111'	; update reg4
		movwf	MASK
		comf 	MASK,w
		andwf	CH1_8420reg4,f
		movlw	B'00000001'	; CLOCKFLOW CNTRL
		andwf	MASK,w
		iorwf	CH1_8420reg4,f

		; --------- CH2 -----------------------
		movlw	B'00011111'	; update reg3
		movwf	MASK
		comf 	MASK,w
		andwf	CH2_8420reg3,f
		movlw	B'00001100'	; DATAFLOW CNTRL
		andwf	MASK,w
		iorwf	CH2_8420reg3,f

		movlw	B'00111111'	; update reg4
		movwf	MASK
		comf 	MASK,w
		andwf	CH2_8420reg4,f
		movlw	B'00000001'	; CLOCKFLOW CNTRL
		andwf	MASK,w
		iorwf	CH2_8420reg4,f

		movlw	B'00000000'	; clk source - 12 MHz, CNT1 & CNT2 independent
		movwf	TO_ALTERA2	; 
		movlw	B'01000100'	; CNT1_frame->ILRCLK1,OLRCLK1; CNT2_frame->ILRCLK2,OLRCLK2
		movwf	TO_ALTERA1	; 
		movlw	B'10011001'	; RMCK1->CNT1,OMCK1; RMCK2->CNT2,OMCK2;  
		movwf	TO_ALTERA0	
		movlw	REAL_MODE_8
		movwf	real_mode
		return
#endif
;--------------------------------------------------------------------------------------------------------
#ifndef	SHARC_EXIST
set_MODE_9	; ref from CH1, CH2 with SRC, audio from AESin directly to AESout without SHARC;
		; --------- CH1 -----------------------
		movlw	B'00011111'	; update reg3
		movwf	MASK
		comf 	MASK,w
		andwf	CH1_8420reg3,f
		movlw	B'00010101'	; DATAFLOW CNTRL
		andwf	MASK,w
		iorwf	CH1_8420reg3,f

		movlw	B'00111111'	; update reg4
		movwf	MASK
		comf 	MASK,w
		andwf	CH1_8420reg4,f
		movlw	B'00000001'	; CLOCKFLOW CNTRL
		andwf	MASK,w
		iorwf	CH1_8420reg4,f

		; --------- CH2 -----------------------
		movlw	B'00011111'	; update reg3
		movwf	MASK
		comf 	MASK,w
		andwf	CH2_8420reg3,f
		movlw	B'00000001'	; DATAFLOW CNTRL
		andwf	MASK,w
		iorwf	CH2_8420reg3,f

		movlw	B'00111111'	; update reg4
		movwf	MASK
		comf 	MASK,w
		andwf	CH2_8420reg4,f
		movlw	B'00000001'	; CLOCKFLOW CNTRL
		andwf	MASK,w
		iorwf	CH2_8420reg4,f

		; --------- ALTERA -----------------------
		movlw	B'00000010'	; clk source - 12 MHz, CNT2 tied to CNT1
		movwf	TO_ALTERA2	; 
		movlw	B'01000100'	; CNT1_frame->ILRCLK1,OLRCLK1; CNT2_frame->ILRCLK2,OLRCLK2
		movwf	TO_ALTERA1	; 
		movlw	B'01010101'	; RMCK1->CNT1,CNT2,OMCK1,OMCK2; 
		movwf	TO_ALTERA0	
		movlw	REAL_MODE_9
		movwf	real_mode
		return
#endif
;--------------------------------------------------------------------------------------------------------
#ifndef	SHARC_EXIST
set_MODE_a	; ref from CH2, CH1 with SRC, audio from AESin directly to AESout without SHARC;
		; --------- CH1 -----------------------
		movlw	B'00011111'	; update reg3
		movwf	MASK
		comf 	MASK,w
		andwf	CH1_8420reg3,f
		movlw	B'00000001'	; DATAFLOW CNTRL
		andwf	MASK,w
		iorwf	CH1_8420reg3,f

		movlw	B'00111111'	; update reg4
		movwf	MASK
		comf 	MASK,w
		andwf	CH1_8420reg4,f
		movlw	B'00000001'	; CLOCKFLOW CNTRL
		andwf	MASK,w
		iorwf	CH1_8420reg4,f


	;	btfsc	DITH_OFF_ON		
	;	CALL	set_CH1_dither_on
	;	btfss	DITH_OFF_ON
	;	CALL	set_CH1_dither_off


		; --------- CH2 -----------------------
		movlw	B'00011111'	; update reg3
		movwf	MASK
		comf 	MASK,w
		andwf	CH2_8420reg3,f
		movlw	B'00010101'	; DATAFLOW CNTRL
		andwf	MASK,w
		iorwf	CH2_8420reg3,f

		movlw	B'00111111'	; update reg4
		movwf	MASK
		comf 	MASK,w
		andwf	CH2_8420reg4,f
		movlw	B'00000001'	; CLOCKFLOW CNTRL
		andwf	MASK,w
		iorwf	CH2_8420reg4,f

		; --------- ALTERA -----------------------
		movlw	B'00000010'	; clk source - 12 MHz, CNT2 tied to CNT1
		movwf	TO_ALTERA2	; 
		movlw	B'01000100'	; CNT1_frame->ILRCLK1,OLRCLK1; CNT2_frame->ILRCLK2,OLRCLK2
		movwf	TO_ALTERA1	; 
		movlw	B'10101010'	; RMCK2->CNT1,CNT2,OMCK1,OMCK2; 
		movwf	TO_ALTERA0	
		movlw	REAL_MODE_a
		movwf	real_mode
		return
#endif
;--------------------------------------------------------------------------------------------------------
#ifdef	ML6431_EXIST
set_MODE_b	; ref from video chip, audio data from AESin directly to AESout without SHARC;
		; --------- CH1 -----------------------
		movlw	B'00011111'	; update reg3
		movwf	MASK
		comf 	MASK,w
		andwf	CH1_8420reg3,f
		movlw	B'00000001'	; DATAFLOW CNTRL
		andwf	MASK,w
		iorwf	CH1_8420reg3,f

		movlw	B'00111111'	; update reg4
		movwf	MASK
		comf 	MASK,w
		andwf	CH1_8420reg4,f
		movlw	B'00000001'	; CLOCKFLOW CNTRL
		andwf	MASK,w
		iorwf	CH1_8420reg4,f

		; --------- CH2 -----------------------
		movlw	B'00011111'	; update reg3
		movwf	MASK
		comf 	MASK,w
		andwf	CH2_8420reg3,f
		movlw	B'00001010'	; DATAFLOW CNTRL
		andwf	MASK,w
		iorwf	CH2_8420reg3,f

		movlw	B'00111111'	; update reg4
		movwf	MASK
		comf 	MASK,w
		andwf	CH2_8420reg4,f
		movlw	B'00000000'	; CLOCKFLOW CNTRL
		andwf	MASK,w
		iorwf	CH2_8420reg4,f

		movlw	B'00000011'	; clk source - 12 MHz, CNT1 & CNT2 tied to VIDEOFS
		movwf	TO_ALTERA2	; 
		movlw	B'01001000'	; VIDEO->ILRCLK2; CNT1_frame->ILRCLK1,OLRCLK1; CNT2_frame->OLRCLK2
		movwf	TO_ALTERA1	; 
		movlw	B'10101010'	; RMCK2->CNT1,CNT2,OMCK1,OMCK2; 
		movwf	TO_ALTERA0	
		movlw	REAL_MODE_b
		movwf	real_mode
		return
#endif
;--------------------------------------------------------------------------------------------------------
#ifndef	SHARC_EXIST
set_MODE_c	; CH1 and CH2 without SRC, audio data from AESin directly to AESout without SHARC;
		; --------- CH1 -----------------------
		movlw	B'00011111'	; update reg3
		movwf	MASK
		comf 	MASK,w
		andwf	CH1_8420reg3,f
		movlw	B'00010101'	; DATAFLOW CNTRL
		andwf	MASK,w
		iorwf	CH1_8420reg3,f

		movlw	B'00111111'	; update reg4
		movwf	MASK
		comf 	MASK,w
		andwf	CH1_8420reg4,f
		movlw	B'00001001'	; CLOCKFLOW CNTRL
		andwf	MASK,w
		iorwf	CH1_8420reg4,f

		; --------- CH2 -----------------------
		movlw	B'00011111'	; update reg3
		movwf	MASK
		comf 	MASK,w
		andwf	CH2_8420reg3,f
		movlw	B'00010101'	; DATAFLOW CNTRL
		andwf	MASK,w
		iorwf	CH2_8420reg3,f

		movlw	B'00111111'	; update reg4
		movwf	MASK
		comf 	MASK,w
		andwf	CH2_8420reg4,f
		movlw	B'00000001'	; CLOCKFLOW CNTRL
		andwf	MASK,w
		iorwf	CH2_8420reg4,f

		; --------- ALTERA -----------------------
		movlw	B'00000010'	; clk source - 12 MHz, CNT2 tied to CNT1
		movwf	TO_ALTERA2	; 
		movlw	B'01000100'	; CNT1_frame->ILRCLK1,OLRCLK1; CNT2_frame->ILRCLK2,OLRCLK2
		movwf	TO_ALTERA1	; 
		movlw	B'00000000'	; intrn 12 MHz->CNT1,CNT2,OMCK1,OMCK2; 
		movwf	TO_ALTERA0	
		movlw	REAL_MODE_c
		movwf	real_mode
		return
#endif


;--------------------------------------------------------------------------------------------------------
#ifdef	SHARC_EXIST
set_MODE_d	; ref from CH2, CH1 with SRC; for D8206 aud SRC mode
		; --------- CH1 -----------------------
	
	;	bsf portc,0
	;	bsf portc,1
		movlw	B'00011111'	; update reg3
		movwf	MASK
		comf 	MASK,w
		andwf	CH1_8420reg3,f
		movlw	B'00000000'	; DATAFLOW CNTRL
		andwf	MASK,w
		iorwf	CH1_8420reg3,f

;ifdef	D8206	;if in silence mode take data from serial input port not src
	
		bcf CH1_8420reg3,3
		btfsc temp2,1
		bsf CH1_8420reg3,3	;data source for 8206 dsb july 24
;#endif		 		
		movlw	B'00111111'	; update reg4
		movwf	MASK
		comf 	MASK,w
		andwf	CH1_8420reg4,f
		movlw	B'00000000'	; CLOCKFLOW CNTRL
		andwf	MASK,w
		iorwf	CH1_8420reg4,f

		; --------- CH2 -----------------------
		movlw	B'00011111'	; update reg3
		movwf	MASK
		comf 	MASK,w
		andwf	CH2_8420reg3,f
		movlw	B'00000000'	; DATAFLOW CNTRL
		andwf	MASK,w
		iorwf	CH2_8420reg3,f

;#ifdef	D8206
		bcf CH2_8420reg3,3
		btfsc temp2,0
		bsf CH2_8420reg3,3	;data source for 8206 dsb july 24
;#endif	

		movlw	B'00111111'	; update reg4
		movwf	MASK
		comf 	MASK,w
		andwf	CH2_8420reg4,f
		movlw	B'00001101'	; CLOCKFLOW CNTRL
		andwf	MASK,w
		iorwf	CH2_8420reg4,f

		; --------- ALTERA -----------------------
		movlw	B'00000010'	; clk source - 12 MHz, CNT2 tied to CNT1
		movwf	TO_ALTERA2	; 
		movlw	B'01000100'	; CNT1_frame->ILRCLK1,OLRCLK1; CNT2_frame->ILRCLK2,OLRCLK2
		movwf	TO_ALTERA1	; 
		movlw	B'00100000'	; intrn256fs->OMCK2,CNT1,CNT2; RMCK2->OMCK1
		movwf	TO_ALTERA0	
		movlw	REAL_MODE_d
		movwf	real_mode
		return
#endif

;--------------------------------------------------------------------------------------------------------
#ifdef	SHARC_EXIST
set_MODE_f	; internal 48 kHz for test tone generator. Inputs from Serial Port of cs8420s
		; --------- CH1 -----------------------
		movlw	B'00011111'	; update reg3
		movwf	MASK
		comf 	MASK,w
		andwf	CH1_8420reg3,f
		movlw	B'00001010'	; DATAFLOW CNTRL
		andwf	MASK,w
		iorwf	CH1_8420reg3,f

		movlw	B'00111111'	; update reg4
		movwf	MASK
		comf 	MASK,w
		andwf	CH1_8420reg4,f
		movlw	B'00000100'	; CLOCKFLOW CNTRL
		andwf	MASK,w
		iorwf	CH1_8420reg4,f

		; --------- CH2 -----------------------
		movlw	B'00011111'	; update reg3
		movwf	MASK
		comf 	MASK,w
		andwf	CH2_8420reg3,f
		movlw	B'00001010'	; DATAFLOW CNTRL
		andwf	MASK,w
		iorwf	CH2_8420reg3,f

		movlw	B'00111111'	; update reg4
		movwf	MASK
		comf 	MASK,w
		andwf	CH2_8420reg4,f
		movlw	B'00000100'	; CLOCKFLOW CNTRL
		andwf	MASK,w
		iorwf	CH2_8420reg4,f

		; --------- ALTERA -----------------------
		movlw	B'00000010'	; clk source - 12 MHz, CNT2 tied to CNT1
		movwf	TO_ALTERA2	; 
		movlw	B'01000100'	; intrn 12 MHz->OMCK1,OMCK2,CNT1,CNT2 ; 
		movwf	TO_ALTERA1	; 
		movlw	B'00000000'	; CNT1_frame->ILRCLK1,OLRCLK1; CNT2_frame->ILRCLK2,OLRCLK2
		movwf	TO_ALTERA0	
		movlw	REAL_MODE_f
		movwf	real_mode
		return
#endif

;--------------------------------------------------------------------------------------------------------
set_20bit
		;bcf	CH1_8420reg5, 5	; Serial input  20 bit
		;bsf	CH1_8420reg5, 4
		bsf	CH1_8420reg5, 5	; Serial input  16 bit
		bcf	CH1_8420reg5, 4
		;bcf	CH1_8420reg6, 5	; Serial Output 20 bit  
		;bsf	CH1_8420reg6, 4
		bsf 	CH1_8420reg6, 5 ; Serial Output 16 bit
		bcf	CH1_8420reg6, 4 ; 
		
		;bcf	CH2_8420reg5, 5	; Serial input  20 bit
		;bsf	CH2_8420reg5, 4
		bsf	CH2_8420reg5, 5	; Serial input  16 bit
		bcf	CH2_8420reg5, 4
		;bcf	CH2_8420reg6, 5	; Serial Output 20 bit  
		;bsf	CH2_8420reg6, 4
		bsf 	CH2_8420reg6, 5 ; Serial Output 16 bit
		bcf	CH2_8420reg6, 4 ; 
		return
set_24bit
		;bcf	CH1_8420reg5, 5	; Serial input  24 bit
		;bcf	CH1_8420reg5, 4
		bsf	CH1_8420reg5, 5	; Serial input  16 bit
		bcf	CH1_8420reg5, 4
		;bcf	CH1_8420reg6, 5	; Serial Output 24 bit  
		;bcf	CH1_8420reg6, 4
		bsf	CH1_8420reg6, 5 ; Serial Output 16 bit
		bcf	CH1_8420reg6, 4
		
		;bcf	CH2_8420reg5, 5	; Serial input  24 bit
		;bcf	CH2_8420reg5, 4
		bsf	CH2_8420reg5, 5	; Serial input  16 bit
		bcf	CH2_8420reg5, 4
		;bcf	CH2_8420reg6, 5	; Serial Output 24 bit  
		;bcf	CH2_8420reg6, 4
		bsf 	CH2_8420reg6, 5 ; Serial Output 16 bit
		bcf	CH2_8420reg6, 4 ; 
		return

;--------------------------------------------------------------------------------------------------------
set_CH1_dither_on
		bcf	CH1_8420reg1, 3
		bcf	CH2_8420reg1, 3

		return
set_CH1_dither_off
		bsf	CH2_8420reg1, 3
		bsf	CH1_8420reg1, 3
		return
;**************************************************************************************
flush8420reg
		; ------------  flush to MAIN ---------------------
		movlw	0x01		; Miscellaneous Control 1 (1)
		movwf	MAP
#ifdef	D8206
		bsf CH1_8420reg1,3	;dither off for 8206 dsb july 24
#endif		 		 
		movf	CH1_8420reg1,w
		movwf	DATAO
		call 	WR_CH1	 
		movlw	0x02		; Miscellaneous Control 2 (2)
		movwf	MAP		 
		movf	CH1_8420reg2,w
		movwf	DATAO
		call 	WR_CH1	 
		movlw	0x03		; MAP: DATAFLOW CNTRL (3)
		movwf	MAP

		movf	CH1_8420reg3,w
		movwf	DATAO
		call 	WR_CH1	 
		movlw	0x04		; MAP: CLOCKFLOW CNTRL (4)
		movwf	MAP		 
		movf	CH1_8420reg4,w
		movwf	DATAO
		call 	WR_CH1	 
		movlw	0x05		; Serial Audio Input Port Data Format (5)
		movwf	MAP		 
		movf	CH1_8420reg5,w
		movwf	DATAO
		call 	WR_CH1	 
		movlw	0x06		; Serial Audio Output Port Data Format (6)
		movwf	MAP		 
		movf	CH1_8420reg6,w
		movwf	DATAO
		call 	WR_CH1	 
		movlw	0x09		; Interupt 1 Register Mask (9)
		movwf	MAP		 
		movf	CH1_8420reg9,w
		movwf	DATAO
		call 	WR_CH1	 
		movlw	0x11		; Receive Error Mask (17)
		movwf	MAP		 
		movf	CH1_8420reg17,w
		movwf	DATAO
		call 	WR_CH1	 
		movlw	0x12		; Channel Status Data Buffer Control (18)
		movwf	MAP		 
		movf	CH1_8420reg18,w
		movwf	DATAO
		call 	WR_CH1	 

		;------------  flush to REF ---------------------

		movlw	0x01		; Miscellaneous Control 1 (1)
		movwf	MAP
#ifdef	D8206
		bsf CH2_8420reg1,3	;dither off for 8206 dsb july 24
#endif		 		 
		movf	CH2_8420reg1,w
		movwf	DATAO
		call 	WR_CH2
		movlw	0x02		; Miscellaneous Control 2 (2)
		movwf	MAP		 
		movf	CH2_8420reg2,w
		movwf	DATAO
		call 	WR_CH2
		movlw	0x03		; MAP: DATAFLOW CNTRL (3)
		movwf	MAP
	 	

		movf	CH2_8420reg3,w
		movwf	DATAO
		call 	WR_CH2
		movlw	0x04		; MAP: CLOCKFLOW CNTRL (4)
		movwf	MAP		 
		movf	CH2_8420reg4,w
		movwf	DATAO
		call 	WR_CH2
		movlw	0x05		; Serial Audio Input Port Data Format (5)
		movwf	MAP		 
		movf	CH2_8420reg5,w
		movwf	DATAO
		call 	WR_CH2
		movlw	0x06		; Serial Audio Output Port Data Format (6)
		movwf	MAP		 
		movf	CH2_8420reg6,w
		movwf	DATAO
		call 	WR_CH2
		movlw	0x09		; Interupt 1 Register Mask (9)
		movwf	MAP		 
		movf	CH2_8420reg9,w
		movwf	DATAO
		call 	WR_CH2
		movlw	0x11		; Receive Error Mask (17)
		movwf	MAP		 
		movf	CH2_8420reg17,w
		movwf	DATAO
		call 	WR_CH2
		movlw	0x12		; Channel Status Data Buffer Control (18)
		movwf	MAP		 
		movf	CH2_8420reg18,w
		movwf	DATAO
		call 	WR_CH2
		return

;***********************************************************************************************************************
; This routine make exchange session to ALTERA (and to SHARC across ALTERA).
;***********************************************************************************************************************
Link_to_ALTERA
    		bcf 	ALTERA_A1		; address 00 - LSB ----------------------------------------------------
    		bcf 	ALTERA_A0
		movlw	0xe4			
		movwf 	SSPBUF			; send dummy byte for clock pulses
		call	SSP_RDY_WAIT
    		bcf 	ALTERA_CS
		movf	TO_ALTERA0,w
		movwf 	SSPBUF
		call	SSP_RDY_WAIT
		movf	SSPBUF,w		; send byte 0
		movwf	FROM_ALTERA0
    		bsf 	ALTERA_CS

    		bcf 	ALTERA_A1		; address 01 ----------------------------------------------------
    		bsf 	ALTERA_A0
		movlw	0xe4			
		movwf 	SSPBUF			; send dummy byte for clock pulses
		call	SSP_RDY_WAIT
    		bcf 	ALTERA_CS
		movf	TO_ALTERA1,w
		movwf 	SSPBUF			; send byte 1
		call	SSP_RDY_WAIT
		movf	SSPBUF,w
		movwf	FROM_ALTERA1
    		bsf 	ALTERA_CS

    		bsf 	ALTERA_A1		; address 10 -  - MSB  ----------------------------------------------------
    		bcf 	ALTERA_A0
		movlw	0xe4			
		movwf 	SSPBUF			; send dummy byte for clock pulses
		call	SSP_RDY_WAIT
    		bcf 	ALTERA_CS
		movf	TO_ALTERA2,w
		iorlw	AUD_OUTPUT_ROUTE	; routing outputs of cs8420s
		movwf 	SSPBUF			; send byte 2
		call	SSP_RDY_WAIT
		movf	SSPBUF,w
		movwf	FROM_ALTERA2
    		bsf 	ALTERA_CS

    		bsf 	ALTERA_A1		; address 11 - communicate to SHARC  ----------------------------------------------------
    		bsf 	ALTERA_A0
		movlw	0xe4			
		movwf 	SSPBUF			; send dummy byte for clock pulses
		call	SSP_RDY_WAIT
    		bcf 	ALTERA_CS
		movf	TO_ALTERA3,w
		movwf 	SSPBUF			; send byte 3
		call	SSP_RDY_WAIT
		movf	SSPBUF,w
		movwf	FROM_ALTERA3
    		bsf 	ALTERA_CS

		return	

;************************************************************************************************************************
; This routine packing MODE1,MODE2,CODE1,CODE2 into TO_ALTERA3 reg for xmiting to sharc
;************************************************************************************************************************
; Whole cycle consist of 16 bytes to transmit sequencively. Each byte has following format "AAAADDDD", 
; where AAAA - 4 bit address, DDDD - 4 bit data. 
; In 0,1 bytes we transmit FRAME_CODE; 2 byte is reserved; in 3rd byte - PRODUCT_NUMBER
; in 4,5 - MODE1 reg; in 6,7 - MODE2; in 8,9 - CODE1; in a,b - CODE2; in c,d - CODE3; in e,f - CODE4;

#ifdef	SHARC_EXIST
Link_to_SHARC

		switch	sharc_adr_xmit, ltsx_PCL, 0xf	; this is SWITCH macros. 
ltsx_PCL	addwf 	pcl,f				; ADDWF PCL -  should be always follow line with SWITCH macros.
		goto	ltsx_0_handler	; xmit framecode
		goto	ltsx_1_handler	; xmit framecode
		goto	ltsx_2_handler	; xmit reserved
		goto	ltsx_3_handler	; xmit product_number
		goto	ltsx_4_handler	; xmit mode1
		goto	ltsx_5_handler	; xmit mode1
		goto	ltsx_6_handler	; xmit mode2
		goto	ltsx_7_handler	; xmit mode2
		goto	ltsx_8_handler	; xmit code1
		goto	ltsx_9_handler	; xmit code1
		goto	ltsx_a_handler	; xmit code2
		goto	ltsx_b_handler	; xmit code2
		goto	ltsx_c_handler	; xmit code3
		goto	ltsx_d_handler	; xmit code3
		goto	ltsx_e_handler	; xmit code4
		goto	ltsx_f_handler	; xmit code4
ltsx_0_handler	; ----------------------------------- FRAME_CODE ----------------------------------------
		movlw	FRAME_CODE
		movwf	sharc_data_xmit
		movwf	TO_ALTERA3		; send MS 4bit of byte
		swapf	TO_ALTERA3,f
		CALL	ltxs_add_address		
		incf	sharc_adr_xmit,f
		return
ltsx_1_handler	; ----------------------------------- FRAME_CODE ----------------------------------------
		movf	sharc_data_xmit,w
		movwf	TO_ALTERA3		; send LS 4bit of byte
		CALL	ltxs_add_address		
		incf	sharc_adr_xmit,f
		return
ltsx_2_handler	; ----------------------------------- reserved ----------------------------------------
		movlw	0x00
		movwf	sharc_data_xmit
		movwf	TO_ALTERA3		; send MS 4bit of byte
		swapf	TO_ALTERA3,f
		CALL	ltxs_add_address		
		incf	sharc_adr_xmit,f
		return
ltsx_3_handler	; ----------------------------------- PRODUCT_NUMBER ----------------------------------------
		movlw	PRODUCT_NUMBER
		movwf	TO_ALTERA3		; send LS 4bit of byte
		CALL	ltxs_add_address		
		incf	sharc_adr_xmit,f
		return
ltsx_4_handler	; ----------------------------------- MODE1 ----------------------------------------
		movf	mode1,w
		movwf	sharc_data_xmit
		movwf	TO_ALTERA3		; send MS 4bit of byte
		swapf	TO_ALTERA3,f
		CALL	ltxs_add_address		
		incf	sharc_adr_xmit,f
		return
ltsx_5_handler	; ----------------------------------- MODE1 ----------------------------------------
		movf	sharc_data_xmit,w
		movwf	TO_ALTERA3		; send LS 4bit of byte
		CALL	ltxs_add_address		
		incf	sharc_adr_xmit,f
		return
ltsx_6_handler	; ----------------------------------- MODE2 ----------------------------------------
		movf	mode2,w
		movwf	sharc_data_xmit
		movwf	TO_ALTERA3		; send MS 4bit of byte
		swapf	TO_ALTERA3,f
		CALL	ltxs_add_address		
		incf	sharc_adr_xmit,f
		return
ltsx_7_handler	; ----------------------------------- MODE2 ----------------------------------------
		movf	sharc_data_xmit,w
		movwf	TO_ALTERA3		; send LS 4bit of byte
		CALL	ltxs_add_address		
		incf	sharc_adr_xmit,f
		return
ltsx_8_handler	; ----------------------------------- CODE1 ---------------------------------
		;movf	code1,w
		movlw	197
		btfsc	G_20dBFS_12dBFS
		movlw	129
		movwf	sharc_data_xmit
		movwf	TO_ALTERA3		; send MS 4bit of byte
		swapf	TO_ALTERA3,f
		CALL	ltxs_add_address		
		incf	sharc_adr_xmit,f
		return
ltsx_9_handler	; ----------------------------------- CODE1 ---------------------------------
		movf	sharc_data_xmit,w
		movwf	TO_ALTERA3		; send LS 4bit of byte
		CALL	ltxs_add_address		
		incf	sharc_adr_xmit,f
		return
ltsx_a_handler	; ----------------------------------- CODE2 ---------------------------------
		;movf	code2,w
		movlw	197
		btfsc	G_20dBFS_12dBFS
		movlw	129
		movwf	sharc_data_xmit
		movwf	TO_ALTERA3		; send MS 4bit of byte
		swapf	TO_ALTERA3,f
		CALL	ltxs_add_address		
		incf	sharc_adr_xmit,f
		return
ltsx_b_handler	; ----------------------------------- CODE2 ---------------------------------
		movf	sharc_data_xmit,w
		movwf	TO_ALTERA3		; send LS 4bit of byte
		CALL	ltxs_add_address		
		incf	sharc_adr_xmit,f
		return
ltsx_c_handler	; ----------------------------------- CODE3 ---------------------------------
		movf	code3,w
		movwf	sharc_data_xmit
		movwf	TO_ALTERA3		; send MS 4bit of byte
		swapf	TO_ALTERA3,f
		CALL	ltxs_add_address		
		incf	sharc_adr_xmit,f
		return
ltsx_d_handler	; ----------------------------------- CODE3 ---------------------------------
		movf	sharc_data_xmit,w
		movwf	TO_ALTERA3		; send LS 4bit of byte
		CALL	ltxs_add_address		
		incf	sharc_adr_xmit,f
		return
ltsx_e_handler	; ----------------------------------- CODE4 ---------------------------------
		movf	code4,w
		movwf	sharc_data_xmit
		movwf	TO_ALTERA3		; send MS 4bit of byte
		swapf	TO_ALTERA3,f
		CALL	ltxs_add_address		
		incf	sharc_adr_xmit,f
		return
ltsx_f_handler	; ----------------------------------- CODE4 ---------------------------------
		movf	sharc_data_xmit,w
		movwf	TO_ALTERA3		; send LS 4bit of byte
		CALL	ltxs_add_address		
		clrf	sharc_adr_xmit
		return
ltxs_add_address ; ----------------------------------------------------------------------------
		movf	TO_ALTERA3,w
		andlw	0x0f
		movwf	TO_ALTERA3
		movf	sharc_adr_xmit,w
		movwf	temp
		swapf	temp,w		
		andlw	0xf0
		iorwf	TO_ALTERA3,f
		return
#endif


