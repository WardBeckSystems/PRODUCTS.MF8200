;**********************************************************************
;                                                                     *
;    Filename:      D8207.asm                                         *
;    Date:          November  15, 1999                                *
;    File Version:  1.01                                              *
;                                                                     *
;    Author:        Slava Lee                                         *
;    Company:       WBS                                               *
;                                                                     *
;**********************************************************************
;                                                                     *
;    Notes:         Software to support D8207 (Sample rate converter) *
;    New in v101:   When main audio source is plug off,               *
;                   the output of MN8420  is off                      *
;                                                                     *
;                                                                     *
;**********************************************************************


    list      p=16c73a            ; list directive to define processor
    #include <p16c73a.inc>        ; processor specific variable definitions

;    __CONFIG   _CP_OFF & _WDT_ON & _BODEN_ON & _PWRTE_ON & _RC_OSC

; '__CONFIG' directive is used to embed configuration data within .asm file.
; The lables following the directive are located in the respective .inc file.
; See respective data sheet for additional information on configuration word.


REF_SRC_ADR	EQU     B'00100010'     ; I2C Address "0010001x" of refference Sample rate converter
MN_SRC_ADR	EQU     B'00100000'     ; I2C Address "0010000x" of main Sample rate converter
ML6431_ADR	EQU     B'10110010'     ; I2C Address "10110010" of main Sample rate converter
BCOUNT_NUM	EQU     0x08
REF_LED_FL_DELAY EQU     0x10
AES_OUTPUT_CNT_NUM EQU     0x10

;*****************************************************************************
;                     Bit Assignments
;******** BIT_BUF Bits ********************************************************

DI      	EQU     7               ; BIT_BUF input
DO      	EQU     6               ; BIT_BUF output

;******* FLAG Bits ***********************************************************
MN_AES_OUTPUT_OFF EQU	7		; 
REF_FLASH_TGL	EQU	6		; toggle bit for flash ref LED
MN_DE_YES	EQU	5		; 
REF_DE_YES	EQU	4		; 
REF_LOCK_YES	EQU	3		; 
AUX_MODE	EQU	2		; 
debounce_on	EQU	1		; debounce procedure is going
ERR_1   	EQU     0               ; Error flag

;******* PORT C bits *********************************************************
SDA     	EQU     4               ; I2C Interface
SCL     	EQU     3               ; I2C Interface
LOCKED     	EQU     2               ; From ML6431
NO_SIGNAL     	EQU     1               ; From ML6431

;******* PORT B bits *********************************************************
LED_ERROR    	EQU     7               ; Red LED 
LED_AUDIO_LOCK 	EQU     6               ; Green LED 
LED_REF_LOCK   	EQU     5               ; Yellow LED 
ERR_MN_SRC    	EQU     4               ; Error of refference Sample rate converter
RST_REF_SRC    	EQU     3               ; Reset refference Sample rate converter
RST_MN_SRC     	EQU     2               ; Reset main Sample rate converter

;******* PORT A bits *********************************************************
ERR_REF_SRC    	EQU     5               ; Error of main Sample rate converter
JMP_H1    	EQU     4               ; Jumper H1			| for MODE register too
JMP_48_44    	EQU     3               ; Jumper 48k\44k1		| for MODE register too
JMP_SRC    	EQU     2               ; Jumper SRC on\off		| for MODE register too
JMP_DITHER    	EQU     1               ; Jumper DITHER on\off		| for MODE register too
JMP_20_24    	EQU     0               ; Jumper 20\24 bit audio data	| for MODE register too

;******* MODE register *********************************************************
MODE_H1    	EQU     4               ; Mode H1			
MODE_48_44    	EQU     3               ; Mode 1=48k\0=44k1		
MODE_SRC    	EQU     2               ; Mode 1=SRC on\0=SRC off		
MODE_DITHER   	EQU     1               ; Mode 1=DITHER on\0=DITHER off		
MODE_20_24    	EQU     0               ; Mode 1=20\0=24 bit audio data	


;*****************************************************************************
	        ORG     0x000             ; processor reset vector
start	        CALL    init              ; ensure page bits are claared
	        goto    main              ; go to beginning of program


	        ORG     0x004             ; interrupt vector location
	        retfie                    ; return from interrupt
init
		clrwdt
		clrf	FLAG
		clrf	BIT_BUF
		clrf	ERCODE
		clrf	DEV_ADDR
		clrf	MAP
		clrf	MASK
		clrf	DATAI
		clrf	DATAO
		clrf	SLAVE
		clrf	TXBUF
		clrf	RXBUF
		clrf	COUNT
		clrf	TEMP
		clrf	ROW
		clrf	NEW_KEY
		clrf	OLD_KEY
		clrf	DISPVAL
		clrf	TEMP1
		clrf	TEMP_W
		clrf	TEMP_STAT
		clrf	TEST_RESULT
		clrf	TMP_JMPTST
		clrf	bcount
		clrf	bcount_reg
		clrf	bounce_reg
		clrf	b0_REF
		clrf	b1_REF
		clrf	b2_REF
		clrf	b3_REF
		clrf	b4_REF
		clrf	tmp_b_REF
		clrf	PORTC		; Set SDA, SCL low when not is tri-state
		movlw	B'00111011'	; I2C 7 bit slave mode with master 
		movwf	SSPCON		;  mode enabled
		movlw	REF_LED_FL_DELAY
		movwf	REFLED_flash_cnt

		bcf	PORTB, RST_MN_SRC	
		bcf	PORTB, RST_REF_SRC	

		bsf	STATUS,RP0	; Select page 1
		bsf	ADCON1,PCFG2	; disable AD converters	
		bsf	ADCON1,PCFG1	; disable AD converters	
		movlw	0xff
		movwf	TRISA		; Set PORT_A to all inputs
		movlw	B'00010000'
		movwf	TRISB		; Set PORT_B to outputs
		movlw	0xff
		movwf	TRISC		; Set PORT_C to input
