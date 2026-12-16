#!/bin/bash
set -x

[ -z "${BUILDDIR}" ] && BUILDDIR="."
[ -z "${DESTDIR}" ] && DESTDIR="/"
[ -z "${LIBDIR}" ] && LIBDIR=/usr/lib
[ -z "${DSAP_LIBDIR}" ] && DSAP_LIBDIR="/usr/lib"

if [ ! -f "${BUILDDIR}/RELEASE_PATH" ]; then
    echo "Wrong BUILDDIR? No such file ${BUILDDIR}/RELEASE_PATH"
    exit 1
fi

source OpenIb_Host/ff_filegroups.sh

release_string="CornelisOPX-Tools-FF.$BUILD_TARGET_OS_ID.$MODULEVERSION"

mkdir -p ${DESTDIR}/usr/bin
mkdir -p ${DESTDIR}/usr/sbin
mkdir -p ${DESTDIR}/usr/lib/opa/{tools,fm_tools}
mkdir -p ${DESTDIR}/usr/share/opa/{samples,help}
mkdir -p ${DESTDIR}/${DSAP_LIBDIR}/ibacm
mkdir -p ${DESTDIR}/etc/rdma
mkdir -p ${DESTDIR}/etc/opa
mkdir -p ${DESTDIR}/etc/cron.d
mkdir -p ${DESTDIR}/usr/include/infiniband
mkdir -p ${DESTDIR}/usr/include/opamgt/iba/public
mkdir -p ${DESTDIR}/usr/src/opamgt
mkdir -p ${DESTDIR}/usr/share/man/man1
mkdir -p ${DESTDIR}/usr/share/man/man8
mkdir -p ${DESTDIR}/etc/sysconfig/opa
mkdir -p ${DESTDIR}/usr/lib/systemd/system

# NOTE: ff_filegroups.sh.base defines two parallel sets of file-group variables:
#   1. Legacy install variables (basic_tools_sbin, ff_tools_sbin, ff_tools_misc, etc.)
#      used below for the actual cp/ln operations.
#   2. Package-split variables (cn5k6k_sbin, cn5k6k_tools, opa100_sbin, opa100_tools_opt,
#      etc.) used by update_opa_spec.sh.base to generate RPM %files sections for the
#      opa-commands-cn5k6k and opa-commands-opa100 sub-packages.
# WARNING: verify_package_split() (below) only checks the forward direction — that every
# file named in the split vars is present in the buildroot. It does NOT check that every
# file installed by the legacy cp lines is claimed by a split var. That inverse is caught
# only by rpmbuild's "installed but unpackaged files" error; dpkg has no equivalent.
# If you add a file to a legacy install var, also add it to the appropriate
# cn5k6k_*/opa100_* var, and vice versa.

# Capture the source root (RPM build source directory) before cd'ing into the staged build tree.
# After the cd below, $(pwd) will be deep inside stage.OPENIB_FF.debug/...
# and BUILDDIR (%{_builddir}) points to the top-level source tree (this directory), not the stage dir.
# Delta/opa-scripts lives here, so we must record this path now.
SOURCE_ROOT=$(pwd)

#Binaries and scripts installing (basic tools)
#cd builtbin.OPENIB_FF.release
cd $(cat ${BUILDDIR}/RELEASE_PATH)

cd bin
cp -t ${DESTDIR}/usr/sbin $basic_tools_sbin
cp -t ${DESTDIR}/usr/lib/opa/tools/ $basic_tools_opt
ln -s ./opaportinfo ${DESTDIR}/usr/sbin/opaportconfig
ln -s ./opasmaquery ${DESTDIR}/usr/sbin/opapmaquery

cd ../opasadb
cp -t ${DESTDIR}/usr/bin $opasadb_bin
cp -t ${DESTDIR}/usr/include/infiniband $opasadb_header

