//******************************************************************/
//                      DETECTORS
//******************************************************************/
.GLOBAL peak_ovfl;
.GLOBAL vol_detector;
.GLOBAL peak_detector;
.GLOBAL init_detectors;

.SEGMENT/PM     seg_pmdf;        /* Declare variables in 48 bit data memory */
.VAR vd_thrsh;
.VAR vd_normlz;
.VAR vd_sum[2];
.VAR phs_sum[2];

.ENDSEG;

.SEGMENT/DM     seg_dmda;        /* Declare variables in data memory */

//#define VD_TESTMODE
#define VD_N                1000
#define VD_DAC_MAX          0x7fffffff
#define VD_THRSH            0.1
#define VD_PWVOLT_COEF      0.707106781

.VAR vd_cnt;
.VAR vd_test_tooth;


//#define PHS_TESTMODE
#define PHS_1_M              0.05
#define PHS_M                20
#define PHS_N                10

//#define PHS_1_M              0.005
//#define PHS_M                200
//#define PHS_N                50

#define PHS_PEAK_THRSH       0x7fffffff
#define PHS_PHASE_IN_THRSH   0.01
#define PHS_PHASE_LOCK_THRSH 0.6
#define PHS_DAC_MAX          0x7fffffff

.VAR phs_cor;
.VAR phs_cnt1;
.VAR phs_cnt2;
.VAR phs_test_tooth;

#define PEAK_CNT_VALUE 0x24f
.VAR peak_cnt;
.VAR peak_ovfl;

.ENDSEG;

.SEGMENT/PM     seg_pmco;        /* Programm Segment */
//-----------------------------------------------------------------------
init_detectors:
            // calculate trsh
            f7=1.0; r12=VD_N; f12=float r12;
            call _float_divide;    // f7/f12=f7 (f0-altered)
            pm(vd_normlz)=f7;      // normalizer

            r7=VD_DAC_MAX; f7=float r7;  // full scale
            f12=VD_THRSH;          // threshold
            f7=f7*f12;
            f12=VD_PWVOLT_COEF;          // coef for volt to power conver
            f7=f7*f12;
            pm(vd_thrsh)=f7;
            r0=VD_N; dm(vd_cnt)=r0; // preset cnt for vol_detector

            r0=PHS_N; dm(phs_cnt1)=r0; // preset cnt1 for phs_detector
            r0=PHS_M; dm(phs_cnt2)=r0; // preset cnt2 for phs_detector

            r0=PEAK_CNT_VALUE; dm(peak_cnt)=r0; //preset cnt for peak_detector
            RTS;

//-----------------------------------------------------------------------
vol_detector:
            r0=dm(vol_peak_flag); r0=pass r0; if eq RTS;

            f0=pm(vd_sum); f2=pm(AUD_fx_buf); f2=abs f2;
            f0=f0+f2; pm(vd_sum)=f0;    // f0 - sum1
            f1=pm(vd_sum+1); f3=pm(AUD_fx_buf+1); f3=abs f3;
            f1=f1+f3; pm(vd_sum+1)=f1;  // f1 - sum2
#ifdef VD_TESTMODE
            f15=pm(vd_normlz); f15=f0*f15; r15= fix f15;
            r15=LSHIFT r15 by -8; dm(AUD_tx_buf)=r15;
#endif
            r2=dm(vd_cnt); // decrement cnt1 and compare to ZERO
            r2=pass r2;
            if ne RTS (DB);
            r2=r2-1; dm(vd_cnt)=r2;

            r10=VD_N; dm(vd_cnt)=r10;  // preset cnt

            f5=pm(vd_normlz); f0=f0*f5; f1=f1*f5;
            f4=pm(vd_thrsh);               // f4 - thrsh
#ifdef VD_TESTMODE
            r15=VD_DAC_MAX; f15=float r15;  f14=VD_PWVOLT_COEF;
            f15=f15*f14; r15=fix f15;
            r15=LSHIFT r15 by -8; dm(AUD_tx_buf)=r15;
#endif
            f5=0.; dm(vd_sum)=r5; dm(vd_sum+1)=r5;
            r6=r6-r6;
            comp(f0,f4); if GT r6=r6+1;
            comp(f1,f4); if GT r6=r6+1;
            r6=pass r6;
            if ne jump vd_led_on;
            RTS (DB);
            r1=0; dm(proc_LED_on)=r1;
vd_led_on:
            RTS (DB);
            r1=1; dm(proc_LED_on)=r1;

//-----------------------------------------------------------------------
phase_detector:
            r0=dm(vol_peak_flag);
            r0=pass r0;
            if eq RTS;

            f0=pm(phs_sum); f2=pm(AUD_fx_buf);
            f0=f0+f2; pm(phs_sum)=f0;    // f0 - sum1
            f1=dm(phs_sum+1); f3=pm(AUD_fx_buf+1);
            f1=f1+f3; pm(phs_sum+1)=f1;  // f1 - sum2
