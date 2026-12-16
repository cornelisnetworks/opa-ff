# BEGIN_ICS_COPYRIGHT8 ****************************************
#
# Copyright (c) 2015-2020, Intel Corporation
# Copyright (c) 2020, Cornelis Networks, Inc.
#
# Redistribution and use in source and binary forms, with or without
# modification, are permitted provided that the following conditions are met:
#
#     * Redistributions of source code must retain the above copyright notice,
#       this list of conditions and the following disclaimer.
#     * Redistributions in binary form must reproduce the above copyright
#       notice, this list of conditions and the following disclaimer in the
#       documentation and/or other materials provided with the distribution.
#     * Neither the name of Cornelis Networks nor the names of its contributors
#       may be used to endorse or promote products derived from this software
#       without specific prior written permission.
#
# THIS SOFTWARE IS PROVIDED BY THE COPYRIGHT HOLDERS AND CONTRIBUTORS "AS IS"
# AND ANY EXPRESS OR IMPLIED WARRANTIES, INCLUDING, BUT NOT LIMITED TO, THE
# IMPLIED WARRANTIES OF MERCHANTABILITY AND FITNESS FOR A PARTICULAR PURPOSE ARE
# DISCLAIMED. IN NO EVENT SHALL THE COPYRIGHT OWNER OR CONTRIBUTORS BE LIABLE
# FOR ANY DIRECT, INDIRECT, INCIDENTAL, SPECIAL, EXEMPLARY, OR CONSEQUENTIAL
# DAMAGES (INCLUDING, BUT NOT LIMITED TO, PROCUREMENT OF SUBSTITUTE GOODS OR
# SERVICES; LOSS OF USE, DATA, OR PROFITS; OR BUSINESS INTERRUPTION) HOWEVER
# CAUSED AND ON ANY THEORY OF LIABILITY, WHETHER IN CONTRACT, STRICT LIABILITY,
# OR TORT (INCLUDING NEGLIGENCE OR OTHERWISE) ARISING IN ANY WAY OUT OF THE USE
# OF THIS SOFTWARE, EVEN IF ADVISED OF THE POSSIBILITY OF SUCH DAMAGE.
#
# END_ICS_COPYRIGHT8   ****************************************
# Makefile for LINUX

# Include Make Control Settings
include $(TL_DIR)/$(PROJ_FILE_DIR)/Makesettings.project

#=============================================================================#
# Definitions:
#-----------------------------------------------------------------------------#

# Name of SubProjects
DS_SUBPROJECTS	= 
# name of executable or downloadable image
EXECUTABLE		= #LINUX$(EXE_SUFFIX)
# list of sub directories to build
DIRS			= 
# C files (.c)
CFILES			= \
				# Add more c files here
# C++ files (.cpp)
CCFILES			= \
				# Add more cpp files here
# lex files (.lex)
LFILES			= \
				# Add more lex files here
# archive library files (basename, $ARFILES will add MOD_LIB_DIR/prefix and suffix)
LIBFILES = 
# Windows Resource Files (.rc)
RSCFILES		=
# Windows IDL File (.idl)
IDLFILE			=
# Windows Linker Module Definitions (.def) file for dll's
DEFFILE			=
# targets to build during INCLUDES phase (add public includes here)
INCLUDE_TARGETS	= \
				# Add more h hpp files here
# Non-compiled files
MISC_FILES		=  \
				README \
				# Add more files here
# all source files
SOURCES			= $(CFILES) $(CCFILES) $(LFILES) $(RSCFILES) $(IDLFILE)

ifeq "$(BUILD_TARGET_OS_VENDOR)" "ubuntu"
	UTIL_PKG = $(TL_DIR)/CommonInstall/util_deb.pl
else
	UTIL_PKG = $(TL_DIR)/CommonInstall/util_rpm.pl
endif
INSTALL_SOURCES= \
				 $(TL_DIR)/CommonInstall/util_init.pl \
				 $(TL_DIR)/CommonInstall/util_basicio.pl \
				 $(TL_DIR)/CommonInstall/util_basicfile.pl \
				 $(TL_DIR)/CommonInstall/util_configfile.pl \
				 $(TL_DIR)/CommonInstall/util_startup.pl \
				 $(TL_DIR)/CommonInstall/util_driver.pl \
				 $(TL_DIR)/CommonInstall/util_components.pl \
				 $(TL_DIR)/CommonInstall/util_blacklist.pl \
				 $(TL_DIR)/CommonInstall/util_ifcfg.pl \
				 $(TL_DIR)/CommonInstall/util_linuxconfig.pl \
				 $(TL_DIR)/CommonInstall/util_hosttools.pl \
                                 $(UTIL_PKG) \
				 $(TL_DIR)/CommonInstall/util_build.pl \
				 $(TL_DIR)/CommonInstall/ofed_firmware.pl \
				 $(TL_DIR)/CommonInstall/comp_oftools.pl \
				 $(TL_DIR)/CommonInstall/comp_fastfabric.pl \
				 $(TL_DIR)/CommonInstall/overrides_ff.pl \
				 $(TL_DIR)/CommonInstall/main_omnipathwrap_delta.pl