cd ../opamgt
cp -t ${DESTDIR}/usr/include/opamgt $opamgt_headers
cp -t ${DESTDIR}/usr/include/opamgt/iba $opamgt_iba_headers
cp -t ${DESTDIR}/usr/include/opamgt/iba/public $opamgt_iba_public_headers
cp -t ${DESTDIR}/usr/src/opamgt $opamgt_examples

OPAMGT_VERNO_MAJOR=$(cat version | cut -d . -f 1)

cd ../bin
cp -t ${DESTDIR}/usr/lib/opa/tools/ $ff_tools_opt
cp -t ${DESTDIR}/usr/lib/opa/tools/ $opasnapconfig_bin

mkdir -p ${DESTDIR}/sbin
cp ../INSTALL ${DESTDIR}/sbin/opaconfig
chmod 755 ${DESTDIR}/sbin/opaconfig
# INSTALL is already patched with the correct version and brand by the prepfiles
# STAGE target (PATCH_VERSION/PATCH_BRAND in OpenIb_Host/Makefile) before rpmbuild
# runs this script. No re-patching needed here.
mkdir -p ${DESTDIR}/etc/opa
[ -s ../version ] || { echo "ERROR: ../version missing or empty"; exit 1; }
cat ../version > ${DESTDIR}/etc/opa/version_wrapper
cp ../man/man1/opaconfig.1 ${DESTDIR}/usr/share/man/man1/opaconfig.1

cd ../fastfabric
cp -t ${DESTDIR}/usr/sbin $ff_tools_sbin
cp -t ${DESTDIR}/usr/lib/opa/tools/ $ff_tools_misc
cp -t ${DESTDIR}/usr/share/opa/help $help_doc
cp -t ${DESTDIR}/etc/opa $basic_configs

cd ../etc
cp -t ${DESTDIR}/usr/lib/opa/fm_tools/ $ff_tools_fm
ln -s /usr/lib/opa/fm_tools/config_check ${DESTDIR}/usr/sbin/opafmconfigcheck
ln -s /usr/lib/opa/fm_tools/config_diff ${DESTDIR}/usr/sbin/opafmconfigdiff
cd cron.d
cp -t ${DESTDIR}/etc/cron.d opa-cablehealth
cd ..

cd ../fastfabric/samples
cp -t ${DESTDIR}/usr/share/opa/samples $ff_iba_samples $basic_samples
cd ..

cd ../fastfabric/tools
cp -t ${DESTDIR}/usr/lib/opa/tools/ $ff_tools_exp
cp -t ${DESTDIR}/usr/lib/opa/tools/ $ff_libs_misc
cp -t ${DESTDIR}/usr/lib/opa/tools/ osid_wrapper
cp -t ${DESTDIR}/etc/opa allhosts chassis esm_chassis hosts ports switches
cd ..

cd ../man/man1
cp -t ${DESTDIR}/usr/share/man/man1 $basic_mans
cp -t ${DESTDIR}/usr/share/man/man1 $opasadb_mans
cd ../man8
cp -t ${DESTDIR}/usr/share/man/man8 $ff_mans
cd ..


#Config files
cd ../config
cp -t ${DESTDIR}/etc/rdma dsap.conf
cp -t ${DESTDIR}/etc/rdma op_path_rec.conf
cp -t ${DESTDIR}/etc/rdma opasadb.xml
cp -t ${DESTDIR}/etc/opa opamon.conf opamon.si.conf

# opa-scripts source files (formerly a separate RPM, now merged into cn5k6k and opa100)
OPA_SCRIPTS_SRC="${SOURCE_ROOT}/Delta/opa-scripts/src"
OPA_SCRIPTS_MAN="${SOURCE_ROOT}/Delta/opa-scripts/man"

# Verify the opa-scripts source tree is present before attempting any installs.
# fixup_delta.sh (run during STAGE) must have populated these directories; if
# they are missing the build environment is broken and we should fail loudly
# rather than silently installing an incomplete package.
test -d "${OPA_SCRIPTS_SRC}" || { echo "ERROR: ${OPA_SCRIPTS_SRC} not found"; exit 1; }
test -d "${OPA_SCRIPTS_MAN}" || { echo "ERROR: ${OPA_SCRIPTS_MAN} not found"; exit 1; }

