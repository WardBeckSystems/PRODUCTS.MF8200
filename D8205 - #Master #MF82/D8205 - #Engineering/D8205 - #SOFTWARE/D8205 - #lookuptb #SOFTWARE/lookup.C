#include <math.h>
#include <stdio.h>

main()
{ int i; double temp, max,min, u_max, u_min;

printf("// This is D8205  VOLUME look up table \n");
printf("// for converting  8bit code to multiplier coeff.\n");
printf("// \n");
printf("// V = 10 powered by ((-(255-X)/20)*(90/256)) \n");
printf("// Where  V=VOLUME coeff.; 90=dB range; 256=number of code positions\n\n");

//    temp=0.0; i=0;
//    printf("%.20le  //%23.20lf\ti=%d \n",temp,temp,i);

    max=12; u_max=powl(10.0,max/20.0);

for(i=0;i<256;i++)
 {
    temp=(u_max/256.0)* ((double)(i));
    printf("%.20le  //%23.20lf\ti=%d \n",temp,temp,i);
 }

/*
printf("// This is D8205  VOLUME look up table \n");
printf("// for converting  8bit code to multiplier coeff.\n");
printf("// \n");
printf("// V = 10 powered by ((-(255-X)/20)*(90/256)) \n");
printf("// Where  V=VOLUME coeff.; 90=dB range; 256=number of code positions\n\n");

    temp=0.0; i=0;
    printf("%.20le  //%23.20lf\ti=%d \n",temp,temp,i);
for(i=1;i<256;i++)
 {
    temp=powl(10.0,-(double)(255-i)*90.0/20.0/256.0);
    printf("%.20le  //%23.20lf\ti=%d \n",temp,temp,i);
 }
*/
printf("\n");
printf("\n");
printf("// This is D8205  TRIM look up table \n");
printf("// for converting  8bit code to multiplier coeff.\n");
printf("// \n");
printf("// V = 10 powered by ((X/20)*(15/128)) \n");
printf("// Where  V=TRIM coeff.; 15=dB range; 128=number of code positions\n\n");

for(i=-128;i<128;i++)
 {
    temp=powl(10.0,( double)i*15.0/20.0/128.0);
    printf("%.20le  //%23.20lf\ti=%d\ti=%d\n",temp,temp,i+128,i);
 }


}
