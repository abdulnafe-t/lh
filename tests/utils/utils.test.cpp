#include "utils/utils.hpp"

#include <catch2/catch_test_macros.hpp>
#include <catch2/matchers/catch_matchers.hpp>
#include <catch2/matchers/catch_matchers_string.hpp>
#include <cstdlib>
#include <filesystem>
#include <fstream>
#include <optional>
#include <stdexcept>
#include <string_view>
#include <system_error>
#include <vector>

TEST_CASE(
"Utils::split_line splits on the given delimiter, defaulting to space.") {
      CHECK(Utils::split_line("A B C")
            == std::vector<std::string_view> {"A", "B", "C"});

      CHECK(Utils::split_line("A,B,C", ",")
            == std::vector<std::string_view> {"A", "B", "C"});

      CHECK(Utils::split_line("A B C", ",")
            == std::vector<std::string_view> {"A B C"});
}

TEST_CASE("Utils::split_line filters out empty fields.") {
      CHECK(Utils::split_line("A     B C")
            == std::vector<std::string_view> {"A", "B", "C"});
}

class Find_DB_Fixture {
private:
      std::optional<std::string> old_xdg;
      std::optional<std::string> old_home;

      static std::optional<std::string> read(const char* key) {
            if (const auto* value {std::getenv(key)}; value != nullptr) {
                  return std::string {value};
            }
            return std::nullopt;
      }

      static void set(const char* key, const std::string& value) {
            if (setenv(key, value.c_str(), 1) != 0) {
                  throw std::runtime_error {"find-db test: setenv failed"};
            }
      }

public:
      const std::filesystem::path root {std::filesystem::temp_directory_path()
                                        / "find-db-test"};
      const std::filesystem::path xdg {root / "xdg"};
      const std::filesystem::path home {root / "home"};

      Find_DB_Fixture() {
            std::error_code ec;
            std::filesystem::remove_all(root, ec);
            std::filesystem::create_directories(xdg, ec);
            std::filesystem::create_directories(home, ec);

            old_xdg  = read("XDG_CONFIG_HOME");
            old_home = read("HOME");
            set("XDG_CONFIG_HOME", xdg.string());
            set("HOME", home.string());
      }

      ~Find_DB_Fixture() {
            if (old_xdg) {
                  setenv("XDG_CONFIG_HOME", old_xdg->c_str(), 1);
            } else {
                  unsetenv("XDG_CONFIG_HOME");
            }
            if (old_home) {
                  setenv("HOME", old_home->c_str(), 1);
            } else {
                  unsetenv("HOME");
            }

            std::error_code ec;
            std::filesystem::remove_all(root, ec);
      }

      static void unset_xdg() {
            unsetenv("XDG_CONFIG_HOME");
      }

      static void unset_home() {
            unsetenv("HOME");
      }
      static void unset_all() {
            unset_xdg();
            unset_home();
      }

      static std::filesystem::path
      create_db(const std::filesystem::path& path) {
            std::filesystem::create_directories(path.parent_path());
            std::ofstream out {path};
            out.close();
            return path;
      }
};

TEST_CASE("Utils::find_db searches XDG, then HOME/.config, then HOME.") {
      auto fix {Find_DB_Fixture {}};

      const auto xdg_db {
      Find_DB_Fixture::create_db(fix.xdg / "lh/data/en.txt")};
      const auto home_cfg_db {
      Find_DB_Fixture::create_db(fix.home / ".config/lh/data/en.txt")};
      const auto home_db {Find_DB_Fixture::create_db(fix.home / "en.txt")};

      CHECK(Utils::find_db("en") == xdg_db);
      std::filesystem::remove(xdg_db);
      CHECK(Utils::find_db("en") == home_cfg_db);
      std::filesystem::remove(home_cfg_db);
      CHECK(Utils::find_db("en") == home_db);
}

TEST_CASE("Utils::find_db throws when no DB matching the language is found.") {
      auto fix {Find_DB_Fixture {}};

      Find_DB_Fixture::create_db(fix.home / "zh.txt");

      CHECK_THROWS(Utils::find_db("fr"));
}

TEST_CASE(
"Utils::find_db throws when neither HOME nor XDG_CONFIG_HOME is set.") {
      auto fix {Find_DB_Fixture {}};
      Find_DB_Fixture::unset_all();
      CHECK_THROWS(Utils::find_db("zh"));
}
