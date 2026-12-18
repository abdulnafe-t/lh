# ==============================================================================
# Init
# ==============================================================================

.PHONY: init-lib
## Initialize the libraries. Part of ‘make init’
init-lib:
	git submodule $(ifeq $(V),,--quiet) init
	git submodule $(ifeq $(V),,--quiet) update

# ==============================================================================
# isocline
# ==============================================================================

isocline_prefix := $(build_dir)/lib/isocline

isocline_include_dir := $(lib_dir)/isocline/include

isocline_obj := $(isocline_prefix)/isocline.$(objext)
isocline_lib := $(isocline_prefix)/libisocline.$(libext)

isocline_win_obj := $(isocline_prefix)/isocline-win.$(win_objext)
isocline_win_lib := $(isocline_prefix)/isocline.$(win_libext)

CPPFLAGS += -isystem $(isocline_include_dir)

LDLIBS += -L$(isocline_prefix)

$(rel_target) $(deb_target) $(deb_test_target): $(isocline_lib)

$(win_rel_target) $(win_deb_target): $(isocline_win_lib)

.PHONY: isocline
## Compile isocline into a library object
isocline: $(isocline_lib) $(isocline_win_lib)

$(isocline_obj): compiler = $(CC)
$(isocline_obj): build_flags = -O3 -g0 -std=c99
$(isocline_obj): $(lib_dir)/isocline/src/isocline.c | $$(dir $$@)
	$(compile)
	$(postcompile)

$(isocline_lib): $(isocline_obj)
	$(archive)

$(isocline_win_obj): compiler = $(CC)
$(isocline_win_obj): comp_env = $(win_env)
$(isocline_win_obj): build_flags = -O3 -std=c99 $(WIN_CXXFLAGS)
$(isocline_win_obj): $(lib_dir)/isocline/src/isocline.c | $$(dir $$@)
	$(compile)
	$(postcompile)

$(isocline_win_lib): AR = llvm-ar --format=coff
$(isocline_win_lib): $(isocline_win_obj)
	$(archive)

include $(wildcard $(addsuffix .d,$(basename $(isocline_obj) $(isocline_win_obj))))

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

# ==============================================================================
# MSVC
# ==============================================================================

msvc_env := $(msvc_lib_dir)/bin/x64/msvcenv.sh

.PHONY: msvc-wine
## Prepare the MSVC standard library for Windows targets
msvc-wine: $(msvc_env)

$(msvc_env): $(msvc_wine_dir)/vsdownload.py $(msvc_wine_dir)/install.sh | $$(dir $$@)
	cd "$(msvc_wine_dir)" && ./vsdownload.py --dest "$(abspath	\
	$(msvc_lib_dir))" --accept-license
	cd "$(msvc_wine_dir)" && ./install.sh "$(abspath $(msvc_lib_dir))"

$(win_rel_target) $(win_deb_target) $(win_rel_objects) $(win_deb_objects) \
$(isocline_win_obj): | $(msvc_env)

.PHONY: reset-msvc
## Remove the MSVC library
reset-msvc:
	$(call remove,$(msvc_lib_dir))
