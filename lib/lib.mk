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

catch2_lib      := $(BUILD_DIR)/lib/catch2/libCatch2.a
catch2_main_lib := $(BUILD_DIR)/lib/catch2/libCatch2Main.a

CPPFLAGS += -I$(BUILD_DIR)/lib/
CPPFLAGS += -I$(lib_dir)/

catch_build_dir := lib/Catch2/build

$(DEB_TEST_OBJECTS): $(catch2_lib) $(catch2_main_lib)
$(ASAN_TEST_OBJECTS): $(catch2_lib) $(catch2_main_lib)

## Compile Catch2 into library objects
catch2: $(catch2_lib) $(catch2_main_lib)
.PHONY: catch2

$(catch2_lib) $(catch2_main_lib) &:
	cmake -S lib/Catch2/ -B $(catch_build_dir) -DBUILD_TESTING=OFF \
-DCMAKE_EXPORT_COMPILE_COMMANDS=ON \
-DCMAKE_INSTALL_PREFIX=build/lib/catch2/ && \
	cmake --build $(catch_build_dir) && \
	cmake --install $(catch_build_dir) && \
	cd build/lib/catch2/ && \
	$(RM) -r share && \
	mv lib/*.a -t . && \
	$(RM) -r lib && \
	mkdir -p ../../../include && \
	mv include/catch2 -t ../../../include && \
	$(RM) -r ./include && \
	cd ../../../ && \
	mkdir -p build/lib/catch2/ && \
	mv $(catch_build_dir)/compile_commands.json -t build/lib/catch2/

distclean: reset-catch2

reset-catch2:
	$(call REMOVE,$(catch_build_dir))
	$(call REMOVE,include/catch2/)

.PHONY: reset-catch2
