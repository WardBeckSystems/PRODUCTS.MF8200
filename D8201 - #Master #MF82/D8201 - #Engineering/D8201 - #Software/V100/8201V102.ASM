	ERRORLEVEL -302
;********************************************************
;      D8201V1.02 AES\EBU DA
; V 1.02 is a cleaned up version of V 1.00.  It includes
; the delay subroutine.
;********************************************************
	LIST	P=16C5X,r=dec
	#INCLUDE "P16C5X.INC"

;********************************************************
		ORG 07H 	;BANK0 MEMORY 
MUX		RES 1	;HOLDS MUX STSATUS
STATERR		RES 1	;
ERR		RES 1
FREQ		RES 1
STAT		RES 1
TEMP		RES 1
TEMP2		RES 1
CONFFLAG	RES 1
DELAY1		RES 1		;TEMP REG FOR DELAY ROUTINES
DELAY2		RES 1		;TEMP REG FOR DELAY ROUTINES

;*************	INTERRUPTS  *************************
	ORG 4H
	RETFIE

;***************  RESET  ****************************
	ORG 0X1FF
	GOTO RESET
	ORG 0
	GOTO RESET
	ORG	0X10
RESET   CALL INIT
	GOTO MAIN

;******  TABLE LOOKUP ****************************
TABLE1	ADDWF PCL
	RETLW B'00000001'
	RETLW B'00000001'
	RETLW B'00000010'
	RETLW B'00000010'	;
	RETLW B'00000010'
	RETLW B'00000010'
	RETLW B'00000010'
	RETLW B'00000100'
	NOP
	NOP

;************** INIT  ******************************
INIT	MOVLW B'10111100'
	TRIS PORTB
	MOVLW B'00000000'
	TRIS PORTA
	CLRF PORTA	;SEL
	CLRF PORTB
	RETLW 0

;************** INIT  ******************************
INIT2	MOVLW B'10111100'
	TRIS PORTB
	MOVLW B'00000000'
	TRIS PORTA
	return

;************** DELAY ROUTINE **********************
DELVIS	MOVLW 0XFF
	MOVWF DELAY2
	CALL DELAY
	RETLW 0

;**************  MAIN  ******************************
;READ ERROR FLAGS CHECK FOR LOCK
;****************************************************
MAIN	CALL INIT2
	CLRF ERR
	BCF PORTB,6	;SEL LINE LOW
	CALL DELVIS
	BTFSC PORTB,3
	BSF ERR,0
	BTFSC PORTB,4
	BSF ERR,1
	BTFSC PORTB,5
	BSF ERR,2
	BSF PORTB,6	;SEL LINE HIGH
	MOVF ERR,W
	CALL TABLE1	;
	MOVWF ERR
	BTFSC ERR,0
	GOTO ERR1
	BTFSC ERR,1
	GOTO ERR2
;************** NO LOCK *******************
	BSF PORTA,3	;NO LOCK		
	BSF PORTA,0	;NO LOCK ALARM
	BCF PORTA,1	;CONF ERR ALERM
	BCF PORTB,0	;CONF LED	
	BCF PORTB,1	;LOCK LED
	CLRF CONFFLAG
	GOTO MAIN
;**************** LOCK ********************
ERR1	BCF PORTA,3	;NO LOCK		
	BCF PORTA,0	;NO LOCK ALARM
	BCF PORTA,1	;CONF ERR ALERM
	BCF PORTB,0	;CONF LED	
	BSF PORTB,1	;LOCK LED
	CLRF CONFFLAG
	GOTO MAIN
;************* CONFIDENCE *****************
ERR2	BTFSS CONFFLAG,1
	GOTO CONF
	BCF PORTA,3	;NO LOCK		
	BCF PORTA,0	;NO LOCK ALARM
	BSF PORTA,1	;CONF ERR ALERM
	BSF PORTB,0	;CONF LED	
	BSF PORTB,1	;LOCK LED
	GOTO MAIN

CONF	INCF CONFFLAG,F	;GHANGED FROM BSF XXX,0-NOT TESTED
	GOTO MAIN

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