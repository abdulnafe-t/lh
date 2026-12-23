#pragma once

#include <algorithm>
#include <cstdlib>
#include <filesystem>
#include <random>
#include <ranges>
#include <stdexcept>
#include <string>
#include <string_view>
#include <vector>

namespace Utils {
      using namespace std::string_literals;
      using namespace std::string_view_literals;

      inline std::vector<std::string_view>
      split_line(std::string_view line, const std::string& delimiter = "\t") {
            return line
                   | std::views::split(delimiter)
                   | std::views::filter([](auto field) {
                           return !field.empty();
                     })
                   | std::views::transform([](auto field) {
                           return std::string_view {field};
                     })
                   | std::ranges::to<std::vector>();
      }

      inline void trim_in_place(std::string&           str,
                                const std::string_view whitespace = " \t") {
            str.erase(0, str.find_first_not_of(whitespace));
            const std::size_t end = str.find_last_not_of(whitespace);
            if (end != std::string::npos) {
                  str.erase(end + 1);
            } else {
                  str.clear();
            }
      }

      inline std::filesystem::path find_db(std::string_view lang) {
            const auto file_name {std::string {lang} + ".txt"};

            struct Platform {
                  const char* config_env;
                  const char* home_env;
                  const char* home_config_dir;
            };

#ifdef _WIN32
            constexpr Platform platform {.config_env      = "APPDATA",
                                         .home_env        = "USERPROFILE",
                                         .home_config_dir = "AppData\\Roaming"};
#else
            constexpr Platform platform {.config_env      = "XDG_CONFIG_HOME",
                                         .home_env        = "HOME",
                                         .home_config_dir = ".config"};
#endif

            constexpr auto db_dir {"lh"sv};
            constexpr auto db_subdir {"data"sv};

            std::vector<std::filesystem::path> to_search;

            if (const auto* config_dir {std::getenv(platform.config_env)};
                config_dir != nullptr && *config_dir != '\0') {
                  to_search.push_back(std::filesystem::path {config_dir}
                                      / db_dir / db_subdir / file_name);
            }

            if (const auto* home {std::getenv(platform.home_env)};
                home != nullptr && *home != '\0') {
                  const std::filesystem::path home_path {home};
                  to_search.push_back(home_path / platform.home_config_dir
                                      / db_dir / db_subdir / file_name);
                  to_search.push_back(home_path / file_name);
            }

            if (to_search.empty()) {
                  throw std::runtime_error {"Utils::find_db: neither "s
                                            + platform.config_env + " nor "
                                            + platform.home_env + " is set."};
            }

            if (const auto it {
                std::ranges::find_if(to_search,
                                     [](const auto& path) {
                                           return std::filesystem::exists(path);
                                     })};
                it != to_search.end()) {

                  return *it;
            }

            auto message {"Utils::find_db: no db found for '"
                          + std::string {lang} + "'. Tried:"};
            for (const auto& path : to_search) {
                  message += "\n" + path.string();
            }

            throw std::runtime_error {message};
      }

      namespace Random {
            inline std::size_t get(std::size_t min, std::size_t max) {
                  static std::mt19937 mt {std::random_device {}()};
                  return std::uniform_int_distribution {min, max}(mt);
            }
      };
};
