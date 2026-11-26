	ERRORLEVEL -302
;********************************************************
;      D8203V1.xx AES\EBU Analog to Digital Converter
;	NOTE : This program has a two calibration setup-
;********************************************************
	LIST	P=16C5X,r=dec
	#INCLUDE "P16C5X.INC"

E1		equ	0x00	;---------------
D0		equ	0x01	;	P
D1		equ	0x02	;	O
D2		equ	0x03	;	R
EXT_L		equ	0x04	;	T
INT_R		equ	0x05	;
CAL		equ	0x06	;	B
E0		equ	0x07	;---------------
SEL		equ	0x00	;---------------
PDN		equ	0x02	;	PORT A
E2		equ	0x03	;---------------
int_set		equ	0x00	;---------------
ext_set		equ	0x01	;	FLAG1
init_set	equ	0x02	;---------------
bounce_num	equ	0x0A

;********************************************************
	ORG 07H 	
DELAY1		RES 	1	
DELAY2		RES	1
delay3		res	1
bounce_count	res	1
flag1		res	1
;*************	INTERRUPTS  *************************
	ORG 4H
	RETFIE

;***************  RESET  ****************************
	ORG 	0X1FF
	GOTO 	RESET
	ORG 	0
	GOTO 	RESET
	ORG	0X10
RESET   GOTO 	INIT

;************** INIT  ******************************
INIT	MOVLW 	B'10000001'
	TRIS 	PORTB
	MOVLW 	B'00001000'
	TRIS 	PORTA
	movlw	0x30		;Set Initial Delay
	movwf	delay3
	clrf	flag1
	CLRF	PORTA
	bsf	PORTA,PDN
init2	btfss	flag1,init_set
	CLRF 	PORTB
	bcf	PORTA,SEL
	bcf	PORTB,D1
	bcf	PORTB,D2
	bsf 	PORTB,CAL	; Turn on CAL light
	call	delvis1
	call	delvis1
	call	delvis1
	call	delvis1
	call	delvis1
	call	delvis1
	call	delvis1
	call	delvis1
	call	delvis1
	call	delvis1
	bcf	PORTB,EXT_L
	bcf	PORTB,INT_R
	bcf	PORTA,PDN
	bsf	PORTA,SEL
	btfss	PORTB,E0
	call	locked
	btfss	PORTB,E1
	call	locked
	btfss	PORTA,E2
	call	locked
	btfss	PORTB,EXT_L
	bsf	PORTB,INT_R
	btfss	PORTB,EXT_L
	bcf	PORTB,D0
	call	DELVIS3
	bsf	PORTB,D2
	call	DELVIS2
	bcf	PORTB,D2
	bcf	PORTB,CAL
	bcf	PORTA,SEL
	bsf	PORTB,D1
	movlw	0x1C
	movwf	delay3
	btfsc	flag1,init_set
	goto	main
	bsf	flag1,init_set
	GOTO 	init2

locked	bcf	PORTB,INT_R
	bsf	PORTB,D0
	bsf	PORTB,EXT_L
	return
;************** INIT  ******************************
RE_INIT	
	MOVLW 	B'10000001'
	TRIS 	PORTB
	MOVLW 	B'00001000'
	TRIS 	PORTA
	CLRWDT
	movlw	0x10
	movwf	delay3
	return

;************** DELAY ROUTINES *********************

;******* DELAY2 = 1 will give 1.2 msec delay *******
DELVIS1		MOVLW 	0X30
		MOVWF 	DELAY2
		CALL 	DELAY
		RETLW 	0

;********* ??? SEC Delay ***********
DELVIS2		movlw	0x04		; 0x08 gives good consistent levels
		movwf	delay3
big_lp		bcf	PORTA,SEL
		MOVLW 	0X70
		MOVWF 	DELAY2
		CALL 	DELAY
		bsf	PORTA,SEL
		btfss	PORTB,E0
		goto	check_lock
		btfss	PORTB,E1
		goto	check_lock
		btfss	PORTA,E2
		goto	check_lock
		btfss	PORTB,INT_R
		goto	check_reset
		goto	cont_delvis
check_lock	btfsc	PORTB,INT_R
		goto	check_reset
cont_delvis	decfsz	delay3,1
		goto	big_lp
		RETLW 	0
 
;********* 3 SEC Delay ***********
DELVIS3		bcf	PORTA,SEL
		MOVLW 	0XFF
		MOVWF 	DELAY2
		CALL 	DELAY
		bsf	PORTA,SEL
		btfss	PORTB,E0
		goto	check_lock1
		btfss	PORTB,E1
		goto	check_lock1
		btfss	PORTA,E2
		goto	check_lock1
		btfss	PORTB,INT_R
		goto	check_reset
		goto	cont_delvis1
check_lock1	btfsc	PORTB,INT_R
		goto	check_reset
cont_delvis1	decfsz	delay3,1
		goto	DELVIS3
		RETLW 	0
check_reset	btfss	flag1,init_set
		goto	reset
		movlw	0x10
		movwf	delay3
		goto	init2
;**************  MAIN  ******************************
;READ ERROR FLAGS CHECK FOR LOCK
;****************************************************
main		CALL	RE_INIT
		BCF 	PORTA,SEL
		call	delvis1
		BSF 	PORTA,SEL
		BTFSS 	PORTB,E0
		goto	lock_debounce
		BTFSS 	PORTB,E1
		goto	lock_debounce
		BTFSS 	PORTA,E2
		goto	lock_debounce
		btfss	flag1,int_set
		goto	reset_int
		decfsz	bounce_count,1
		goto	main
		btfsc	PORTB,EXT_L
		goto	init2
		bsf	PORTB,INT_R
		bcf	PORTB,EXT_L
		bcf	PORTB,D0
reset_int	bsf	flag1,int_set
		bcf	flag1,ext_set
		goto	reset_bounce
lock_debounce	btfss	flag1,ext_set
		goto	reset_ext
		decfsz	bounce_count,1
		goto	main
		btfsc	PORTB,INT_R
		goto	init2
		bcf	PORTB,INT_R
		bsf	PORTB,EXT_L
		bsf	PORTB,D0
reset_ext	bsf	flag1,ext_set
		bcf	flag1,int_set
reset_bounce	movlw	bounce_num
		movwf	bounce_count
		goto	main
;****************  DELAY ROUTINE *********************
; INIT DELAY 2 BEFORE ENTERING
; DELAY=:: DELAY1(255*1/1.53MHZ*2 * DELAY2)
; DELAY2 = 15 FOR RELAY PULSE(5mS)
; DELAY2 = 255 4 TIMES FOR VISIBLE DELAY 
;*****************************************************
DELAY	MOVLW 0XFF
DEL1	MOVWF DELAY1
DEC1	CLRWDT
	DECFSZ DELAY1,F
	GOTO DEC1
	DECFSZ DELAY2,F
	GOTO DEL1
	RETURN

	END
