;*************************************************************************************************************************
;                                            
;    Filename:      d820x.asm           software for D820x     
;    Date:          February 18, 2000         
;    File Version:  1.00                     
;                                            
;    Author:        Slava Lee                
;    Company:       WBS                      
;
;       revision:  1.01                     
;                                            
;         doug bascombe                
;       	1. Dither not working on d8207. Missing 'return' at dither on routine( in d820xswr.asm)also dither ch2 and ch1.
;		2. Outputs not muting on d8205 when audio input is lost.
;		
;	revision: 1.02
;	  tim clarke
;		1. Distorted audio on d8205.  Added run stop subroutine.
;
;	revision: 1.03
;	  tim clarke
;		1. Distorted audio on d8207. Added run stop subroutine.
;                
;*************************************************************************************************************************
;                                            
;     	Software to support D820x that is new prototype with 14 jumpers and both SPORTs of SHARC connected 
;	to altera. (2 channel mixer, sample rate convertor , test audio signal generator and so on)		     
;
;		The difference of this new board to compare the previous issue is:
;		1) AES Audio signals is buffered on input and outputs.
;		2) Both SHARC'S SPORTs are connected to cs8420s across Altera, so it's possible to organize two independent 
;		audio streams on this board with independent sample rates. PIC communicated with SHARC via the ALTERA and
;		occupying one of the audio stream of one of the SPORT. Each SPORT has 2 audio streams, so total possible 
; 		audio streams in current version of ALTRERA software is 3.
;		3) This board has two additional jumpers (total 14 ).
;		4) Two AES outputs of cs8420 can be routed to 3 outputs of board across Altera.
;		5) Jack output can be routed from CH1 or CH2 outs.
;		6) Frame synh can be routed to one of the output.
;	
;    Notes:    Some registers, related to AD conver., averaging and hysterisis, are placed  in bank1				
;    Notes:    Some proc, related to AD conver., averaging and hysterisis, are placed  in code page 1				
;*************************************************************************************************************************
;	Comm protocol with ALTERA:
;	PIC transmit to and receive from ALTERA 4 bytes:
;		byte 0: Internal regs of ALTERA	 MS
;		byte 1: Internal regs of ALTERA
;		byte 2: Internal regs of ALTERA  LS
;		byte 3: SHARC communication
;*************************************************************************************************************************
;	Comm protocol with SHARC:
;       PIC communicate with SHARC across ALTERA, useing 1 byte to transmit and receive 
;		byte to transmit: aaaadddd - (aaaa - 4 bit address, dddd - 4 bit data)
;				address altering from 00 to 0xff, so we transmit 16 nibbles
;				nibble 0 - MS part of Frame code 0xe4
;				nibble 1 - LS part of Frame code 0xe4
;				nibble 2 - reserved
;				nibble 3 - reserved
;				nibble 4 - MS part of MODE1 reg	( LOCK statuses and JMPers )
;				nibble 5 - LS part of MODE1 reg
;				nibble 6 - MS part of MODE2 reg	( JMPers )
;				nibble 7 - LS part of MODE2 reg
;				nibble 8 - MS part of CODE1 reg ( code value from internal POT Left)
;				nibble 9 - LS part of CODE1 reg 
;				nibble a - MS part of CODE2 reg ( code value from internal POT Right)
;				nibble b - LS part of CODE2 reg 
;				nibble c - MS part of CODE3 reg ( code value from remote POT Left)
;				nibble d - LS part of CODE3 reg 
;				nibble e - MS part of CODE4 reg ( code value from remote POT Right)
;				nibble f - LS part of CODE4 reg 
;		byte to receive: 11100100 - became frame code (0xE4) when SHARC finished booting, startup and ready. 
;*************************************************************************************************************************

	;list	p=16C73A
	#include "P16f73.INC"
	errorlevel	-302, -207, -205
    	__CONFIG   _CP_OFF & _WDT_ON & _BODEN_ON & _PWRTE_ON & _HS_OSC


	#include <d820x.h> 			 


WHOLE_RESET	org	0
		call 	init
		goto	main
	
		ORG 	4h
;**********************************************************
interupt	RETFIE

	#include <D820xINI.asm> 			 


