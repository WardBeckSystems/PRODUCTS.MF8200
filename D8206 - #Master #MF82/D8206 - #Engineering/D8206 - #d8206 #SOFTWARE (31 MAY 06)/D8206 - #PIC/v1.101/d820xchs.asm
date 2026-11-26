;********************************************************************************************************************
;********************************************************************************************************************
; AES channel status data,  AES channel status data, AES channel status data, AES channel status data
;********************************************************************************************************************
;********************************************************************************************************************

CHAN_STATUS_FS_NOT_IND	equ 	B'00000000'
CHAN_STATUS_FS_32K	equ 	B'00000011'
CHAN_STATUS_FS_44K	equ 	B'00000010'
CHAN_STATUS_FS_48K	equ 	B'00000001'

;********************************************************************************************************************
; This is routines that initializing channel status data in CH1_8420 and CH2_8420
;********************************************************************************************************************
init_channel_status
	; ----------------------------------------------------------------------------------------------
	#ifdef	TWO_C8420_ONBOARD_EXIST
		clrf	chan_status_stp
		CALL 	chan_status_fill_reg
		CALL	CH1_disable_DE		; CH1
		movlw	CHAN_STAT_BUF_BEG_CH1		
		movwf	FSR
		bcf	CH_sel,0
		CALL 	chan_status_write
		CALL	CH1_enable_EF 
		CALL	CH2_disable_DE		; CH2
		movlw	CHAN_STAT_BUF_BEG_CH2
		movwf	FSR
		bsf	CH_sel,0
		CALL 	chan_status_write
		CALL	CH2_enable_EF 
	#else
		CALL	CH2_enable_EF 
		CALL	CH2_enable_DE 
	#endif	
		return

;**********************************************************************************************************************
; This is routines that processing channel status data in CH1_8420 and CH2_8420
;**********************************************************************************************************************
channel_status_proc
	#ifdef	TWO_C8420_ONBOARD_EXIST
		clrf	temp		
		switch	chan_status_stp, csp_PCL, 0x7	; this is SWITCH macros. 
csp_PCL		addwf 	pcl,f				; should be always follow line with SWITCH macros.
		goto	chan_status_set_DE_CH1	; STEP 0x00 :	
		goto	chan_status_read_CH1	; STEP 0x01 : read channel status of CH1 in internal buffer	
		goto	chan_status_set_DE_CH2	; STEP 0x02 : 	
		goto	chan_status_read_CH2	; STEP 0x03 : read channel status of CH1 in internal buffer	 	
		goto	chan_status_OUT		; STEP 0x04 : routing channel status data between CH1 & CH2	
		goto	chan_status_fs_CH	; STEP 0x05 : insert fs value from reference CH
		goto	chan_status_write_CH1	; STEP 0x06 : write channel status into CH1
		goto	chan_status_write_CH2	; STEP 0x07 : write channel status into CH2

		CALL	init_channel_status
	#endif
		return

;------------------------------------------------------------------------------ STEP 0x00		
chan_status_set_DE_CH1
	#ifndef	D8206
		btfss	CH1_8420_LOCKED		; is CH1 locked ?
		goto	css_end_CH1

		CALL	CH1_read_interupt_reg 
		btfss	DATAI,1		; EFTC interruption ?
		return
		CALL	CH1_disable_EF
		CALL	CH1_read_interupt_reg 	; clear interupt reg
		CALL	CH1_enable_DE 
css_end_CH1
	#endif
		incf	chan_status_stp,f
		return