ifeq "$(BUILD_TARGET_OS_VENDOR_VERSION)" "ES77"
        PREREQ_SOURCE= $(TL_DIR)/CommonInstall/comp_ff_of_prereq_RHEL77.pl
endif
ifeq "$(BUILD_TARGET_OS_VENDOR_VERSION)" "ES78"
        PREREQ_SOURCE= $(TL_DIR)/CommonInstall/comp_ff_of_prereq_RHEL78.pl
endif
ifeq "$(BUILD_TARGET_OS_VENDOR_VERSION)" "ES8"
        PREREQ_SOURCE= $(TL_DIR)/CommonInstall/comp_ff_of_prereq_RHEL8.pl
endif
ifeq "$(BUILD_TARGET_OS_VENDOR_VERSION)" "ES81"
        PREREQ_SOURCE= $(TL_DIR)/CommonInstall/comp_ff_of_prereq_RHEL81.pl
endif
ifeq "$(BUILD_TARGET_OS_VENDOR_VERSION)" "ES82"
        PREREQ_SOURCE= $(TL_DIR)/CommonInstall/comp_ff_of_prereq_RHEL82.pl
endif
ifeq "$(BUILD_TARGET_OS_VENDOR_VERSION)" "ES83"
        PREREQ_SOURCE= $(TL_DIR)/CommonInstall/comp_ff_of_prereq_RHEL83.pl
endif
ifeq "$(BUILD_TARGET_OS_VENDOR_VERSION)" "ES84"
        PREREQ_SOURCE= $(TL_DIR)/CommonInstall/comp_ff_of_prereq_RHEL84.pl
endif
ifeq "$(BUILD_TARGET_OS_VENDOR_VERSION)" "ES85"
        PREREQ_SOURCE= $(TL_DIR)/CommonInstall/comp_ff_of_prereq_RHEL85.pl
endif
ifeq "$(BUILD_TARGET_OS_VENDOR_VERSION)" "ES86"
        PREREQ_SOURCE= $(TL_DIR)/CommonInstall/comp_ff_of_prereq_RHEL86.pl
endif
ifeq "$(BUILD_TARGET_OS_VENDOR_VERSION)" "ES810"
        PREREQ_SOURCE= $(TL_DIR)/CommonInstall/comp_ff_of_prereq_RHEL810.pl
endif
ifeq "$(BUILD_TARGET_OS_VENDOR_VERSION)" "ES9"
        PREREQ_SOURCE= $(TL_DIR)/CommonInstall/comp_ff_of_prereq_RHEL9.pl
endif
ifeq "$(BUILD_TARGET_OS_VENDOR_VERSION)" "ES92"
        PREREQ_SOURCE= $(TL_DIR)/CommonInstall/comp_ff_of_prereq_RHEL92.pl
endif
ifeq "$(BUILD_TARGET_OS_VENDOR_VERSION)" "ES93"
        PREREQ_SOURCE= $(TL_DIR)/CommonInstall/comp_ff_of_prereq_RHEL93.pl
endif
ifeq "$(BUILD_TARGET_OS_VENDOR_VERSION)" "ES94"
        PREREQ_SOURCE= $(TL_DIR)/CommonInstall/comp_ff_of_prereq_RHEL94.pl
endif
ifeq "$(BUILD_TARGET_OS_VENDOR_VERSION)" "ES95"
        PREREQ_SOURCE= $(TL_DIR)/CommonInstall/comp_ff_of_prereq_RHEL95.pl
endif
ifeq "$(BUILD_TARGET_OS_VENDOR_VERSION)" "ES96"
        PREREQ_SOURCE= $(TL_DIR)/CommonInstall/comp_ff_of_prereq_RHEL96.pl
endif
ifeq "$(BUILD_TARGET_OS_VENDOR_VERSION)" "ES97"
        PREREQ_SOURCE= $(TL_DIR)/CommonInstall/comp_ff_of_prereq_RHEL97.pl
endif
ifeq "$(BUILD_TARGET_OS_VENDOR_VERSION)" "ES98"
        PREREQ_SOURCE= $(TL_DIR)/CommonInstall/comp_ff_of_prereq_RHEL98.pl
endif
ifeq "$(BUILD_TARGET_OS_VENDOR_VERSION)" "ES99"
        PREREQ_SOURCE= $(TL_DIR)/CommonInstall/comp_ff_of_prereq_RHEL99.pl
endif
ifeq "$(BUILD_TARGET_OS_VENDOR_VERSION)" "ES10"
        PREREQ_SOURCE= $(TL_DIR)/CommonInstall/comp_ff_of_prereq_RHEL10.pl
endif
ifeq "$(BUILD_TARGET_OS_VENDOR_VERSION)" "ES101"
        PREREQ_SOURCE= $(TL_DIR)/CommonInstall/comp_ff_of_prereq_RHEL101.pl
