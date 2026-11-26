.PRECISION=40;
.ROUND_NEAREST;

#define SER_AUDIO_SPORT1 // assign SPROT0 or SPORT1 to AUDIO codec
//#define SER_AUDIO_SPORT0 // assign SPROT0 or SPORT1 to AUDIO codec
#define SER_CNTRL_SPORT1 // assign SPROT0 or SPORT1 to CNTRL bus

#ifdef SER_AUDIO_SPORT0
#define AUD_STCTL       STCTL0
#define AUD_SRCTL       SRCTL0
#define AUD_TX          TX0
#define AUD_RX          RX0
#define AUD_TDIV        TDIV0
#define AUD_RDIV        RDIV0
#define AUD_MTCS        MTCS0
#define AUD_MRCS        MRCS0
#define AUD_MTCCS       MTCCS0
#define AUD_MRCCS       MRCCS0
#define AUD_SPTxI       SPT0I
#define AUD_SPRxI       SPR0I
#define AUD_DMA_IIxT    II2
#define AUD_DMA_IMxT    IM2
#define AUD_DMA_CxT     C2
#define AUD_DMA_CPxT    CP2
#define AUD_DMA_GPxT    GP2
#define AUD_DMA_DBxT    DB2
#define AUD_DMA_DAxT    DA2
#define AUD_DMA_IIxR    II0
#define AUD_DMA_IMxR    IM0
#define AUD_DMA_CxR     C0
#define AUD_DMA_CPxR    CP0
#define AUD_DMA_GPxR    GP0
#define AUD_DMA_DBxR    DB0
#define AUD_DMA_DAxR    DA0
#endif

#ifdef SER_AUDIO_SPORT1
#define AUD_STCTL       STCTL1
#define AUD_SRCTL       SRCTL1
#define AUD_TX          TX1
#define AUD_RX          RX1
#define AUD_TDIV        TDIV1
#define AUD_RDIV        RDIV1
#define AUD_MTCS        MTCS1
#define AUD_MRCS        MRCS1
#define AUD_MTCCS       MTCCS1
#define AUD_MRCCS       MRCCS1
#define AUD_SPTxI       SPT1I
#define AUD_SPRxI       SPR1I
#define AUD_DMA_IIxT    II3
#define AUD_DMA_IMxT    IM3
#define AUD_DMA_CxT     C3
#define AUD_DMA_CPxT    CP3
#define AUD_DMA_GPxT    GP3
#define AUD_DMA_DBxT    DB3
#define AUD_DMA_DAxT    DA3
#define AUD_DMA_IIxR    II1
#define AUD_DMA_IMxR    IM1
#define AUD_DMA_CxR     C1
#define AUD_DMA_CPxR    CP1
#define AUD_DMA_GPxR    GP1
#define AUD_DMA_DBxR    DB1
#define AUD_DMA_DAxR    DA1
#endif

#ifdef SER_CNTRL_SPORT0
#define CTRL_STCTL       STCTL0
#define CTRL_SRCTL       SRCTL0
#define CTRL_TX          TX0
#define CTRL_RX          RX0
#define CTRL_TDIV        TDIV0
#define CTRL_RDIV        RDIV0
#define CTRL_MTCS        MTCS0
#define CTRL_MRCS        MRCS0
#define CTRL_MTCCS       MTCCS0
#define CTRL_MRCCS       MRCCS0
#define CTRL_SPTxI       SPT0I
#define CTRL_SPRxI       SPR0I
#define CTRL_DMA_IIxT    II2
#define CTRL_DMA_IMxT    IM2
#define CTRL_DMA_CxT     C2
#define CTRL_DMA_CPxT    CP2
#define CTRL_DMA_GPxT    GP2
#define CTRL_DMA_DBxT    DB2
#define CTRL_DMA_DAxT    DA2
#define CTRL_DMA_IIxR    II0
#define CTRL_DMA_IMxR    IM0
#define CTRL_DMA_CxR     C0
#define CTRL_DMA_CPxR    CP0
#define CTRL_DMA_GPxR    GP0
#define CTRL_DMA_DBxR    DB0
#define CTRL_DMA_DAxR    DA0
#endif