;------------------------------------------------------------------------------ STEP 0x01		
chan_status_read_CH1
	#ifndef	D8206
		btfss	CH1_8420_LOCKED		; is CH1 locked ?
		goto	csr_end_CH1

		CALL	CH1_read_interupt_reg 
		btfss	DATAI,2		; DETC interruption ?
		return
		CALL	CH1_disable_DE 
		movlw	CHAN_STAT_BUF_BEG_CH1
		movwf	FSR
		bcf	CH_sel,0
		CALL 	chan_status_read	

		bsf	STATUS,5		; set bank 1  for access to registers 
		movf	chan_status_b0_CH1,w
		bcf	STATUS,5		; set bank 0  for access to registers 
		movwf	chan_status_b0_inp_CH1
		bsf	STATUS,5		; set bank 1  for access to registers 
		movf	chan_status_b1_CH1,w
		bcf	STATUS,5		; set bank 0  for access to registers 
		movwf	chan_status_b1_inp_CH1
		bsf	STATUS,5		; set bank 1  for access to registers 
		movf	chan_status_b2_CH1,w
		bcf	STATUS,5		; set bank 0  for access to registers 
		movwf	chan_status_b2_inp_CH1
		bsf	STATUS,5		; set bank 1  for access to registers 
		movf	chan_status_b3_CH1,w
		bcf	STATUS,5		; set bank 0  for access to registers 
		movwf	chan_status_b3_inp_CH1
		bsf	STATUS,5		; set bank 1  for access to registers 
		movf	chan_status_b4_CH1,w
		bcf	STATUS,5		; set bank 0  for access to registers 
		movwf	chan_status_b4_inp_CH1
csr_end_CH1
	#endif
		incf	chan_status_stp,f
		return
;------------------------------------------------------------------------------ STEP 0x02		
chan_status_set_DE_CH2
	#ifdef	D8206
		btfsc	VID_AUD
		goto	css_end_CH2
	#endif
		btfss	CH2_8420_LOCKED		; is CH2 locked ?
		goto	css_end_CH2

		CALL	CH2_read_interupt_reg 
		btfss	DATAI,1		; EFTC interruption ?
		return
		CALL	CH2_disable_EF
		CALL	CH2_read_interupt_reg 	; clear interupt reg
		CALL	CH2_enable_DE
css_end_CH2 
		incf	chan_status_stp,f
		return
;------------------------------------------------------------------------------ STEP 0x03		
chan_status_read_CH2
	#ifdef	D8206
		btfsc	VID_AUD
		goto	csr_end_CH2
	#endif
		btfss	CH2_8420_LOCKED		; is CH2 locked ?
		goto	csr_end_CH2

		CALL	CH2_read_interupt_reg 
		btfss	DATAI,2		; DETC interruption ?
		return
		CALL	CH2_disable_DE 
		movlw	CHAN_STAT_BUF_BEG_CH2
		movwf	FSR
		bsf	CH_sel,0
		CALL 	chan_status_read	

		bsf	STATUS,5		; set bank 1  for access to registers 
		movf	chan_status_b0_CH2,w
		bcf	STATUS,5		; set bank 0  for access to registers 
		movwf	chan_status_b0_inp_CH2
		bsf	STATUS,5		; set bank 1  for access to registers 
		movf	chan_status_b1_CH2,w
		bcf	STATUS,5		; set bank 0  for access to registers 
		movwf	chan_status_b1_inp_CH2
		bsf	STATUS,5		; set bank 1  for access to registers 
		movf	chan_status_b2_CH2,w
		bcf	STATUS,5		; set bank 0  for access to registers 
		movwf	chan_status_b2_inp_CH2
		bsf	STATUS,5		; set bank 1  for access to registers 
		movf	chan_status_b3_CH2,w
		bcf	STATUS,5		; set bank 0  for access to registers 
		movwf	chan_status_b3_inp_CH2
		bsf	STATUS,5		; set bank 1  for access to registers 
		movf	chan_status_b4_CH2,w
		bcf	STATUS,5		; set bank 0  for access to registers 
		movwf	chan_status_b4_inp_CH2
csr_end_CH2
		incf	chan_status_stp,f
		return
;------------------------------------------------------------------------------ STEP 0x04		
; This routing for coping channel status data from one ch to another
;------------------------------------------------------------------------

