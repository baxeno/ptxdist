# -*-makefile-*-
#
# Copyright (C) 2006 by Robert Schwebel
#               2009 by Marc Kleine-Budde <mkl@pengutronix.de>
#
# For further information about the PTXdist project and license conditions
# see the README file.
#

#
# We provide this package
#
PACKAGES-$(PTXCONF_FFTW) += fftw

#
# Paths and names
#
FFTW_VERSION	:= 3.3.11
FFTW_SHA256	:= 5630c24cdeb33b131612f7eb4b1a9934234754f9f388ff8617458d0be6f239a1
FFTW		:= fftw-$(FFTW_VERSION)
FFTW_SUFFIX	:= tar.gz
FFTW_SOURCE	:= $(SRCDIR)/$(FFTW).$(FFTW_SUFFIX)
FFTW_DIR	:= $(BUILDDIR)/$(FFTW)
FFTW_URL	:= http://www.fftw.org/$(FFTW).$(FFTW_SUFFIX)
FFTW_LICENSE	:= GPL-2.0-or-later
FFTW_LICENSE_FILES	:= \
	file://COPYRIGHT;md5=96792cb77e04bd5788a36fdc2ff74650 \
	file://COPYING;md5=59530bdf33659b29e73d4adb9f9f6552 \
	file://kernel/planner.c;startline=1;endline=19;md5=fcfcc7face56d6e66451920703e79cd4

# ----------------------------------------------------------------------------
# Prepare
# ----------------------------------------------------------------------------

# configure builds one precision at a time, so every selected precision gets
# its own build directory below FFTW_BUILD_DIR.
FFTW_PRECISIONS-$(PTXCONF_FFTW_SINGLE)		+= single
FFTW_PRECISIONS-$(PTXCONF_FFTW_DOUBLE)		+= double
FFTW_PRECISIONS-$(PTXCONF_FFTW_LONG_DOUBLE)	+= long-double

FFTW_LIB_SUFFIX_single		:= f
FFTW_LIB_SUFFIX_double		:=
FFTW_LIB_SUFFIX_long-double	:= l

# x86 and LoongArch SIMD code is selected at runtime depending on the CPU,
# so all of it can be built. SIMD code is available for single and double
# precision only, AltiVec supports single precision only and NEON double
# precision on ARM64 only. SVE has no runtime detection and needs the whole
# library to be built for an SVE capable CPU, so it is not used.
FFTW_OPT_single-$(PTXCONF_ARCH_X86)		+= sse2 avx avx2 avx-128-fma
FFTW_OPT_single-$(PTXCONF_ARCH_X86_64)		+= avx512
FFTW_OPT_single-$(PTXCONF_ARCH_ARM_NEON)	+= neon
FFTW_OPT_single-$(PTXCONF_ARCH_PPC_ALTIVEC)	+= altivec
FFTW_OPT_single-$(PTXCONF_ARCH_LOONGARCH)	+= lsx lasx
FFTW_OPT_double-$(PTXCONF_ARCH_X86)		+= sse2 avx avx2 avx-128-fma
FFTW_OPT_double-$(PTXCONF_ARCH_X86_64)		+= avx512
FFTW_OPT_double-$(PTXCONF_ARCH_ARM64)		+= neon
FFTW_OPT_double-$(PTXCONF_ARCH_LOONGARCH)	+= lsx lasx
# These always have fused multiply-add with a hardware FPU.
ifdef PTXCONF_HAS_HARDFLOAT
FFTW_OPT-$(PTXCONF_ARCH_ARM64)			+= fma
FFTW_OPT-$(PTXCONF_ARCH_LOONGARCH)		+= fma
FFTW_OPT-$(PTXCONF_ARCH_RISCV)			+= fma
endif
# Linux allows userspace to read the virtual counter. Without a cycle
# counter the planner falls back to FFTW_ESTIMATE.
FFTW_OPT-$(PTXCONF_ARCH_ARM64)			+= armv8-cntvct-el0

# $(call fftw/endis, precision, option)
fftw/endis = $(if $(filter $(2),$(FFTW_OPT-y) $(FFTW_OPT_$(strip $(1))-y)),enable,disable)

# KCVI needs a Xeon Phi compiler. VSX and the ARMv7 generic timer have no
# platform option, the PMU cycle counters need a kernel module and generic
# SIMD without vector hardware is just scalar code.
# $(call fftw/conf-opt, precision)
fftw/conf-opt = \
	--$(if $(filter single,$(1)),enable,disable)-single \
	--$(if $(filter single,$(1)),enable,disable)-float \
	--$(if $(filter long-double,$(1)),enable,disable)-long-double \
	--$(call fftw/endis,$(1),sse2)-sse2 \
	--$(call fftw/endis,$(1),avx)-avx \
	--$(call fftw/endis,$(1),avx2)-avx2 \
	--$(call fftw/endis,$(1),avx512)-avx512 \
	--$(call fftw/endis,$(1),avx-128-fma)-avx-128-fma \
	--$(call fftw/endis,$(1),altivec)-altivec \
	--$(call fftw/endis,$(1),neon)-neon \
	--$(call fftw/endis,$(1),lsx)-lsx \
	--$(call fftw/endis,$(1),lasx)-lasx \
	--$(call fftw/endis,$(1),armv8-cntvct-el0)-armv8-cntvct-el0 \
	--$(call fftw/endis,$(1),fma)-fma

