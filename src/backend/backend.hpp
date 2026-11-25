#pragma once

#include "backend/dbio/dbio.hpp"
#include "prompt/prompt.hpp"

#include <string>
#include <vector>

class Backend {
private:
      DB_IO db;

      std::vector<std::string_view> question_format;
      std::vector<std::string_view> last_fetched_line;

      static std::vector<std::string_view>
      split_line(std::string_view line, const std::string& delimiter = " ");

public:
      explicit Backend(const std::string& path)
        : db {path} {
            question_format = split_line(db.read_first_line());
      }

      Prompt new_question();
};
