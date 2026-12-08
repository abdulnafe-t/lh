#pragma once

#include <algorithm>
#include <cstdlib>
#include <filesystem>
#include <random>
#include <ranges>
#include <string>
#include <string_view>
#include <vector>

namespace Utils {
      inline constexpr std::string_view db_dir_name {"lh/data"};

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

            std::vector<std::filesystem::path> to_search;
            if (auto* xdg {std::getenv("XDG_CONFIG_HOME")}; xdg != nullptr) {
                  const std::filesystem::path xdg_path {xdg};
                  to_search.push_back(xdg_path / db_dir_name / file_name);
            }

            if (auto* home {std::getenv("HOME")}; home != nullptr) {

                  const std::filesystem::path home_path {home};
                  to_search.push_back(home_path / ".config" / db_dir_name
                                      / file_name);
                  to_search.push_back(home_path / file_name);
            }

            if (to_search.empty()) {
                  throw std::runtime_error {
                  "Utils::find_db: neither XDG_CONFIG_HOME nor HOME is set."};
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
                  message += "\n\t" + path.string();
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