#
# autoconf
#
FFTW_CONF_TOOL	:= autoconf
FFTW_BUILD_OOT	:= YES
# Without CFLAGS, configure tries -mtune=native and -malign-double. Never
# tune for the build host and don't change the x86 ABI.
FFTW_CONF_ENV	:= \
	$(CROSS_ENV) \
	ax_cv_c_flags__mtune_native=no \
	ax_cv_c_flags__malign_double=no
FFTW_CONF_OPT	:= \
	$(CROSS_AUTOCONF_USR) \
	--enable-shared \
	--disable-debug \
	--disable-doc \
	--disable-random-estimator \
	--enable-alloca \
	--disable-quad-precision \
	--disable-sse \
	--disable-kcvi \
	--disable-vsx \
	--disable-sve \
	--disable-armv8-pmccntr-el0 \
	--disable-armv7a-cntvct \
	--disable-armv7a-pmccntr \
	--disable-generic-simd128 \
	--disable-generic-simd256 \
	--disable-mips-zbus-timer \
	--disable-mpi \
	--disable-fortran \
	--disable-openmp \
	--$(call ptx/endis, PTXCONF_FFTW_THREADS)-threads \
	--without-slow-timer \
	--without-our-malloc \
	--without-our-malloc16 \
	--without-windows-f77-mangling \
	--without-incoming-stack-boundary \
	--without-g77-wrappers \
	--without-combined-threads

# $(call fftw/env, precision)
fftw/env = \
	$(call world/env, FFTW) \
	pkg_build_dir="$(call ptx/escape,$(FFTW_DIR)-build/$(1))" \
	pkg_conf_opt="$(call ptx/escape,$(FFTW_CONF_OPT) $(call fftw/conf-opt,$(1)))"

# $(call fftw/world, stage function)
fftw/world = \
	$(foreach prec,$(FFTW_PRECISIONS-y), \
		$(call fftw/env,$(prec)) $(1)$(ptx/nl))

$(STATEDIR)/fftw.prepare:
	@$(call targetinfo)
	@$(call fftw/world, ptxd_make_world_prepare)
	@$(call touch)

# ----------------------------------------------------------------------------
# Compile
# ----------------------------------------------------------------------------

$(STATEDIR)/fftw.compile:
	@$(call targetinfo)
	@+$(call fftw/world, ptxd_make_world_compile)
	@$(call touch)

# ----------------------------------------------------------------------------
# Install
# ----------------------------------------------------------------------------

# world/install starts with an empty package dir, so it installs the first
# precision only and the others are added on top of it.
$(STATEDIR)/fftw.install:
	@$(call targetinfo)
	@$(call fftw/env,$(firstword $(FFTW_PRECISIONS-y))) \
		ptxd_make_world_install
	@$(foreach prec,$(wordlist 2,3,$(FFTW_PRECISIONS-y)), \
		PATH=$(CROSS_PATH) $(MAKE) -C $(FFTW_DIR)-build/$(prec) \
			DESTDIR=$(FFTW_PKGDIR) install -j1$(ptx/nl))
	@$(call touch)

# ----------------------------------------------------------------------------
# Target-Install
# ----------------------------------------------------------------------------

$(STATEDIR)/fftw.targetinstall:
	@$(call targetinfo)

	@$(call install_init, fftw)
	@$(call install_fixup, fftw,PRIORITY,optional)
	@$(call install_fixup, fftw,SECTION,base)
	@$(call install_fixup, fftw,AUTHOR,"Robert Schwebel <r.schwebel@pengutronix.de>")
	@$(call install_fixup, fftw,DESCRIPTION,missing)

	@$(foreach prec,$(FFTW_PRECISIONS-y), \
		$(call install_lib, fftw, 0, 0, 0644, \
			libfftw3$(FFTW_LIB_SUFFIX_$(prec)))$(ptx/nl))
ifdef PTXCONF_FFTW_THREADS
	@$(foreach prec,$(FFTW_PRECISIONS-y), \
		$(call install_lib, fftw, 0, 0, 0644, \
			libfftw3$(FFTW_LIB_SUFFIX_$(prec))_threads)$(ptx/nl))
endif

	@$(call install_finish, fftw)

	@$(call touch)

# vim: syntax=make