;		bsf	TRISC, SCL	; Set SCL high
;		bsf	TRISC, SDA	; Set SDA high
		bcf	STATUS,RP0	; Select page 0

		bsf	PORTB, LED_ERROR

		CALL 	delay
		bsf	PORTB, RST_MN_SRC	
		bsf	PORTB, RST_REF_SRC	
		CALL 	preset_chips
		clrf	MODE

		btfsc	PORTA, JMP_20_24	;0=20bit , 1=24bit
		CALL	set_main8420_24bit
		btfss	PORTA, JMP_20_24
		CALL	set_main8420_20bit

		btfsc	PORTA, JMP_48_44	;0=48k , 1=44k
		CALL	set_ML6431_44
		btfss	PORTA, JMP_48_44
		CALL	set_ML6431_48

		btfsc	PORTA, JMP_DITHER	;0=dither_on ,1=dither_off 
		CALL	set_main8420_dither_off
		btfss	PORTA, JMP_DITHER
		CALL	set_main8420_dither_on

		btfsc	PORTA, JMP_H1		;0=video, 1=audio
		CALL	set_ref8420_audio
		btfss	PORTA, JMP_H1
		CALL	set_ref8420_video

		btfsc	PORTA, JMP_SRC		;0=SRC_on, 1=SRC_off
		CALL 	rst_aux_mode
		btfss	PORTA, JMP_SRC		
		CALL 	set_aux_mode

		bcf	PORTB, LED_ERROR

		return

preset_chips
		;----- preset ML6431 ------------------------------------------
		movlw	ML6431_ADR	; Address and  READ mode
		movwf	DEV_ADDR		
		movlw	0x70		; Enable Audio on pin 16
		movwf	DATAO		; 
		call 	WRBYTE		; 
		movlw	0x80		; 48K
		movwf	DATAO		; 
		call 	WRBYTE		; 
		movlw	0xA2		; NTSC 601 Standard
		movwf	DATAO		; 
		call 	WRBYTE		; 

		;----- preset reference CS8420 --------------------------------
		movlw	REF_SRC_ADR	; I2C Address
		movwf	DEV_ADDR		
		movlw	0x00		; default
		movwf	DATAO		; 
		movlw	0x01		; MAP: Miscellaneous Control 1
		movwf	MAP		; 
		call 	WRBYTE_M	; 
		movlw	0x02		; MAP: Miscellaneous Control 2
		movwf	MAP		; 
		call 	WRBYTE_M	; 
		movlw	0x05		; MAP: Serial audio input port
		movwf	MAP		; 
		call 	WRBYTE_M	; 
		movlw	0x0A		; MAP: Int reg 1 mode register
		movwf	MAP		; 
		call 	WRBYTE_M	; 
		movlw	0x0B		; MAP: Int reg 1 mode register
		movwf	MAP		; 
		call 	WRBYTE_M	; 
		movlw	0x0C		; MAP: Int reg 2 register mask
		movwf	MAP		; 
		call 	WRBYTE_M	; 
		movlw	0x0D		; MAP: Int reg 2 mode register
		movwf	MAP		; 
		call 	WRBYTE_M	; 
		movlw	0x0E		; MAP: Int reg 2 mode register
		movwf	MAP		; 
		call 	WRBYTE_M	; 
		movlw	0x12		; MAP: Channel Status Data buffer Control (18)
		movwf	MAP		; 
		call 	WRBYTE_M	; 
		movlw	0x13		; MAP: User Data buffer Control (19)
		movwf	MAP		; 
		call 	WRBYTE_M	; 

		movlw	0x03		; MAP: DATAFLOW CNTRL
		movwf	MAP		; 
		movlw	B'00000001'	; AES input
		movwf	DATAO		; 
		call 	WRBYTE_M	; 
		movlw	0x04		; MAP: CLOCKFLOW CNTRL
		movwf	MAP		; 
		movlw	B'01001001'	; AES input
		movwf	DATAO		; 
		call 	WRBYTE_M	; 
		movlw	0x06		; MAP: Serial output
		movwf	MAP		; 
		movlw	B'10000000'	; Serial output in master mode
		movwf	DATAO		; 
		call 	WRBYTE_M	; 
		movlw	0x09		; MAP: Interrupt 1 Register Mask
		movwf	MAP		; 
		movlw	B'00000110'	; DETCM=1, EFTCM=1
		movwf	DATAO		; 
		CALL 	WRBYTE_M	; 
		movlw	0x11		; MAP: Receive Error Mask (17)
		movwf	MAP		; 
		movlw	B'00011110'	; Unmasking error bits
		movwf	DATAO		; 
		call 	WRBYTE_M	; 

		;----- preset main CS8420 ---------------------------------------

		movlw	MN_SRC_ADR	; I2C Address
		movwf	DEV_ADDR		
		movlw	0x00		; default
		movwf	DATAO		; 
		movlw	0x01		; MAP: Miscellaneous Control 1
		movwf	MAP		; 
		call 	WRBYTE_M	; 
		movlw	0x02		; MAP: Miscellaneous Control 2
		movwf	MAP		; 
		call 	WRBYTE_M	; 
		movlw	0x05		; MAP: Serial audio input port
		movwf	MAP		; 
		call 	WRBYTE_M	; 
		movlw	0x0A		; MAP: Int reg 1 mode register
		movwf	MAP		; 
		call 	WRBYTE_M	; 
		movlw	0x0B		; MAP: Int reg 1 mode register
		movwf	MAP		; 
		call 	WRBYTE_M	; 
		movlw	0x0C		; MAP: Int reg 2 register mask
		movwf	MAP		; 
		call 	WRBYTE_M	; 
		movlw	0x0D		; MAP: Int reg 2 mode register
		movwf	MAP		; 
		call 	WRBYTE_M	; 
		movlw	0x0E		; MAP: Int reg 2 mode register
		movwf	MAP		; 
		call 	WRBYTE_M	; 
		movlw	0x12		; MAP: Channel Status Data buffer Control (18)
		movwf	MAP		; 
		call 	WRBYTE_M	; 
		movlw	0x13		; MAP: User Data buffer Control (19)
		movwf	MAP		; 
		call 	WRBYTE_M	; 

		movlw	0x03		; MAP: DATAFLOW CNTRL
		movwf	MAP		; 
		movlw	B'00000001'	; AES input
		movwf	DATAO		; 
		call 	WRBYTE_M	; 
		movlw	0x04		; MAP: CLOCKFLOW CNTRL
		movwf	MAP		; 
		movlw	B'01001001'	; AES input
		movwf	DATAO		; 
		call 	WRBYTE_M	; 
		movlw	0x06		; MAP: Serial output
		movwf	MAP		; 
		movlw	B'10000000'	; Serial output in master mode
		movwf	DATAO		; 
		call 	WRBYTE_M	; 
		movlw	0x09		; MAP: Interrupt 1 Register Mask
		movwf	MAP		; 
		movlw	B'00000110'	; DETCM=1, EFTCM=1
		movwf	DATAO		; 
		CALL 	WRBYTE_M	; 
		movlw	0x11		; MAP: Receive Error Mask (17)
		movwf	MAP		; 
		movlw	B'00011110'	; Unmasking error bits
		movwf	DATAO		; 
		call 	WRBYTE_M	; 
		return

		ORG 20H 	;BANK0 MEMORY 
