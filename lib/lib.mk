# ==============================================================================
# Init
# ==============================================================================

.PHONY: init-lib
## Initialize the libraries. Part of ‘make init’
init-lib:
	git submodule $(if $(V),,--quiet) init
	git submodule $(if $(V),,--quiet) update

# ==============================================================================
# linenoise
# ==============================================================================

linenoise_prefix := $(build_dir)/lib/linenoise

linenoise_obj := $(linenoise_prefix)/linenoise.$(objext)
linenoise_lib := $(linenoise_prefix)/liblinenoise.$(libext)

CPPFLAGS += -isystem $(lib_dir)

LDLIBS += -L$(linenoise_prefix)

$(deb_test_target) $(deb_target) $(rel_target): $(linenoise_lib)

.PHONY: linenoise
## Compile linenoise into a library object
linenoise: $(linenoise_lib)

$(linenoise_lib): $(linenoise_obj)
	$(archive)

$(linenoise_obj): compiler = $(CC)
$(linenoise_obj): build_flags = -Wall -Wextra -O3 -g0 -std=gnu99
$(linenoise_obj): $(lib_dir)/linenoise/linenoise.c | $$(dir $$@)
	$(compile)
	$(postcompile)

include $(wildcard $(linenoise_obj:.o=.d))

# ==============================================================================
# Catch2
# ==============================================================================

catch2_prefix    := $(build_dir)/lib/catch2
catch2_cmake_dir := $(catch2_prefix)/cmake
catch2_lib_dir   := $(catch2_prefix)/lib

catch2_lib       := $(catch2_lib_dir)/libCatch2.a
catch2_main_lib  := $(catch2_lib_dir)/libCatch2Main.a

CPPFLAGS += -isystem $(catch2_prefix)/include

$(deb_test_objects):  $(catch2_lib) $(catch2_main_lib)

$(deb_test_target): LDLIBS += -L$(catch2_lib_dir)

.PHONY: catch2
## Compile Catch2 into library objects
catch2: $(catch2_lib) $(catch2_main_lib)

$(catch2_lib) $(catch2_main_lib) &: lib/Catch2/CMakeLists.txt | $$(dir $$@)
	cmake -S lib/Catch2 -B "$(catch2_cmake_dir)" \
	-DCMAKE_BUILD_TYPE=Release \
	-DBUILD_TESTING=OFF \
	-DCATCH_INSTALL_DOCS=OFF \
	-DCATCH_INSTALL_EXTRAS=OFF \
	-DCMAKE_INSTALL_LIBDIR=lib \
	-DCMAKE_INSTALL_PREFIX="$(catch2_prefix)" && \
	cmake --build "$(catch2_cmake_dir)" && \
	cmake --install "$(catch2_cmake_dir)"

distclean: reset-catch2

.PHONY: reset-catch2
## Remove the Catch2 artifacts. Part of ‘make distclean’
reset-catch2:
	$(call remove,$(catch2_prefix))

# ==============================================================================
# Lyra
# ==============================================================================

CPPFLAGS += -isystem $(lib_dir)/Lyra/include
