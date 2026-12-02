# -*-makefile-*-
#
# Copyright (C) 2011 by Hans Kortenoeven <hans.kortenoeven@home.nl>
#
# For further information about the PTXdist project and license conditions
# see the README file.
#

#
# We provide this package
#
PACKAGES-$(PTXCONF_LIBNFNETLINK) += libnfnetlink

#
# Paths and names
#
LIBNFNETLINK_VERSION	:= 1.0.2
LIBNFNETLINK_SHA256	:= b064c7c3d426efb4786e60a8e6859b82ee2f2c5e49ffeea640cfe4fe33cbc376
LIBNFNETLINK		:= libnfnetlink-$(LIBNFNETLINK_VERSION)
LIBNFNETLINK_SUFFIX	:= tar.bz2
LIBNFNETLINK_URL	:= https://ftp.netfilter.org/pub/libnfnetlink/$(LIBNFNETLINK).$(LIBNFNETLINK_SUFFIX)
LIBNFNETLINK_SOURCE	:= $(SRCDIR)/$(LIBNFNETLINK).$(LIBNFNETLINK_SUFFIX)
LIBNFNETLINK_DIR	:= $(BUILDDIR)/$(LIBNFNETLINK)
LIBNFNETLINK_LICENSE	:= GPL-2.0-or-later
LIBNFNETLINK_LICENSE_FILES	:= \
	file://COPYING;md5=8ca43cbc842c2336e835926c2166c28b \
	file://README;startline=40;endline=44;md5=7605b15893dc4a9af89c8b55d0ef7331

#
# autoconf
#
LIBNFNETLINK_CONF_TOOL	:= autoconf

# ----------------------------------------------------------------------------
# Target-Install
# ----------------------------------------------------------------------------

$(STATEDIR)/libnfnetlink.targetinstall:
	@$(call targetinfo)

	@$(call install_init, libnfnetlink)
	@$(call install_fixup, libnfnetlink,PRIORITY,optional)
	@$(call install_fixup, libnfnetlink,SECTION,base)
	@$(call install_fixup, libnfnetlink,AUTHOR,"Hans Kortenoeven <hans.kortenoeven@home.nl>")
	@$(call install_fixup, libnfnetlink,DESCRIPTION,missing)

	@$(call install_lib, libnfnetlink, 0, 0, 0644, libnfnetlink)

	@$(call install_finish, libnfnetlink)

	@$(call touch)