#ifdef SER_CNTRL_SPORT1
#define CTRL_STCTL       STCTL1
#define CTRL_SRCTL       SRCTL1
#define CTRL_TX          TX1
#define CTRL_RX          RX1
#define CTRL_TDIV        TDIV1
#define CTRL_RDIV        RDIV1
#define CTRL_MTCS        MTCS1
#define CTRL_MRCS        MRCS1
#define CTRL_MTCCS       MTCCS1
#define CTRL_MRCCS       MRCCS1
#define CTRL_SPTxI       SPT1I
#define CTRL_SPRxI       SPR1I
#define CTRL_DMA_IIxT    II3
#define CTRL_DMA_IMxT    IM3
#define CTRL_DMA_CxT     C3
#define CTRL_DMA_CPxT    CP3
#define CTRL_DMA_GPxT    GP3
#define CTRL_DMA_DBxT    DB3
#define CTRL_DMA_DAxT    DA3
#define CTRL_DMA_IIxR    II1
#define CTRL_DMA_IMxR    IM1
#define CTRL_DMA_CxR     C1
#define CTRL_DMA_CPxR    CP1
#define CTRL_DMA_GPxR    GP1
#define CTRL_DMA_DBxR    DB1
#define CTRL_DMA_DAxR    DA1
#endif

#define CP_PCI 0x20000          /* Program-Controlled Interrupts bit */
#define CP_MAF 0x1ffff          /* Valid memory address field bits   */
#define II_OFFSET 8
#define IM_OFFSET 7
#define C_OFFSET  6
#define CP_OFFSET 5

#define CALC_MODE UUI

// mode_flags bits
#define FLG_IN_0      3
#define FLG_IN_1      2
#define FLG_IN_2      1
#define FLG_IN_3      0

.GLOBAL     start;
.GLOBAL     AUD_DMA_tx_buf;
.GLOBAL     AUD_DMA_rx_buf;
.GLOBAL     AUD_tx_buf;
.GLOBAL     AUD_rx_buf;
.GLOBAL     AUD_fx_buf;
.GLOBAL     vol_peak_flag;
.GLOBAL     aud_testtone_flag;
.GLOBAL     stereo_mono_flag;
.GLOBAL     sampl_gn;
.GLOBAL     lookup_tbl;
.GLOBAL     stop_transm_flag;
.GLOBAL     synhron_error_flag;
.GLOBAL     the20bit_flag;

.GLOBAL     proc_LED_on;
.GLOBAL     err_LED_on;

.SEGMENT/PM     seg_pmda;        /* Declare variables in progr memory */
.VAR AUD_fx_buf[2];
.ENDSEG;

.SEGMENT/DM     seg_dmda;        /* Declare variables in data memory */

.VAR AUD_DMA_tx_buf[2];
.VAR AUD_DMA_rx_buf[2];
.VAR AUD_tx_buf[2];
.VAR AUD_rx_buf[2];
.VAR AUD_rx_tcb[9] = 0, 0, 0, 0, 0, 0, 1, 1, 0;      /* receive tcb */
.VAR AUD_tx_tcb[9] = 0, 0, 0, 0, 0, 0, 2, 1, 0;      /* transmit tcb */

.VAR CTRL_tx_buf[2];
.VAR CTRL_rx_buf[2];
.VAR CTRL_rx_tcb[9] = 0, 0, 0, 0, 0, 0, 1, 1, 0;      /* receive tcb */
.VAR CTRL_tx_tcb[9] = 0, 0, 0, 0, 0, 0, 1, 1, 0;      /* transmit tcb */

.VAR lookup_tbl;

.VAR delay_cnt;
.VAR code1;
.VAR code2;
.VAR timeout;

// flags
.VAR sampl_gn;
.VAR vol_peak_flag;
.VAR aud_testtone_flag;
.VAR stereo_mono_flag;
.VAR stop_transm_flag;
.VAR synhron_error_flag;
.VAR the20bit_flag;

.VAR proc_LED_on;
.VAR err_LED_on;

.ENDSEG;

