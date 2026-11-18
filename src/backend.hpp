#pragma once

#include "dbio.hpp"
#include "results.hpp"

#include <string>
#include <string_view>
#include <vector>

class Backend {
private:
      DB_IO db;

      std::vector<std::string> field_format;
      std::vector<std::string> last_fetched_fields;
      std::string              real_answer;

      static std::vector<std::string> split_line(std::string        line,
                                                 const std::string& delimiter = " ");

public:
      explicit Backend(const std::string& path)
        : db {path} {
            field_format = split_line(db.read_first_line());
      }

      size_t  score {0};
      Results test_answer(const std::string& ans);

      std::string_view new_question();
};
