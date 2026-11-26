	ERRORLEVEL -302
;********************************************************
;	D8202 V100 D-to-A Converter
;	based on the DA301V101 AES\EBU DA 
;
; 	VERSION V1.00
; 	September 22, 2005
;********************************************************
	LIST	P=16C5X,r=dec
	#INCLUDE "P16C5X.INC"
                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                    
;default cs8420 settings

cs8420reg1def	equ b'00001000'	; Miscellaneous Control 1 (1)
cs8420reg2def	equ b'00000000'	; Miscellaneous Control 2 (2)
cs8420reg3def	equ b'10010101'	; Data Flow Control (3)
cs8420reg4def	equ b'01001001'	; Clock Flow Control (4)
cs8420reg5def	equ b'00000000'	; Serial Audio Input Port Data Format (5)
cs8420reg6def	equ b'10010010'	; Serial Audio Output Port Data Format (6)
cs8420reg9def	equ b'00000000'	; Interupt 1 Register Mask (9) 0=masked-
cs8420reg17def	equ b'00110111'	; Receive Error Mask (17)

cs8420reg3mute	equ b'11010101'	; Mute AES3 Transmitter (3)
;********************************************************
		ORG 07H 	;BANK0 MEMORY 

DELAY1		RES 1		;TEMP REG FOR DELAY ROUTINES
DELAY2		RES 1		;TEMP REG FOR DELAY ROUTINES
temp0		RES 1		;
temp1		RES 1		;
temp2		RES 1

stage		res 1
stage1		res 1
write		res 1

; cs8420 setup registers

cs8420reg1		res	1		; Miscellaneous Control 1 (1)
cs8420reg2		res	1		; Miscellaneous Control 2 (2)
cs8420reg3		res	1		; Data Flow Control (3)
cs8420reg4		res	1		; Clock Flow Control (4)
cs8420reg5		res	1		; Serial Audio Input Port Data Format (5)
cs8420reg6		res	1		; Serial Audio Output Port Data Format (6)
cs8420reg9		res	1		; Interupt 1 Register Mask (9)
cs8420reg17		res	1		; Receive Error Mask (17)

CS8420_16		res	1		;status for lock detect
cs8420_6		res 	1

confidence		res	1

;***************  RESET  ****************************
	ORG 0X1FF
	GOTO RESET
	ORG 0
	GOTO RESET
	ORG	0X10
RESET   

;************** INIT  ******************************
INIT
			bcf portb,1
			MOVLW B'00000100'
			TRIS PORTB
			MOVLW B'11110010'
			TRIS PORTA
			
			CLRF PORTA	;SEL
			CLRF PORTB
			
			bsf porta,0	;8420 chip select
		;*************************
			bsf stage,0
			clrf stage1
			clrf write
		;****************************
			clrf temp0
powerupdelay		decfsz temp0,f
			goto powerupdelay

;------------ setup cs8420  ------------------------------------------------

		movlw cs8420reg1def	;set files registers to default settings
		movwf cs8420reg1
		movlw cs8420reg2def
		movwf cs8420reg2
		movlw cs8420reg3def
		movwf cs8420reg3
		movlw cs8420reg4def
		movwf cs8420reg4
		movlw cs8420reg4def
		movwf cs8420reg4
		movlw cs8420reg5def
		movwf cs8420reg5
		movlw cs8420reg6def
		movwf cs8420reg6
		movlw cs8420reg9def
		movwf cs8420reg9
		movlw cs8420reg17def
		movwf cs8420reg17
		bsf portb,1		;take 8420 out of reset
		call refresh8420

		clrf confidence
	

;**************  MAIN  ******************************
;
;****************************************************

MAIN
	clrwdt
	MOVLW B'00000100'
	TRIS PORTB
	MOVLW B'11110010'
	TRIS PORTA
	
	CALL READ8420
	CALL REFRESHSTATUS
	CALL REFRESH8420

	goto main


;**************** REFRESHSTATUS *****************************
;test  cs8420_16 for error status and set leds 8420 registers
;
REFRESHSTATUS

;test lock state cs8420_16,4 - 0=locked 
;mute dac if no lock

	movlw cs8420reg6def
	subwf cs8420_6,w
	btfss status,z
	goto init

	btfsc cs8420_16,4
	goto no_lock		
	goto lock		

lock
	movlw cs8420reg3def
	movwf cs8420reg3
	bsf portb,3		;mute dac on no lock(0=mute)
	bcf portb,4		;no lock led (error)
	bsf portb,6		;lock led
	bcf portb,7		;no lock flag (error)
	goto next

no_lock	
	movlw cs8420reg3mute
	movwf cs8420reg3
	bcf portb,3		;mute dac on no lock (0=mute)
	bsf portb,4		;no lock led(error)
	bcf portb,6		;lock led
	bsf portb,7		;no lock flag(error)
;test for confidence
next
	btfss cs8420_16,4	;if error, no need to check confidence
	goto check_confidence			
	bcf portb,5

	bcf portb,0		;not in DA301
	return

