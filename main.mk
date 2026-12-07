#@meta {author: "Paul Landes"}
#@meta {desc: "entry point include file", date: "2025-04-22"}
#@meta {doc: "include one of the files from ../proj instead of this"}


## Build
#
# substitution utility
null :=
comma :=		,
space := 		${null} ${null}

# make logging
BUILD_DEBUG ?=		0
BUILD_INFO ?=		1

# build environment
BUILD_HOME_DIR :=	$(realpath $(dir $(lastword $(MAKEFILE_LIST))))
BUILD_SRC_DIR :=	$(BUILD_HOME_DIR)/src
BUILD_BIN_DIR :=	$(BUILD_HOME_DIR)/bin
BUILD_MK_DIR :=		$(BUILD_SRC_DIR)/mk

# to be included (PROJ_LOCAL_MODULES include variables needed to be defined
# before targets)
PROJ_LOCAL_MKS =	$(addsuffix .mk,$(addprefix $(BUILD_MK_DIR)/,$(PROJ_LOCAL_MODULES)))

# to be included
PROJ_MKS =		$(addsuffix .mk,$(addprefix $(BUILD_MK_DIR)/,$(PROJ_MODULES) clean))

# build defaults
PROJ_TYPE ?=		default
MTARG ?=		$(abspath ./target)
APP_INST_DIR ?=		./inst

# default programs
RENDER_BIN ?=		$(PYTHON_UTIL_HOME)/bin/rend
MKDOC_BIN ?=		$(PYTHON_UTIL_HOME)/bin/mkdoc


## Defines
#
define logdebug
# second to last makefile is calling into this file
	@[ "$(BUILD_DEBUG)" -eq 1 ] && echo "DEBUG: $(1)" || true
endef
define loginfo
	@[ "$(BUILD_INFO)" -ne 0 ] && echo "$(1)" || true
endef


## Default targets
#
all:			help


## Includes
#
# local site configuration if it exists
-include $(HOME)/.zenbuild.mk
# local settings used by the project
include $(PROJ_LOCAL_MKS)
# main project include (i.e. python)
include $(BUILD_SRC_DIR)/proj/$(PROJ_TYPE).mk
# includes dependent on the project
include $(PROJ_MKS)


## Targets
#
# print help for this build process
.PHONY:	help
help:
	@ if [ ! -x "$(MKDOC_BIN)" ] ; then \
		echo "make: mkdoc program not found: $(MKDOC_BIN)" > /dev/stderr ; \
		echo "make: install the Python util environment that provides mkdoc" > /dev/stderr ; \
		exit 1 ; \
	fi ; \
	$(MKDOC_BIN) --filter '^makefile|(?:zenbuild\/src\/(?:proj|mk\/clean))'

# print all targets for this build process
.PHONY:	helpall
helpall:
	@ if [ ! -x "$(MKDOC_BIN)" ] ; then \
		echo "make: mkdoc program not found: $(MKDOC_BIN)" > /dev/stderr ; \
		exit 1 ; \
	fi ; \
	$(MKDOC_BIN)

# print build information
.PHONY:	info
info:	$(INFO_TARGETS)
	@echo "project-modules: $(PROJ_MODULES)"
	@echo "module-include-files: $(PROJ_MKS)"
	@echo "info-targs: $(INFO_TARGETS)"
	@echo "build-home: $(BUILD_HOME_DIR)"
