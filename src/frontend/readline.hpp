#pragma once

#include <isocline.h>
#include <memory>
#include <optional>
#include <string>

namespace Frontend::RL {
      using Read_Line_Ptr = std::unique_ptr<char, decltype(&free)>;

      inline std::optional<std::string> read_line() {
            if (const Read_Line_Ptr c_str {ic_readline(""), free}) {
                  return std::string {c_str.get()};
            }
            return std::nullopt;
      }
}
