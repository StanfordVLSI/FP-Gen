#!/bin/bash

HELP="
    DESCRIPTION
      Do 'make clean run' for EVERY pre-built config in \$configs
      (configs = '$configs')

    EXAMPLE
      $(basename $0) >& dotests.log &   # Launch the tests
      tail -f dotests.log           # monitor progress, ^C to end
      $(basename $0) -s dotests.log     # Summarize the results

"
[ "$1" == "--help" ] && echo "$HELP" && exit

function MAIN {
    # Run "make clean run <config>" function (below) on each config in $configs
    # Output goes to test/dotests-NNNN/make-<config>.log

    configs="DEFAULT null"  # Can do this to test defaults
    configs='bf-cma bf-fma bf-cma00 bf-fma00 cma dp-cma dp-fma sp-cma sp-fma'

    cd $(git rev-parse --show-toplevel)      # E.g. top=/nobackup/steveri/github/FP-Gen
    rand4=$(printf "%04d" $[SRANDOM%10000])  # Four-digit rand w leading zeroes
    dotests test/dotests-$rand4 $configs
}

# TODO find a better rand!!!
function dotests {
    # dotests <logdir> <config1> [<config2> ...]
    # - assumes we are in FP-Gen clone top-level dir
    # - for each config bf-cma,dp-fma... 
    # -- builds "dotests-NNNN/make-$config.log"

    # Sample values for <config>:
    #    null    => do not set GENESIS_CFG_SCRIPT
    #    DEFAULT => set c1=GENESIS_CFG_SCRIPT=DEFAULT 
    #    bf-cma  => set c1=GENESIS_CFG_SCRIPT=SysCfgs/bf-cma.cfg
    #    etc.

    logdir="$1"; shift
    test -e logdir && echo "ERROR log dir '$logdir' already exists; try again with different logdir"
    test -e logdir && exit 13
    mkdir -p $logdir
    for c0 in $*; do
        [ "$c0" == null ]      && c1= || c1=GENESIS_CFG_SCRIPT=SysCfgs/$c0.cfg
        [ "$c0" == "DEFAULT" ] && c1=GENESIS_CFG_SCRIPT=DEFAULT
        echo "LOG $logdir/make-$c0.log"
        echo "make clean run $c1 >& $logdir/make-$c0.log"
        echo "BEGIN $(date +%H%M)"
        make clean run $c1 >& $logdir/make-$c0.log
        egrep 'FOUND|IS DONE' $logdir/make-$c0.log
        echo "END   $(date +%H%M)"

        # Final one-line summary
        # "SUM dotests-9858/make-bf-cma00.log   40000: TESTBENCH IS DONE -- TEST PASS"
        result=$(grep 'TEST PASS.*' $logdir/make-$c0.log || echo "FAIL?")
        logtail=$(basename $logdir)
        logfile=$(printf "%-32s" $logtail/make-$c0.log)
        echo SUM "$logfile  " $result
        echo "============================================================================"
        echo ""
    done
}

# To summarize results can do e.g. "dotests.sh -s dotests.log"
if expr "$1" : "-" > /dev/null; then  # Matches -s, --sum, --summary, etc.
    echo egrep ^SUM $2
         egrep ^SUM $2
    exit
fi

#------------------------------------------------------------------------#
MAIN  # DO IT!
exit
#------------------------------------------------------------------------#