;***** VARIABLE DEFINITIONS
FLAG    	res     1             ; Common flag bits register
BIT_BUF  	res     1             ; Bit buffer
ERCODE  	res     1             ; Error code (to indicate bus status)
DEV_ADDR   	res     1             ; Stored data output register
MAP	    	res     1             ; Memory Address Pointer
MASK		res	1
DATAI   	res     1             ; Stored data input register
DATAO   	res     1             ; Stored data output register
SLAVE   	res     1             ; Device address (1010xxx0)
TXBUF   	res     1             ; TX buffer
RXBUF   	res     1             ; RX buffer
COUNT   	res     1             ; Bit counter
TEMP		res     1		; Temporary storage
ROW		res     1		; Keypad row
NEW_KEY		res     1		; Storage for latest key
OLD_KEY		res     1		; Storage for last key pressed
DISPVAL		res     1		; Value displayed on LEDs
TEMP1		res     1		; Scratchpad register
TEMP_W		res     1		; Storage for W register
TEMP_STAT	res     1		; Storage for STATUS register
MODE		res     1		; MODE 
TEST_RESULT	res     1		; storage of test lock result
TMP_JMPTST	res	1
bcount		res	1
bcount_reg	res	1
bounce_reg	res	1
b0_REF		res	1
b1_REF		res	1
b2_REF		res	1
b3_REF		res	1
b4_REF		res	1
tmp_b_REF	res	1
REFLED_flash_cnt res	1
shut_off_AES_cnt res	1

;**************************************************************************************
		ORG 100H 	
main
		clrwdt
		CALL 	test_lock_state
		CALL 	test_jmp_state
		CALL 	REF_channel_status
		CALL 	MN_channel_status

		call 	delay
		goto 	main		; branch if not lock

;**************************************************************************************
; This is routines that processing channel data in MN8420 and REF8420
;**************************************************************************************

REF_channel_status
		btfss	FLAG,AUX_MODE	; check if bypass mode then return
		return
		btfsc	FLAG,REF_DE_YES
		return
		btfss	MODE,MODE_H1	; If MODE_H1=0 (video) then return
		goto 	REF_end

		movlw	REF_SRC_ADR	; Read interruption D-E in reference
		movwf	DEV_ADDR		
		movlw	0x07		; MAP: INTERRUPT REGISTER
		movwf	MAP		; 
		CALL 	RDBYTE_M	;
		btfss	DATAI,2		; DETC interruption
		return

		movlw	0x20		; MAP: REF8420 channel buffer byte 0 
		movwf	MAP		; 
		CALL 	RDBYTE_M	;
		movf	DATAI,w
		movwf 	b0_REF 
		movlw	0x21		; MAP: REF8420 channel buffer byte 1
		movwf	MAP		; 
		CALL 	RDBYTE_M	;
		movf	DATAI,w
		movwf 	b1_REF 
		movlw	0x22		; MAP: REF8420 channel buffer byte 2
		movwf	MAP		; 
		CALL 	RDBYTE_M	;
		movf	DATAI,w
		movwf 	b2_REF 
		movlw	0x23		; MAP: REF8420 channel buffer byte 3
		movwf	MAP		; 
		CALL 	RDBYTE_M	;
		movf	DATAI,w
		movwf 	b3_REF 
		movlw	0x24		; MAP: REF8420 channel buffer byte 4
		movwf	MAP		; 
		CALL 	RDBYTE_M	;
		movf	DATAI,w
		movwf 	b4_REF 

REF_end
		bsf 	FLAG,REF_DE_YES

		movlw	MN_SRC_ADR	; 
		movwf	DEV_ADDR		
		movlw	0x07		; MAP: INTERRUPT REGISTER
		movwf	MAP		; 
		CALL 	RDBYTE_M	; Clear interruption bits for MN8420
		movlw	0x12		; MAP: Channel Status Data Buffer Control
		movwf	MAP		; 
		movlw	B'00000100'	; DETCI=0, EFTCI=1 
		movwf	DATAO		; 
		CALL 	WRBYTE_M	; 
		return
		
MN_channel_status
		btfss	FLAG,AUX_MODE	; check if bypass mode then return
		return
		btfss	FLAG,REF_DE_YES
		return
		btfsc	FLAG,MN_DE_YES
		goto 	MN_wt_EF_int

		movlw	MN_SRC_ADR	; Wait interruption D-E in main
		movwf	DEV_ADDR		
		movlw	0x07		; MAP: INTERRUPT REGISTER
		movwf	MAP		; 
		CALL 	RDBYTE_M	;
		btfss	DATAI,2		; DETC interruption
		return
		
		movlw	0x20		; MAP: MN8420 channel buffer 0 byte 
		movwf	MAP		; 
		CALL 	RDBYTE_M	;
		btfsc	DATAI,7		;test if in main channel prof mode
		goto 	MN_prof_mode
		movlw	0x12		; MAP: Channel Status Data Buffer Control
		movwf	MAP		; 
		movlw	B'00000000'	; DETCI=0, EFTCI=0 
		movwf	DATAO		; 
		CALL 	WRBYTE_M	; 
		bcf	FLAG,MN_DE_YES
		bcf	FLAG,REF_DE_YES
		return

