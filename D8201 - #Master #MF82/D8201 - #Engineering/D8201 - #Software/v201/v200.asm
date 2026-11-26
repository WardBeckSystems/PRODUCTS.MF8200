	ERRORLEVEL -302
;********************************************************
;	DA301V101 AES\EBU DA 
; 	VERSION V1.01
; 	JUNE 30, 2001
;********************************************************

;************ CPU CONTROL MACROS **********

BANK0	MACRO
	BCF STATUS,5
    	BCF STATUS,6
	ENDM

BANK1	MACRO
	BSF STATUS,5
	BCF STATUS,6
	ENDM

BANK2	MACRO
	BCF STATUS,5
	BSF STATUS,6
	ENDM

BANK3	MACRO
	BSF STATUS,5
	BSF STATUS,6
	ENDM

PBCLOCK	MACRO
	BSF PORTC,1
	BCF PORTC,1
	ENDM

;************ PROGRAM CONSTANTS*************

	#INCLUDE "P16f874.INC"
                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                    
;default cs8420 settings

cs8420reg1def	equ b'00000000'	; Miscellaneous Control 1 (1)
cs8420reg2def	equ b'00000000'	; Miscellaneous Control 2 (2)
cs8420reg3def	equ b'10010101'	; Data Flow Control (3)
cs8420reg4def	equ b'01001001'	; Clock Flow Control (4)
cs8420reg5def	equ b'00000000'	; Serial Audio Input Port Data Format (5)
cs8420reg6def	equ b'10010010'	; Serial Audio Output Port Data Format (6)
cs8420reg9def	equ b'00000000'	; Interupt 1 Register Mask (9) 0=masked-
cs8420reg17def	equ b'00010000'	; Receive Error Mask (17)

cs8420reg3off	equ b'11010101'


	ORG 0
RESET   GOTO INIT

;*************	INTERRUPTS  *************************
	ORG 4H
	retfie

;********************************************************
		ORG 20H 	;BANK0 MEMORY 

DELAY1		RES 1		;TEMP REG FOR DELAY ROUTINES
DELAY2		RES 1		;TEMP REG FOR DELAY ROUTINES
temp0		RES 1		;
temp1		RES 1		;
temp2		RES 1

lock_8420	res 1

; cs8420 setup registers

cs8420reg11		res	1		; Miscellaneous Control 1 (1)
cs8420reg12		res	1		; Miscellaneous Control 2 (2)
cs8420reg13		res	1		; Data Flow Control (3)
cs8420reg14		res	1		; Clock Flow Control (4)
cs8420reg15		res	1		; Serial Audio Input Port Data Format (5)
cs8420reg16		res	1		; Serial Audio Output Port Data Format (6)
cs8420reg19		res	1		; Interupt 1 Register Mask (9)
cs8420reg117		res	1		; Receive Error Mask (17)

cs8420reg21		res	1		; Miscellaneous Control 1 (1)
cs8420reg22		res	1		; Miscellaneous Control 2 (2)
cs8420reg23		res	1		; Data Flow Control (3)
cs8420reg24		res	1		; Clock Flow Control (4)
cs8420reg25		res	1		; Serial Audio Input Port Data Format (5)
cs8420reg26		res	1		; Serial Audio Output Port Data Format (6)
cs8420reg29		res	1		; Interupt 1 Register Mask (9)
cs8420reg217		res	1		; Receive Error Mask (17)

CS8420_16		res	1		;status for lock detect
cs8420_6		res 	1
;***************  RESET  ****************************

;************** INIT  ******************************
INIT
	bank0

	MOVLW B'00000000'	;
	MOVWF PORTA

	MOVLW B'11111111'	;
	MOVWF PORTB

	MOVLW B'00000000'	;
	MOVWF PORTC

	MOVLW B'11100110'	;
	MOVWF PORTd

	MOVLW B'11100110'	;
	MOVWF PORTe

	BANK1

	MOVLW B'00000000'	;
	MOVWF TRISA

	MOVLW B'11111000'	;
	MOVWF TRISB
		
 	BCF OPTION_REG,7	;ENABLE PORT B WEAK PULL-UPS
	
	MOVLW B'00001000'	;C6=CD LED
	MOVWF TRISC

	MOVLW B'01111111'	;
	MOVWF TRISd

	MOVLW B'11101000'	;E2=AUD1 LED,E1=AUD2 LED,E0=ERROR LED
	MOVWF TRISe

	BCF ADCON1,PCFG3	;porta/e is digital i/o
	BSF ADCON1,PCFG2
	BSF ADCON1,PCFG1
	BSF ADCON1,PCFG0

	BANK0
			
	bsf	portb,0		;error
	bsf	portb,1		;error
	bcf	portb,2		;lock
	bcf	portd,7		;lock

			clrf temp0