;-----------------------------------------------------------------------------------------------------------------
main		clrwdt

		#ifdef	SHARC_EXIST
		movlw	high (AtoD_data_preparing)	; load code page of "AtoD_data_preparing" function. Its placed in PAGE1.
		movwf	PCLATH
		CALL	AtoD_data_preparing	; Choose what analog input (1 of 4) to convert, gathering data, make averaging&hysterisis 
		movlw	high (AtoD)		; load code page of "AtoD" function. Its placed in PAGE1.
		movwf	PCLATH
		CALL	AtoD			; A to D routine
			
		clrwdt
		movlw	high (Link_to_SHARC)	; load code page
		movwf	PCLATH
		CALL 	Link_to_SHARC		; prepare data to send to SHARC
		#endif
		CALL 	Link_to_ALTERA		; make exchange session to ALTERA (and across ALTERA to SHARC)
		#ifdef	SHARC_EXIST
		CALL 	SHARC_link_control	; analize data from SHARC. Check for TIMEOUT 
		#endif


		CALL 	jmp_input		; input jumpers state
		CALL 	debounce		; debounce JMPs

		CALL 	switch_8420_modes	; watch for locks of CH1 & CH2 and switch modes


		clrwdt
		CALL 	channel_status_proc	; update channel status blocks of CH1 and CH2

		CALL 	LED_processing		; watch for current modes and display state
		CALL	flush8420reg		; update all regs in cs8420s
		CALL	AES_output_control	; delayed switch_on of AES outputs when mode is changed

		#ifdef	D8207		; for D8207 we have a lot of spare time, so delay
		CALL	delay
		CALL	delay
		CALL	delay
		#endif

		#ifdef	D8206		; for D8206 we have a lot of spare time, so delay
;		CALL	delay
;		CALL	delay
;		CALL	delay
		#endif

		goto	main

;*************************************************************************************************************************
;*************************************************************************************************************************
;*************************************************************************************************************************
#ifdef 	D8206
;-----------------------------------------------------------------------------------------------------------------
init_modes
		CALL	set_MODE_f	; starting with internal mode with cs8420's PLLs plugged to SERIAL PORT
		movf	real_mode,w
		movwf	jmp_mode
		return
;-----------------------------------------------------------------------------------------------------------------
init_modes_after_SHARC_respond
		; It seems to be a specific in CS8420.
		; There are 2 input internal PLL can locked from: AES and SERIAL. 
		; Suppose on start up CS8420 was programed to lock from AES input. It wait while PLL locked 
		; and until this AES output is disabled. So if there is nothing on AES input on power up, then 
		; we cannot transmit test tone signal from SHARC. 
		; After first time CS8420 was locked it work fine. So solution is:
		; On start up we program CS8420s into mode f - that mean wait signal from SERIAL. 
		; As Frame synh exist from Altera so PLL locked.
		; Here after SHARC answer we analize jumpers state and switch modes.

		movlw	0xff
		movwf	MODE_XOR1
		movwf	MODE_XOR2
		CALL	MODE_change_analize	; read current state of JMP and switch mode
		movf	real_mode,w
		movwf	jmp_mode
		clrf	MODE_XOR1
		clrf	MODE_XOR2
		return
;-----------------------------------------------------------------------------------------------------------------
MODE_change_analize
		#ifdef	SHARC_EXIST
		btfsc 	SHARC_IN_INIT
		return
		#endif

		btfss	FS_48K_44K_XOR 	; check if 48k or 44k?
		goto 	sw_next0
		btfsc	FS_48K_44K
		;CALL	set_ML6431_44
		CALL	set_ML6431_48
		btfss	FS_48K_44K
		CALL	set_ML6431_48
sw_next0
		btfss	VID_AUD_XOR 	; check if VID or AUD reference?
		goto 	sw_next1
		btfsc	VID_AUD			;1=video, 0=audio
		CALL	set_MODE_7		; set video mode
		btfss	VID_AUD
		CALL	set_MODE_d		; set audio mode for D8206

		movf	real_mode,w		; set jmp_mode reg according to switched mode
		movwf	jmp_mode
sw_next1
		btfss	W_24bit_20bit_XOR 	; check if 20 or 24 bit?
		goto 	sw_next2
		btfsc	W_24bit_20bit		; 1=20 bit, 0=24 bit
		CALL	set_20bit
		btfss	W_24bit_20bit
		CALL	set_24bit
sw_next2
		return

;-----------------------------------------------------------------------------------------------------------------
switch_8420_modes
		#ifdef	SHARC_EXIST
		btfsc 	SHARC_IN_INIT
		return
		#endif



		switch	jmp_mode, swm_PCL, 0xf	; this is SWITCH macros. 
