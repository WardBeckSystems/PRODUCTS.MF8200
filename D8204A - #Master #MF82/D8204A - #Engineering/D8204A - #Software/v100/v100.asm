	ERRORLEVEL -302
;********************************************************
;	D8204A AES\EBU DA 
; 	VERSION V1.00
; 	June 13, 2005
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

CLOCK4392	MACRO
	BSF PORTd,1
	BCF PORTd,1
	ENDM

;************ PROGRAM CONSTANTS*************

	#INCLUDE "P16f874.INC"

pconstant	equ	5
                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                    
;default cs8420 settings

cs8420reg1def	equ b'00000000'	; Miscellaneous Control 1 (1)
cs8420reg2def	equ b'00000000'	; Miscellaneous Control 2 (2)
cs8420reg3def	equ b'10010101'	; Data Flow Control (3)
cs8420reg4def	equ b'01001001'	; Clock Flow Control (4)
cs8420reg5def	equ b'00000000'	; Serial Audio Input Port Data Format (5)
cs8420reg6def	equ b'10000010'	; Serial Audio Output Port Data Format (6)
cs8420reg9def	equ b'00000000'	; Interupt 1 Register Mask (9) 0=masked-
cs8420reg17def	equ b'00010000'	; Receive Error Mask (17)

cs8420reg3off	equ b'11010101'

cs4392reg1def	equ b'10000000'	; Mode Control 1 (1)
cs4392reg2def	equ b'01101001'	; Volume and Mixing Control (2)
cs4392reg3def	equ b'00000000'	; Channel A Volume Control (3)
cs4392reg4def	equ b'00000000'	; Channel B Volume Control (4)
cs4392reg5def	equ b'00100000'	; Mode Control 2 (5)
cs4392reg6def	equ b'00010000'	; Mode Control 3 (6)

cs4392reg5start	equ b'00110000'	; Mode Control 2 (5)

cs4392reg2_left_right 	equ b'01101001'	; Volume and Mixing Control (2)
cs4392reg2_right_right 	equ b'01100101'	; Volume and Mixing Control (2)
cs4392reg2_mono_right 	equ b'01101101'	; Volume and Mixing Control (2)
cs4392reg2_mute_right 	equ b'01100001'	; Volume and Mixing Control (2)
cs4392reg2_left_left 	equ b'01101010'	; Volume and Mixing Control (2)
cs4392reg2_right_left 	equ b'01100110'	; Volume and Mixing Control (2)
cs4392reg2_mono_left 	equ b'01101110'	; Volume and Mixing Control (2)
cs4392reg2_mute_left 	equ b'01110010'	; Volume and Mixing Control (2)
cs4392reg2_left_mono 	equ b'01101011'	; Volume and Mixing Control (2) 
cs4392reg2_right_mono 	equ b'01100111'	; Volume and Mixing Control (2)
cs4392reg2_mono_mono 	equ b'01101111'	; Volume and Mixing Control (2)
cs4392reg2_mute_mono 	equ b'01100011'	; Volume and Mixing Control (2)
cs4392reg2_left_mute 	equ b'01101000'	; Volume and Mixing Control (2)
cs4392reg2_right_mute 	equ b'01100100'	; Volume and Mixing Control (2)
cs4392reg2_mono_mute 	equ b'01101100'	; Volume and Mixing Control (2)
cs4392reg2_mute_mute 	equ b'01100000'	; Volume and Mixing Control (2)

cs4392reg3_20	equ b'00000000'	; Channel A Volume Control (3)
cs4392reg4_20	equ b'00000000'	; Channel B Volume Control (4)
cs4392reg3_18	equ b'00000010'	; Channel A Volume Control (3)
cs4392reg4_18	equ b'00000010'	; Channel B Volume Control (4)
cs4392reg3_16	equ b'00000100'	; Channel A Volume Control (3)
cs4392reg4_16	equ b'00000100'	; Channel B Volume Control (4)
cs4392reg3_14	equ b'00000110'	; Channel A Volume Control (3)
cs4392reg4_14	equ b'00000110'	; Channel B Volume Control (4)
cs4392reg3_12	equ b'00001000'	; Channel A Volume Control (3)
cs4392reg4_12	equ b'00001000'	; Channel B Volume Control (4)
cs4392reg3_10	equ b'00001010'	; Channel A Volume Control (3)
cs4392reg4_10	equ b'00001010'	; Channel B Volume Control (4)
cs4392reg3_mute	equ b'01111111'	; Channel A Volume Control (3)
cs4392reg4_mute	equ b'01111111'	; Channel B Volume Control (4)
	
;********************************************************
		ORG 20H 	;BANK0 MEMORY 

DELAY1		RES 1		;TEMP REG FOR DELAY ROUTINES
DELAY2		RES 1		;TEMP REG FOR DELAY ROUTINES
temp0		RES 1		;
temp1		RES 1		;
temp2		RES 1

lock_8420	res 1
dip_switch	res 1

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