check_confidence	; changed from previous DA301
	clrf confidence

	btfss cs8420_16,5	;crc flag
	bcf confidence,5	;confidence error
	btfsc cs8420_16,5
	bsf confidence,5

	btfss cs8420_16,2	;confidence flag
	bcf confidence,2	;confidence error
	btfsc cs8420_16,2
	bsf confidence,2

	btfss cs8420_16,1	;biphase flag
	bcf confidence,1	;confidence error
	btfsc cs8420_16,1
	bsf confidence,1

	btfss cs8420_16,0	;parity flag
	bcf confidence,0	;confidence error
	btfsc cs8420_16,0
	bsf confidence,0

	movf confidence,w
	btfsc status,z		
	goto confidence_off
	btfss status,z
	goto confidence_on

confidence_on
	bsf portb,5		;turn on confidence led
	bsf portb,0		;turn on confidence oc
	return

confidence_off
	bcf portb,5		;turn off confidence led
	bcf portb,0		;turn off confidence oc
	return
;****************  read cs8420 *****************************
;
;test for lock
;return

read8420
	
;set address 16 to read ERROR bits

		bcf portA,0			;cs8420 chip select = 0
		movlw b'00100000'		; address + write bit (bit0=0 for write)
		movwf temp0
		;call shiftout1
		goto shiftout1

s1		bsf stage1,0
		movlw 16			;address of receive error register
		movwf temp0
		;call shiftout_1
		goto shiftout1

s2		bsf stage1,1
		bsf portA,0			;cs8420 chip select = 1
		nop
		nop
		bcf portA,0			;cs8420 chip select = 0
		movlw b'00100001'		; address + write bit (bit0=0 for write)
		movwf temp0
		;call shiftout_1			;set read mode
		goto shiftout1

s3		call shiftin			;read data into temp
		bsf portA,0			;cs8420 chip select = 1
		movf temp2,w
		movwf cs8420_16
		
		bsf stage1,2
		bcf portA,0			;cs8420 chip select = 0
		movlw b'00100000'		; address + write bit (bit0=0 for write)
		movwf temp0
		;call shiftout1
		goto shiftout1

s4		bsf stage1,3
		movlw 6				;address of receive error register
		movwf temp0
		;call shiftout_1
		goto shiftout1

s5		bsf stage1,4
		bsf portA,0			;cs8420 chip select = 1
		nop
		nop
		bcf portA,0			;cs8420 chip select = 0
		movlw b'00100001'		; address + write bit (bit0=0 for write)
		movwf temp0
		;call shiftout_1			;set read mode
		goto shiftout1

s6		clrf stage1
		call shiftin			;read data into temp
		bsf portA,0			;cs8420 chip select = 1
		movf temp2,w
		movwf cs8420_6
		return



shiftin	
;shift 8 bits into temp2

		clrf temp2
	;	bsf portA,2
	;	bcf portA,2
	;	nop
		btfsc portA,1	;msb first
		bsf temp2,7	;data out

	
		bsf portA,2
		bcf portA,2
	;	nop
		btfsc portA,1	;qcrc
		bsf temp2,6	;data out


		bsf portA,2
		bcf portA,2
	;	nop
		btfsc portA,1	;crc
		bsf temp2,5	;data out
				
	
		bsf portA,2
		bcf portA,2
	;	nop
		btfsc portA,1	;lock
		bsf temp2,4	;data out
	
		bsf portA,2
		bcf portA,2
	;	nop
		btfsc portA,1	;validity
		bsf temp2,3	;data out
	
		bsf portA,2
		bcf portA,2
	;	nop
		btfsc portA,1	;conf
		bsf temp2,2	;data out
	
		bsf portA,2
		bcf portA,2
	;	nop
		btfsc portA,1	;biphase
		bsf temp2,1	;data out
	
		bsf portA,2
		bcf portA,2
	;	nop
		btfsc portA,1	;lsb last=par
		bsf temp2,0	;data out
		return

shiftout1	;shift 8 bits in temp0 to cs8420

		bcf portA,3	;data out
		btfsc temp0,7	;msb first
		bsf portA,3
		bsf portA,2
		bcf portA,2

		bcf portA,3	;data out
		btfsc temp0,6	;msb first
		bsf portA,3
		bsf portA,2
		bcf portA,2
		
		bcf portA,3	;data out
		btfsc temp0,5	;msb first
		bsf portA,3
		bsf portA,2
		bcf portA,2

		bcf portA,3	;data out
		btfsc temp0,4	;msb first
		bsf portA,3
		bsf portA,2
		bcf portA,2

		bcf portA,3	;data out
		btfsc temp0,3	;msb first
		bsf portA,3
		bsf portA,2
		bcf portA,2

		bcf portA,3	;data out
		btfsc temp0,2	;msb first
		bsf portA,3
		bsf portA,2
		bcf portA,2

		bcf portA,3	;data out
		btfsc temp0,1	;msb first
		bsf portA,3
		bsf portA,2
		bcf portA,2

		bcf portA,3	;data out
		btfsc temp0,0	;msb first
		bsf portA,3
		bsf portA,2
		bcf portA,2

		btfss stage1,0
		goto s1
		btfss stage1,1
		goto s2
		btfss stage1,2
		goto s3
		btfss stage1,3
		goto s4
		btfss stage1,4
		goto s5
		goto s6
		;return