# cn5k6k: driver stack init binaries (called by opa.service), systemd unit,
# sysconfig files, and version_delta tracking file
install -m 0755 ${OPA_SCRIPTS_SRC}/opad.sbin    ${DESTDIR}/usr/sbin/opa-init-kernel
install -m 0755 ${OPA_SCRIPTS_SRC}/arptbl_tuneup ${DESTDIR}/usr/sbin/opa-arptbl-tuneup
install -m 0644 ${OPA_SCRIPTS_SRC}/opa.service   ${DESTDIR}/usr/lib/systemd/system/opa.service
install -m 0644 ${OPA_SCRIPTS_SRC}/limits.conf         ${DESTDIR}/etc/sysconfig/opa/limits.conf
install -m 0644 ${OPA_SCRIPTS_SRC}/udev.permissions    ${DESTDIR}/etc/sysconfig/opa/udev.permissions
install -m 0644 ${OPA_SCRIPTS_SRC}/udev.rules          ${DESTDIR}/etc/sysconfig/opa/udev.rules
install -m 0755 ${OPA_SCRIPTS_SRC}/hintpolicy_exact_hfi1.sh ${DESTDIR}/etc/sysconfig/opa/hintpolicy_exact_hfi1.sh
# opasystemconfig: toggles Irq_Balance/Memory_Limit/Udev_Access (the sysconfig
# files installed above); not OPA100-specific, so it ships in cn5k6k.
install -m 0755 ${OPA_SCRIPTS_SRC}/opasystemconfig     ${DESTDIR}/sbin/opasystemconfig
# Generate version_delta using the same logic as fixup_delta.sh (Ofed_Delta pipeline).
# fixup_delta.sh copies $PROJ_STAGE_DIR/Version (= format_releasetag.sh $RELEASE_TAG output)
# into Delta/opa-scripts/src/version_delta before the opa-scripts tarball is assembled.
# Now that opa-scripts content is installed directly here, replicate that generation.
# Degrade gracefully to an empty file if RELEASE_TAG is unset (e.g. bare rpmbuild invocation).
if [ -n "${RELEASE_TAG}" ]; then
    "${SOURCE_ROOT}/MakeTools/format_releasetag.sh" "${RELEASE_TAG}" > "${DESTDIR}/etc/opa/version_delta" \
        || { echo "ERROR: format_releasetag.sh failed for RELEASE_TAG='${RELEASE_TAG}'"; exit 1; }
else
    echo "WARNING: RELEASE_TAG unset; version_delta will be empty"
    touch "${DESTDIR}/etc/opa/version_delta"
fi

# opa100: IPoIB/RDMA stack configuration tools (OPA100-only)
install -m 0755 ${OPA_SCRIPTS_SRC}/opaautostartconfig ${DESTDIR}/sbin/opaautostartconfig

cp -t ${DESTDIR}/usr/share/man/man1 \
    ${OPA_SCRIPTS_MAN}/opa-arptbl-tuneup.1 \
    ${OPA_SCRIPTS_MAN}/opa-init-kernel.1 \
    ${OPA_SCRIPTS_MAN}/opaautostartconfig.1 \
    ${OPA_SCRIPTS_MAN}/opasystemconfig.1

#Libraries installing
#cd ../builtlibs.OPENIB_FF.release
cd $(cat $BUILDDIR/LIB_PATH)
cp -t ${DESTDIR}/${DSAP_LIBDIR} libopasadb.so.*
ln -s libopasadb.so.* ${DESTDIR}/${DSAP_LIBDIR}/libopasadb.so.1
ln -s libopasadb.so.1 ${DESTDIR}/${DSAP_LIBDIR}/libopasadb.so
cp -t ${DESTDIR}/${DSAP_LIBDIR}/ibacm libdsap.so.*
cp -t ${DESTDIR}/usr/lib libopamgt.so.*
ln -s libopamgt.so.${OPAMGT_VERNO_MAJOR} ${DESTDIR}/usr/lib/libopamgt.so