chan_status_OUT
	#ifdef	D8205		; if its D8207,D8206 - return
		movf	MODE2,w		; output 1
		andlw	0x0f
		movwf	temp
		
		sublw	B'00000001'	; In2->Out1, In1->Out2
		btfsc	STATUS,Z
		goto	cs_out_0
		movf	temp,w		
		sublw	B'00000000'	; In1->Out2
		btfsc	STATUS,Z
		goto	cs_out_1
		movf	temp,w		
		sublw	B'00000010'	; In1->Out2
		btfsc	STATUS,Z
		goto	cs_out_1
		movf	temp,w		
		sublw	B'00000011'	; In1->Out2
		btfsc	STATUS,Z
		goto	cs_out_1
		movf	temp,w		
		sublw	B'00000101'	; In2->Out1
		btfsc	STATUS,Z
		goto	cs_out_2
		movf	temp,w		
		sublw	B'00001001'	; In2->Out1
		btfsc	STATUS,Z
		goto	cs_out_2
		movf	temp,w		
		sublw	B'00001101'	; In2->Out1
		btfsc	STATUS,Z
		goto	cs_out_2
		goto	cs_out_end
cs_out_0
		CALL	chan_status_swap
		goto	cs_out_end
cs_out_1
		CALL	chan_status_copy_CH1_to_CH2
		goto	cs_out_end
cs_out_2
		CALL	chan_status_copy_CH2_to_CH1
cs_out_end
	#endif
	#ifdef	D8206		
		CALL 	chan_status_fill_reg
	#endif
		incf	chan_status_stp,f
		return
;------------------------------------------------------------------------------ STEP 0x05		
; This routing for processing FS value (48, 32, 44.1, 96  and  24bit, 20bit)
;------------------------------------------------------
chan_status_fs_CH

		switch	real_mode, cse_PCL, 0xf	; this is SWITCH macros. arg1=ORG of table, ARG2=table length
cse_PCL		addwf 	pcl,f			; should be always follow line with SWITCH macros.
		goto	cse_MODE_0_handler
		goto	cse_MODE_1_handler
		goto	cse_MODE_2_handler
		goto	cse_MODE_3_handler
		goto	cse_MODE_4_handler
		goto	cse_MODE_5_handler
		goto	cse_MODE_6_handler
		goto	cse_MODE_7_handler
		goto	cse_MODE_8_handler
		goto	cse_MODE_9_handler
		goto	cse_MODE_a_handler
		goto	cse_MODE_b_handler
		goto	cse_MODE_c_handler
		goto	cse_MODE_d_handler
		goto	cse_MODE_e_handler
		goto	cse_MODE_f_handler
cse_MODE_0_handler
cse_MODE_1_handler
cse_MODE_2_handler
cse_MODE_8_handler
cse_MODE_c_handler
cse_MODE_d_handler
cse_MODE_e_handler
cse_MODE_f_handler
		goto	cse_end
cse_MODE_7_handler	; fs from VIDEO
cse_MODE_b_handler	; fs from VIDEO
		#ifdef	ML6431_EXIST
		
		btfss	FS_48K_44K
		movlw	CHAN_STATUS_FS_48K	; sample rate 48K
		btfsc	FS_48K_44K
		movlw	CHAN_STATUS_FS_44K	; sample rate 44K
		movwf 	chan_status_fs
		CALL	chan_status_insert_fs_CH1
		CALL	chan_status_insert_fs_CH2
		#endif
		goto	cse_end
cse_MODE_3_handler	; fs from CH1
cse_MODE_5_handler	; fs from CH1
cse_MODE_9_handler	; fs from CH1
		CALL	chan_status_extract_fs_CH1
		CALL	chan_status_insert_fs_CH1
		CALL	chan_status_insert_fs_CH2
		goto	cse_end
cse_MODE_4_handler	; fs from CH2
cse_MODE_6_handler	; fs from CH2
cse_MODE_a_handler	; fs from CH2
		CALL	chan_status_extract_fs_CH2
		CALL	chan_status_insert_fs_CH1
		CALL	chan_status_insert_fs_CH2
cse_end
		CALL	chan_status_insert_24_20_CH1
		CALL	chan_status_insert_24_20_CH2

		incf	chan_status_stp,f
		return
;------------------------------------------------------------------------------ STEP 0x06		
chan_status_write_CH1
		movlw	CHAN_STAT_BUF_BEG_CH1
		movwf	FSR
		bcf	CH_sel,0
		CALL 	chan_status_write
		CALL	CH1_read_interupt_reg 		; clear interupt reg
		CALL	CH1_enable_EF 
		incf	chan_status_stp,f
		return
