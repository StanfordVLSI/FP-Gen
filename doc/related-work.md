TODO

TODO
- figure out what to do with "0notes" subdirectory

DONE
# 0summary.txt  KEEP
# 
# savedir/
# TODO.txt
# 
# ARCHIVE THESE
# 0todo.txt
# fpu-related-github.txt*
# fpu-related.txt*
# gittybot.txt*
# gittyprompt2a.txt
# gittyprompt2.txt
# gittysum1.txt*
# gittytable.json
# gittytable.txt
# opencores.txt
# related.txt
# TODO.txt

DONE
- NO GOOD: try again with fpnew, use the verilog-simplifier-thing maybe
- 0notes-fpgen I guess? maybe see 0notes/sum0.txt 
- see 0notes/sum0.txt
- top-level summary here in the README
- contact amaranth-fp, see who to credit
- clean up related/0notes, run through every file



==============================================================================
==============================================================================
==============================================================================
I searched the web (mostly github) for FOSH mul-add units and came up with a short list of reasonable alternatives, listed in the table below.

|:----------|:-----------------------------------------------------------------|
| FP-Gen    | <https://github.com/StanfordVLSI/FP-Gen>           |
| Amaranth  | <https://github.com/key2/amaranth-fp>              |
| Hardfloat | <https://www.jhauser.us/arithmetic/HardFloat.html> |
| Dawson    | <https://github.com/dawsonjon/fpu>                 |
| Burada    | <https://github.com/nishthaparashar/Floating-Point-ALU-in-Verilog> |

A sixth alternative,
[FPnew](https://github.com/openhwfoundation/cvfpu), seemed very promising, but 
I could not get the verilog to tapeout under Librelane, so could not really 
evaluate it. I hope to revisit this option later. Other alternatives were 
considered and rejected, see further below for details.



### SP32 MUL-ADD
```
  Who      Size  Latency,Speed  Mul    IEEE nlines license    generator
  -------- ----  -------------  ------ ---- ------ ------- ---------------
  FP-Gen    105    7 x 80MHz    Custom   y  20,000   BSD3    Perl/Genesis2
  Amaranth   88   11 x 37MHz    Custom   ~   3,700   BSD2   Python/Amaranth
  Hardfloat  50    1 x 40MHz    Star     y   1,400  UC/BSD   SV parameters
  Dawson     44    N x 40MHz    Custom   y     500    MIT   None (sp32 only)
  Burada     43    1 x 40MHz    Star     n     342  burada  None (sp32 only)
```

### BF16 MUL-ADD
  Who      Size  Latency,Speed  Mul    IEEE nlines license    generator
  -------- ----  -------------  ------ ---- ------ ------- ---------------
  FP-Gen7    57    7 x 80MHz    Custom   y  14,000   BSD3    Perl/Genesis2
  Amaranth   35   11 x 40MHz    Custom   ~   3,100   BSD2   Python/Amaranth
  FP-Gen1    17    1 x 40MHz    Custom   y  10,000   BSD3    Perl/Genesis2
  Hardfloat  17    1 x 50MHz    Star     y   1,400  UC/BSD   SV parameters

Notes:
* Dawson uses iterative algorithm for multiply, latency varies according to operands

### Notes

FP-GEN is easy to install, produces the fastest and most complex designs.

Amaranth requires significant infrastructure, does not claim to be fully IEEE-compliant. Its cycle time is similar to that of hardfloat, while the latency is signifcantly worse (11 vs. 1).

Hardfloat is simple and elegant with excellent latency. Being unpipelined, its throughput is just half that of FP-Gen.

Dawson is an extremely simple iterative design with unpredictable latency that changes according to the specific operands being multiplied. It appears to handle ony single-precision 32-bit values.

Burada is even simpler and faster, with unpipelined 40MHz performance. Like Dawson, it is specific to 32-bit single-precision values only.

FP-New seemed extremely promising, but I could not get it to tapeout under Librelane because of its use of packages.

### Other options

Here are some other options that I looked at, but gave up on evaluating for various reasons.

- **FPNew** - could not push it through Librelane tapeout

- **Hanley** - too many errors during Librelane/Yosys synthesis

- ** mfkiwl** - "work in progress" with no updates since 2021

- ** Flopoco** - similar to Amaranth-FP above, but VHDL instead of Verilog, and also I could not figure out any easy way to build just an FP mul-add unit

- **zkf** - uses own FP format and "not all states are mappable [to IEEE format]"

- **Berkeley-hardfloat** - same as jhauser hardfloat above except wrapped in several hundred megabytes of Scala/Chisel infrastructure

|:---------|:--------------------------------------------------------------------|
| FPNew    | <https://github.com/openhwfoundation/cvfpu>                         |
| Hanley   | <https://github.com/danshanley/FPU>                                 |
| mfkiwl   | <https://github.com/mfkiwl/Bfloat16-Floating-Point-Arithmetic-Unit> |
| Flopoco  | <https://gitlab.com/flopoco/flopoco.git>                            |
| zkf      | <https://github.com/Zubax/zkf>                                      |
| Berkeley-hardfloat | <https://github.com/ucb-bar/berkeley-hardfloat>           |

