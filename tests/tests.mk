# ==============================================================================
# === Variables
# ==============================================================================

# --- Test configurations ------------------------------------------------------

# Main-build configurations that get a test suite
test_configs := deb

# --- Files & directories ------------------------------------------------------

test_build_dir := $(build_dir)/tests

test_src      := $(shell find "$(test_dir)" -name "*.test.cpp")
test_src_dirs := $(shell find "$(test_dir)" -type d)

define prepare_test
$(1)_test_dir     := $(test_build_dir)/$(notdir $($(1)_dir))
$(1)_test_target  := $(test_build_dir)/$(notdir	\
$($(1)_dir))/$(target_name)_tests
$(1)_test_objects := $$(patsubst $(test_dir)/%.cpp,$(test_build_dir)/$(notdir	\
$($(1)_dir))/%.$($(1)_objext),$(test_src))
$(1)_test_deps    := $$($(1)_test_objects:.$($(1)_objext)=.d)
$(1)_test_sut     := $$(filter-out $($(1)_dir)/main.$($(1)_objext),$$($(1)_objects))
endef

define build_test
$($(1)_test_target): build_flags = $($(1)_flags)
$($(1)_test_target): LDLIBS += -lCatch2Main -lCatch2
$($(1)_test_target): $($(1)_test_objects) $($(1)_test_sut) $(test_src_dirs)	\
$(src_dirs) | $$$$(dir $$$$@)
	$$(link)
	$$(message) Linked "$$@"

$($(1)_test_dir)/%.$($(1)_objext): build_flags = $($(1)_flags)
$($(1)_test_dir)/%.$($(1)_objext): cdb_flags =
$($(1)_test_dir)/%.$($(1)_objext): CPPFLAGS += -I$(test_dir)
$($(1)_test_dir)/%.$($(1)_objext): $(test_dir)/%.cpp $($(1)_test_dir)/%.d Makefile	\
$(test_dir)/tests.mk | $$$$(dir $$$$@)
	$$(compile)
	$$(postcompile)

$($(1)_test_deps):
endef

$(foreach c,$(test_configs),$(eval $(call prepare_test,$(c))))
$(foreach c,$(test_configs),$(eval $(call build_test,$(c))))

# ==============================================================================
# === Rules
# ==============================================================================

# --- Test ---------------------------------------------------------------------

.PHONY: build-tests-debug
## Build test suite
build-tests-debug: $(deb_test_target)

.PHONY: run-tests-debug
## Run the test suite
run-tests-debug: $(deb_test_target)
	"./$(deb_test_target)"

.PHONY: build-tests
## Equivalent to ‘make build-tests-debug’
build-tests: build-tests-debug

.PHONY: run-tests
## Equivalent to ‘make run-tests-debug’
run-tests: run-tests-debug

# --- Clean --------------------------------------------------------------------

clean: clean-tests

.PHONY: clean-tests
## Clean up the tests subdirectory. Part of ‘make clean’
clean-tests:
	$(call remove,$(test_build_dir))

include $(wildcard $(foreach c,$(test_configs),$($(c)_test_deps)))