MN_prof_mode	bsf	FLAG,MN_DE_YES
		movlw	0x12		; MAP: Channel Status Data Buffer Control
		movwf	MAP		; 
		movlw	B'00001100'	; DETCI=1, EFTCI=1 
		movwf	DATAO		; 
		CALL 	WRBYTE_M	; 

		movlw	0x20		; MAP: MN8420 channel buffer byte 0 
		movwf	MAP		; 
		movlw	B'00000011'	; MASK
		movwf 	MASK
		btfsc	MODE,MODE_H1	; If MODE_H1=1 (audio) then goto 
		goto 	MN_aud
		btfss	MODE,MODE_48_44
		goto 	MN_set_44k
		goto 	MN_set_48k

MN_aud		btfss	b0_ref,7	; synh audio: test if it is prof mode or consumer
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
		CALL	MDFBYTE_M
		goto 	MN_dto
MN_set_48k
		movlw	B'00000001'	; sample rate 48K
		movwf 	DATAO
		CALL	MDFBYTE_M
		goto 	MN_dto

MN_set_44k	movlw	B'00000010'	; sample rate 44K
		movwf 	DATAO
		goto 	MN_dto

MN_dto
		CALL	MDFBYTE_M	; refresh sample rate	
		movlw	0x22		; MAP: MN8420 channel buffer (byte 2)
		movwf	MAP		; 
		btfss 	MODE,MODE_20_24	;0=20bit , 1=24bit
		movlw	B'00110000'
		btfsc 	MODE,MODE_20_24	;0=20bit , 1=24bit
		movlw	B'00110100'
		movwf 	DATAO
		movlw	B'11111100'	; MASK
		movwf 	MASK
		CALL	MDFBYTE_M	; refresh data width

		movlw	0x07		; MAP: INTERRUPT REGISTER 
		movwf	MAP		; 
		CALL 	RDBYTE_M	; Clear interrupt status register
		movlw	0x12		; MAP: Channel Status Data Buffer Control
		movwf	MAP		; 
		movlw	B'00001000'	; DETCI=1, EFTCI=0 
		movwf	DATAO		; 
		CALL 	WRBYTE_M	; 

MN_wt_EF_int
		movlw	MN_SRC_ADR	; 
		movwf	DEV_ADDR		
		movlw	0x07		; MAP: INTERRUPT REGISTER
		movwf	MAP		; 
		CALL 	RDBYTE_M	;
		btfss	DATAI,1		; EFTC interruption
		return	

		movlw	0x12		; MAP: Channel Status Data Buffer Control
		movwf	MAP		; 
		movlw	B'00000100'	; DETCI=0, EFTCI=1 
		movwf	DATAO		; 
		CALL 	WRBYTE_M	; 
		bcf	FLAG,MN_DE_YES
		bcf	FLAG,REF_DE_YES
		return

;**************************************************************************************
; This is routine that check LOCK state and switch main 8420 to bypass or aux mode 
;**************************************************************************************
test_lock_state
		movlw	REF_SRC_ADR	; Read error word from REF
		movwf	DEV_ADDR		
		movlw	0x10		; MAP: Receive Error (16)
		movwf	MAP		; 
		CALL 	RDBYTE_M	;

		bcf	FLAG,REF_LOCK_YES
		btfss	DATAI,4 
		bsf	FLAG,REF_LOCK_YES
		btfsc	MODE,MODE_H1	; If MODE_H1=0 (video) then test for lock
		goto 	tst_mn_lck	
		btfss	PORTC,LOCKED
		bcf	FLAG,REF_LOCK_YES

tst_mn_lck	movlw	MN_SRC_ADR	; Read error word from MAIN	
		movwf	DEV_ADDR		
		movlw	0x10		; MAP: Receive Error (16)
		movwf	MAP		; 
		CALL 	RDBYTE_M	;

		bcf	PORTB,LED_ERROR
		btfsc	DATAI,2 	; confidence
		bsf	PORTB,LED_ERROR
		btfsc	DATAI,1 	; biphase error
		bsf	PORTB,LED_ERROR
		bcf	PORTB,LED_AUDIO_LOCK

		bsf	PORTB,LED_AUDIO_LOCK	; suppose that MN lock = Ok
		btfsc	DATAI,4 		; TEST FOR MN LOCK
		goto 	tls_no_mn_lck		
		btfss	FLAG,MN_AES_OUTPUT_OFF	; MN lock=yes
		goto 	tls_next		; MN lock=yes, FLAG MN_AES_OUTPUT_OFF=0
		decfsz	shut_off_AES_cnt,f	; MN lock=yes, FLAG MN_AES_OUTPUT_OFF=1	
		goto 	tls_next		
		CALL 	shut_on_AES_output	; switch on AES output	
		bcf	FLAG,MN_AES_OUTPUT_OFF	
		goto 	tls_next		
tls_no_mn_lck
		bcf	PORTB,LED_AUDIO_LOCK	; MN lock=no
		movlw 	AES_OUTPUT_CNT_NUM
		movwf	shut_off_AES_cnt
		btfss	FLAG,MN_AES_OUTPUT_OFF		
		CALL 	shut_off_AES_output	; MN lock=no, FLAG MN_AES_OUTPUT_OFF=0
		bsf	FLAG,MN_AES_OUTPUT_OFF	; MN lock=no, FLAG MN_AES_OUTPUT_OFF=1

tls_next
		btfsc	FLAG,ERR_1	; if error occured in I2C protocol then restart
		goto  	start

		movlw	0x01		; MAP: Miscellaneous Control 1 (1)
		movwf	MAP		; 
		btfss	DATAI,3 
		movlw	B'00000000'
		btfsc	DATAI,3 
		movlw	B'01000000'
		movwf 	DATAO
		movlw	B'01000000'	; MASK
		movwf 	MASK
		CALL	MDFBYTE_M	; refresh Validity bit

		btfsc	MODE, MODE_SRC		; if MODE_SRC=1 (No SRC) then make ref LED to flash and return
		goto 	mk_ref_flash

		btfss	FLAG,REF_LOCK_YES
		bcf	PORTB,LED_REF_LOCK
		btfsc	FLAG,REF_LOCK_YES
		bsf	PORTB,LED_REF_LOCK

		btfsc	FLAG,REF_LOCK_YES
		goto 	ref_lck_yes

		btfss 	FLAG,AUX_MODE 		; REFLOCK=No 
		return				; REFLOCK=No & AUX MODE=0 
