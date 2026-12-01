# -*-makefile-*-
#
# Copyright (C) 2026 by Philipp Zabel <p.zabel@pengutronix.de>
#
# For further information about the PTXdist project and license conditions
# see the README file.
#

#
# We provide this package
#
PACKAGES-$(PTXCONF_VENUS_PROTOCOL) += venus-protocol

#
# Paths and names
#
VENUS_PROTOCOL_VERSION		:= 1.1.3
VENUS_PROTOCOL_SHA256		:= 58ba4573ba0f9c7435af5953ac633f8a91cd0f130ba916b097bec6aa0ec6ec2e
VENUS_PROTOCOL			:= venus-protocol-$(VENUS_PROTOCOL_VERSION)
VENUS_PROTOCOL_SUFFIX		:= tar.gz
VENUS_PROTOCOL_URL		:= https://gitlab.freedesktop.org/virgl/venus-protocol.git;tag=v$(VENUS_PROTOCOL_VERSION)
VENUS_PROTOCOL_SOURCE		:= $(SRCDIR)/$(VENUS_PROTOCOL).$(VENUS_PROTOCOL_SUFFIX)
VENUS_PROTOCOL_DIR		:= $(BUILDDIR)/$(VENUS_PROTOCOL)
VENUS_PROTOCOL_LICENSE		:= MIT

#
# meson
#
VENUS_PROTOCOL_CONF_TOOL	:= meson
VENUS_PROTOCOL_CONF_OPT		:= \
	$(CROSS_MESON_USR)

# vim: syntax=make
