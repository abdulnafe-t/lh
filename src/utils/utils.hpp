#pragma once

#include <ranges>
#include <string_view>
#include <vector>

namespace Utils {
      inline std::vector<std::string_view>
      split_line(std::string_view line, const std::string& delimiter = " ") {

            return line
                   | std::views::split(delimiter)
                   | std::views::transform([](auto field) {
                           return std::string_view {field};
                     })
                   | std::ranges::to<std::vector>();
      }
};