# Now that we've put everything in the buildroot, copy any default config files to their expected location for user
# to edit. To prevent nuking existing user configs, the files section of this spec file will reference these as noreplace
# config files.
cp ${DESTDIR}/usr/lib/opa/tools/opafastfabric.conf.def ${DESTDIR}/etc/opa/opafastfabric.conf

verify_package_split() {
	local errors=0

	# cn5k6k: sbin commands
	# Use -e instead of -f so that symlinks (e.g. opafmconfigcheck, opafmconfigdiff)
	# are accepted even when their absolute targets don't exist on the build host.
	for f in $cn5k6k_sbin; do
		[ -e "${DESTDIR}/usr/sbin/$f" ] || [ -L "${DESTDIR}/usr/sbin/$f" ] || { echo "ERROR: cn5k6k_sbin: ${DESTDIR}/usr/sbin/$f not installed"; errors=$((errors+1)); }
	done
	# cn5k6k: tools (ff_funcs, opafastfabric.conf.def)
	for f in $cn5k6k_tools; do
		[ -f "${DESTDIR}/usr/lib/opa/tools/$f" ] || { echo "ERROR: cn5k6k_tools: ${DESTDIR}/usr/lib/opa/tools/$f not installed"; errors=$((errors+1)); }
	done
	# cn5k6k: FM tools (config_check, config_diff)
	for f in $cn5k6k_fm_tools; do
		[ -f "${DESTDIR}/usr/lib/opa/fm_tools/$f" ] || { echo "ERROR: cn5k6k_fm_tools: ${DESTDIR}/usr/lib/opa/fm_tools/$f not installed"; errors=$((errors+1)); }
	done
	# cn5k6k: man1 pages (accept .1 or .1.gz — rpmbuild may compress)
	for f in $cn5k6k_mans_1; do
		[ -f "${DESTDIR}/usr/share/man/man1/$f" ] || [ -f "${DESTDIR}/usr/share/man/man1/$f.gz" ] || \
			{ echo "ERROR: cn5k6k_mans_1: $f not installed"; errors=$((errors+1)); }
	done
	# cn5k6k: man8 pages
	for f in $cn5k6k_mans_8; do
		[ -f "${DESTDIR}/usr/share/man/man8/$f" ] || [ -f "${DESTDIR}/usr/share/man/man8/$f.gz" ] || \
			{ echo "ERROR: cn5k6k_mans_8: $f not installed"; errors=$((errors+1)); }
	done
	# cn5k6k: opatop interactive help screens
	for f in $cn5k6k_help; do
		[ -f "${DESTDIR}/usr/share/opa/help/$f" ] || { echo "ERROR: cn5k6k_help: ${DESTDIR}/usr/share/opa/help/$f not installed"; errors=$((errors+1)); }
	done
	# cn5k6k: sample files
	for f in $cn5k6k_samples; do
		[ -f "${DESTDIR}/usr/share/opa/samples/$f" ] || { echo "ERROR: cn5k6k_samples: ${DESTDIR}/usr/share/opa/samples/$f not installed"; errors=$((errors+1)); }
	done

	# opa100: optional tools (setup_self_ssh, usemem, opaipcalc, stream)
	for f in $opa100_tools_opt; do
		[ -f "${DESTDIR}/usr/lib/opa/tools/$f" ] || { echo "ERROR: opa100_tools_opt: ${DESTDIR}/usr/lib/opa/tools/$f not installed"; errors=$((errors+1)); }
	done
	# opa100: sbin commands
	for f in $opa100_sbin; do
		[ -f "${DESTDIR}/usr/sbin/$f" ] || { echo "ERROR: opa100_sbin: ${DESTDIR}/usr/sbin/$f not installed"; errors=$((errors+1)); }
	done
	# opa100: FM tools (config_generate, config_convert)
	for f in $opa100_fm_tools; do
		[ -f "${DESTDIR}/usr/lib/opa/fm_tools/$f" ] || { echo "ERROR: opa100_fm_tools: ${DESTDIR}/usr/lib/opa/fm_tools/$f not installed"; errors=$((errors+1)); }
	done
	# opa100: man1 pages
	for f in $opa100_mans_1; do
		[ -f "${DESTDIR}/usr/share/man/man1/$f" ] || [ -f "${DESTDIR}/usr/share/man/man1/$f.gz" ] || \
			{ echo "ERROR: opa100_mans_1: $f not installed"; errors=$((errors+1)); }
	done
	# opa100: man8 pages
	for f in $opa100_mans_8; do
		[ -f "${DESTDIR}/usr/share/man/man8/$f" ] || [ -f "${DESTDIR}/usr/share/man/man8/$f.gz" ] || \
			{ echo "ERROR: opa100_mans_8: $f not installed"; errors=$((errors+1)); }
	done
	# opa100: sample files
	for f in $opa100_samples; do
		[ -f "${DESTDIR}/usr/share/opa/samples/$f" ] || { echo "ERROR: opa100_samples: ${DESTDIR}/usr/share/opa/samples/$f not installed"; errors=$((errors+1)); }
	done

	# Verify that the cn5k6k and opa100 file-group variables are disjoint within
	# each shared destination directory.  Overlap would cause duplicate RPM file
	# ownership and dpkg conflicts.

	# /usr/sbin: cn5k6k_sbin vs opa100_sbin
	for f in $cn5k6k_sbin; do
		for g in $opa100_sbin; do
			[ "$f" = "$g" ] && { echo "ERROR: '$f' appears in both cn5k6k_sbin and opa100_sbin"; errors=$((errors+1)); }
		done
	done

	# /usr/lib/opa/tools: cn5k6k_tools vs opa100_tools_opt
	for f in $cn5k6k_tools; do
		for g in $opa100_tools_opt; do
			[ "$f" = "$g" ] && { echo "ERROR: '$f' appears in both cn5k6k_tools and opa100_tools_opt"; errors=$((errors+1)); }
		done
	done

	# /usr/lib/opa/fm_tools: cn5k6k_fm_tools vs opa100_fm_tools
	for f in $cn5k6k_fm_tools; do
		for g in $opa100_fm_tools; do
			[ "$f" = "$g" ] && { echo "ERROR: '$f' appears in both cn5k6k_fm_tools and opa100_fm_tools"; errors=$((errors+1)); }
		done
	done

	# man1 pages: cn5k6k_mans_1 vs opa100_mans_1
	for f in $cn5k6k_mans_1; do
		for g in $opa100_mans_1; do
			[ "$f" = "$g" ] && { echo "ERROR: '$f' appears in both cn5k6k_mans_1 and opa100_mans_1"; errors=$((errors+1)); }
		done
	done

	# man8 pages: cn5k6k_mans_8 vs opa100_mans_8
	for f in $cn5k6k_mans_8; do
		for g in $opa100_mans_8; do
			[ "$f" = "$g" ] && { echo "ERROR: '$f' appears in both cn5k6k_mans_8 and opa100_mans_8"; errors=$((errors+1)); }
		done
	done

	# /usr/share/opa/samples: cn5k6k_samples vs opa100_samples
	for f in $cn5k6k_samples; do
		for g in $opa100_samples; do
			[ "$f" = "$g" ] && { echo "ERROR: sample file '$f' appears in both cn5k6k_samples and opa100_samples"; errors=$((errors+1)); }
		done
	done

	[ $errors -eq 0 ] || { echo "ERROR: $errors package-split verification failure(s)"; exit 1; }
}

verify_package_split