;------------------------------------------------------------------------------ STEP 0x07
chan_status_write_CH2
		movlw	CHAN_STAT_BUF_BEG_CH2
		movwf	FSR
		bsf	CH_sel,0
		CALL 	chan_status_write
		CALL	CH2_read_interupt_reg 		; clear interupt reg
		CALL	CH2_enable_EF 
		clrf	chan_status_stp
		return

;***********************************************************************************************************************
chan_status_extract_fs_CH2
		clrf	chan_status_fs

		btfss	chan_status_b0_inp_CH2,7	; test if it is prof mode or consumer
		goto 	csef_consum_CH2

		movf	chan_status_b0_inp_CH2,w 	; PROCESSING PROFESSIONAL BYTES FROM CH2
		andlw	0x03
		iorwf 	chan_status_fs,f
		return
csef_consum_CH2			; PROCESSING CONSUMER BYTES FROM CH2
		movf	chan_status_b3_inp_CH2,w	
		andlw	0xf0
		movwf	temp
		movlw	B'00000000'	;44k1
		subwf 	temp,w
		btfsc	STATUS,Z
		goto	csef_44k_CH2
		movlw	B'01000000'	;48k
		subwf 	temp,w
		btfsc	STATUS,Z
		goto	csef_48k_CH2
		movlw	B'11000000'	;32k
		subwf 	temp,w
		btfsc	STATUS,Z
		goto	csef_32k_CH2
		movlw	CHAN_STATUS_FS_NOT_IND	; Sample rate not indicated
		goto 	csef_dto_CH2
csef_32k_CH2	movlw	CHAN_STATUS_FS_32K	; sample rate 32K
		goto 	csef_dto_CH2
csef_48k_CH2	movlw	CHAN_STATUS_FS_48K	; sample rate 48K
		goto 	csef_dto_CH2
csef_44k_CH2	movlw	CHAN_STATUS_FS_44K	; sample rate 44K
		goto 	csef_dto_CH2
csef_dto_CH2	movwf 	chan_status_fs
		return

;-------------------------------------------------------------------------------------		
chan_status_extract_fs_CH1
		clrf	chan_status_fs
		btfss	chan_status_b0_inp_CH1,7	; synh audio: test if it is prof mode or consumer
		goto 	csef_consum_CH1

		movf	chan_status_b0_inp_CH1,w 	; PROCESSING PROFESSIONAL BYTES FROM CH2
		andlw	0x03
		iorwf 	chan_status_fs,f
		return
csef_consum_CH1			; PROCESSING CONSUMER BYTES FROM CH2
		movf	chan_status_b3_inp_CH1,w	
		andlw	0xf0
		movwf	temp
		movlw	B'00000000'	;44k1
		subwf 	temp,w
		btfsc	STATUS,Z
		goto	csef_44k_CH1
		movlw	B'01000000'	;48k
		subwf 	temp,w
		btfsc	STATUS,Z
		goto	csef_48k_CH1
		movlw	B'11000000'	;32k
		subwf 	temp,w
		btfsc	STATUS,Z
		goto	csef_32k_CH1
		movlw	CHAN_STATUS_FS_NOT_IND	; Sample rate not indicated
		goto 	csef_dto_CH1
csef_32k_CH1	movlw	CHAN_STATUS_FS_32K	; sample rate 32K
		goto 	csef_dto_CH1
csef_48k_CH1	movlw	CHAN_STATUS_FS_48K	; sample rate 48K
		goto 	csef_dto_CH1
csef_44k_CH1	movlw	CHAN_STATUS_FS_44K	; sample rate 44K
		goto 	csef_dto_CH1
csef_dto_CH1	movwf 	chan_status_fs
		return

;-------------------------------------------------------------------------------------		
chan_status_insert_24_20_CH1

		bsf	STATUS,5		; set bank 1  for access to registers 

		btfss	chan_status_b0_CH1,7	; synh audio: test if it is prof mode or consumer
		goto 	csi_24_20_end_CH1

		movlw	0x03		; mask 
		andwf	chan_status_b2_CH1,f		; prepare chan_status_b2_CH1
		bcf	STATUS,5		; set bank 0  for access to registers 

		btfsc 	W_24bit_20bit	;0=24bit , 1=20bit
		movlw	B'00110000'
		btfss 	W_24bit_20bit	;0=24bit , 1=20bit
		movlw	B'00110100'

		andlw	B'11111100'	; MASK

		bsf	STATUS,5		; set bank 1  for access to registers 
		iorwf	chan_status_b2_CH1,f