endif
ifeq "$(BUILD_TARGET_OS_VENDOR_VERSION)" "ES102"
        PREREQ_SOURCE= $(TL_DIR)/CommonInstall/comp_ff_of_prereq_RHEL102.pl
endif
ifeq "$(BUILD_TARGET_OS_VENDOR_VERSION)" "ES103"
        PREREQ_SOURCE= $(TL_DIR)/CommonInstall/comp_ff_of_prereq_RHEL103.pl
endif
ifeq "$(BUILD_TARGET_OS_VENDOR_VERSION)" "ES123"
        PREREQ_SOURCE= $(TL_DIR)/CommonInstall/comp_ff_of_prereq_SLES123.pl
endif
ifeq "$(BUILD_TARGET_OS_VENDOR_VERSION)" "ES124"
        PREREQ_SOURCE= $(TL_DIR)/CommonInstall/comp_ff_of_prereq_SLES124.pl
endif
ifeq "$(BUILD_TARGET_OS_VENDOR_VERSION)" "ES125"
        PREREQ_SOURCE= $(TL_DIR)/CommonInstall/comp_ff_of_prereq_SLES125.pl
endif
ifeq "$(BUILD_TARGET_OS_VENDOR_VERSION)" "ES15"
        PREREQ_SOURCE= $(TL_DIR)/CommonInstall/comp_ff_of_prereq_SLES15.pl
endif
ifeq "$(BUILD_TARGET_OS_VENDOR_VERSION)" "ES151"
        PREREQ_SOURCE= $(TL_DIR)/CommonInstall/comp_ff_of_prereq_SLES151.pl
endif
ifeq "$(BUILD_TARGET_OS_VENDOR_VERSION)" "ES152"
        PREREQ_SOURCE= $(TL_DIR)/CommonInstall/comp_ff_of_prereq_SLES152.pl
endif
ifeq "$(BUILD_TARGET_OS_VENDOR_VERSION)" "ES153"
        PREREQ_SOURCE= $(TL_DIR)/CommonInstall/comp_ff_of_prereq_SLES153.pl
endif
ifeq "$(BUILD_TARGET_OS_VENDOR_VERSION)" "ES154"
        PREREQ_SOURCE= $(TL_DIR)/CommonInstall/comp_ff_of_prereq_SLES154.pl
endif
ifeq "$(BUILD_TARGET_OS_VENDOR_VERSION)" "ES157"
        PREREQ_SOURCE= $(TL_DIR)/CommonInstall/comp_ff_of_prereq_SLES157.pl
endif
ifeq "$(BUILD_TARGET_OS_VENDOR_VERSION)" "ES16"
        PREREQ_SOURCE= $(TL_DIR)/CommonInstall/comp_ff_of_prereq_SLES16.pl
endif
ifeq "$(BUILD_TARGET_OS_VENDOR_VERSION)" "ES161"
        PREREQ_SOURCE= $(TL_DIR)/CommonInstall/comp_ff_of_prereq_SLES161.pl
endif

COMP_SOURCES= \
				 $(TL_DIR)/CommonInstall/comp_oftools.pl \
				 $(TL_DIR)/CommonInstall/comp_fastfabric.pl
# Source files to include in DSP File
DSP_SOURCES		= $(INCLUDE_TARGETS) $(SOURCES) $(MISC_FILES) \
				  $(RSCFILES) $(DEFFILE) $(MAKEFILE) 
# all object files
OBJECTS			= $(CFILES:.c=$(OBJ_SUFFIX)) $(CCFILES:.cpp=$(OBJ_SUFFIX)) \
				  $(LFILES:.lex=$(OBJ_SUFFIX))
RSCOBJECTS		= $(RSCFILES:.rc=$(RES_SUFFIX))
# targets to build during LIBS phase
LIB_TARGETS_IMPLIB	=
LIB_TARGETS_ARLIB	= # $(LIB_PREFIX)LINUX$(ARLIB_SUFFIX)
LIB_TARGETS_EXP		= $(LIB_TARGETS_IMPLIB:$(ARLIB_SUFFIX)=$(EXP_SUFFIX))
LIB_TARGETS_MISC	= 
# targets to build during CMDS phase
CMD_TARGETS_SHLIB	= 
CMD_TARGETS_EXE		= $(EXECUTABLE)
CMD_TARGETS_MISC	= opacapture INSTALL.pl comp.pl
# files to remove during clean phase
CLEAN_TARGETS_MISC	=  
CLEAN_TARGETS		= $(OBJECTS) $(RSCOBJECTS) $(IDL_TARGETS) $(CLEAN_TARGETS_MISC)
# other files to remove during clobber phase
CLOBBER_TARGETS_MISC= opacapture.sh
# sub-directory to install to within bin
BIN_SUBDIR		= 
# sub-directory to install to within include
INCLUDE_SUBDIR		=