cs4392reg1		res	1		; Mode Control 1 (1)
cs4392reg2		res	1		; Volume and Mixing Control (2)
cs4392reg3		res	1		; Channel A Volume Control (3)
cs4392reg4		res	1		; Channel B Volume Control (4)
cs4392reg5		res	1		; Mode Control 2 (5)
cs4392reg6		res	1		; Mode Control 3 (6)

CS8420_16		res	1		;status for lock detect
cs8420_6		res 	1
;***************  RESET  ****************************
	ORG 0
RESET   GOTO INIT

;*************	INTERRUPTS  *************************
	ORG 4H
	retfie

	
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

	MOVLW B'00111111'	;
	MOVWF TRISA

	MOVLW B'11111000'	;
	MOVWF TRISB
		
 	BCF OPTION_REG,7	;ENABLE PORT B WEAK PULL-UPS
	
	MOVLW B'00001000'	;C6=CD LED
	MOVWF TRISC

	MOVLW B'01110000'	;
	MOVWF TRISd

	MOVLW B'11101011'	;E2=AUD1 LED,E1=AUD2 LED,E0=ERROR LED
	MOVWF TRISe

	BCF ADCON1,PCFG3	;porta/e is digital i/o
	BSF ADCON1,PCFG2
	BSF ADCON1,PCFG1
	BSF ADCON1,PCFG0

	BANK0
			
	bcf	portb,2		;lock
	bsf	portd,7		;error

			clrf temp0
powerupdelay		decfsz temp0,f
			goto powerupdelay

;------------ setup cs4392 part1  ------------------------------------------------
	
	        movlw cs4392reg5start	;set files registers to default settings
		movwf cs4392reg5
		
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
		CALL REFRESH4392
		call refresh8420_1
		call refresh8420_2

;------------ setup cs4392 part2  ------------------------------------------------
	
	        movlw cs4392reg1def	;set files registers to default settings
		movwf cs4392reg1
		movlw cs4392reg2def	
		movwf cs4392reg2
		movlw cs4392reg3def	
		movwf cs4392reg3
		movlw cs4392reg4def	
		movwf cs4392reg4
		movlw cs4392reg5def	
		movwf cs4392reg5
		movlw cs4392reg6def	
		movwf cs4392reg6
		CALL REFRESH4392
		
		
;**************  MAIN  ******************************
;
;****************************************************

MAIN
	clrwdt
	
	CALL READ_SWITCHES
	CALL PROCESS_SWITCHES
	CALL REFRESH8420_1
	CALL REFRESH8420_2
	CALL READ8420s
	CALL REFRESHSTATUS
	CALL REFRESH4392
	
	movlw pconstant
	movwf temp1
	clrf temp0
pdelay	decfsz temp0,f
	goto pdelay
	decfsz temp1,f
	goto pdelay

	goto main


;**************** READ DIP SWITCHES *************************
READ_SWITCHES
	clrf	dip_switch

	btfss	porta,2		;switch #6
	bsf	dip_switch,0
	btfss	porta,1		;switch #7
	bsf	dip_switch,1
	btfss	porta,0		;switch #8
	bsf 	dip_switch,2
	
	btfss	porta,4		;switch #4
	bsf	dip_switch,3
	btfss	porta,3		;switch #5
	bsf	dip_switch,4
	
	btfss	porte,0		;switch #2
	bsf	dip_switch,5
	btfss	porta,5		;switch #3
	bsf	dip_switch,6
	
	btfss	porte,1		;switch #1
	bsf	dip_switch,7
	return

;**************** PROCESS SWITCHES **************************
;switch 2,1,0 indicates reference level output
;switch 4,3 indicates analog left output type
;switch 6,5 indicates analog right output type
;switch 7 reserved

PROCESS_SWITCHES
	movf dip_switch,w
	andlw 0x07	;isolate the reference level information
	call reference_level_table
	
	movf dip_switch,w
	andlw 0x78	
	movwf temp0
	rrf temp0,f
	rrf temp0,f
	rrf temp0,f
	call analog_type_table
	
	return

reference_level_table
	addwf pcl,f
	goto reference_20dbfs
	goto reference_18dbfs
	goto reference_16dbfs
	goto reference_14dbfs
	goto reference_12dbfs
	goto reference_10dbfs
	goto reference_mute
	goto reference_mute
	
reference_20dbfs
	movlw cs4392reg3_20
	movwf cs4392reg3
	movlw cs4392reg4_20	
	movwf cs4392reg4
	return

reference_18dbfs
	movlw cs4392reg3_18
	movwf cs4392reg3
	movlw cs4392reg4_18	
	movwf cs4392reg4
	return

reference_16dbfs
	movlw cs4392reg3_16
	movwf cs4392reg3
	movlw cs4392reg4_16	
	movwf cs4392reg4
	return

reference_14dbfs
	movlw cs4392reg3_14
	movwf cs4392reg3
	movlw cs4392reg4_14	
	movwf cs4392reg4
	return
		
