![mul,fma,cma block diagrams](doc/multipliers2.png)

# FP-Gen Floating-Point-Unit Generator
FP-Gen is a floating-point multiply-adder generator and testbench.
It can build and verify pipelined multipliers and/or multiply-add units
of any given exponent/fraction sizes.
You can tapeout to GDS with a simple `"make tapeout"` command.

Also see this [user guide](doc/FPGen_user_guide.pdf) and also some
[background reading](doc/background.md).

And here is a discussion of competing and related FOSH mul-add projects:
[doc/related-work.txt](doc/related-work.md).

### QUICK DEMO I: RTL

The command below should very quickly produce a set
of verilog files `"genesis_{synth,verif}/*.v"` that implement a fast 16-bit 
bfloat [cascade multiply add unit (CMA)](doc/FPGen_user_guide.pdf) and testbench.

```
    source scripts/setup.sh  # Verify requirements and install Genesis if needed
    make clean gen           # Build the verilog
```

### QUICK DEMO II: Verification with VCS or Verilator

Default verification uses Verilator, a FOSS verilog simulator
[freely available online](https://www.veripool.org/verilator).
Once Verilator is installed, you can run the testbench and
verify your design by doing `"make clean run"`.

Or, if you have access to the Synopsys VCS verilog simulator and
would prefer to use that, you can use the `"SIMULATOR=VCS"` option.
VCS-based verification may require setting a `"SYNOPSYS"` environment variable,
see the *Environment* section below for more information.
```
    make clean run                # Option 1: Use default Verilator simulator
    make clean run SIMULATOR=VCS  # Option 2: Use Synopsys VCS simulator
```

### QUICK DEMO III: Tapeout

If you have [Docker](https://www.docker.com) installed in your system,
"`make tapeout`" will install librelane FOSS tools in a docker
container and use them to produce a GDS-II tape for the librelane
default process (skywater 130 maybe).

The process is definitely "quick" for a tapeout, historically, but it's still going to
take at least 10-20 minutes to build the default bfloat CMA configuration.
The final tape will be in a docker container in a directory called something
like `"my_designs/fpgen/runs/RUN*/final/"` --
you should be able to find it by doing `"docker ps"` etc.

Also see [doc/0notes-tapeout.md](doc/0notes-tapeout.md).

```
    make clean tapeout                # Option 1: Build the default pipelined bfloat CMA
    make clean tapeout SIMULATOR=VCS  # Option 2: Use Synopsys VCS simulator instead of Verilator default
```


## DETAILED INFO

### To run the generator:
```
  make clean gen|run|tapeout [ GENESIS_CFG_SCRIPT=SysCfgs/dp-fma.cfg ] [ SIMULATOR=VCS ]
```
#### Examples:
```
  # Build default mul-add unit, no verification [1]
  make clean gen              

  # Build and verify default mul-add unit
  export SIMULATOR=VERILATOR    # Use Verilator to verify the RTL testbench OR
  export SIMULATOR=VCS          # Use VCS to verify the RTL testbench
  make clean run                # Build and verify

  # Build and verify a 32-bit single-precision cascaded multiply-add unit
  make clean run GENESIS_CFG_SCRIPT=SysCfgs/sp-cma.cfg
```
_[1] The default configuration is a double-precision 7-cycle FMA (fused mul-add)
unit with 3-cycle pipelined Wallace-tree Booth-2 multiplier._

Also see [SysCfgs/README.md](SysCfgs/README.md).


<!--
XXX #### Explanation:
XXX 
XXX * `"gen|run"` just generate the design (gen) or generate and then also run a testbench (gen)
XXX * `"GENESIS_CFG_XML=SysCfgs/changefile.xml"` tells genesis to use the design configuration specified in `changefile.xml`
XXX * `"GENESIS_CFG_SCRIPT=SysCfgs/dp-fma.cfg"` -- an alternative way to load a script for setting configuration
XXX * Replace `SIM_ENGINE=synopsys` with `SIM_ENGINE=mentor` to use mentor simulation tools.
XXX * `"GENESIS_HIERARCHY=new.xml"` redirect the output xml file to file `new.xml` (important for the (unsupported) gui)
-->

### Environment:
You can do this to help prepare your environment:
```
    source scripts/setup.sh
```
Among other things, the script will check to see if you have
`"Genesis2"` and, if not, will attempt to install it locally for you.
`"Genesis2"` is based on Perl_5, so you need to have that installed
on your system---but a standard linux environment should already have it..

Along with `Genesis2`, the generator tool, you'll need at least one other CAD tool
in your path, a Verilog simulator. We currently support Synopsys `"VCS"` and a FOSS
alternative, `"Verilator."`

To check your environment, do "command -v" for the required tools,
and you should get a valid result, e.g.
```
    % command -v Genesis2
      /usr/local/bin/Genesis2

    % command -v vcs
      /cad/synopsys/vcs/Q-2020.03-SP2/bin/vcs

    % command -v verilator
      /usr/local/bin/verilator

    % perl --version
      This is perl 5, version 34... (does not have to be 34 maybe)
```
Without a VCS or Verilator simulator, you can still generate verilog, but you'll be on your own
for running the simulation test afterwards.

Also, for VCS, you'll need to locate the libraries that VCS uses for testing. Default locations are
```
  $SYNOPSYS/dw/sim_ver
  $SYNOPSYS/packages/gtech/src_ver
```
where SYNOPSYS=/hd/cad/synopsys/dc_shell/G-2012.06-SP5-1

If this is not where they exist on your system, you will need to locate them and then set the
SYNOPSYS environment/makefile variable appropriately when doing a `"make run"` verification.

E.g. on your system, suppose you find the designware libraries here:
```
  /mycaddir/synopsys/dc_shell/J-2014.09-SP3/dw/sim_ver
```
Then, instead of e.g.
```
   % make clean run GENESIS_CFG_SCRIPT=SysCfgs/dp-fma.cfg
```
you would do
```
   % make clean run GENESIS_CFG_SCRIPT=SysCfgs/dp-fma.cfg \
       SYNOPSYS=/mycaddir/synopsys/dc_shell/J-2014.09-SP3
```

#### Designware

The main build is supposed to be free of proprietary software i.e. <i>Synopsys Designware,</i> but apparently some of it snuck in.
So, rather than rewrite the existing RTL, I made some clean lookalike modules and put them in the local directory "rtl/dwsub".
```
    % (cd rtl/dwsub/; ls -1 *.v)
        DWSUB01_add.v
        DWSUB01_csa.v
        DWSUB_decode_en.v
        DWSUB_lzd.v
```
To use the original Designware version, specify parameter `"top_FPGen.WHICH_DW=DW"`
in your cfg file. By default, FP-Gen uses the Designware-free version i.e.
`"top_FPGen.WHICH_DW=DWSUB"`.

<!--
To use the clean version, specify parameter `"top_FPGen.WHICH_DW=DWSUB"` in your cfg file.
And/or you can specify it on the command line as shown below. Or, if you specify
`"SIMULATOR=VERILATOR"` during code generation, this will be set automatically.
Also, certain configurations set this parameter by default, e.g. `"SysCfgs/bf-cma.cfg"`.
```
    # Any one of these will suffice to compile Designware-free RTL
    make clean run GEN="-parameter top_FPGen.WHICH_DW=DWSUB"
    SIMULATOR=VERILATOR make clean run
    make clean gen GENESIS_CFG_SCRIPT=SysCfgs/bf-cma.cfg
```
-->

### Pre-Built Examples For Comparison

For comparison, the `"examples/"` subdirectory contains the results of a successful
`"make clean run"` building and verifying a double-precision FMA.
The example may not be up to date with the latest version, so it's always better to do
your own local `"make clean gen"` from scratch.
<!-- Verilog for the generated FMA is in the `"examples/genesis_verif"` directory and
standard-output from running the `"make"` command is in `"examples/make.log"`. -->
```
    examples/genesis_verif  # Verilog for the generated double-precision FMA
    examples/make.log       # stdout captured from a succeessful "make clean run"
```

## EXTRAS / DESIGN SPACE EXPLORATION

Notes on how our tools can help you do distributed design 
space exploration and plot the results can be found here:
[scripts/design-space-exploration.txt](scripts/design-space-exploration.txt)

## RELATED WORK

See [doc/related-work.txt](doc/related-work.md)
for a discussion of competing and related FOSH mul-add projects.
