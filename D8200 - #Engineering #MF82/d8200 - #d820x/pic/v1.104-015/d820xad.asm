;********************************************************************************************************************
;********************************************************************************************************************
; AD conversion-hysterisis; AD conversion-hysterisis; AD conversion-hysterisis; AD conversion-hysterisis; 
;********************************************************************************************************************
;********************************************************************************************************************
#ifdef	SHARC_EXIST

;*******************************************************************
; This routine choose what analog input to use for AtoD 
; and store the results in "code1,code2,code3,code4" registers
; In total we proc. 4 channels from 4 analog pins of PIC
;*******************************************************************
AtoD_data_preparing
		btfsc	AD_GO
		return

		btfsc	AD_INP_CH_STEP2	
		goto 	sw_2

		btfsc	AD_INP_CH_STEP1
		goto 	sw_1

		movf	ad_res_reg,w		; store code for left ch	
		bsf	STATUS,5		; set bank 1  for access to registers 
		movwf	avrg_code
		movf	code1_avr1,w		; preparing for averaging
		movwf	avrg_1
		movf	code1_avr2,w
		movwf	avrg_2
		movf	code1_avr3,w
		movwf	avrg_3
		movf	code1_avr4,w
		movwf	avrg_4
		movlw	high (Average)		; load code page of function, because its placed in CODE PAGE1.
		movwf	PCLATH
		CALL 	Average			; smoothing the value
		bsf	STATUS,5		; set bank 1  for access to registers 
		movf	avrg_1,w
		movwf	code1_avr1		; restore avr registers
		movf	avrg_2,w
		movwf	code1_avr2
		movf	avrg_3,w
		movwf	code1_avr3
		movf	avrg_4,w
		movwf	code1_avr4
		movf	avrg_code,w		; preparing for hyster
		movwf	hstrz_code
		movf	code1_hst_storage,w
		movwf	hstrz_storage
		movf	code1_hst_cnt1,w
		movwf	hstrz_cnt1
		movf	code1_hst_cnt2,w
		movwf	hstrz_cnt2
		movf	code1_hst_flg,w
		movwf	hstrz_flg
		movlw	high (Hysterisis)	; load code page of function, because its placed in CODE PAGE1.
		movwf	PCLATH
		CALL 	Hysterisis		; make hysterisis
		bsf	STATUS,5		; set bank 1  for access to registers 
		movf	hstrz_storage,w		; restore hyst registers
		movwf	code1_hst_storage
		movf	hstrz_cnt1,w
		movwf	code1_hst_cnt1
		movf	hstrz_cnt2,w
		movwf	code1_hst_cnt2
		movf	hstrz_flg,w
		movwf	code1_hst_flg
		movf	hstrz_code,w
		bcf	STATUS,5		; set bank 0 
		movwf	code1			; save code byte
		movlw	ANAL_PIN2		; preparing for right chan AD 
		movwf	ANAL_INPUT
		bsf	AD_GO		
		bsf	AD_INP_CH_STEP1	; set ad_inp_ch_step: 01
		return
sw_1	
		movf	ad_res_reg,w		; store code for left ch	
		bsf	STATUS,5		; set bank 1  for access to registers 
		movwf	avrg_code
		movf	code2_avr1,w		; preparing for averaging
		movwf	avrg_1
		movf	code2_avr2,w
		movwf	avrg_2
		movf	code2_avr3,w
		movwf	avrg_3
		movf	code2_avr4,w
		movwf	avrg_4
		movlw	high (Average)		; load code page of function, because its placed in CODE PAGE1.
		movwf	PCLATH
		CALL 	Average			; smoothing the value
		bsf	STATUS,5		; set bank 1  for access to registers 
		movf	avrg_1,w
		movwf	code2_avr1		; restore avr registers
		movf	avrg_2,w
		movwf	code2_avr2
		movf	avrg_3,w
		movwf	code2_avr3
		movf	avrg_4,w
		movwf	code2_avr4
		movf	avrg_code,w		; preparing for hyster
		movwf	hstrz_code
		movf	code2_hst_storage,w
		movwf	hstrz_storage
		movf	code2_hst_cnt1,w
		movwf	hstrz_cnt1
		movf	code2_hst_cnt2,w
		movwf	hstrz_cnt2
		movf	code2_hst_flg,w
		movwf	hstrz_flg
		movlw	high (Hysterisis)	; load code page of function, because its placed in CODE PAGE1.
		movwf	PCLATH
		CALL 	Hysterisis		; make hysterisis
		bsf	STATUS,5		; set bank 1  for access to registers 
		movf	hstrz_storage,w		; restore hyst registers
		movwf	code2_hst_storage
		movf	hstrz_cnt1,w
		movwf	code2_hst_cnt1
		movf	hstrz_cnt2,w
		movwf	code2_hst_cnt2
		movf	hstrz_flg,w
		movwf	code2_hst_flg
		movf	hstrz_code,w
		bcf	STATUS,5		; set bank 0
		movwf	code2			; save code byte
		movlw	ANAL_PIN3		; preparing for remote left ch AD 
		movwf	ANAL_INPUT
		bsf	AD_GO
		bcf	AD_INP_CH_STEP1	; set ad_inp_ch_step: 10
		bsf	AD_INP_CH_STEP2
		return
