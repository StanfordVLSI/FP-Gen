#!/bin/bash

NOTES='
build_fma FP16 0 BEFORE
  FpFormat    = fpnew_pkg::FP16
  NumPipeRegs = 0,
  PipeConfig  = fpnew_pkg::BEFORE

build_fma FP16 3 INSIDE
  FpFormat    = fpnew_pkg::FP16
  NumPipeRegs = 3,
  PipeConfig  = fpnew_pkg::INSIDE

build_fma FP32 0
build_fma FP32 3
'

output_filename="top_fma_$1_$2_$3.sv"
if test -e $output_filename; then
    echo "ERROR This would overwrite existing file '$output_filename'"
    exit 13
else
    echo "Sending output to '$output_filename'"
fi
format="  parameter fpnew_pkg::fp_format_e   FpFormat    = fpnew_pkg::$1,   // build_fma"
p_regs="  parameter int unsigned             NumPipeRegs = $2,                 // build_fma"
p_conf="  parameter fpnew_pkg::pipe_config_t PipeConfig  = fpnew_pkg::$3, // build_fma"

cat cvfpu/src/fpnew_fma.sv | sed "
  s|module fpnew_fma|module top_fma_$1_$2_$3|;
  s|.*parameter ....*FpFormat.*|$format|;
  s|.*parameter .*NumPipeRegs.*|$p_regs|;
  s|.*parameter ..*PipeConfig.*|$p_conf|;
" > "$output_filename"

set -x
diff cvfpu/src/fpnew_fma.sv "$output_filename"

exit



##############################################################################
# TRASH/OLD
# 
# # cat cvfpu/src/fpnew_fma.sv | awk '
# #   /parameter .*FpFormat/    { print }
# #   /parameter .*NumPipeRegs/ { print }
# #   /parameter .*PipeConfig/  { print }
# # '; exit
# 
# # cat cvfpu/src/fpnew_fma.sv | awk '
# #   /parameter .*FpFormat/    { print "'"$format"'" ; next }
# #   /parameter .*NumPipeRegs/ { print "'"$p_regs"'" ; next }
# #   /parameter .*PipeConfig/  { print "'"$p_conf"'" ; next }
# #   { print }
# # '
# set -x
# cat cvfpu/src/fpnew_fma.sv | while read line; do
#     if   egrep 'parameter .*FpFormat'    <<< "$line"; then echo "$format"
#     elif egrep 'parameter .*NumPipeRegs' <<< "$line"; then echo "$p_regs"
#     elif egrep 'parameter .*PipeConfig'  <<< "$line"; then echo "$p_conf"
#     else echo "$line";
#     fi
# done
