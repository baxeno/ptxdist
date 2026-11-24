# -*-makefile-*-
#
# Copyright (C) 2006 by Juergen Beisert
#           (C) 2010 by Michael Olbrich <m.olbrich@pengutronix.de>
#
# For further information about the PTXdist project and license conditions
# see the README file.
#

#
# We provide this package
#
PACKAGES-$(PTXCONF_FINDUTILS) += findutils

#
# Paths and names
#
FINDUTILS_VERSION	:= 4.11.0
FINDUTILS_SHA256	:= bfd19cb06cc71f3352d567e90284d8cdac02ac89774bbeadf0b533b0c11432fd
FINDUTILS		:= findutils-$(FINDUTILS_VERSION)
FINDUTILS_SUFFIX	:= tar.xz
FINDUTILS_URL		:= $(call ptx/mirror, GNU, findutils/$(FINDUTILS).$(FINDUTILS_SUFFIX))
FINDUTILS_SOURCE	:= $(SRCDIR)/$(FINDUTILS).$(FINDUTILS_SUFFIX)
FINDUTILS_DIR		:= $(BUILDDIR)/$(FINDUTILS)
FINDUTILS_LICENSE   := GPL-3.0-or-later
FINDUTILS_LICENSE_FILES   := \
	file://COPYING;md5=1ebbd3e34237af26da5dc08a4e440464 \
	file://find/finddata.c;startline=1;endline=16;md5=89e4f1ef3776bb59d93d84a1ce5cab9f


# ----------------------------------------------------------------------------
# Prepare
# ----------------------------------------------------------------------------

#
# where to place the database at runtime
#
FINDUTILS_DBASE_PATH := /var/lib/locate
#
# autoconf
#
# Note: regardless of --{en,dis}able-compiler-warnings{,-are-errors} configure
# always enables them, so avoid passing these options.
#
FINDUTILS_CONF_TOOL := autoconf
FINDUTILS_CONF_OPT := \
	$(CROSS_AUTOCONF_USR) \
	--libexecdir=/usr/bin \
	--localstatedir=$(FINDUTILS_DBASE_PATH) \
	--enable-leaf-optimisation \
	--enable-d_type-optimization \
	$(GLOBAL_LARGE_FILE_OPTION) \
	--enable-threads=posix \
	--enable-cross-guesses=conservative \
	--disable-assert \
	--disable-nls \
	--disable-rpath \
	--$(call ptx/endis, PTXDIST_Y2038)-year2038 \
	--without-included-regex \
	--$(call ptx/wwo, PTXCONF_GLOBAL_SELINUX)-selinux \
	--with-packager \
	--with-packager-version \
	--with-packager-bug-reports

# ----------------------------------------------------------------------------
# Target-Install
# ----------------------------------------------------------------------------

$(STATEDIR)/findutils.targetinstall:
	@$(call targetinfo)

	@$(call install_init, findutils)
	@$(call install_fixup, findutils,PRIORITY,optional)
	@$(call install_fixup, findutils,SECTION,base)
	@$(call install_fixup, findutils,AUTHOR,"Robert Schwebel <r.schwebel@pengutronix.de>")
	@$(call install_fixup, findutils,DESCRIPTION,missing)

ifdef PTXCONF_FINDUTILS_FIND
	@$(call install_copy, findutils, 0, 0, 0755, -, /usr/bin/find)
endif
ifdef PTXCONF_FINDUTILS_XARGS
	@$(call install_copy, findutils, 0, 0, 0755, -, /usr/bin/xargs)
endif
ifdef PTXCONF_FINDUTILS_DATABASE
	@$(call install_copy, findutils, 0, 0, 0755, -, /usr/bin/locate)
	@$(call install_copy, findutils, 0, 0, 0755, -, /usr/bin/updatedb,n)
	@$(call install_copy, findutils, 0, 0, 0755, -, /usr/bin/frcode)
	@$(call install_copy, findutils, 0, 0, 0755, $(FINDUTILS_DBASE_PATH))
endif
	@$(call install_finish, findutils)

	@$(call touch)

# vim: syntax=make