sw_2
		btfsc	AD_INP_CH_STEP1
		goto 	sw_3

		movf	ad_res_reg,w		; store code for left ch	
		bsf	STATUS,5		; set bank 1  for access to registers 
		movwf	avrg_code
		movf	code3_avr1,w		; preparing for averaging
		movwf	avrg_1
		movf	code3_avr2,w
		movwf	avrg_2
		movf	code3_avr3,w
		movwf	avrg_3
		movf	code3_avr4,w
		movwf	avrg_4
		movlw	high (Average)		; load code page of function, because its placed in CODE PAGE1.
		movwf	PCLATH
		CALL 	Average			; smoothing the value
		bsf	STATUS,5		; set bank 1  for access to registers 
		movf	avrg_1,w
		movwf	code3_avr1		; restore avr registers
		movf	avrg_2,w
		movwf	code3_avr2
		movf	avrg_3,w
		movwf	code3_avr3
		movf	avrg_4,w
		movwf	code3_avr4
		movf	avrg_code,w		; preparing for hyster
		movwf	hstrz_code
		movf	code3_hst_storage,w
		movwf	hstrz_storage
		movf	code3_hst_cnt1,w
		movwf	hstrz_cnt1
		movf	code3_hst_cnt2,w
		movwf	hstrz_cnt2
		movf	code3_hst_flg,w
		movwf	hstrz_flg
		movlw	high (Hysterisis)	; load code page of function, because its placed in CODE PAGE1.
		movwf	PCLATH
		CALL 	Hysterisis		; make hysterisis
		bsf	STATUS,5		; set bank 1  for access to registers 
		movf	hstrz_storage,w		; restore hyst registers
		movwf	code3_hst_storage
		movf	hstrz_cnt1,w
		movwf	code3_hst_cnt1
		movf	hstrz_cnt2,w
		movwf	code3_hst_cnt2
		movf	hstrz_flg,w
		movwf	code3_hst_flg
		movf	hstrz_code,w
		bcf	STATUS,5		; set bank 0
		movwf	code3			; save code byte
		movlw	ANAL_PIN4		; preparing for remote right chan AD 
		movwf	ANAL_INPUT
		bsf	AD_GO
		bsf	AD_INP_CH_STEP1		; set ad_inp_ch_step: 11
		return
sw_3	
		movf	ad_res_reg,w		; store code for left ch	
		bsf	STATUS,5		; set bank 1  for access to registers 
		movwf	avrg_code
		movf	code4_avr1,w		; preparing for averaging
		movwf	avrg_1
		movf	code4_avr2,w
		movwf	avrg_2
		movf	code4_avr3,w
		movwf	avrg_3
		movf	code4_avr4,w
		movwf	avrg_4
		movlw	high (Average)		; load code page of function, because its placed in CODE PAGE1.
		movwf	PCLATH
		CALL 	Average			; smoothing the value
		bsf	STATUS,5		; set bank 1  for access to registers 
		movf	avrg_1,w
		movwf	code4_avr1		; restore avr registers
		movf	avrg_2,w
		movwf	code4_avr2
		movf	avrg_3,w
		movwf	code4_avr3
		movf	avrg_4,w
		movwf	code4_avr4
		movf	avrg_code,w		; preparing for hyster
		movwf	hstrz_code
		movf	code4_hst_storage,w
		movwf	hstrz_storage
		movf	code4_hst_cnt1,w
		movwf	hstrz_cnt1
		movf	code4_hst_cnt2,w
		movwf	hstrz_cnt2
		movf	code4_hst_flg,w
		movwf	hstrz_flg
		movlw	high (Hysterisis)	; load code page of function, because its placed in CODE PAGE1.
		movwf	PCLATH
		CALL 	Hysterisis		; make hysterisis
		bsf	STATUS,5		; set bank 1  for access to registers 
		movf	hstrz_storage,w		; restore hyst registers
		movwf	code4_hst_storage
		movf	hstrz_cnt1,w
		movwf	code4_hst_cnt1
		movf	hstrz_cnt2,w
		movwf	code4_hst_cnt2
		movf	hstrz_flg,w
		movwf	code4_hst_flg
		movf	hstrz_code,w
		bcf	STATUS,5		; set bank 0
		movwf	code4			; save code byte
		movlw	ANAL_PIN1		; preparing for left ch AD 
		movwf	ANAL_INPUT
		bsf	AD_GO
		bcf	AD_INP_CH_STEP1		; set ad_inp_ch_step: 00
		bcf	AD_INP_CH_STEP2
		return