# Additional Settings
#CLOCALDEBUG	= User defined C debugging compilation flags [Empty]
#CCLOCALDEBUG	= User defined C++ debugging compilation flags [Empty]
#CLOCAL	= User defined C flags for compiling [Empty]
#CCLOCAL	= User defined C++ flags for compiling [Empty]
#BSCLOCAL	= User flags for Browse File Builder [Empty]
#DEPENDLOCAL	= user defined makedepend flags [Empty]
#LINTLOCAL	= User defined lint flags [Empty]
#LOCAL_INCLUDE_DIRS	= User include directories to search for C/C++ headers [Empty]
#LDLOCAL	= User defined C flags for linking [Empty]
#IMPLIBLOCAL	= User flags for Object Library Manager [Empty]
#MIDLLOCAL	= User flags for IDL compiler [Empty]
#RSCLOCAL	= User flags for resource compiler [Empty]
#LOCALDEPLIBS	= User libraries to include in dependencies [Empty]
#LOCALLIBS		= User libraries to use when linking [Empty]
#				(in addition to LOCALDEPLIBS)
#LOCAL_LIB_DIRS	= User library directories for libpaths [Empty]

LOCALDEPLIBS = 

# Include Make Rules definitions and rules
include $(TL_DIR)/$(PROJ_FILE_DIR)/Makerules.project

#=============================================================================#
# Overrides:
#-----------------------------------------------------------------------------#
#CCOPT			=	# C++ optimization flags, default lets build config decide
#COPT			=	# C optimization flags, default lets build config decide
#SUBSYSTEM = Subsystem to build for (none, console or windows) [none]
#					 (Windows Only)
#USEMFC	= How Windows MFC should be used (none, static, shared, no_mfc) [none]
#				(Windows Only)
#=============================================================================#

#=============================================================================#
# Rules:
#-----------------------------------------------------------------------------#
# process Sub-directories
include $(TL_DIR)/Makerules/Maketargets.toplevel

# build cmds and libs
include $(TL_DIR)/Makerules/Maketargets.build

# install for includes, libs and cmds phases
include $(TL_DIR)/Makerules/Maketargets.install

# to avoid conflicts with the INSTALL pseudo target in make system build as .pl
# and rename during STAGE
INSTALL.pl: $(INSTALL_SOURCES)
	cat $(INSTALL_SOURCES) > INSTALL.pl
	chmod +x INSTALL.pl

comp.pl:
	cat $(PREREQ_SOURCE) $(COMP_SOURCES) > comp.pl
	chmod +x comp.pl

# install for stage phase
#include $(TL_DIR)/Makerules/Maketargets.stage
STAGE:
	$(VS)$(STAGE_INSTALL) $(STAGE_INSTALL_DIR_OPT) $(PROJ_STAGE_DIR) INSTALL.pl
	cd $(PROJ_STAGE_DIR) ; mv INSTALL.pl INSTALL
	$(VS)$(STAGE_INSTALL) $(STAGE_INSTALL_DIR_OPT) $(PROJ_STAGE_DIR) comp.pl
	$(VS)$(STAGE_INSTALL) $(STAGE_INSTALL_DIR_OPT) $(PROJ_STAGE_DIR) README
	$(VS)$(STAGE_INSTALL) $(STAGE_INSTALL_DIR_OPT) $(PROJ_STAGE_BIN_DIR) opacapture
	
# TBD - should build an rpm here
# can't use STAGE_SUB_DIR since RELEASE_TAG may not be set and it is used to
# put version suffix on STAGE_SUB_DIR
# TBD - make this a script, the wildcards for CornelisOPX-Tools.* are a problem
# packaging should be filelist based, especially for release media which will
# be a subset of things found in stage
# TBD - make some of these "make variables" so this can be a simple sequence
# of commands and make will test exit codes for us


# TBD - make some of these "make variables" so this can be a simple sequence
# of commands and make will test exit codes for us

DIR_ARCH := $(shell echo $(BUILD_TARGET) | tr '[A-Z]' '[a-z]')

ifeq "$(BUILD_TARGET_OS_VENDOR)" "ubuntu"
	RPM_ARCH := $(subst ia32,i386,$(subst em64t,amd64,$(subst x86_64,amd64,$(DIR_ARCH))))
	RPMDIR := $(TL_DIR)/debbuild
	RPM_BUILD_DIR := build
	SRPMSDIR := $(RPM_BUILD_DIR)
	RPMSDIR := $(RPM_BUILD_DIR)
	DEVEL := dev
	SEPARATOR := _
	DEBUGINFO := dbgsym
	SRPM_EXT := {.tar.xz,.dsc,_$(RPM_ARCH).changes}
	RPM_EXT := _$(RPM_ARCH).deb
	DEBUG_EXT := _$(RPM_ARCH).ddeb
	EXT := deb
	pkg_arch = _$(DEB_TARGET_ARCH)
	pkg_ver = _$${MKRPM_VER}
