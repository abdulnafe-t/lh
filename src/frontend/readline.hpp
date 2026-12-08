#pragma once

#include <cstdlib>
#include <memory>
#include <optional>
#include <readline/readline.h>

namespace Frontend::RL {
      using Read_Line_Ptr = std::unique_ptr<char, decltype(&free)>;

      inline std::optional<std::string> read_line() {
            if (Read_Line_Ptr c_str {readline(""), std::free}) {
                  std::string str {c_str.get()};
                  return str;
            }
            return std::nullopt;
      }
}