reference_12dbfs
	movlw cs4392reg3_12
	movwf cs4392reg3
	movlw cs4392reg4_12	
	movwf cs4392reg4
	return

reference_10dbfs
	movlw cs4392reg3_10
	movwf cs4392reg3
	movlw cs4392reg4_10	
	movwf cs4392reg4
	return

reference_mute
	movlw cs4392reg3_mute
	movwf cs4392reg3
	movlw cs4392reg4_mute	
	movwf cs4392reg4
	return

analog_type_table
	movf temp0,w
	addwf pcl,f
	goto left_right
	goto right_right
	goto mono_right
	goto mute_right
	goto left_left
	goto right_left
	goto mono_left
	goto mute_left
	goto left_mono
	goto right_mono
	goto mono_mono
	goto mute_mono
	goto left_mute
	goto right_mute
	goto mono_mute
	goto mute_mute

left_right
	movlw cs4392reg2_left_right
	movwf cs4392reg2
	return
right_right
	movlw cs4392reg2_right_right
	movwf cs4392reg2
	return
mono_right
	movlw cs4392reg2_mono_right
	movwf cs4392reg2
	return
mute_right
	movlw cs4392reg2_mute_right
	movwf cs4392reg2
	return
left_left
	movlw cs4392reg2_left_left
	movwf cs4392reg2
	return
right_left
	movlw cs4392reg2_right_left
	movwf cs4392reg2
	return
mono_left
	movlw cs4392reg2_mono_left
	movwf cs4392reg2
	return
mute_left
	movlw cs4392reg2_mute_left
	movwf cs4392reg2
	return
left_mono
	movlw cs4392reg2_left_mono
	movwf cs4392reg2
	return
right_mono
	movlw cs4392reg2_right_mono
	movwf cs4392reg2
	return
mono_mono
	movlw cs4392reg2_mono_mono
	movwf cs4392reg2
	return
mute_mono
	movlw cs4392reg2_mute_mono
	movwf cs4392reg2
	return
left_mute
	movlw cs4392reg2_left_mute
	movwf cs4392reg2
	return
right_mute
	movlw cs4392reg2_right_mute
	movwf cs4392reg2
	return
mono_mute
	movlw cs4392reg2_mono_mute
	movwf cs4392reg2
	return
mute_mute
	movlw cs4392reg2_mute_mute
	movwf cs4392reg2
	return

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

	;btfss	lock_8420,0
	;bsf	portb,2			;signal1 error
	;btfsc	lock_8420,0
	;bcf	portb,2			;signal1 error

	btfss	lock_8420,0
	bsf	portc,6			;signal1 error open collector
	btfsc	lock_8420,0
	bcf	portc,6			;signal1 error open collector

	btfss	lock_8420,0
	movlw	cs8420reg3off		;signal1 error tx off
	btfsc	lock_8420,0
	movlw	cs8420reg3def		;signal1 lock normal operation
	movwf	cs8420reg13

	return
;****************  refresh cs8420 control registers ***************************
;this routine will refresh control registers 1-6,9 and 17
;values are stored in file registers 'cs8420regxx'
;using spi port on 8420

refresh4392
		bcf portd,0		;volume cs

		movlw b'00100000'	;address + write bit (bit0=0 for write)
		movwf temp0
		call shiftout4392

		movlw 1+128		;address + 128 for auto increment
		movwf temp0
		call shiftout4392

		movf cs4392reg1,w	;data1
		movwf temp0
		call shiftout4392

		movf cs4392reg2,w	;data2
		movwf temp0
		call shiftout4392

		movf cs4392reg3,w	;data3
		movwf temp0
		call shiftout4392

		movf cs4392reg4,w	;data4
		movwf temp0
		call shiftout4392

		movf cs4392reg5,w	;data5
		movwf temp0
		call shiftout4392

		movf cs4392reg6,w	;data6
		movwf temp0
		call shiftout4392

		bsf portd,0		;volume cs
		return

shiftout4392	;shift 8 bits in temp0 to cs8420

		bcf portd,2	;data out
		btfsc temp0,7	;msb first
		bsf portd,2

		clock4392

		bcf portd,2	;data out
		btfsc temp0,6	;msb first
		bsf portd,2
		
		clock4392

		bcf portd,2	;data out
		btfsc temp0,5	;msb first
		bsf portd,2

		clock4392

		bcf portd,2	;data out
		btfsc temp0,4	;msb first
		bsf portd,2
		
		clock4392

		bcf portd,2	;data out
		btfsc temp0,3	;msb first
		bsf portd,2
		
		clock4392

		bcf portd,2	;data out
		btfsc temp0,2	;msb first
		bsf portd,2
		
		clock4392

		bcf portd,2	;data out
		btfsc temp0,1	;msb first
		bsf portd,2
		
		clock4392

		bcf portd,2	;data out
		btfsc temp0,0	;msb first
		bsf portd,2
		
		clock4392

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