else
	RPM_ARCH := $(DIR_ARCH)
	RPMDIR := $(TL_DIR)/rpmbuild
	RPM_BUILD_DIR := BUILD
	SRPMSDIR := SRPMS
	RPMSDIR := RPMS/$(RPM_ARCH)
	DEVEL := devel
	SEPARATOR := -
	DEBUGINFO := debuginfo
	SRPM_EXT := .src.rpm
	RPM_EXT := .$(RPM_ARCH).rpm
	DEBUG_EXT := $(RPM_EXT)
	EXT := rpm
	pkg_arch = .`echo $(BUILD_TARGET) | tr '[A-Z]' '[a-z]'`
	pkg_ver = -$${MKRPM_VER}
endif

package:
	mkdir -p $(RELEASE_DIR)
	rm -f packaged_files dist_files
	# opa-snapconfig eligibility mirrors Fd/buildFeatureDefs.base: it is only
	# built for profiles with APR=1 AND FM_APR_ASIC=0 (e.g. opa11), and
	# excluded for opa12 (FM_APR_ASIC=1) and opa10 (APR=0).
	# NOTE: relying on $$(OPA_FEATURE_ENABLE_APR)/$$(OPA_FEATURE_ENABLE_FM_APR_ASIC)
	# Make-variable substitution here is fragile: a real "setfs opa11 &&
	# dobuildall" build reached this target with packaged_files/dist_files
	# missing the opa-snapconfig entries even though the profile was eligible
	# (confirmed empirically prior to this fix). Regardless of the exact
	# mechanism, we do not want package manifests silently depending on
	# ambient Make/env state, so we defensively re-derive the two toggles as
	# real shell variables here by re-running
	# OpaBuildFeatureToggles/opa_build_import_feature_settings.sh and sourcing
	# its generated settings file, then test plain shell variables below.
	# If OpaBuildFeatureToggles/ itself is unavailable (e.g. the scoped
	# opa-ff export used to build the OPENIB_FF product does not include
	# this monorepo-only directory, see STL-79187 buildall.res failures),
	# fall back to a static mapping from $$OPA_FEATURE_SET, mirroring
	# OpaBuildFeatureToggles/OPA_FEATURE_TOGGLES, so eligibility detection
	# degrades gracefully instead of hard-failing the package build.
	@cd $(TL_DIR)/$(PROJ_FILE_DIR); \
	if [ -x $(TL_DIR)/OpaBuildFeatureToggles/opa_build_import_feature_settings.sh ]; then \
		if ! $(TL_DIR)/OpaBuildFeatureToggles/opa_build_import_feature_settings.sh; then \
			echo "ERROR: opa_build_import_feature_settings.sh failed" >&2; \
			exit 1; \
		fi; \
		if [ ! -e ./opa_feature_settings.$(PRODUCT).$(BUILD_CONFIG) ]; then \
			echo "ERROR: opa_feature_settings.$(PRODUCT).$(BUILD_CONFIG) not found" >&2; \
			exit 1; \
		fi; \
		. ./opa_feature_settings.$(PRODUCT).$(BUILD_CONFIG); \
		if [ -z "$$OPA_FEATURE_ENABLE_APR" -o -z "$$OPA_FEATURE_ENABLE_FM_APR_ASIC" ]; then \
			echo "ERROR: OPA_FEATURE_ENABLE_APR/OPA_FEATURE_ENABLE_FM_APR_ASIC not set after sourcing opa_feature_settings.$(PRODUCT).$(BUILD_CONFIG)" >&2; \
			exit 1; \
		fi; \
	else \
		case "$$OPA_FEATURE_SET" in \
			opa10) OPA_FEATURE_ENABLE_APR=0; OPA_FEATURE_ENABLE_FM_APR_ASIC=0 ;; \
			opa12) OPA_FEATURE_ENABLE_APR=1; OPA_FEATURE_ENABLE_FM_APR_ASIC=1 ;; \
			*)     OPA_FEATURE_ENABLE_APR=1; OPA_FEATURE_ENABLE_FM_APR_ASIC=0 ;; \
		esac; \
	fi; \
	cd $(STAGE_DIR) ; \
	dir=`echo CornelisOPX-Tools-FF.*`; \
	ver=`expr CornelisOPX-Tools-FF.* : 'CornelisOPX-Tools-FF.\(.*\)$$'`; \
	arch=$(pkg_arch); \
	vers=$(pkg_ver); \
	rm -rf $(RELEASE_DIR)/CornelisOPX-Tools-FF.$$ver ; \
	mkdir -p $(RELEASE_DIR)/CornelisOPX-Tools-FF.$$ver ; \
	cp -r $$dir/arch $$dir/distro $$dir/distro_version $$dir/os_id $(RELEASE_DIR)/CornelisOPX-Tools-FF.$$ver 2>/dev/null; \
	cp -r $$dir/INSTALL $$dir/comp.pl $$dir/README $$dir/version $(RELEASE_DIR)/CornelisOPX-Tools-FF.$$ver ; \
	cp -r $$dir/Lsf $(RELEASE_DIR)/CornelisOPX-Tools-FF.$$ver 2>/dev/null; \
	cp -r $$dir/Moab $(RELEASE_DIR)/CornelisOPX-Tools-FF.$$ver 2>/dev/null; \
	echo "$(RELEASE_DIR)/CornelisOPX-Tools-FF.$$ver.tgz" >> $(TL_DIR)/packaged_files; \
	echo "$(RELEASE_DIR)/CornelisOPX-Tools-FF.$$ver.tgz" >> $(TL_DIR)/dist_files; \
	echo "$(RELEASE_DIR)/CornelisOPX-Tools.$$ver.tgz" >> $(TL_DIR)/packaged_files; \
	echo "$(RELEASE_DIR)/CornelisOPX-Tools.$$ver.tgz" >> $(TL_DIR)/dist_files; \
	if [ "$$OPA_FEATURE_ENABLE_APR" = "1" -a "$$OPA_FEATURE_ENABLE_FM_APR_ASIC" = "0" ]; then \
		echo "opa-snapconfig included in this build (OPA_FEATURE_ENABLE_APR=$$OPA_FEATURE_ENABLE_APR OPA_FEATURE_ENABLE_FM_APR_ASIC=$$OPA_FEATURE_ENABLE_FM_APR_ASIC)"; \
		echo "$(RELEASE_DIR)/opa-snapconfig$${vers}-$${MKRPM_REL}$${arch}.$(EXT)" >> $(TL_DIR)/packaged_files; \
		echo "$(RELEASE_DIR)/opa-snapconfig$${vers}-$${MKRPM_REL}$${arch}.$(EXT)" >> $(TL_DIR)/dist_files; \
	else \
		echo "opa-snapconfig excluded from this build (OPA_FEATURE_ENABLE_APR=$$OPA_FEATURE_ENABLE_APR OPA_FEATURE_ENABLE_FM_APR_ASIC=$$OPA_FEATURE_ENABLE_FM_APR_ASIC)"; \
	fi; \

