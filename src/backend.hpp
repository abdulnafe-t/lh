#pragma once

#include "dbio.hpp"
#include "prompt.hpp"

#include <string>
#include <vector>

class Backend {
private:
      DB_IO db;

      std::vector<std::string> question_format;
      std::vector<std::string> last_fetched_line;

      static std::vector<std::string> split_line(std::string        line,
                                                 const std::string& delimiter = " ");

public:
      explicit Backend(const std::string& path)
        : db {path} {
            question_format = split_line(db.read_first_line());
      }

      Prompt new_question();
};
