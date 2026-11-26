;********************************************************************************************************************
;********************************************************************************************************************
;SPI,SPI,SPI,SPI,SPI,SPI,SPI,SPI,SPI,SPI,SPI,SPI,SPI,SPI,SPI,SPI,SPI,SPI,SPI,SPI,SPI,SPI,SPI,SPI,SPI,SPI,SPI,SPI,SPI
;********************************************************************************************************************
;********************************************************************************************************************

;-----------------------------------------------------------------------------
;       BYTE-WRITE, write MAP byte and one DATA byte to 8420 via SSP
;-----------------------------------------------------------------------------
;       Input   :       MAP	    	= destination address
;			DATAO		= data to be written
;       Output  :       Data written to SSP
;-----------------------------------------------------------------------------
WR_CH
		btfss	CH_sel,0
		goto	WR_CH1
		btfsc	CH_sel,0
		goto	WR_CH2
		return
WR_CH1
		bcf	CS_8420_CH1 
		movlw	B'00100000'	; address + write bit	
		movwf 	SSPBUF
		call	SSP_RDY_WAIT
		movf	MAP,w		; MAP destination address
		movwf 	SSPBUF
		call	SSP_RDY_WAIT
		movf	DATAO,w		; MAP destination address
		movwf 	SSPBUF
		call	SSP_RDY_WAIT
		bsf	CS_8420_CH1
		return

WR_CH2

		bcf	CS_8420_CH2
		movlw	B'00100000'	; address + write bit	
		movwf 	SSPBUF
		call	SSP_RDY_WAIT
		movf	MAP,w		; MAP destination address
		movwf 	SSPBUF
		call	SSP_RDY_WAIT
		movf	DATAO,w		; MAP destination address
		movwf 	SSPBUF
		call	SSP_RDY_WAIT
		bsf	CS_8420_CH2
		return
;-----------------------------------------------------------------------------
;       BYTE-READ, write MAP byte and read one DATA byte from 8420 via SSP
;-----------------------------------------------------------------------------
;       Input   :       MAP	    	= destination address
;       Output  :       DATAI		= input data
;-----------------------------------------------------------------------------
RD_CH
		btfss	CH_sel,0
		goto	RD_CH1
		btfsc	CH_sel,0
		goto	RD_CH2
		return
RD_CH1
		bcf	CS_8420_CH1
		movlw	B'00100000'	; address + write bit	
		movwf 	SSPBUF
		call	SSP_RDY_WAIT
		movf	MAP,w		; MAP destination address
		movwf 	SSPBUF
		call	SSP_RDY_WAIT
		bsf	CS_8420_CH1
		movlw	B'00100001'	; address + read bit	
		bcf	CS_8420_CH1
		movwf 	SSPBUF
		call	SSP_RDY_WAIT
		movlw	0x00		; dummy byte
		movwf 	SSPBUF
		call	SSP_RDY_WAIT
		movf	SSPBUF,w
		movwf	DATAI
		bsf	CS_8420_CH1
		return
RD_CH2

		bcf	CS_8420_CH2
		movlw	B'00100000'	; address + write bit	
		movwf 	SSPBUF
		call	SSP_RDY_WAIT
		movf	MAP,w		; MAP destination address
		movwf 	SSPBUF
		call	SSP_RDY_WAIT
		bsf	CS_8420_CH2
		movlw	B'00100001'	; address + read bit	
		bcf	CS_8420_CH2
		movwf 	SSPBUF
		call	SSP_RDY_WAIT
		movlw	0x00		; dummy byte
		movwf 	SSPBUF
		call	SSP_RDY_WAIT
		movf	SSPBUF,w
		movwf	DATAI
		bsf	CS_8420_CH2
		return
;-----------------------------------------------------------------------------
;       WAIT FOR SSP BUFFER READY
;-----------------------------------------------------------------------------
SSP_RDY_WAIT	bsf	STATUS,5	; wait for READY
ssp_st_lp	clrwdt
		btfss 	SSPSTAT,BF
		goto 	ssp_st_lp
		bcf	STATUS,5
		return

;-----------------------------------------------------------------------------
;       DELAY, Provide a 1.54mS delay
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



;********************************************************************************************************************
;********************************************************************************************************************
;I2C,I2C,I2C,I2C,I2C,I2C,I2C,I2C,I2C,I2C,I2C,I2C,I2C,I2C,I2C,I2C,I2C,I2C,I2C,I2C,I2C,I2C,I2C,I2C,I2C,I2C,I2C,I2C,I2C
;********************************************************************************************************************
;********************************************************************************************************************

#ifdef	ML6431_EXIST

;*****************************************************************************
;                     I2C PORT Assignments
;******** BIT_BUF Bits ********************************************************
#define 	I2C_PORT	PORTB		
#define 	I2C_MASK	B'00111111'	; need for clear I2C pins
#define 	I2C_TRIS_SDA	TRISB,7
#define 	I2C_TRIS_SCL	TRISB,6