;****************  refresh cs8420 control registers ***************************
;this routine will refresh control registers 1-6,9 and 17
;values are stored in file registers 'cs8420regxx'
;using spi port on 8420



refresh8420

reg1
		bsf write,0
		movlw b'00100000'	;address + write bit (bit0=0 for write)
		movwf temp0
		movlw 1			;address
		movwf temp1
		movf cs8420reg1,w
		movwf temp2
		goto wr8420reg

reg2
		bsf write,1
		movlw b'00100000'	;address + write bit (bit0=0 for write)
		movwf temp0
		movlw 2			;address
		movwf temp1
		movf cs8420reg2,w
		movwf temp2
		goto wr8420reg
reg3
		bsf write,2
		movlw b'00100000'	;address + write bit (bit0=0 for write)
		movwf temp0
		movlw 3			;address
		movwf temp1
		movf cs8420reg3,w
		movwf temp2
		goto wr8420reg
reg4
		bsf write,3
		movlw b'00100000'	; address + write bit (bit0=0 for write)
		movwf temp0
		movlw 4			;address
		movwf temp1
		movf cs8420reg4,w
		movwf temp2
		goto wr8420reg
reg5
		bsf write,4
		movlw b'00100000'	; address + write bit (bit0=0 for write)
		movwf temp0
		movlw 5			;address-
		movwf temp1
		movf cs8420reg5,w
		movwf temp2
		goto wr8420reg
reg6
		bsf write,5
		movlw b'00100000'	; address + write bit (bit0=0 for write)
		movwf temp0
		movlw 6			;address
		movwf temp1
		movf cs8420reg6,w
		movwf temp2
		goto wr8420reg

reg9
		bsf write,6
		movlw b'00100000'	; address + write bit (bit0=0 for write)
		movwf temp0
		movlw 9			;address
		movwf temp1
		movf cs8420reg9,w
		movwf temp2
		goto wr8420reg
reg17
		bsf write,7
		movlw b'00100000'	; address + write bit (bit0=0 for write)
		movwf temp0
		movlw 17			;address
		movwf temp1
		movf cs8420reg17,w
		movwf temp2
		goto wr8420reg
		
wr8420reg	;write  data into cs8420 control register
		;on entry temp0=address, temp1=map and temp2=data

		bcf portA,0		;cs8420 chip select = 0
		;call shiftout		;send address first
;*********************************
		goto shiftout
;********************************

r1		clrf stage
		bsf stage,1
		movf temp1,w
		movwf temp0
		;call shiftout		;send map second
		;****************
		goto shiftout
		;*************

r2		clrf stage
		bsf stage,2
		movf temp2,w
		movwf temp0
		;call shiftout		;send data third
		;**************
		goto shiftout
		;**************

r3		clrf stage
		bsf stage,0
		bsf portA,0		;cs8420 chip select = 1
		
		btfss write,1
		goto reg2
		btfss write,2
		goto reg3
		btfss write,3
		goto reg4
		btfss write,4
		goto reg5
		btfss write,5
		goto reg6
		btfss write,6
		goto reg9
		btfss write,7
		goto reg17
		clrf write
		return

shiftout	;shift 8 bits in temp0 to cs8420

		bcf portA,3	;data out
		btfsc temp0,7	;msb first
		bsf portA,3
		bsf portA,2
		bcf portA,2

		bcf portA,3	;data out
		btfsc temp0,6	;msb first
		bsf portA,3
		bsf portA,2
		bcf portA,2
		
		bcf portA,3	;data out
		btfsc temp0,5	;msb first
		bsf portA,3
		bsf portA,2
		bcf portA,2

		bcf portA,3	;data out
		btfsc temp0,4	;msb first
		bsf portA,3
		bsf portA,2
		bcf portA,2

		bcf portA,3	;data out
		btfsc temp0,3	;msb first
		bsf portA,3
		bsf portA,2
		bcf portA,2

		bcf portA,3	;data out
		btfsc temp0,2	;msb first
		bsf portA,3
		bsf portA,2
		bcf portA,2

		bcf portA,3	;data out
		btfsc temp0,1	;msb first
		bsf portA,3
		bsf portA,2
		bcf portA,2

		bcf portA,3	;data out
		btfsc temp0,0	;msb first
		bsf portA,3
		bsf portA,2
		bcf portA,2

		btfsc stage,0
		goto r1
		btfsc stage,1
		goto r2
		btfsc stage,2
		goto r3
		;return
		END

