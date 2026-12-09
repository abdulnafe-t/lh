#ifdef __SANITIZE_ADDRESS__
extern "C" const char* __asan_default_options() {
      return "verbosity=0:check_initialization_order=true";
}
#endif