#ifdef PHS_TESTMODE
            r15=dm(phs_test_tooth); dm(AUD_tx_buf)=r15;
#endif
            r2=dm(phs_cnt1); // decrement cnt1 and compare to ZERO
            r2=pass r2;
            if ne RTS (DB);
            r2=r2-1; dm(phs_cnt1)=r2;

            r10=PHS_N; dm(phs_cnt1)=r10;  // preset cnt1
            f10=float r10;              // f10 - N
            f11=PHS_PHASE_IN_THRSH;
            r12=PHS_PEAK_THRSH; f12=float r12;
            f4=f11*f12; f4=f4*f10;      // f4 - thrsh
            f5=0.; dm(phs_sum)=r5; dm(phs_sum+1)=r5;
            r5=r5-r5;  r6=r6-r6;
            comp(f0,f4); if GT r5=r5+1;
            f4=-f4;
            comp(f1,f4); if LT r6=r6+1;
            r5=r5 xor r6;
            r6=dm(phs_cor); r5=r6+r5;
            dm(phs_cor)=r5;                 // r5 - cor

#ifdef PHS_TESTMODE
            f0=PHS_1_M; f1=float r5; f1=f0*f1;
            r0=PHS_DAC_MAX; f0=float r0; f1=f0*f1; r1=fix f1;
            r1=LSHIFT r1 by -8; dm(AUD_tx_buf)=r1; dm(phs_test_tooth)=r1;
#endif
            r2=dm(phs_cnt2); // decrement cnt2 and compare to ZERO
            r2=pass r2;
            if ne RTS (DB);
            r2=r2-1; dm(phs_cnt2)=r2;

            r10=PHS_M; dm(phs_cnt2)=r10;  // preset cnt2
            f10=float r10;              // f10 - M
            f12=PHS_PHASE_LOCK_THRSH;
            f4=f12*f10; r4=fix f4;      // r4 - thrsh
#ifdef PHS_TESTMODE
            r0=PHS_DAC_MAX;
            r0=LSHIFT r0 by -8; dm(AUD_tx_buf)=r0; dm(phs_test_tooth)=r0;
#endif
            r6=r6-r6; dm(phs_cor)=r6;
            comp(r5,r4); if GT r6=r6+1;
            r6=pass r6;
            if ne jump phs_led_on;
            RTS (DB);
            r1=0; dm(proc_LED_on)=r1;
phs_led_on:
            RTS (DB);
            r1=1; dm(proc_LED_on)=r1;
/*
#define PEAK_THREASH 32767
#define PHASE_IN_THREASH 0.01
#define PHASE_LOCK_THREASH 0.6
#define DAC_MAX 0x7fff

static int M=200, N=50, cor, cnt1, cnt2;
static int rx_buf[2],tx_buf[2];
static float sum[2];

     // InPhase detector
     cnt1++;
     sum[0]+=(float)rx_buf[0]; sum[1]+=(float)rx_buf[1];
     if(cnt1>=N)      // number of samples to sum for LP filtration
      {  float thrs;
         cnt1=0;
         thrs=PHASE_IN_THREASH*PEAK_THREASH*N;
         cor +=( ((sum[0]>thrs) ? 1 : 0)  ^ ((sum[1]>thrs) ? 1 : 0) );
//       tx_buf[0]=cor*DAC_MAX/M; // this is for view TOOTH on output
         sum[0]=sum[1]=0.0;
         cnt2++;
         if(cnt2>=M) // number of integrating points (TOOTH PULSE)
           { cnt1=cnt2=0;
//           tx_buf[0]=DAC_MAX;   // this is for view TOOTH on output
             if (cor>((int)(PHASE_LOCK_THREASH*M)))
                { set_flag(SET_FLAG1, SET_FLAG); }
             else
                { set_flag(SET_FLAG1, CLR_FLAG); }
             cor=0;
           }
      }
*/

//-----------------------------------------------------------------------
peak_detector:
            r0=dm(vol_peak_flag);
            r0=pass r0;
            if ne RTS;

            r1=dm(proc_LED_on); r1=pass r1; // test if peak LED is on already
            if NE jump vpd_gn;

            r0=dm(peak_ovfl);     // test for signal ovfl
            r0=pass r0;
            if eq RTS;
vpd_strt:
            r1=1; dm(proc_LED_on)=r1;    // set PROC LED on
            RTS (DB);
            r1=PEAK_CNT_VALUE;           // preset cnt
            dm(peak_cnt)=r1;
vpd_gn:
            r0=dm(peak_cnt);             // decrement cnt
            r0=pass r0;
            if ne RTS (DB);
            r0=r0-1; dm(peak_cnt)=r0;

            RTS (DB);
            r1=0; dm(proc_LED_on)=r1;    // set PROC LED off
.ENDSEG;