powerupdelay		decfsz temp0,f
			goto powerupdelay

;------------ setup cs8420  ------------------------------------------------

		movlw cs8420reg1def	;set files registers to default settings
		movwf cs8420reg11
		movlw cs8420reg2def
		movwf cs8420reg12
		movlw cs8420reg3def
		movwf cs8420reg13
		movlw cs8420reg4def
		movwf cs8420reg14
		movlw cs8420reg5def
		movwf cs8420reg15
		movlw cs8420reg6def
		movwf cs8420reg16
		movlw cs8420reg9def
		movwf cs8420reg19
		movlw cs8420reg17def
		movwf cs8420reg117
		
		movlw cs8420reg1def	;set files registers to default settings
		movwf cs8420reg21
		movlw cs8420reg2def
		movwf cs8420reg22
		movlw cs8420reg3def
		movwf cs8420reg23
		movlw cs8420reg4def
		movwf cs8420reg24
		movlw cs8420reg5def
		movwf cs8420reg25
		movlw cs8420reg6def
		movwf cs8420reg26
		movlw cs8420reg9def
		movwf cs8420reg29
		movlw cs8420reg17def
		movwf cs8420reg217
		
		bsf portc,7		;take 8420 out of reset
		call refresh8420_1
		call refresh8420_2

	

;**************  MAIN  ******************************
;
;****************************************************

MAIN
	clrwdt
	
	CALL REFRESH8420_1
	CALL REFRESH8420_2
	CALL READ8420s
	CALL REFRESHSTATUS
	
	goto main


;**************** REFRESHSTATUS *****************************
REFRESHSTATUS
	
	btfss 	lock_8420,0
	bcf   	portd,7			;signal1 lock
	btfsc 	lock_8420,0
	bsf   	portd,7			;signal1 lock

 	btfss	lock_8420,0
	bsf	portb,0			;signal1 error
	btfsc	lock_8420,0
	bcf	portb,0			;signal1 error

	btfss	lock_8420,0
	bsf	portc,6			;signal1 error open collector
	btfsc	lock_8420,0
	bcf	portc,6			;signal1 error open collector

	btfss	lock_8420,0
	movlw	cs8420reg3off		;signal1 error tx off
	btfsc	lock_8420,0
	movlw	cs8420reg3def		;signal1 lock normal operation
	movwf	cs8420reg13

	
	btfss 	lock_8420,1
	bcf   	portb,1			;signal2 lock
	btfsc 	lock_8420,1
	bsf   	portb,1			;signal2 lock

	btfss	lock_8420,1
	bsf	portb,2			;signal2 error
	btfsc	lock_8420,1
	bcf	portb,2			;signal2 error

	btfss	lock_8420,1
	bsf	portc,5			;signal2 error open collector	
	btfsc	lock_8420,1
	bcf	portc,5			;signal2 error open collector

	btfss	lock_8420,1
	movlw	cs8420reg3off		;signal1 error tx off
	btfsc	lock_8420,1
	movlw	cs8420reg3def		;signal1 lock normal operation
	movwf	cs8420reg23

	return
;****************  refresh cs8420 control registers ***************************
;this routine will refresh control registers 1-6,9 and 17
;values are stored in file registers 'cs8420regxx'
;using spi port on 8420

refresh8420_1
		bcf portc,2		;aes1 cs

		movlw b'00100000'	;address + write bit (bit0=0 for write)
		movwf temp0
		call shiftout

		movlw 1+128		;address + 128 for auto increment
		movwf temp0
		call shiftout

		movf cs8420reg11,w	;data1
		movwf temp0
		call shiftout

		movf cs8420reg12,w	;data
		movwf temp0
		call shiftout

		movf cs8420reg13,w	;data
		movwf temp0
		call shiftout

		movf cs8420reg14,w	;data
		movwf temp0
		call shiftout

		movf cs8420reg15,w	;data
		movwf temp0
		call shiftout

		movf cs8420reg16,w	;data
		movwf temp0
		call shiftout

		clrf temp0
		call shiftout		;read 7,8 are read only, shift to auto increment
		call shiftout

		movf cs8420reg19,w	;data
		movwf temp0
		call shiftout
	
		call shiftout		;reg10 int mode 
		call shiftout		;reg 11
		call shiftout		;reg 12
		call shiftout		;reg 13
		call shiftout		;reg 14
		call shiftout		;reg 15
		call shiftout		;reg 16

		movf cs8420reg117,w	;data
		movwf temp0
		call shiftout

		bsf portc,2		;aes1 cs
		return

