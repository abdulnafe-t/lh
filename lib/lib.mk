# ==============================================================================
# linenoise
# ==============================================================================

linenoise_obj := $(BUILD_DIR)/lib/linenoise/linenoise.o
linenoise_lib := $(BUILD_DIR)/lib/linenoise/liblinenoise.a

$(REL_TARGET) $(DEB_TARGET) $(ASAN_TARGET) $(DEB_TEST_TARGET)	\
$(ASAN_TEST_TARGET): $(linenoise_lib)

## Compile linenoise into a library object
.PHONY: linenoise
linenoise: $(linenoise_lib)

$(linenoise_obj): COMPILER = $(CC)
$(linenoise_obj): BUILDFLAGS = -Wall -Wextra -O3 -g0 -std=gnu99
$(linenoise_obj): $(lib_dir)/linenoise/linenoise.c | $$(dir $$@)
	$(COMPILE)
	$(POSTCOMPILE)

$(linenoise_lib): $(linenoise_obj)
	$(ARCHIVE)

include $(wildcard $(linenoise_obj:.o=.d))

# ==============================================================================
# Catch2
# ==============================================================================

catch2_build_dir := $(BUILD_DIR)/lib/catch2

catch2_lib      := $(catch2_build_dir)/libCatch2.a
catch2_main_lib := $(catch2_build_dir)/libCatch2Main.a

CPPFLAGS += -isystem $(BUILD_DIR)/lib/
CPPFLAGS += -isystem $(lib_dir)/

catch_cmake_dir := $(catch2_build_dir)/cmake

$(DEB_TEST_OBJECTS): $(catch2_lib) $(catch2_main_lib)
$(ASAN_TEST_OBJECTS): $(catch2_lib) $(catch2_main_lib)

## Compile Catch2 into library objects
catch2: $(catch2_lib) $(catch2_main_lib)
.PHONY: catch2

$(catch2_lib) $(catch2_main_lib) &:
	mkdir -p $(catch2_build_dir) && \
	cmake -S lib/Catch2/ -B $(catch_cmake_dir) -DBUILD_TESTING=OFF \
-DCMAKE_EXPORT_COMPILE_COMMANDS=ON \
-DCMAKE_INSTALL_PREFIX=build/lib/catch2/ && \
	cmake --build $(catch_cmake_dir) && \
	cmake --install $(catch_cmake_dir) && \
	cd $(catch2_build_dir) && \
	$(RM) -r share && \
	mv lib/*.a -t . && \
	$(RM) -r lib && \
	mkdir -p ../../../include && \
	mv include/catch2 -t ../../../include && \
	$(RM) -r ./include && \
	cd ../../../ && \
	mv $(catch_cmake_dir)/compile_commands.json -t $(catch2_build_dir)

distclean: reset-catch2

reset-catch2:
	$(call REMOVE,$(catch_cmake_dir))
	$(call REMOVE,include/catch2/)
.PHONY: reset-catch2

# ==============================================================================
# Lyra
# ==============================================================================

lyra_header := include/lyra/lyra.hpp

## Command line parser
lyra: $(lyra_header)
.PHONY: lyra

$(lyra_header):
	mkdir -p include/lyra
	cp -r -t include/lyra/ /home/a-t/Projects/lh/lib/Lyra/include/lyra/*

distclean: clean-lyra

clean-lyra:
	$(call REMOVE,include/lyra)
.PHONY: clean-lyra
