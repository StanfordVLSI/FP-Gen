# Related Work

I searched the web for FOSH mul-add units and came up
with a short list of reasonable alternatives:

<p/>
| Project   | Link                                                               |
| :-------- | :----------------------------------------------------------------- |
| FP-Gen    | <https://github.com/StanfordVLSI/FP-Gen>                           |
| Amaranth  | <https://github.com/key2/amaranth-fp>                              |
| Hardfloat | <https://www.jhauser.us/arithmetic/HardFloat.html>                 |
| Dawson    | <https://github.com/dawsonjon/fpu>                                 |
| Burada    | <https://github.com/nishthaparashar/Floating-Point-ALU-in-Verilog> |

A sixth alternative,
[FPnew](https://github.com/openhwfoundation/cvfpu), seemed very promising, but 
I could not get the verilog to tapeout under Librelane, so could not really 
evaluate it. I hope to revisit this option later. Other alternatives were 
considered and rejected, see further below for details.

## Comparison

Where possible, I tried to push each process through Librelane using
its default Skywater-130 process.

I tried to make two variants of each
mul-add unit, a single-precision 32-bit version and a 16-bit bfloat version.

### SP32 MUL-ADD
```
  Who       Size  Latency,Speed  Mul     IEEE  nlines   license     generator
  --------  ----  -------------  ------  ----  ------   -------   ---------------
  FP-Gen     105    7 x 80MHz    Custom    y   20,000    BSD-3     Perl/Genesis2
  Amaranth    88   11 x 37MHz    Custom    ~    3,700    BSD-2    Python/Amaranth
  Hardfloat   50    1 x 40MHz    Star      y    1,400    BSD-UC    SV parameters
  Dawson      44    N x 40MHz    Custom    y      500    MIT      None (sp32 only)
  Burada      43    1 x 40MHz    Star      n      342 (c)burada   None (sp32 only)

  *  Sizes are in 1000's of square microns
  * "Star" means the multiplier uses a verilog "star" operator, so
     the base multiplier is whatever gets supplied by synthesis tools.
  *  Dawson uses an iterative algorithm for multiplication, so latency
     varies according to specific operands
```

### BF16 MUL-ADD
```
  Who        Size  Latency,Speed  Mul    IEEE  nlines  license     generator
  --------   ----  -------------  ------ ----  ------  -------   --------------
  FP-Gen7     57     7 x 80MHz    Custom   y   14,000   BSD-3     Perl/Genesis2
  Amaranth    35    11 x 40MHz    Custom   ~    3,100   BSD-2    Python/Amaranth
  FP-Gen1     17     1 x 40MHz    Custom   y   10,000   BSD-3     Perl/Genesis2
  Hardfloat   17     1 x 50MHz    Star     y    1,400   BSD-UC    SV parameters
```

## Notes

`FP-Gen` is easy to install, produces the fastest, largest, and most complex designs.

`Hardfloat` is simple and elegant with excellent latency. Being
unpipelined, its throughput is just half that of FP-Gen.

`Amaranth` requires significant infrastructure, does not claim to be
fully IEEE-compliant.  Its cycle time is similar to that of hardfloat,
while the latency is signifcantly worse (11 vs. 1).

`Dawson` is an extremely simple iterative design with unpredictable
latency that changes according to the specific operands being
multiplied. It appears to handle ony single-precision 32-bit values.

`Burada` is even simpler and faster, with unpipelined 40MHz performance.
Like Dawson, it is specific to 32-bit single-precision values only.

`FP-New` seemed extremely promising, but I could not get it to tapeout
under Librelane because of its use of packages.

## Other Projects

Here are some other options that I looked at, but gave up on evaluating for various reasons.

<p/>
| Project  | Link                                                                |
|:---------|:--------------------------------------------------------------------|
| FPNew    | <https://github.com/openhwfoundation/cvfpu>                         |
| Hanley   | <https://github.com/danshanley/FPU>                                 |
| mfkiwl   | <https://github.com/mfkiwl/Bfloat16-Floating-Point-Arithmetic-Unit> |
| Flopoco  | <https://gitlab.com/flopoco/flopoco.git>                            |
| zkf      | <https://github.com/Zubax/zkf>                                      |
| Berk     | <https://github.com/ucb-bar/berkeley-hardfloat>                     |

- **FPNew** - could not push it through Librelane tapeout

- **Hanley** - too many errors during Librelane/Yosys synthesis

- **mfkiwl** - "work in progress" with no updates since 2021

- **Flopoco** - similar to Amaranth-FP above, but VHDL instead of Verilog, and also I could not figure out any easy way to build just an FP mul-add unit

- **zkf** - uses own FP format and "not all states are mappable [to IEEE format]"

- **Berkeley-hardfloat** - same as **jhauser** above, except wrapped in several hundred megabytes of Scala/Chisel infrastructure

<p/>