csi_24_20_end_CH1
		bcf	STATUS,5		; set bank 0  for access to registers 
		return

;-------------------------------------------------------------------------------------		
chan_status_insert_24_20_CH2

		bsf	STATUS,5		; set bank 1  for access to registers 

		btfss	chan_status_b0_CH2,7	; synh audio: test if it is prof mode or consumer
		goto 	csi_24_20_end_CH2

		movlw	0x03		; mask 
		andwf	chan_status_b2_CH2,f		; prepare chan_status_b2_CH2
		bcf	STATUS,5		; set bank 0  for access to registers 

		btfsc 	W_24bit_20bit	;0=24bit , 1=20bit
		movlw	B'00110000'
		btfss 	W_24bit_20bit	;0=24bit , 1=20bit
		movlw	B'00110100'

		andlw	B'11111100'	; MASK

		bsf	STATUS,5		; set bank 1  for access to registers 
		iorwf	chan_status_b2_CH2,f

csi_24_20_end_CH2
		bcf	STATUS,5		; set bank 0  for access to registers 
		return
;-------------------------------------------------------------------------------------		
chan_status_insert_fs_CH1
		bsf	STATUS,5		; set bank 1  for access to registers 

		btfss	chan_status_b0_CH1,7	; test if this channel consumer?
		goto 	csi_fs_CH1

		movlw	0xfc		; mask 
		andwf	chan_status_b0_CH1,f		; prepare chan_status_b2_CH1
		bcf	STATUS,5		; set bank 0  for access to registers 

		movf	chan_status_fs,w 	
		andlw	0x03
		bsf	STATUS,5		; set bank 1  for access to registers 
		iorwf 	chan_status_b0_CH1,f
csi_fs_CH1
		bcf	STATUS,5		; set bank 0  for access to registers 
		return
;-------------------------------------------------------------------------------------		
chan_status_insert_fs_CH2
		bsf	STATUS,5		; set bank 1  for access to registers 

		btfss	chan_status_b0_CH2,7	; test if this channel consumer?
		goto 	csi_fs_CH2

		movlw	0xfc		; mask 
		andwf	chan_status_b0_CH2,f		; prepare chan_status_b2_CH2
		bcf	STATUS,5		; set bank 0  for access to registers 

		movf	chan_status_fs,w 	
		andlw	0x03
		bsf	STATUS,5		; set bank 1  for access to registers 
		iorwf 	chan_status_b0_CH2,f
csi_fs_CH2
		bcf	STATUS,5		; set bank 0  for access to registers 
		return

;---------------------------------------------------------------------------------------------------------------------
chan_status_copy_CH1_to_CH2

		movlw	CHAN_STAT_BUF_BEG_CH1
		movwf	temp
		movlw	CHAN_STAT_BUF_BEG_CH2
		movwf	temp1

csc12
		movf	temp,w			; pointer to buffer 1
		movwf	FSR	

		bsf	STATUS,5		; set bank 1  for access to registers 
		movf 	INDF,w
		movwf	temp1_in_bank1		; used as temp reg for data from CH1
		bcf	STATUS,5		; set bank 0  for access to registers 

		movf	temp1,w			; pointer to buffer 2
		movwf	FSR	

		bsf	STATUS,5		; set bank 1  for access to registers 
		movf 	temp1_in_bank1,w
		movwf 	INDF
		bcf	STATUS,5		; set bank 0  for access to registers 

		incf	temp,f			; increment pointers
		incf	temp1,f

		movf	temp,w
		sublw	CHAN_STAT_BUF_BEG_CH2
		btfss	STATUS,Z
		goto	csc12

		return

;---------------------------------------------------------------------------------------------------------------------
chan_status_copy_CH2_to_CH1

		movlw	CHAN_STAT_BUF_BEG_CH1
		movwf	temp
		movlw	CHAN_STAT_BUF_BEG_CH2
		movwf	temp1