rst_aux_mode	bcf 	FLAG,AUX_MODE		; REFLOCK=No & AUX MODE=1 	(reset AUX mode)
		CALL 	set_main8420_bypass 	
		return
ref_lck_yes	btfsc 	FLAG,AUX_MODE 		; REFLOCK=Yes 
		return				; REFLOCK=Yes & AUX MODE=1 
set_aux_mode	bsf 	FLAG,AUX_MODE		; REFLOCK=Yes & AUX MODE=0 	(set AUX mode)
		CALL 	set_main8420_aux_synh
		return

mk_ref_flash					; This is for make ref LED flash
		bcf	PORTB,LED_REF_LOCK
		btfss	FLAG, REF_LOCK_YES
		return

		btfsc	FLAG, REF_FLASH_TGL
		goto	mk_ref_fl_on

		bcf	PORTB, LED_REF_LOCK
		decfsz	REFLED_flash_cnt,f
		return
		bsf	FLAG, REF_FLASH_TGL
		movlw	REF_LED_FL_DELAY
		movwf	REFLED_flash_cnt

		return
mk_ref_fl_on
		bsf	PORTB,LED_REF_LOCK
		decfsz	REFLED_flash_cnt,f
		return
		bcf	FLAG, REF_FLASH_TGL
		movlw	REF_LED_FL_DELAY
		movwf	REFLED_flash_cnt
		return

;**************************************************************************************
; This is routine that check JMP state, debounce and change mode 
;**************************************************************************************
test_jmp_state
		btfsc	FLAG,debounce_on	;Test if waiting for closure or releas
		goto	processing

		movf	PORTA,w
		andlw 	0x1f
		movwf	TMP_JMPTST
		subwf	MODE,w
		btfsc	STATUS,Z
		return	

		bsf	FLAG,debounce_on
bounceset	
		movf	TMP_JMPTST,w
		andlw 	0x1f
		movwf	bounce_reg
reset_bcount	movlw	BCOUNT_NUM	;Set bounce counter
		movwf	bcount
		return	

processing	
		movf	PORTA,w
		andlw 	0x1f
		subwf	bounce_reg,w
		btfss	STATUS,Z
		goto 	outside

		decfsz	bcount,f
		return		

		movf	bounce_reg,w
		xorwf	MODE,w
		movwf 	TMP_JMPTST 	; bits=1 indicate what JMP were changed
		movf	bounce_reg,w
		movwf 	MODE

		btfss	TMP_JMPTST,MODE_20_24 	
		goto 	sw_next0
		btfsc	MODE, MODE_20_24	;0=20bit , 1=24bit
		CALL	set_main8420_24bit
		btfss	MODE, MODE_20_24
		CALL	set_main8420_20bit
sw_next0
		btfss	TMP_JMPTST,MODE_48_44 	
		goto 	sw_next1
		btfsc	MODE, MODE_48_44	;0=48k , 1=44k
		CALL	set_ML6431_44
		btfss	MODE, MODE_48_44
		CALL	set_ML6431_48
sw_next1
		btfss	TMP_JMPTST,MODE_DITHER
		goto 	sw_next2
		btfsc	MODE, MODE_DITHER	;0=dither_on ,1=dither_off 
		CALL	set_main8420_dither_off
		btfss	MODE, MODE_DITHER
		CALL	set_main8420_dither_on
sw_next2
		btfss	TMP_JMPTST,MODE_H1
		goto 	sw_next3
		btfsc	MODE, MODE_H1		;0=video, 1=audio
		CALL	set_ref8420_audio
		btfss	MODE, MODE_H1
		CALL	set_ref8420_video
sw_next3
		btfss	TMP_JMPTST,MODE_SRC	
		goto 	outside
		btfsc	MODE, MODE_SRC		;0=SRC_on, 1=SRC_off
		CALL 	rst_aux_mode
		btfss	MODE, MODE_SRC		
		CALL 	set_aux_mode

outside 	bcf	FLAG,debounce_on
		return

;*******************************************************************
; set CHIPS routines
;******************************************************************* 

;----- set ML6431 ---------------------------------------
set_ML6431_48 
		movlw	ML6431_ADR	; Address and  READ mode
		movwf	DEV_ADDR		
		movlw	0x80		; 48K
		movwf	DATAO		; 
		call 	WRBYTE		; Output byte 
		return
set_ML6431_44
		movlw	ML6431_ADR	; Address and  READ mode
		movwf	DEV_ADDR		
		movlw	0x81		; 44K
		movwf	DATAO		; 
		call 	WRBYTE		; Output byte 
		return
		
		;----- set reference CS8420 --------------------------------
set_ref8420_audio
		movlw	REF_SRC_ADR	; I2C Address
		movwf	DEV_ADDR		
		movlw	0x03		; MAP: DATAFLOW CNTRL
		movwf	MAP		; 
		movlw	B'01010101'	; AES input
		movwf	DATAO		; 
		call 	WRBYTE_M	; 
		movlw	0x04		; MAP: CLOCKFLOW CNTRL
		movwf	MAP		; 
		movlw	B'01001001'	; AES input
		movwf	DATAO		; 
		call 	WRBYTE_M	; 
		return
set_ref8420_video
		movlw	REF_SRC_ADR	; I2C Address
		movwf	DEV_ADDR		
		movlw	0x03		; MAP: DATAFLOW CNTRL
		movwf	MAP		; 
		movlw	B'01001010'	; Serial input
		movwf	DATAO		; 
		call 	WRBYTE_M	; 
		movlw	0x04		; MAP: CLOCKFLOW CNTRL
		movwf	MAP		; 
		movlw	B'01001000'	; Serial input
		movwf	DATAO		; 
		call 	WRBYTE_M	; 
		return

		;----- set main CS8420 ---------------------------------------
