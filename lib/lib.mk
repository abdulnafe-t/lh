CPPFLAGS += -I$(lib_dir)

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