csc21
		movf	temp1,w			; pointer to buffer 2
		movwf	FSR	

		bsf	STATUS,5		; set bank 1  for access to registers 
		movf 	INDF,w
		movwf	temp1_in_bank1		; used as temp reg for data from CH2
		bcf	STATUS,5		; set bank 0  for access to registers 

		movf	temp,w			; pointer to buffer 1
		movwf	FSR	

		bsf	STATUS,5		; set bank 1  for access to registers 
		movf 	temp1_in_bank1,w
		movwf 	INDF
		bcf	STATUS,5		; set bank 0  for access to registers 

		incf	temp,f			; increment pointers
		incf	temp1,f

		movf	temp,w
		sublw	CHAN_STAT_BUF_BEG_CH2
		btfss	STATUS,Z
		goto	csc21

		return

;---------------------------------------------------------------------------------------------------------------------
chan_status_swap

		movlw	CHAN_STAT_BUF_BEG_CH1
		movwf	temp
		movlw	CHAN_STAT_BUF_BEG_CH2
		movwf	temp1

css

		movf	temp,w			; pointer to buffer 1
		movwf	FSR	

		bsf	STATUS,5		; set bank 1  for access to registers 
		movf 	INDF,w
		movwf	temp1_in_bank1		; used as temp reg for data from CH1
		bcf	STATUS,5		; set bank 0  for access to registers 

		movf	temp1,w			; pointer to buffer 2
		movwf	FSR	

		bsf	STATUS,5		; set bank 1  for access to registers 
		movf 	INDF,w
		movwf	temp2_in_bank1		; used as temp reg for data from CH2
		movf 	temp1_in_bank1,w
		movwf 	INDF
		bcf	STATUS,5		; set bank 0  for access to registers 

		movf	temp,w			; pointer to buffer 1
		movwf	FSR	

		bsf	STATUS,5		; set bank 1  for access to registers 
		movf 	temp2_in_bank1,w
		movwf 	INDF
		bcf	STATUS,5		; set bank 0  for access to registers 
		
		incf	temp,f			; increment pointers
		incf	temp1,f

		movf	temp,w
		sublw	CHAN_STAT_BUF_BEG_CH2
		btfss	STATUS,Z
		goto	css

		return
;---------------------------------------------------------------------------------------------------------------------
chan_status_read
		movlw	0x37
		movwf	temp

		movlw	0x20		; 8420 channel buffer byte 0 
		movwf	MAP		; 

csr
		CALL 	RD_CH
		movf	DATAI,w

		bsf	STATUS,5		; set bank 1  for access to registers 
		movwf 	INDF
		bcf	STATUS,5		; set bank 0  for access to registers 

		incf	FSR,f
		incf	MAP,f

		movf	MAP, w
		subwf	temp,w
		btfss	STATUS,Z
		goto	csr
		
		return
;---------------------------------------------------------------------------------------------------------------------
chan_status_write
		movlw	0x37
		movwf	temp

		movlw	0x20		; 8420 channel buffer byte 0 
		movwf	MAP		; 
csw
		bsf	STATUS,5		; set bank 1  for access to registers 
		movf 	INDF,w
		bcf	STATUS,5		; set bank 0  for access to registers 

		movwf	DATAO
		CALL 	WR_CH

		incf	FSR,f
		incf	MAP,f

		movf	MAP, w
		subwf	temp,w
		btfss	STATUS,Z
		goto	csw

		return
;-------------------------------------------------------------------------------------		
CH1_disable_DE 
		bsf	CH1_8420reg18, 3	; DETCI=1 Disable DE interupt
		CALL	CH1_8420_updt_reg18 
		return
CH1_disable_EF 
		bsf	CH1_8420reg18, 2	; EFTCI=1 Disable EF interupt
		CALL	CH1_8420_updt_reg18 
		return
CH1_enable_DE 
		bcf	CH1_8420reg18, 3	; DETCI=0 Enable DE interupt
		CALL	CH1_8420_updt_reg18 
		return
CH1_enable_EF 
		bcf	CH1_8420reg18, 2	; EFTCI=0 Enable EF interupt
		CALL	CH1_8420_updt_reg18 
		return
