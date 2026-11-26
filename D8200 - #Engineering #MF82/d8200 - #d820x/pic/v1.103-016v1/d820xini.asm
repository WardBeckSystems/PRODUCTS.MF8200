;*************************************************************************************************************************
;	INIT
;*************************************************************************************************************************

init		clrwdt

		BSF	STATUS,5	; set bank 1

		bcf 	ADCON1,PCFG2	; RA0 = A 	RA1 = A
		bcf 	ADCON1,PCFG1	; RA2 = A 	RA5 = A
		bcf	ADCON1,PCFG0	; RA3 = A ; ref
		movlw	0xef		; RA4	- digital output
		movwf	TRISA		; set portA 
		movlw	0xc0		; I2C pins in TRISTATE and data from altera in input
		movwf	TRISB		; set portB 
	;	movlw	0x10		; SCK, SDO for serial port make output
		movlw	0x11		; SCK, SDO for serial port make output
		movwf	TRISC		; set portC 
		clrf 	avrg_1
		clrf 	avrg_2
		clrf 	avrg_3
		clrf 	avrg_4
		clrf	code1_hst_flg
		clrf	code2_hst_flg
		clrf	code3_hst_flg
		clrf	code4_hst_flg
		clrf	hstrz_flg
		bcf	PCLATH,4	; make page 0 for code
		bcf	PCLATH,3	;
		movlw	HSTRZ_CNT_NUM1	; preset HSTRZ CNT 1
		movwf	hstrz_cnt1	
		movwf	code1_hst_cnt1	
		movwf	code2_hst_cnt1	
		movwf	code3_hst_cnt1	
		movwf	code4_hst_cnt1	

		movlw	HSTRZ_CNT_NUM2	; preset HSTRZ CNT 2
		movwf	hstrz_cnt2	
		movwf	code1_hst_cnt2	
		movwf	code2_hst_cnt2	
		movwf	code3_hst_cnt2	
		movwf	code4_hst_cnt2	

		BCF	STATUS,5	; set bank 0

		CALL 	delay

		clrf	PORTB
		bsf	LED_0
		bsf	LED_1
		bsf	LED_2
		bsf	LED_3

		bcf	RESET	; turn off all chips

		bsf	CS_8420_CH1
		bsf	CS_8420_CH2
		bsf	CS_SHARC
		bsf	ALTERA_CS
		clrf 	FLAG
		clrf 	chan_status_stp
		clrf	CH_sel
		bsf	RESET	; turn on all chips

		bsf	SSPCON,SSPEN	; serial port enable
		bsf	SSPCON,CKP	; clock polarity of SSP

		CALL 	delay

		clrf	lock
		clrf 	MODE1
		clrf 	MODE2
		clrf 	TO_ALTERA0
		clrf 	TO_ALTERA1
		clrf 	TO_ALTERA2
		clrf 	TO_ALTERA3
		CALL 	preset_chips
		CALL	init_modes


		CALL 	shut_off_AES_output_CH1
		CALL 	shut_off_AES_output_CH2
		CALL	flush8420reg

		CALL 	init_channel_status
		clrwdt

		movlw	SHARC_TIMEOUT_NUM2
		movwf	SHARC_timeout_cnt2
		movlw	SHARC_TIMEOUT_NUM1
		movwf	SHARC_timeout_cnt1

		bcf	SHARC_IN_INIT
		#ifdef	SHARC_EXIST
		bsf	SHARC_IN_INIT
		#endif

		return