swm_PCL		addwf 	pcl,f			; should be always follow line with SWITCH macros.
		goto	MODE_0_handler
		goto	MODE_1_handler
		goto	MODE_2_handler
		goto	MODE_3_handler
		goto	MODE_4_handler
		goto	MODE_5_handler
		goto	MODE_6_handler
		goto	MODE_7_handler
		goto	MODE_8_handler
		goto	MODE_9_handler
		goto	MODE_a_handler
		goto	MODE_b_handler
		goto	MODE_c_handler
		goto	MODE_d_handler
		goto	MODE_e_handler
		goto	MODE_f_handler
MODE_1_handler:		; internal 96 kHz mode
MODE_2_handler:		; internal 32 kHz mode
MODE_3_handler:		; 
MODE_4_handler:		; 
MODE_5_handler:		; 
MODE_6_handler:		; 
MODE_8_handler:		; 
MODE_9_handler:		; 
MODE_a_handler:		; 
MODE_b_handler:		; 
MODE_c_handler:		; 
MODE_e_handler:		; 
MODE_f_handler:		;
		return
MODE_7_handler:
		btfss 	ML6431_LOCKED 		; check if VID locked?
		goto	MODE_0_handler

   	;;;; added in v1.101

;		btfsc	video_mode,0
;		goto	MODE_7_handler_cont
;		
;		incf	video_lock_counter,f
;		btfss	status,z
;		goto	MODE_0_handler
;
;		bsf	video_mode,0
MODE_7_handler_cont

        ;;; end of v1.101 addition

		movf	real_mode,w		; lock=Yes
		sublw	REAL_MODE_7
		btfsc	STATUS,Z
		return
		CALL	set_MODE_7		; set mode 7 (ref from video)
		goto	swm_end
MODE_d_handler:
	
		btfss 	CH2_8420_LOCKED 	; check if AUD locked?
		goto	MODE_0_handler
		movf	real_mode,w		; lock=Yes
		sublw	REAL_MODE_d
		btfsc	STATUS,Z
		return
		CALL	set_MODE_d		; set mode 4 (ref from CH2, CH1 with SRC)
		goto	swm_end
MODE_0_handler:
		;clrf	video_lock_counter
		bcf	video_mode,0

		btfsc	FS_48K_44K
		;CALL	set_ML6431_44
		CALL	set_ML6431_48
		btfss	FS_48K_44K
		CALL	set_ML6431_48

		movf	real_mode,w		
		sublw	REAL_MODE_0
		btfsc	STATUS,Z
		return				
		CALL	set_MODE_0		; set mode f (internal 48 kHz)
		goto	swm_end
swm_end
		clrwdt	
	;	CALL 	shut_off_AES_output_CH1
	;	CALL 	shut_off_AES_output_CH2
		CALL	flush8420reg
		return
#endif


;***********************************************************************************************************************
; This routine control the light of LEDs
;***********************************************************************************************************************
; Just indicate mode number in binary

#ifdef		TEST
LED_processing

		btfsc 	SHARC_IN_INIT
		return

		bcf	LED_0
		bcf	LED_1
		bcf	LED_2
		bcf	LED_3

		switch	real_mode, lp_PCL, 0xf	; this is SWITCH macros.
lp_PCL		addwf 	pcl,f			; should be always follow line with SWITCH macros.
		goto	lp_0_handler
		goto	lp_1_handler
		goto	lp_2_handler
		goto	lp_3_handler
		goto	lp_4_handler
		goto	lp_5_handler
		goto	lp_6_handler
		goto	lp_7_handler
		goto	lp_8_handler
		goto	lp_9_handler
		goto	lp_a_handler
		goto	lp_b_handler
		goto	lp_c_handler
		goto	lp_e_handler
		goto	lp_f_handler
lp_0_handler
		return
lp_1_handler
		bsf	LED_3
		return
lp_2_handler
		bsf	LED_2
		return
lp_3_handler
		bsf	LED_2
		bsf	LED_3
		return
lp_4_handler
		bsf	LED_1
		return
lp_5_handler
		bsf	LED_1
		bsf	LED_3
		return
lp_6_handler
		bsf	LED_1
		bsf	LED_2
		return
lp_7_handler
		bsf	LED_1
		bsf	LED_2
		bsf	LED_3
		return