CH1_read_interupt_reg 
		movlw	0x07		; INTERRUPT REGISTER
		movwf	MAP		; 
		CALL 	RD_CH1
		return
CH1_8420_updt_reg18
		movlw	0x12		; Channel Status Data Buffer Control
		movwf	MAP		; 
		movf	CH1_8420reg18,w	; 
		movwf	DATAO		; 
		CALL 	WR_CH1
		return
;-------------------------------------------------------------------------------------		
CH2_disable_DE 
		bsf	CH2_8420reg18, 3	; DETCI=1 Disable DE interupt
		CALL	CH2_8420_updt_reg18 
		return
CH2_disable_EF 
		bsf	CH2_8420reg18, 2	; EFTCI=1 Disable EF interupt
		CALL	CH2_8420_updt_reg18 
		return
CH2_enable_DE 
		bcf	CH2_8420reg18, 3	; DETCI=0 Enable DE interupt
		CALL	CH2_8420_updt_reg18 
		return
CH2_enable_EF 
		bcf	CH2_8420reg18, 2	; EFTCI=0 Enable EF interupt
		CALL	CH2_8420_updt_reg18 
		return
CH2_read_interupt_reg 
		movlw	0x07		; INTERRUPT REGISTER
		movwf	MAP		; 
		CALL 	RD_CH2
		return
CH2_8420_updt_reg18
		movlw	0x12		; Channel Status Data Buffer Control
		movwf	MAP		; 
		movf	CH2_8420reg18,w	; 
		movwf	DATAO		; 
		CALL 	WR_CH2
		return
;-------------------------------------------------------------------------------------		
chan_status_fill_reg
		clrwdt
		bsf	STATUS,5		; set bank 1  for access to registers 
		movlw	B'10000001'	; prof. mode 48 kHz
		movwf	chan_status_b0_CH1
		movwf	chan_status_b0_CH2
		movlw	B'00000000'	; 
		movwf	chan_status_b1_CH1
		movwf	chan_status_b1_CH2
		movlw	B'00110100'	; Max 24 bit, 24 bit
		movwf	chan_status_b2_CH1
		movwf	chan_status_b2_CH2
		movlw	B'00000000'	;
		movwf	chan_status_b3_CH1
		movwf	chan_status_b3_CH2
		movlw	B'00000000'	;
		movwf	chan_status_b4_CH1
		movwf	chan_status_b4_CH2
		movlw	0x00
		movwf	chan_status_b5_CH1
		movwf	chan_status_b5_CH2
		movlw	0x01
		movwf	chan_status_b6_CH1
		movwf	chan_status_b6_CH2
		movwf	chan_status_b7_CH1
		movwf	chan_status_b7_CH2
		movwf	chan_status_b8_CH1
		movwf	chan_status_b8_CH2
		movwf	chan_status_b9_CH1
		movwf	chan_status_b9_CH2
		movwf	chan_status_b10_CH1
		movwf	chan_status_b10_CH2
		movwf	chan_status_b11_CH1
		movwf	chan_status_b11_CH2
		movwf	chan_status_b12_CH1
		movwf	chan_status_b12_CH2
		movwf	chan_status_b13_CH1
		movwf	chan_status_b13_CH2
		movlw	0x00
		movwf	chan_status_b14_CH1
		movwf	chan_status_b14_CH2
		movwf	chan_status_b15_CH1
		movwf	chan_status_b15_CH2
		movwf	chan_status_b16_CH1
		movwf	chan_status_b16_CH2
		movwf	chan_status_b17_CH1
		movwf	chan_status_b17_CH2
		movwf	chan_status_b18_CH1
		movwf	chan_status_b18_CH2
		movwf	chan_status_b19_CH1
		movwf	chan_status_b19_CH2
		movwf	chan_status_b20_CH1
		movwf	chan_status_b20_CH2
		movwf	chan_status_b21_CH1
		movwf	chan_status_b21_CH2
		movwf	chan_status_b22_CH1
		movwf	chan_status_b22_CH2
		bcf	STATUS,5		; set bank 0  for access to registers 
		return


