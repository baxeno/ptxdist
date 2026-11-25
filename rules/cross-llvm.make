# -*-makefile-*-
#
# Copyright (C) 2024 by Michael Olbrich <m.olbrich@pengutronix.de>
#
# For further information about the PTXdist project and license conditions
# see the README file.
#

#
# We provide this package
#
CROSS_PACKAGES-$(PTXCONF_CROSS_LLVM) += cross-llvm

#
# Paths and names
#
CROSS_LLVM_VERSION		= $(LLVM_PROJECT_VERSION)
CROSS_LLVM_SHA256		= $(LLVM_PROJECT_SHA256)
CROSS_LLVM			= llvm-$(CROSS_LLVM_VERSION)
CROSS_LLVM_SUFFIX		= $(LLVM_PROJECT_SUFFIX)
CROSS_LLVM_URL			= $(LLVM_PROJECT_URL)
CROSS_LLVM_SOURCE		= $(LLVM_PROJECT_SOURCE)
CROSS_LLVM_DIR			= $(CROSS_BUILDDIR)/$(CROSS_LLVM)
CROSS_LLVM_SUBDIR		= $(LLVM_PROJECT_SUBDIR)
CROSS_LLVM_LICENSE		= $(LLVM_PROJECT_LICENSE)
CROSS_LLVM_LICENSE_FILES	= $(LLVM_PROJECT_LICENSE_FILES)

# ----------------------------------------------------------------------------
# Prepare
# ----------------------------------------------------------------------------

CROSS_LLVM_CONF_ENV	:= \
	$(HOST_ENV)

#
# cmake
#
CROSS_LLVM_CONF_TOOL	:= cmake
CROSS_LLVM_CONF_OPT	 =  \
	$(HOST_CROSS_CMAKE_OPT) \
	$(call LLVM_PROJECT_SHARED_CONF_OPT,ON,)

CROSS_LLVM_MAKE_OPT	:= \
	llvm-config \
	llvm-tblgen

CROSS_LLVM_INSTALL_OPT	:= \
	install-llvm-config

# ----------------------------------------------------------------------------
# Install
# ----------------------------------------------------------------------------

$(STATEDIR)/cross-llvm.install:
	@$(call targetinfo)
	@$(call world/install, CROSS_LLVM)
	@install -vD -m755 $(CROSS_LLVM_DIR)-build/bin/llvm-tblgen \
		$(CROSS_LLVM_PKGDIR)/usr/bin/llvm-tblgen
	@mv -v $(CROSS_LLVM_PKGDIR)/usr/bin/llvm-config \
		$(CROSS_LLVM_PKGDIR)/usr/bin/llvm-config.orig
	@$(call touch)

# vim: syntax=make