lp_8_handler
		bsf	LED_0
		return
lp_9_handler
		bsf	LED_0
		bsf	LED_3
		return
lp_a_handler
		bsf	LED_0
		bsf	LED_2
		return
lp_b_handler
		bsf	LED_0
		bsf	LED_2
		bsf	LED_3
		return
lp_c_handler
		bsf	LED_0
		bsf	LED_1
		return
lp_d_handler
		bsf	LED_0
		bsf	LED_1
		bsf	LED_3
		return
lp_e_handler
		bsf	LED_0
		bsf	LED_1
		bsf	LED_2
		return
lp_f_handler
		bsf	LED_0
		bsf	LED_1
		bsf	LED_2
		bsf	LED_3
		return
#else
;---------------------------------------------------------------------------------
LED_processing
; if CH1 is locked, LED1 is on
; if CH2 is locked, LED0 is on
; if internal 48 kHz mode, LED2 is on
; if error LED3, is on

		btfsc 	SHARC_IN_INIT
		return

		bcf	LED_0
		bcf	LED_1
		bcf	LED_2
		bcf	LED_3

	#ifdef	D8207

		btfsc	CH1_8420_LOCKED
		bsf	LED_1
		btfsc	CH2_8420_LOCKED
		bsf	LED_0
		

		btfsc	FLG_ERROR_CH1
		bsf	LED_3
	;	btfss	CH1_8420_LOCKED
	
		btfss	CH1_8420_LOCKED
		bsf	LED_3


		btfss	CH2_8420_LOCKED
		bsf	LED_3

		return

	#endif
	#ifdef	D8205
;v1.01
	;	movf	real_mode,w		; indicate err 
	;	subwf	jmp_mode,w
	;	btfss	STATUS,Z
	;	bsf	LED_3

		btfsc	CH1_8420_LOCKED
		bsf	LED_1
		btfsc	CH2_8420_LOCKED
		bsf	LED_0

		btfss	CH1_8420_LOCKED
		bsf	LED_3

		btfss	CH2_8420_LOCKED

		bsf	LED_3
;v1.01
	#endif
	#ifdef	D8208
		btfsc	FLG_ERROR_CH2
		bsf	LED_3
		bcf	FLG_ERROR_CH2

		btfsc	CH2_8420_LOCKED
		bsf	LED_0
	#endif

		switch	real_mode, lp_PCL,0xf	; this is SWITCH macros. 
lp_PCL		addwf 	pcl,f			; should be always follow line with SWITCH macros.
		goto	lp_0_handler
		goto	lp_1_handler
		goto	lp_2_handler
		goto	lp_3_handler
		goto	lp_4_handler
		goto	lp_5_handler
		goto	lp_6_handler
		goto	lp_7_handler
		goto	lp_8_handler
		goto	lp_9_handler
		goto	lp_a_handler
		goto	lp_b_handler
		goto	lp_c_handler
		goto	lp_d_handler
		goto	lp_e_handler
		goto	lp_f_handler
lp_0_handler
lp_1_handler
lp_2_handler
	#ifdef	D8206
		bsf	LED_3
		bsf	LED_0
		return
	#endif
	#ifdef	D8207
		return
	#endif
	#ifdef	D8205
		bsf	LED_2
		return
	#endif
	#ifdef	D8208
		bsf	LED_2
		return
	#endif
lp_7_handler
	#ifdef	D8206
		btfsc	ML6431_LOCKED
		bsf	LED_2
	#endif
		return
lp_a_handler
	#ifdef	D8207
		bsf	LED_0	;changed from 1 on v1.01
	#endif
		return
lp_b_handler
	#ifdef	D8207
		bsf	LED_2
	#endif
		return
lp_c_handler
		return
lp_3_handler
lp_4_handler
lp_5_handler
lp_6_handler
lp_8_handler
lp_9_handler
lp_e_handler
		return
lp_d_handler
	#ifdef	D8206
		btfsc	CH2_8420_LOCKED
		bsf	LED_1
;	call set_MODE_d

	#endif
		return
lp_f_handler
		return
#endif

;**************************************************************************************************************************
		include	<d820xSWR.asm> 			; include input, debounce, switch routings
		include	<d820xspi.asm> 			; include SPI and I2C functions
		include <d820xchs.asm> 			; include AES channel status data processing functions

		org	0x800
		include	<d820xad.asm> 			; include AtoD convertion functions

		END