shut_off_AES_output			; AES transmitter of MN 8420 switch off
		movlw	MN_SRC_ADR	; I2C Address
		movwf	DEV_ADDR		
		movlw	0x03		; MAP: Data Flow Control (3)
		movwf	MAP		; 
		movlw	B'01000000'	; TXOFF=1
		movwf 	DATAO
		movlw	B'01000000'	; MASK
		movwf 	MASK
		call	MDFBYTE_M
		return

shut_on_AES_output			; AES transmitter of MN 8420 switch on
		movlw	MN_SRC_ADR	; I2C Address
		movwf	DEV_ADDR		
		movlw	0x03		; MAP: Data Flow Control (3)
		movwf	MAP		; 
		movlw	B'00000000'	; TXOFF=0
		movwf 	DATAO
		movlw	B'01000000'	; MASK
		movwf 	MASK
		call	MDFBYTE_M
		return

set_main8420_bypass
		movlw	MN_SRC_ADR	; I2C Address
		movwf	DEV_ADDR		
		movlw	0x03		; MAP: DATAFLOW CNTRL
		movwf	MAP		; 
		movlw	B'00010101'	; AES input
		movwf	DATAO		; 
		movlw	B'10111111'	; MASK
		movwf 	MASK
		call	MDFBYTE_M
		movlw	0x04		; MAP: CLOCKFLOW CNTRL
		movwf	MAP		; 
		movlw	B'01001001'	; AES input
		movwf	DATAO		; 
		call 	WRBYTE_M	; 
		movlw	0x12		; MAP: Channel Status Data Buffer Control
		movwf	MAP		; 
		movlw	B'00000000'	; DETCI=0, EFTCI=0 
		movwf	DATAO		; 
		return
set_main8420_aux_synh
		movlw	MN_SRC_ADR	; I2C Address
		movwf	DEV_ADDR		
		movlw	0x03		; MAP: DATAFLOW CNTRL
		movwf	MAP		; 
		movlw	B'00000001'	; AES input
		movwf	DATAO		; 
		movlw	B'10111111'	; MASK
		movwf 	MASK
		call	MDFBYTE_M
		movlw	0x04		; MAP: CLOCKFLOW CNTRL
		movwf	MAP		; 
		movlw	B'01000001'	; AES input
		movwf	DATAO		; 
		call 	WRBYTE_M	; 
		movlw	0x12		; MAP: Channel Status Data Buffer Control
		movwf	MAP		; 
		movlw	B'00000000'	; DETCI=0, EFTCI=0 
		movwf	DATAO		; 
		CALL 	WRBYTE_M	; 
		return
set_main8420_dither_on
		movlw	MN_SRC_ADR	; I2C Address
		movwf	DEV_ADDR		
		movlw	0x01		; MAP: Misc CNTRL1 
		movwf	MAP		; 
		movlw	B'00000000'	; Dither on
		movwf	DATAO		; 
		call 	WRBYTE_M	; 
		return
set_main8420_dither_off
		movlw	MN_SRC_ADR	; I2C Address
		movwf	DEV_ADDR		
		movlw	0x01		; MAP: Misc CNTRL1 
		movwf	MAP		; 
		movlw	B'00001000'	; Dither off
		movwf	DATAO		; 
		call 	WRBYTE_M	; 
		return
set_main8420_20bit
		movlw	MN_SRC_ADR	; I2C Address
		movwf	DEV_ADDR		
		movlw	0x06		; MAP: Serial Output Data format 
		movwf	MAP		; 
		movlw	B'10010000'	; Serial Output in Master mode, 20 bit  
		movwf	DATAO		; 
		call 	WRBYTE_M	; 
		return
set_main8420_24bit
		movlw	MN_SRC_ADR	; I2C Address
		movwf	DEV_ADDR		
		movlw	0x06		; MAP: Serial Output Data format 
		movwf	MAP		; 
		movlw	B'10000000'	; Serial Output in Master mode, 20 bit
		movwf	DATAO		; 
		call 	WRBYTE_M	; 
		return

;*****************************************************************************
;       BYTE-WRITE, write one byte to I2C (Master Mode) without ack.
;-----------------------------------------------------------------------------
;       Input   :       DEV_ADDR	= device address (1010xxx0)
;			DATAO		= data to be written
;       Output  :       Data written to I2C device
;*****************************************************************************
WRBYTE
		bcf STATUS,RP0
    		movf    DEV_ADDR,W      ; Send DEV_ADDR 
		movwf   TXBUF           ;  to TX buffer
		bcf 	TXBUF,0		; make sure that this is write operation
		call    BSTART          ; Generate START bit
		call    TX_WA           ; Output SLAVE data address
		movf    DATAO,W         ; Move DATAO
		movwf   TXBUF           ;  into transmit buffer
		call    TX_WA           ; Output DATA and detect acknowledgement
		call    BSTOP           ; Generate STOP bit
		return

;-----------------------------------------------------------------------------
;       TRANSMIT 8 data bits without acknowledge bit check
;-----------------------------------------------------------------------------
;       Input   :       TXBUF
;       Output  :       Data X'mitted to BIT_BUF device
;-----------------------------------------------------------------------------
TX_WA
    		bcf STATUS,RP0
    		movlw   .8
    		movwf   COUNT
TXLP_WA
   		bcf     BIT_BUF,DO       ; Shift data bit out.
    		btfsc   TXBUF,7         ; If shifted bit = 0, data bit = 0
    		bsf     BIT_BUF,DO       ; Otherwise data bit = 1
    		call    BITOUT          ; Serial data out
    		bcf STATUS,RP0
    		rlf     TXBUF, F        ; Rotate TXBUF left
    		btfss   3,0             ; f(6) ---> f(7)
    		bcf     TXBUF,0         ; f(7) ---> carry
    		btfsc   3,0             ; carry ---> f(0)
    		bsf     TXBUF,0
    		decfsz  COUNT, F        ; 8 bits done?
    		goto    TXLP_WA         ; No.
    		call    BITIN           ; Read acknowledge bit
   		bcf STATUS,RP0
    		movlw   3
