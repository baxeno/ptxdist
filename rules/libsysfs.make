# -*-makefile-*-
#
# Copyright (C) 2009 by Marc Kleine-Budde <mkl@pengutronix.de>
#
# For further information about the PTXdist project and license conditions
# see the README file.
#

#
# We provide this package
#
PACKAGES-$(PTXCONF_LIBSYSFS) += libsysfs

#
# Paths and names
#
LIBSYSFS_VERSION	:= 2.1.1
LIBSYSFS_SHA256		:= f7f669d27c997d3eb3f3e014b4c0aa1aa4d07ce4d6f9e41fa835240f2bf38810
LIBSYSFS		:= sysfsutils-$(LIBSYSFS_VERSION)
LIBSYSFS_SUFFIX		:= tar.gz
LIBSYSFS_URL		:= https://github.com/linux-ras/sysfsutils/archive/refs/tags/v$(LIBSYSFS_VERSION).$(LIBSYSFS_SUFFIX)
LIBSYSFS_SOURCE		:= $(SRCDIR)/$(LIBSYSFS).$(LIBSYSFS_SUFFIX)
LIBSYSFS_DIR		:= $(BUILDDIR)/$(LIBSYSFS)
LIBSYSFS_LICENSE	:= GPL-2.0-only AND LGPL-2.1-or-later
LIBSYSFS_LICENSE_FILES	:= \
	file://cmd/GPL;md5=b234ee4d69f5fce4486a80fdaf4a4263 \
	file://lib/LGPL;md5=4fbd65380cdd255951079008b364516c \
	file://include/libsysfs.h;startline=1;endline=22;md5=218b2ef21498fdbdc3287283abc80af3

# ----------------------------------------------------------------------------
# Prepare
# ----------------------------------------------------------------------------

#
# autoconf
#
LIBSYSFS_CONF_TOOL	:= autoconf
LIBSYSFS_CONF_OPT	:= \
	$(CROSS_AUTOCONF_USR) \
	--with-pci.ids=/usr/share/pci.ids

# ----------------------------------------------------------------------------
# Target-Install
# ----------------------------------------------------------------------------

$(STATEDIR)/libsysfs.targetinstall:
	@$(call targetinfo)

	@$(call install_init, libsysfs)
	@$(call install_fixup, libsysfs,PRIORITY,optional)
	@$(call install_fixup, libsysfs,SECTION,base)
	@$(call install_fixup, libsysfs,AUTHOR,"Marc Kleine-Budde <mkl@pengutronix.de>")
	@$(call install_fixup, libsysfs,DESCRIPTION,missing)

	@$(call install_lib, libsysfs, 0,0, 644, libsysfs)

ifdef PTXCONF_LIBSYSFS_SYSTOOL
	@$(call install_copy, libsysfs, 0, 0, 0775, -, /usr/bin/systool)
endif
	@$(call install_finish, libsysfs)

	@$(call touch)

# vim: syntax=make
