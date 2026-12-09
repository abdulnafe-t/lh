CPPFLAGS += -I$(third_party_dir)

linenoise_obj := $(BUILD_DIR)/third_party/linenoise/linenoise.o

$(REL_TARGET) $(DEB_TARGET) $(ASAN_TARGET) $(DEB_TEST_TARGET)	\
$(ASAN_TEST_TARGET): $(linenoise_obj)

.PHONY: linenoise
linenoise: $(linenoise_obj)

$(linenoise_obj): CXX = $(CC)
$(linenoise_obj): BUILDFLAGS = -std=gnu17 -Wall -Wextra -O2 -g
$(linenoise_obj): $(third_party_dir)/linenoise/linenoise.c | $$(dir $$@)
	$(COMPILE)
	$(POSTCOMPILE)

include $(wildcard $(linenoise_obj:.o=.d))