;*****************************************************************************
;                     Bit Assignments
;******** BIT_BUF Bits ********************************************************
DI      	EQU     7               ; BIT_BUF input
DO      	EQU     6               ; BIT_BUF output

;*****************************************************************************
;       BYTE-WRITE, write one byte to I2C (Master Mode) without ack.
;-----------------------------------------------------------------------------
;       Input   :       DEV_ADDR	= device address (1010xxx0)
;			DATAO		= data to be written
;       Output  :       Data written to I2C device
;*****************************************************************************
WRBYTE
		movlw	I2C_MASK	; due to read-modify-write operation of BCF and BSF on the same port
		ANDWF	I2C_PORT,f	; we need reset every time SDA and SCL before I2C protocol use. So we using AND  but not BCF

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
;       Single bit receive from I2C to PIC
;-----------------------------------------------------------------------------
;       Input   :       None
;       Output  :       Data bit received
;-----------------------------------------------------------------------------
BITIN
    		bsf STATUS,RP0
    		bsf     I2C_TRIS_SDA       ; Set SDA for input
    		bcf STATUS,RP0
    		bcf     BIT_BUF,DI
    		bsf STATUS,RP0
    		bsf     I2C_TRIS_SCL       ; Clock high
    		movlw   1
    		bcf STATUS,RP0
    		btfsc   I2C_SCL       ; Skip if SCL  is high
    		goto    BIT1
    		bcf STATUS,RP0
    		btfss   ERR_1      ; Remain as first error encountered
    		movwf   ERCODE          ; Save error code
    		bsf     ERR_1      ; Set error flag
BIT1
    		bcf STATUS,RP0
    		btfss   I2C_SDA       ; Read SDA pin, for ACK low
    		goto    ACKOK
    		bcf STATUS,RP0
    		bsf     BIT_BUF,DI       ; DI = 1
ACKOK
    		bsf STATUS,RP0
    		nop                     ; Delay
    		bcf     I2C_TRIS_SCL       ; Return SCL to low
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
    		bsf     I2C_TRIS_SDA          ; Output bit 0
    		movlw   2
    		bcf STATUS,RP0
    		btfsc   I2C_SDA          ; Check for error code 2
    		goto    CLK1
    		btfss   ERR_1      ; Remain as first error encountered
    		movwf   ERCODE          ; Save error code
    		bsf     ERR_1      ; Set error flag
    		goto    CLK1            ; SDA locked low by device
;
BIT0
    		bsf STATUS,RP0
    		bcf     I2C_TRIS_SDA       ; Output bit 0
    		nop                      ; Delay
    		nop
    		nop
CLK1
    		bsf STATUS,RP0
    		bsf     I2C_TRIS_SCL
    		movlw   1               ; Error code 1
    		bcf STATUS,RP0
    		btfsc   I2C_SCL       ; SCL locked low?
    		goto    BIT2            ; No.
    		bcf STATUS,RP0
    		btfss   ERR_1      ; Yes.
    		movwf   ERCODE          ; Save error code
    		bsf     ERR_1      ; Set error flag
BIT2
    		nop
    		nop
    		bsf STATUS,RP0
    		bcf     I2C_TRIS_SCL          ; Return SCL to low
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
    		bsf 	STATUS,RP0
    		bsf     I2C_TRIS_SDA       ; Make sure SDA is high
    		bsf     I2C_TRIS_SCL       ; Set clock high
    		movlw   1               ; Ready error status code 1
    		bcf 	STATUS,RP0
    		btfss   I2C_SCL       ; Locked?
    		call    ERR             ; SCL locked low by device, flag error
    		bsf 	STATUS,RP0
    		bcf     I2C_TRIS_SDA       ; SDA goes low during SCL high
    		nop                     ; Timing adjustment, 1.5uS @2MHz
    		nop
    		nop
    		bcf     I2C_TRIS_SCL       ; Start clock train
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
    		bsf 	STATUS,RP0
    		bcf     I2C_TRIS_SDA       ; Return SDA to low
    		bsf     I2C_TRIS_SCL       ; Set SCL high
    		nop
    		nop
    		nop
    		movlw   1               ; Ready error code 1
    		bcf 	STATUS,RP0
    		btfss   I2C_SCL       ; High?
    		call    ERR             ; No, SCL locked low by device
    		bsf 	STATUS,RP0
    		bsf     I2C_TRIS_SDA       ; SDA goes from low to high during SCL high
    		movlw   4               ; Ready error code 4
    		btfss   I2C_TRIS_SDA       ; High?
    		call    ERR             ; No, SDA bus not release for STOP
    		bcf 	STATUS,RP0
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
    		bcf 	STATUS,RP0
    		btfss   ERR_1      ; Keep first error reported
    		movwf   ERCODE          ; Save error code
    		bsf     ERR_1      ; Set error flag
    		retlw   0

#endif