;*******************************************************************
; 	AVERAGING FUNCTION
;*******************************************************************
; This function averaging 4 last bytes of code. Intermediate data are stored in 4 regs. 
; input(outputs):	avrg_code - current byte of code 
; 			avrg_1, avrg_2,avrg_3,avrg_4 - regs for intermediate meanings of code 

Average:	
		bsf	STATUS,5		; set bank 1  for access to registers 
		clrf	avrg_carry
		movf	avrg_3,w	; store new value in registers
		movwf	avrg_4
		movf	avrg_2,w
		movwf	avrg_3
		movf	avrg_1,w
		movwf	avrg_2
		movf	avrg_code,w
		movwf	avrg_1
		addwf	avrg_2,w	; summ 4 value with carry
		addcf 	avrg_carry,f
		addwf	avrg_3,w	
		addcf 	avrg_carry,f
		addwf	avrg_4,w	
		addcf 	avrg_carry,f
		movwf	avrg_code	; forming new smooth value
		rrf	avrg_code,f
		rrf	avrg_code,f
		movlw	0x3f
		andwf	avrg_code,f
		rlf 	avrg_carry,f
		rlf 	avrg_carry,f
		rlf 	avrg_carry,f
		rlf 	avrg_carry,f
		rlf 	avrg_carry,f
		rlf 	avrg_carry,f
		movlw	0xc0
		andwf	avrg_carry,w
		iorwf	avrg_code,f
		return

;******************************************************************************************************
; This routine make hysteresis of input AtoD code
;******************************************************************************************************
; This function  comparing current sample of code with storaged one. If it the same,+1 or -1 for 
; long period of time so locked and don't allow output code to bounce. Locking time is about 4 second.
; If difference became greater then threshold - unlock.

Hysterisis:	
		bsf	STATUS,5	; set bank 1  for access to registers 
		btfss	hstrz_flg,0	; check if flg =1 or =0
		goto	hsz_unlocked	 	 

		movlw	0x01		
		movwf	cmp_thrsh	; cmp_thrsh=1, so ignoring changes if input differ on -1, 0 ,+1 

		movf	hstrz_code,w	; (H==Input) ? 
		movwf	cmp_arg1
		movf	hstrz_storage,w	
		movwf	cmp_arg2
		movlw	high (comp_with_thrsh)	; load code page of function, because its placed in CODE PAGE1.
		movwf	PCLATH
		CALL	comp_with_thrsh
		movf	cmp_ret,w	; cmp_ret=0  if  H_R=Input_R
		btfss	STATUS,Z
		goto 	hsz_unlock_set

		movf	hstrz_storage,w	; Output=H
		movwf	hstrz_code
		return
hsz_unlocked:
		movf	hstrz_code,w	; (H==Input) ? 
		movwf	cmp_arg1
		movf	hstrz_storage,w	
		movwf	cmp_arg2
		movlw	high (comp_with_thrsh)	; load code page of function, because its placed in CODE PAGE1.
		movwf	PCLATH
		CALL	comp_with_thrsh
		movf	cmp_ret,w	; cmp_ret=0  if  H=Input
		btfsc	STATUS,Z
		goto 	hsz_lock_set

hsz_unlock_set:
		movlw	HSTRZ_CNT_NUM1
		movwf	hstrz_cnt1	; preset HSTRZ CNT 1
		movlw	HSTRZ_CNT_NUM2
		movwf	hstrz_cnt2	; preset HSTRZ CNT 2
		movf	hstrz_code,w	; H=Input
		movwf	hstrz_storage
		bcf	hstrz_flg,0
		return
hsz_lock_set:
		movf	hstrz_code,w	; H=Input
		movwf	hstrz_storage

		decfsz	hstrz_cnt1,f	; test counter 1
		return		
		decfsz	hstrz_cnt2,f	; test counter 2
		return		
		bsf	hstrz_flg,0
		return

;--------------------------------------------------------------------
; Compare difference of 2 values
;        RETURN:  if ( abs(cmp_arg1-cmp_arg2)>cmp_thrsh) cmp_ret=1; else cmp_ret=0;
;--------------------------------------------------------------------
comp_with_thrsh: 
		bsf	STATUS,5		; set bank 1  for access to registers 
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
		incf	cmp_ret,f		 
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
AtoD		btfss	AD_GO		; if ad_go is set then start AtoD
		return
		btfsc	AD_GO_STEP1
		goto	start_AtoD	; conversion
		btfsc	AD_GO_STEP2	; if flag is set then retrieve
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
		bsf	AD_GO_STEP1
		return
start_AtoD	bsf	ADCON0,2	
		bcf	AD_GO_STEP1
		bsf	AD_GO_STEP2
		return
AtoD_results	btfsc	ADCON0,2
		return
		bcf	AD_GO
		bcf	AD_GO_STEP1
		bcf	AD_GO_STEP2
		movf	ADRES,w
		movwf	ad_res_reg
		return
#endif
