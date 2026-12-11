# Related Work

I searched the web for FOSH mul-add units and came up
with a short list of reasonable alternatives:

- [FP-Gen](https://github.com/StanfordVLSI/FP-Gen) -
easy to install, produces the fastest, largest, and most complex designs.

- [Hardfloat](https://www.jhauser.us/arithmetic/HardFloat.html) -
simple, elegant and extremely low latency. Being
unpipelined, though, its throughput is half that of FP-Gen (40MHZ vs. 80).

- [Amaranth](https://github.com/key2/amaranth-fp)
requires significant infrastructure, does not claim to be
fully IEEE-compliant.  Its cycle time is similar to that of hardfloat,
while the latency is signifcantly worse (11 vs. 1).

- [Dawson](https://github.com/dawsonjon/fpu)
is an extremely simple iterative design with unpredictable
latency that changes according to the specific operands being
multiplied. It appears to handle ony single-precision 32-bit values.

- [Burada](https://github.com/nishthaparashar/Floating-Point-ALU-in-Verilog)
is even simpler and faster, with unpipelined 40MHz performance.
Like Dawson, it is specific to 32-bit single-precision values only.

A further alternative,
[FPnew](https://github.com/openhwfoundation/cvfpu), seemed very promising,
but because the verilog uses packages I could not get it to tapeout under
Librelane, so could not really evaluate it. I hope to revisit this option later.
This and other alternatives were considered and rejected, see further below for details.

Where possible, I tried to push each process through Librelane using
its default Skywater-130 process. I tried to make two variants of each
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

## Other Projects

Here are some other options that I looked at, but gave up on evaluating for various reasons.

- **[FPNew](https://github.com/openhwfoundation/cvfpu)** -
  could not push it through Librelane tapeout b/c of packages, may try again later using e.g. `sv2v`.

- **[Hanley](https://github.com/danshanley/FPU)** - 
  too many errors during Librelane/Yosys synthesis.

- **[mfkiwl](https://github.com/mfkiwl/Bfloat16-Floating-Point-Arithmetic-Unit)** - 
  "work in progress" with no updates since 2021.

- **[Flopoco](https://gitlab.com/flopoco/flopoco.git)** -
  uses same insfrastructure as Amaranth-FP above, but VHDL instead of Verilog,
  and also not obvious how to build a mul-add unit.

- **[zkf](https://github.com/Zubax/zkf)** -
  uses own FP format and "not all states are mappable [to IEEE format]."

- **[Berkeley-hardfloat](https://github.com/ucb-bar/berkeley-hardfloat)** -
  same as **jhauser-hardfloat** above,
  except wrapped in several hundred megabytes of Scala/Chisel infrastructure.

