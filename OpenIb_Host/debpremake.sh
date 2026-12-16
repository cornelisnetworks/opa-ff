#!/bin/bash
make clobber clobber_stage clobber_release
make $TL_DIR/Fd/buildFeatureDefs || exit 1

# make sure detailed_topology.xlsx is in place for the build
(if [ "$OPA_FEATURE_SET" = "opa110a0" -o "$OPA_FEATURE_SET" = "opa11a21" ]; then OPA_FEATURE_SET=opa11;fi;cd $TL_DIR/IbaTools/opaxlattopology; make detailed_topology.xlsx) || exit 1

# make sure files from BaseFiles are in place
while read comp fn
do
	if ! echo $comp | grep FF > /dev/null
	then
		continue
	fi
	dir=$(dirname $fn)
	bn=$(basename $fn)
	(cd $TL_DIR/$dir;make $bn) || exit 1
done < $TL_DIR/Fd/BaseFiles