final_package:
	mkdir -p $(RELEASE_DIR)
	# See the comment in the package: target above: re-derive
	# OPA_FEATURE_ENABLE_APR/OPA_FEATURE_ENABLE_FM_APR_ASIC as real shell
	# variables here too, since $(OPA_FEATURE_ENABLE_APR)-style Make
	# variable substitution is never populated for this recipe either.
	# See the fallback note in the package: target above: if
	# OpaBuildFeatureToggles/ is unavailable (e.g. the scoped opa-ff
	# export used for the OPENIB_FF product build), fall back to a
	# static $$OPA_FEATURE_SET mapping instead of hard-failing.
	@cd $(TL_DIR)/$(PROJ_FILE_DIR); \
	if [ -x $(TL_DIR)/OpaBuildFeatureToggles/opa_build_import_feature_settings.sh ]; then \
		if ! $(TL_DIR)/OpaBuildFeatureToggles/opa_build_import_feature_settings.sh; then \
			echo "ERROR: opa_build_import_feature_settings.sh failed" >&2; \
			exit 1; \
		fi; \
		if [ ! -e ./opa_feature_settings.$(PRODUCT).$(BUILD_CONFIG) ]; then \
			echo "ERROR: opa_feature_settings.$(PRODUCT).$(BUILD_CONFIG) not found" >&2; \
			exit 1; \
		fi; \
		. ./opa_feature_settings.$(PRODUCT).$(BUILD_CONFIG); \
		if [ -z "$$OPA_FEATURE_ENABLE_APR" -o -z "$$OPA_FEATURE_ENABLE_FM_APR_ASIC" ]; then \
			echo "ERROR: OPA_FEATURE_ENABLE_APR/OPA_FEATURE_ENABLE_FM_APR_ASIC not set after sourcing opa_feature_settings.$(PRODUCT).$(BUILD_CONFIG)" >&2; \
			exit 1; \
		fi; \
	else \
		case "$$OPA_FEATURE_SET" in \
			opa10) OPA_FEATURE_ENABLE_APR=0; OPA_FEATURE_ENABLE_FM_APR_ASIC=0 ;; \
			opa12) OPA_FEATURE_ENABLE_APR=1; OPA_FEATURE_ENABLE_FM_APR_ASIC=1 ;; \
			*)     OPA_FEATURE_ENABLE_APR=1; OPA_FEATURE_ENABLE_FM_APR_ASIC=0 ;; \
		esac; \
	fi; \
	cd $(RPMDIR); \
	if [ -f $(RPM_BUILD_DIR)/opa-$${MKRPM_VER}-build/opa-$${MKRPM_VER}/packaged_files ]; then \
		builddir=$(RPM_BUILD_DIR)/opa-$${MKRPM_VER}-build/opa-$${MKRPM_VER}; \
	else \
		builddir=$(RPM_BUILD_DIR)/opa-$${MKRPM_VER}; \
	fi; \
	dir=`grep 'CornelisOPX-Tools-FF\.' $$builddir/packaged_files | xargs dirname`; \
	filename=`grep 'CornelisOPX-Tools-FF\.' $$builddir/packaged_files | xargs basename`; \
	subdir=$${filename%.tgz}; \
	srpmdir=$$dir/$$subdir/SRPMS; \
	basicdir=`grep 'CornelisOPX-Tools\.' $$builddir/packaged_files | xargs dirname`; \
	basic=`grep 'CornelisOPX-Tools\.' $$builddir/packaged_files | xargs basename`; \
	rpmdir=$$dir/$$subdir/RPMS/$(DIR_ARCH); \
	basicrpmdir=$$basicdir/$${basic%.tgz}/RPMS/$(DIR_ARCH); \
	basicsrpmdir=$$basicdir/$${basic%.tgz}/SRPMS; \
	mkdir -p $$srpmdir || echo "ERR""OR: mkdir $$srpmdir."; \
	mkdir -p $$rpmdir || echo "ERR""OR: mkdir $$rpmdir."; \
	rm -rf $${basicdir}/$${basic} $${basicdir}/$${basic%.tgz}; \
	cp -rp $${dir}/$${subdir} $${basicdir}/$${basic%.tgz} || echo "ERR""OR: cp $${basicdir}/$${basic%.tgz}."; \
	cp $(SRPMSDIR)/opa$(SEPARATOR)$${MKRPM_VER}-$${MKRPM_REL}$(SRPM_EXT) $$srpmdir/ || echo "ERR""OR: cp $$srpmdir."; \
	cp $(SRPMSDIR)/opa$(SEPARATOR)$${MKRPM_VER}-$${MKRPM_REL}$(SRPM_EXT) $$basicsrpmdir/ || echo "ERR""OR: cp $$srpmdir."; \
	cp $(RPMSDIR)/opa-commands-cn5k6k$(SEPARATOR)$${MKRPM_VER}-$${MKRPM_REL}$(RPM_EXT) $$rpmdir/ || echo "ERR""OR: cp $$rpmdir."; \
	cp $(RPMSDIR)/opa-commands-opa100$(SEPARATOR)$${MKRPM_VER}-$${MKRPM_REL}$(RPM_EXT) $$rpmdir/ || echo "ERR""OR: cp $$rpmdir."; \
	cp $(RPMSDIR)/opa-address-resolution$(SEPARATOR)$${MKRPM_VER}-$${MKRPM_REL}$(RPM_EXT) $$rpmdir/ || echo "ERR""OR: cp $$rpmdir."; \
	cp $(RPMSDIR)/opa-libopamgt$(SEPARATOR)$${MKRPM_VER}-$${MKRPM_REL}$(RPM_EXT) $$rpmdir/ || echo "ERR""OR: cp $$rpmdir."; \
	cp $(RPMSDIR)/opa-libopamgt-$(DEVEL)$(SEPARATOR)$${MKRPM_VER}-$${MKRPM_REL}$(RPM_EXT) $$rpmdir/ || echo "ERR""OR: cp $$rpmdir."; \
	cp $(RPMSDIR)/opa-commands-cn5k6k$(SEPARATOR)$${MKRPM_VER}-$${MKRPM_REL}$(RPM_EXT) $$basicrpmdir/ || echo "ERR""OR: cp $$basicrpmdir."; \
	cp $(RPMSDIR)/opa-commands-opa100$(SEPARATOR)$${MKRPM_VER}-$${MKRPM_REL}$(RPM_EXT) $$basicrpmdir/ || echo "ERR""OR: cp $$basicrpmdir."; \
	cp $(RPMSDIR)/opa-address-resolution$(SEPARATOR)$${MKRPM_VER}-$${MKRPM_REL}$(RPM_EXT) $$basicrpmdir/ || echo "ERR""OR: cp $$basicrpmdir."; \
	cp $(RPMSDIR)/opa-libopamgt$(SEPARATOR)$${MKRPM_VER}-$${MKRPM_REL}$(RPM_EXT) $$basicrpmdir/ || echo "ERR""OR: cp $$basicrpmdir."; \
	cp $(RPMSDIR)/opa-libopamgt-$(DEVEL)$(SEPARATOR)$${MKRPM_VER}-$${MKRPM_REL}$(RPM_EXT) $$basicrpmdir/ || echo "ERR""OR: cp $$basicrpmdir."; \
	if [ "$$OPA_FEATURE_ENABLE_APR" = "1" -a "$$OPA_FEATURE_ENABLE_FM_APR_ASIC" = "0" ]; then \
		echo "opa-snapconfig included in this build (OPA_FEATURE_ENABLE_APR=$$OPA_FEATURE_ENABLE_APR OPA_FEATURE_ENABLE_FM_APR_ASIC=$$OPA_FEATURE_ENABLE_FM_APR_ASIC)"; \
		cp $(RPMSDIR)/opa-snapconfig$(SEPARATOR)$${MKRPM_VER}-$${MKRPM_REL}$(RPM_EXT) $$dir/ || echo "ERR""OR: cp $$dir."; \
		cp $(RPMSDIR)/opa-snapconfig$(SEPARATOR)$${MKRPM_VER}-$${MKRPM_REL}$(RPM_EXT) $(RELEASE_DIR)/ || echo "ERR""OR: cp $$dir."; \
	else \
		echo "opa-snapconfig excluded from this build (OPA_FEATURE_ENABLE_APR=$$OPA_FEATURE_ENABLE_APR OPA_FEATURE_ENABLE_FM_APR_ASIC=$$OPA_FEATURE_ENABLE_FM_APR_ASIC)"; \
	fi; \
	if [ "$(BUILD_TARGET_OS_VENDOR)" = "redhat" ]; then \
		cp $(RPMSDIR)/opa-$(DEBUGINFO)$(SEPARATOR)$${MKRPM_VER}-$${MKRPM_REL}$(DEBUG_EXT) $$rpmdir/;  \
		cp $(RPMSDIR)/opa-$(DEBUGINFO)$(SEPARATOR)$${MKRPM_VER}-$${MKRPM_REL}$(DEBUG_EXT) $$basicrpmdir/;  \
		cp $(RPMSDIR)/opa-commands-cn5k6k-$(DEBUGINFO)$(SEPARATOR)$${MKRPM_VER}-$${MKRPM_REL}$(DEBUG_EXT) $$rpmdir/;  \
		cp $(RPMSDIR)/opa-commands-cn5k6k-$(DEBUGINFO)$(SEPARATOR)$${MKRPM_VER}-$${MKRPM_REL}$(DEBUG_EXT) $$basicrpmdir/;  \
		cp $(RPMSDIR)/opa-commands-opa100-$(DEBUGINFO)$(SEPARATOR)$${MKRPM_VER}-$${MKRPM_REL}$(DEBUG_EXT) $$rpmdir/;  \
		cp $(RPMSDIR)/opa-commands-opa100-$(DEBUGINFO)$(SEPARATOR)$${MKRPM_VER}-$${MKRPM_REL}$(DEBUG_EXT) $$basicrpmdir/;  \
		cp $(RPMSDIR)/opa-address-resolution-$(DEBUGINFO)$(SEPARATOR)$${MKRPM_VER}-$${MKRPM_REL}$(DEBUG_EXT) $$rpmdir/;  \
		cp $(RPMSDIR)/opa-address-resolution-$(DEBUGINFO)$(SEPARATOR)$${MKRPM_VER}-$${MKRPM_REL}$(DEBUG_EXT) $$basicrpmdir/;  \
	fi; \
	if [ "$(BUILD_TARGET_OS_VENDOR)" = "SuSE" ]; then \
		cp $(RPMSDIR)/opa-debugsource$(SEPARATOR)$${MKRPM_VER}-$${MKRPM_REL}$(RPM_EXT) $$rpmdir/;  \
	fi; \
	if [ "$(BUILD_TARGET_OS_VENDOR)" = "SuSE" -o "$(BUILD_TARGET_OS_VENDOR)" = "ubuntu" ]; then \
		cp $(RPMSDIR)/opa-commands-cn5k6k-$(DEBUGINFO)$(SEPARATOR)$${MKRPM_VER}-$${MKRPM_REL}$(DEBUG_EXT) $$rpmdir/;  \
		cp $(RPMSDIR)/opa-commands-cn5k6k-$(DEBUGINFO)$(SEPARATOR)$${MKRPM_VER}-$${MKRPM_REL}$(DEBUG_EXT) $$basicrpmdir/;  \
		cp $(RPMSDIR)/opa-commands-opa100-$(DEBUGINFO)$(SEPARATOR)$${MKRPM_VER}-$${MKRPM_REL}$(DEBUG_EXT) $$rpmdir/;  \
		cp $(RPMSDIR)/opa-commands-opa100-$(DEBUGINFO)$(SEPARATOR)$${MKRPM_VER}-$${MKRPM_REL}$(DEBUG_EXT) $$basicrpmdir/;  \
		cp $(RPMSDIR)/opa-address-resolution-$(DEBUGINFO)$(SEPARATOR)$${MKRPM_VER}-$${MKRPM_REL}$(DEBUG_EXT) $$rpmdir/;  \
		cp $(RPMSDIR)/opa-address-resolution-$(DEBUGINFO)$(SEPARATOR)$${MKRPM_VER}-$${MKRPM_REL}$(DEBUG_EXT) $$basicrpmdir/;  \
	fi; \
	cd $$dir; \
	echo "Packaging $$dir/$$filename ..."; \
	tar cvfz $$filename $$subdir; \
	echo "Packaging $$basicdir/$$basic ..."; \
	tar cvfz $${basic} --exclude mpi --exclude shmem $${basic%.tgz}; \
	cp "$(RPMDIR)/$$builddir/packaged_files" "$(TL_DIR)/$(PROJ_FILE_DIR)/"; \
	cp "$(RPMDIR)/$$builddir/dist_files" "$(TL_DIR)/$(PROJ_FILE_DIR)/"

# Unit test execution
#include $(TL_DIR)/Makerules/Maketargets.runtest

# Unit test execution
#include $(TL_DIR)/Makerules/Maketargets.runtest

#=============================================================================#

#=============================================================================#
# DO NOT DELETE THIS LINE -- make depend depends on it.
#=============================================================================#