;****************  refresh cs8420 control registers ***************************
;this routine will refresh control registers 1-6,9 and 17
;values are stored in file registers 'cs8420regxx'
;using spi port on 8420

refresh8420_2
		bcf portc,4		;aes2 cs

		movlw b'00100000'	;address + write bit (bit0=0 for write)
		movwf temp0
		call shiftout

		movlw 1+128		;address + 128 for auto increment
		movwf temp0
		call shiftout

		movf cs8420reg21,w	;data1
		movwf temp0
		call shiftout

		movf cs8420reg22,w	;data
		movwf temp0
		call shiftout

		movf cs8420reg23,w	;data
		movwf temp0
		call shiftout

		movf cs8420reg24,w	;data
		movwf temp0
		call shiftout

		movf cs8420reg25,w	;data
		movwf temp0
		call shiftout

		movf cs8420reg26,w	;data
		movwf temp0
		call shiftout

		clrf temp0
		call shiftout		;read 7,8 are read only, shift to auto increment
		call shiftout

		movf cs8420reg29,w	;data
		movwf temp0
		call shiftout
	
		call shiftout		;reg10 int mode 
		call shiftout		;reg 11
		call shiftout		;reg 12
		call shiftout		;reg 13
		call shiftout		;reg 14
		call shiftout		;reg 15
		call shiftout		;reg 16

		movf cs8420reg217,w	;data
		movwf temp0
		call shiftout

		bsf portc,4		;aes2 cs
		return

shiftout	;shift 8 bits in temp0 to cs8420

		bcf portc,0	;data out
		btfsc temp0,7	;msb first
		bsf portc,0

		pbclock

		bcf portc,0	;data out
		btfsc temp0,6	;msb first
		bsf portc,0
		
		pbclock

		bcf portc,0	;data out
		btfsc temp0,5	;msb first
		bsf portc,0

		pbclock

		bcf portc,0	;data out
		btfsc temp0,4	;msb first
		bsf portc,0
		
		pbclock

		bcf portc,0	;data out
		btfsc temp0,3	;msb first
		bsf portc,0
		
		pbclock

		bcf portc,0	;data out
		btfsc temp0,2	;msb first
		bsf portc,0
		
		pbclock

		bcf portc,0	;data out
		btfsc temp0,1	;msb first
		bsf portc,0
		
		pbclock

		bcf portc,0	;data out
		btfsc temp0,0	;msb first
		bsf portc,0
		
		pbclock

		return

;****************  read cs8420 *****************************
;lock_8420	lock flags x,x,x,x,aud4,aud3,aud2,aud1
;test for lock

read8420s
		clrf lock_8420

;first do global write for to set map byte

		bcf portc,4		;aes2 cs
		bcf portc,2		;aes1 cs

		movlw b'00100000'	;chip address + write bit (bit0=0 for write)
		movwf temp0
		call shiftout

		movlw 16	;address=16 for error register
		movwf temp0
		call shiftout
	
		bsf portc,4		;aes2 cs
		bsf portc,2		;aes1 cs


;second do individual reads of register16 checking for lock

;aes1 first
		bcf portc,2		;aes1 cs

		movlw b'00100001'	;chip address + write bit (bit0=1 for read)
		movwf temp0
		call shiftout
		call shiftin
		bsf portc,2		;aes1 cs
		btfss temp2,4		;1=no lock
		bsf lock_8420,0		;indicate lock(0 in reg16 =lock / 1 in lock_8420 = lock)

;aes2 
		bcf portc,4		;aes2 cs

		movlw b'00100001'	;chip address + write bit (bit0=1 for read)
		movwf temp0
		call shiftout
		call shiftin
		bsf portc,4		;aes2 cs
		btfss temp2,4
		bsf lock_8420,1		;indicate lock

		return
		



shiftin	
;shift 8 bits into temp2

		clrf temp2

		btfsc portc,3	;msb first
		bsf temp2,7	;data out 
	
		pbclock

		btfsc portc,3	;qcrc
		bsf temp2,6	;data out

		pbclock

		btfsc portc,3	;crc
		bsf temp2,5	;data out
				
		pbclock

		btfsc portc,3	;lock
		bsf temp2,4	;data out (out of lock)
	
		pbclock

		btfsc portc,3	;validity
		bsf temp2,3	;data out
	
		pbclock

		btfsc portc,3	;conf
		bsf temp2,2	;data out
	
		pbclock

		btfsc portc,3	;biphase
		bsf temp2,1	;data out
	
		pbclock

		btfsc portc,3	;lsb last=par
		bsf temp2,0	;data out
		
		return

		END