;    		btfsc   BIT_BUF,DI       ; Check for acknowledgement
;    		call    ERR             ; No acknowledge from device
    		bcf STATUS,RP0
    		retlw   0

;-----------------------------------------------------------------------------
;       MODIFY BYTE (READ-WRITE), 
;-----------------------------------------------------------------------------
;       Input   :       DEV_ADDR	= device address (1010xxx0)
;                       MAP	    	= destination address
;                       MASK	    	= mask for modifying bits
;			DATAO		= data to be written
;			DATAI		= temporary used for read data
;       Output  :       Modify byte
;-----------------------------------------------------------------------------
MDFBYTE_M
		CALL 	RDBYTE_M	;
		comf 	MASK,w
		andwf	DATAI,f
		movf	MASK,w		; 
		andwf	DATAO,w
		iorwf	DATAI,w
		movwf	DATAO
		CALL 	WRBYTE_M	;
		return

;-----------------------------------------------------------------------------
;       BYTE-WRITE, write MAP byte and one DATA byte to I2C (Master Mode)
;-----------------------------------------------------------------------------
;       Input   :       DEV_ADDR	= device address (1010xxx0)
;                       MAP	    	= destination address
;			DATAO		= data to be written
;       Output  :       Data written to I2C device
;-----------------------------------------------------------------------------
WRBYTE_M
		bcf STATUS,RP0
    		movf    DEV_ADDR,W      ; Send DEV_ADDR 
		movwf   TXBUF           ;  to TX buffer
		bcf 	TXBUF,0		; make sure that this is write operation
		call    BSTART          ; Generate START bit
		call    TX	        ; Output SLAVE data address
		bcf 	STATUS,RP0
		movf    MAP,W         	; Move MAP
		movwf   TXBUF           ;  into transmit buffer
		call    TX	        ; Output DATA and detect acknowledgement
		movf    DATAO,W         ; Move DATAO
		movwf   TXBUF           ;  into transmit buffer
		call    TX	        ; Output DATA and detect acknowledgement
		call    BSTOP           ; Generate STOP bit
		return

;-----------------------------------------------------------------------------
;       BYTE-READ, write MAP byte and read one byte from I2C (Master Mode)
;-----------------------------------------------------------------------------
;       Input   :       DEV_ADDR	= device address (1010xxx0)
;                       MAP	    	= destination address
;			DATAI		= data to be read
;       Output  :       Data readen from I2C device
;-----------------------------------------------------------------------------
RDBYTE_M
    		bcf STATUS,RP0
    		movf    DEV_ADDR,W      ; Move SLAVE address
    		movwf   TXBUF           ;  into buffer (R/W = 0)
		bcf 	TXBUF,0		; make sure that next MAP byte will be written
    		call    BSTART          ; Generate START bit
    		call    TX              ; Output SLAVE address. Check ACK.
    		bcf STATUS,RP0
    		movf    MAP,W           ; Put slave data address into
    		movwf   TXBUF       	;  Xmit buffer
    		call    TX              ; Output WORD address. Check ACK.
    		call    BSTOP           ; Generate STOP bit

    		movf    DEV_ADDR,W      ; Move SLAVE address
    		movwf   TXBUF           ;  into buffer (R/W = 0)
		bsf 	TXBUF,0		; make sure that next MAP byte will be written
    		call    BSTART          ; START READ
    		call    TX              ; Output SLAVE address
    		call    RX              ; READ in data and acknowledge
    		call    BSTOP           ; Generate STOP bit
    		bcf STATUS,RP0
    		movf    RXBUF,W         ; Save data from buffer
    		movwf   DATAI           ; to DATAI file.
    		return

;-----------------------------------------------------------------------------
;       RECEIVE eight data bits subroutine
;-----------------------------------------------------------------------------
;       Input   :       None
;       Output  :       RXBUF = 8-bit data received
;-----------------------------------------------------------------------------
RX
    		bcf STATUS,RP0
    		movlw   .8              ; 8 bits of data
    		movwf   COUNT
    		clrf    RXBUF
RXLP
    		rlf     RXBUF, F        ; Shift data to buffer
    		btfss   3,0
    		bcf     RXBUF,0         ; carry ---> f(0)
    		btfsc   3,0
    		bsf     RXBUF,0
    		call    BITIN
    		bcf STATUS,RP0
    		btfsc   BIT_BUF,DI
    		bsf     RXBUF,0         ; Input bit =1
    		decfsz  COUNT, F        ; 8 bits?
    		goto    RXLP
    		bsf     BIT_BUF,DO       ; Set acknowledge bit = 1
    		call    BITOUT          ; to STOP further input
    		retlw   0

;-----------------------------------------------------------------------------
;       TRANSMIT 8 data bits subroutine
;-----------------------------------------------------------------------------
;       Input   :       TXBUF
;       Output  :       Data X'mitted to BIT_BUF device
;-----------------------------------------------------------------------------
TX
    		bcf STATUS,RP0
    		movlw   .8
    		movwf   COUNT
TXLP
   		bcf     BIT_BUF,DO       ; Shift data bit out.
    		btfsc   TXBUF,7         ; If shifted bit = 0, data bit = 0
    		bsf     BIT_BUF,DO       ; Otherwise data bit = 1
    		call    BITOUT          ; Serial data out
    		bcf STATUS,RP0
    		rlf     TXBUF, F        ; Rotate TXBUF left
    		btfss   3,0             ; f(6) ---> f(7)
    		bcf     TXBUF,0         ; f(7) ---> carry
    		btfsc   3,0             ; carry ---> f(0)
    		bsf     TXBUF,0
    		decfsz  COUNT, F        ; 8 bits done?
    		goto    TXLP            ; No.
    		call    BITIN           ; Read acknowledge bit
   		bcf STATUS,RP0
    		movlw   3
    		btfsc   BIT_BUF,DI       ; Check for acknowledgement
    		call    ERR             ; No acknowledge from device
    		bcf STATUS,RP0
    		retlw   0

