# ==============================================================================
# isocline
# ==============================================================================

isocline_prefix := $(BUILD_DIR)/lib/isocline

isocline_include_dir := $(lib_dir)/isocline/include

isocline_obj := $(isocline_prefix)/isocline.$(OBJEXT)
isocline_lib := $(isocline_prefix)/libisocline.$(LIBEXT)

isocline_win32_obj := $(isocline_prefix)/isocline-win32.$(WIN_OBJEXT)
isocline_win32_lib := $(isocline_prefix)/isocline.$(WIN_LIBEXT)

CPPFLAGS += -isystem $(isocline_include_dir)

LDLIBS += -L$(isocline_prefix)

$(REL_TARGET) $(DEB_TARGET) $(ASAN_TARGET) $(DEB_TEST_TARGET)	\
$(ASAN_TEST_TARGET): $(isocline_lib)

$(WIN_REL_TARGET) $(WIN_DEB_TARGET): $(isocline_win32_lib)

.PHONY: isocline
## Compile isocline into a library object
isocline: $(isocline_lib) $(isocline_win32_lib)

$(isocline_obj): COMPILER = $(CC)
$(isocline_obj): BUILDFLAGS = -O3 -g0 -std=c99
$(isocline_obj): $(lib_dir)/isocline/src/isocline.c | $$(dir $$@)
	$(COMPILE)
	$(POSTCOMPILE)

$(isocline_lib): $(isocline_obj)
	$(ARCHIVE)

$(isocline_win32_obj): COMPILER = $(CC)
$(isocline_win32_obj): COMP_ENV = $(WIN_ENV)
$(isocline_win32_obj): BUILDFLAGS = -O3 -std=c99 $(WIN_CXXFLAGS)
$(isocline_win32_obj): $(lib_dir)/isocline/src/isocline.c | $$(dir $$@)
	$(COMPILE)
	$(POSTCOMPILE)

$(isocline_win32_lib): AR = llvm-ar --format=coff
$(isocline_win32_lib): $(isocline_win32_obj)
	$(ARCHIVE)

include $(wildcard $(addsuffix .d,$(basename $(isocline_obj) $(isocline_win32_obj))))

# ==============================================================================
# Catch2
# ==============================================================================

catch2_prefix    := $(BUILD_DIR)/lib/catch2
catch2_cmake_dir := $(catch2_prefix)/cmake
catch2_lib_dir   := $(catch2_prefix)/lib

catch2_lib       := $(catch2_lib_dir)/libCatch2.a
catch2_main_lib  := $(catch2_lib_dir)/libCatch2Main.a

CPPFLAGS += -isystem $(catch2_prefix)/include

$(DEB_TEST_OBJECTS):  $(catch2_lib) $(catch2_main_lib)
$(ASAN_TEST_OBJECTS): $(catch2_lib) $(catch2_main_lib)

$(DEB_TEST_TARGET) $(ASAN_TEST_TARGET): LDLIBS += -L$(catch2_lib_dir)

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
	$(call REMOVE,$(catch2_prefix))

# ==============================================================================
# Lyra
# ==============================================================================

CPPFLAGS += -isystem $(lib_dir)/Lyra/include

# ==============================================================================
# Init
# ==============================================================================

.PHONY: init-lib
## Initialize the libraries. Part of ‘make init’
init-lib:
	git submodule $(ifeq $(V),,--quiet) init
	git submodule $(ifeq $(V),,--quiet) update