;--------------------------------------- PRESET CHIPS -----------------------------------
preset_chips
		;----- preset ML6431 --------------------------------
		#ifdef	ML6431_EXIST
		CALL	set_ML6431_48	
		#endif

		;----- preset reference CS8420 --------------------------------

		clrwdt
		movlw	0x00		; default
		movwf	DATAO		; 
		movlw	0x01		; MAP: Miscellaneous Control 1
		movwf	MAP		; 
		call 	WR_CH2	 
		movlw	0x0A		; MAP: Int reg 1 mode register
		movwf	MAP		; 
		call 	WR_CH2	 
		movlw	0x0B		; MAP: Int reg 1 mode register
		movwf	MAP		; 
		call 	WR_CH2	 
		movlw	0x0C		; MAP: Int reg 2 register mask
		movwf	MAP		; 
		call 	WR_CH2	 
		movlw	0x0D		; MAP: Int reg 2 mode register
		movwf	MAP		; 
		call 	WR_CH2	 
		movlw	0x0E		; MAP: Int reg 2 mode register
		movwf	MAP		; 
		call 	WR_CH2	 
		movlw	0x12		; MAP: Channel Status Data buffer Control (18)
		movwf	MAP		; 
		call 	WR_CH2	 
		movlw	0x13		; MAP: User Data buffer Control (19)
		movwf	MAP		; 
		call 	WR_CH2	 

		clrf	CH2_8420reg1
		clrf	CH2_8420reg18
		clrwdt
		movlw	0x02		; MAP: Miscellaneous Control 2
		movwf	MAP		; 
		movlw	B'01000000'	; TRUNC=0, HOLD=10 (not change sampl) 
		movwf	CH2_8420reg2
		movwf	DATAO		; 
		call 	WR_CH2	 
		movlw	0x03		; MAP: DATAFLOW CNTRL
		movwf	MAP		; 
		movlw	B'01001100'	; AES->SER OUT, SER IN->AES, AES TX-OFF
		movwf	CH2_8420reg3
		movwf	DATAO		; 
		call 	WR_CH2	 
		movlw	0x04		; MAP: CLOCKFLOW CNTRL
		movwf	MAP		; 
		movlw	B'01000100'	; RMCK from SER IN 
		movwf	CH2_8420reg4
		movwf	DATAO		; 
		call 	WR_CH2	 
		movlw	0x05		; MAP: Serial INPUT
		movwf	MAP		; 
		movlw	B'00001000'	; Serial input right justified in slave mode, 24 bit
		movwf	CH2_8420reg5
		movwf	DATAO		; 
		call 	WR_CH2	 
		movlw	0x06		; MAP: Serial output
		movwf	MAP		; 
		movlw	B'00001000'	; Serial output right justified in slave mode, 24 bit
		movwf	CH2_8420reg6
		movwf	DATAO		; 
		call 	WR_CH2	 
		movlw	0x09		; MAP: Interrupt 1 Register Mask
		movwf	MAP		; 
		movlw	B'00000110'	; DETCM=1, EFTCM=1
		movwf	CH2_8420reg9
		movwf	DATAO		; 
		call 	WR_CH2	 
		movlw	0x11		; MAP: Receive Error Mask (17)
		movwf	MAP		; 
		movlw	B'00011110'	; Unmasking error bits
		movwf	CH2_8420reg17
		movwf	DATAO		; 
		call 	WR_CH2	 

		;----- preset main CS8420 ---------------------------------------
		clrwdt
		movlw	0x00		; default
		movwf	DATAO		; 
		movlw	0x01		; MAP: Miscellaneous Control 1
		movwf	MAP		; 
		call 	WR_CH1	 
		movlw	0x0A		; MAP: Int reg 1 mode register
		movwf	MAP		; 
		call 	WR_CH1	 
		movlw	0x0B		; MAP: Int reg 1 mode register
		movwf	MAP		; 
		call 	WR_CH1	 
		movlw	0x0C		; MAP: Int reg 2 register mask
		movwf	MAP		; 
		call 	WR_CH1	 
		movlw	0x0D		; MAP: Int reg 2 mode register
		movwf	MAP		; 
		call 	WR_CH1	 
		movlw	0x0E		; MAP: Int reg 2 mode register
		movwf	MAP		; 
		call 	WR_CH1	 
		movlw	0x12		; MAP: Channel Status Data buffer Control (18)
		movwf	MAP		; 
		call 	WR_CH1	 
		movlw	0x13		; MAP: User Data buffer Control (19)
		movwf	MAP		; 
		call 	WR_CH1	 

		clrwdt
		clrf	CH1_8420reg1
		clrf	CH1_8420reg18
		movlw	0x02		; MAP: Miscellaneous Control 2
		movwf	MAP		; 
		movlw	B'01000000'	; TRUNC=0, HOLD=10 (not change sampl) 
		movwf	CH1_8420reg2
		movwf	DATAO		; 
		call 	WR_CH1	 
		movlw	0x03		; MAP: DATAFLOW CNTRL
		movwf	MAP		; 
		movlw	B'01001100'	; AES->SER OUT, SER IN->AES, AES TX-OFF
		movwf	CH1_8420reg3
		movwf	DATAO		; 
		call 	WR_CH1	 
		movlw	0x04		; MAP: CLOCKFLOW CNTRL
		movwf	MAP		; 
		movlw	B'01000100'	; RMCK from SER IN 
		movwf	CH1_8420reg4
		movwf	DATAO		; 
		call 	WR_CH1	 
		movlw	0x05		; MAP: Serial INPUT
		movwf	MAP		; 
		movlw	B'00001000'	; Serial input right justified in slave mode, 24 bit
		movwf	CH1_8420reg5
		movwf	DATAO		; 
		call 	WR_CH1	 
		movlw	0x06		; MAP: Serial output
		movwf	MAP		; 
		movlw	B'00001000'	; Serial output right justified in slave mode, 24 bit
		movwf	CH1_8420reg6
		movwf	DATAO		; 
		call 	WR_CH1	 
		movlw	0x09		; MAP: Interrupt 1 Register Mask
		movwf	MAP		; 
		movlw	B'00000110'	; DETCM=1, EFTCM=1
		movwf	CH1_8420reg9
		movwf	DATAO		; 
		call 	WR_CH1	 
		movlw	0x11		; MAP: Receive Error Mask (17)
		movwf	MAP		; 
		movlw	B'00011110'	; Unmasking error bits
		movwf	CH1_8420reg17
		movwf	DATAO		; 
		call 	WR_CH1	 
		return