;-----------------------------------------------------------------------------
;       Single bit receive from I2C to PIC
;-----------------------------------------------------------------------------
;       Input   :       None
;       Output  :       Data bit received
;-----------------------------------------------------------------------------
BITIN
    		bsf STATUS,RP0
    		bsf     TRISC,SDA       ; Set SDA for input
    		bcf STATUS,RP0
    		bcf     BIT_BUF,DI
    		bsf STATUS,RP0
    		bsf     TRISC,SCL       ; Clock high
    		movlw   1
    		bcf STATUS,RP0
    		btfsc   PORTC,SCL       ; Skip if SCL  is high
    		goto    BIT1
    		bcf STATUS,RP0
    		btfss   FLAG,ERR_1      ; Remain as first error encountered
    		movwf   ERCODE          ; Save error code
    		bsf     FLAG,ERR_1      ; Set error flag
BIT1
    		bcf STATUS,RP0
    		btfss   PORTC,SDA       ; Read SDA pin, for ACK low
    		goto    ACKOK
    		bcf STATUS,RP0
    		bsf     BIT_BUF,DI       ; DI = 1
ACKOK
    		bsf STATUS,RP0
    		nop                     ; Delay
    		bcf     TRISC,SCL       ; Return SCL to low
    		retlw   0

;-----------------------------------------------------------------------------
;       Single bit data transmit from PIC to I2C
;-----------------------------------------------------------------------------
;       Input   :       BIT_BUF register, bit DO
;       Output  :       Bit transmitted over I2C
;           Error bits set as necessary
;-----------------------------------------------------------------------------

BITOUT
    		bcf STATUS,RP0
    		btfss   BIT_BUF,DO
    		goto    BIT0
    		bsf STATUS,RP0
    		bsf     TRISC,SDA          ; Output bit 0
    		movlw   2
    		bcf STATUS,RP0
    		btfsc   PORTC,SDA          ; Check for error code 2
    		goto    CLK1
    		btfss   FLAG,ERR_1      ; Remain as first error encountered
    		movwf   ERCODE          ; Save error code
    		bsf     FLAG,ERR_1      ; Set error flag
    		goto    CLK1            ; SDA locked low by device
;
BIT0
    		bsf STATUS,RP0
    		bcf     TRISC,SDA       ; Output bit 0
    		nop                      ; Delay
    		nop
    		nop
CLK1
    		bsf STATUS,RP0
    		bsf     TRISC,SCL
    		movlw   1               ; Error code 1
    		bcf STATUS,RP0
    		btfsc   PORTC,SCL       ; SCL locked low?
    		goto    BIT2            ; No.
    		bcf STATUS,RP0
    		btfss   FLAG,ERR_1      ; Yes.
    		movwf   ERCODE          ; Save error code
    		bsf     FLAG,ERR_1      ; Set error flag
BIT2
    		nop
    		nop
    		bsf STATUS,RP0
    		bcf     TRISC,SCL          ; Return SCL to low
    		retlw   0

;-----------------------------------------------------------------------------
;       START bit generation routine
;-----------------------------------------------------------------------------
;       input   : none
;       output  : initialize bus communication
;-----------------------------------------------------------------------------

;Generate START bit (SCL is high while SDA goes from high to low transition)
;and check status of the serial clock.
BSTART
    		bsf STATUS,RP0
    		bsf     TRISC,SDA       ; Make sure SDA is high
    		bsf     TRISC,SCL       ; Set clock high
    		movlw   1               ; Ready error status code 1
    		bcf STATUS,RP0
    		btfss   PORTC,SCL       ; Locked?
    		call    ERR             ; SCL locked low by device, flag error
    		bsf STATUS,RP0
    		bcf     TRISC,SDA       ; SDA goes low during SCL high
    		nop                     ; Timing adjustment, 1.5uS @2MHz
    		nop
    		nop
    		bcf     TRISC,SCL       ; Start clock train
    		retlw   0

;-----------------------------------------------------------------------------
;       STOP bit generation routine
;-----------------------------------------------------------------------------
;       Input   :       None
;       Output  :       Bus communication, STOP condition
;-----------------------------------------------------------------------------

;Generate STOP bit (SDA goes from low to high during SCL high state)
;and check bus conditions.

BSTOP
    		bsf STATUS,RP0
    		bcf     TRISC,SDA       ; Return SDA to low
    		bsf     TRISC,SCL       ; Set SCL high
    		nop
    		nop
    		nop
    		movlw   1               ; Ready error code 1
    		bcf STATUS,RP0
    		btfss   PORTC,SCL       ; High?
    		call    ERR             ; No, SCL locked low by device
    		bsf STATUS,RP0
    		bsf     TRISC,SDA       ; SDA goes from low to high during SCL high
    		movlw   4               ; Ready error code 4
    		btfss   TRISC,SDA       ; High?
    		call    ERR             ; No, SDA bus not release for STOP
    		bcf STATUS,RP0
    		retlw   0

;-----------------------------------------------------------------------------
;       Two wire/I2C - CPU communication error status table and subroutine
;-----------------------------------------------------------------------------
;  input  :     W-reg   = error code
;  output :     ERCODE  = error code
;           FLAG(ERR_1) = 1
;
;         code          error status mode
;       -------         ------------------------------------------------------
;           1   :       SCL locked low by device (bus is still busy)
;           2   :       SDA locked low by device (bus is still busy)
;           3   :       No acknowledge from device (no handshake)
;           4   :       SDA bus not released for master to generate STOP bit
;-----------------------------------------------------------------------------
;
;Subroutine to identify the status of the serial clock (SCL) and serial data
;(SDA) condition according to the error status table. Codes generated are
;useful for bus/device diagnosis.

ERR
    		bcf STATUS,RP0
    		btfss   FLAG,ERR_1      ; Keep first error reported
    		movwf   ERCODE          ; Save error code
    		bsf     FLAG,ERR_1      ; Set error flag
    		retlw   0

;-----------------------------------------------------------------------------
;       DELAY, Provide a 1.54mS delay
;-----------------------------------------------------------------------------
;       Input   :       None
;       Output  :       None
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



        	END                      ; directive 'end of program'

