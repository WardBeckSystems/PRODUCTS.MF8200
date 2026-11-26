# ACCEL PCB V15.00.50 Auto-Generated DO File
# Tue Feb 08 17:11:03 2000
#
bestsave on $\best.w
status_file $\progress.sts
#
unit mil
#
grid wire 25.000000 
grid via 25.000000 
#
rule pcb (width 10.0)
#
bus diagonal
route 50
clean 4
route 50 16
clean 4
filter 5
route 100 16
clean 2
delete conflicts
#
write wire $\d8206TMP.w
spread 
miter
write wire $\d8206TMP.m
#
write session $\d8206TMP.ses
report status $\d8206TMP.sts
