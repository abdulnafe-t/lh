#pragma once

#include "backend/dbio/dbio.hpp"
#include "prompt/prompt.hpp"
#include "utils/utils.hpp"

#include <string>
#include <vector>

class Backend {
private:
      DB_IO db;

      std::vector<std::string_view> question_format;
      std::vector<std::string_view> last_fetched_line;

      std::vector<std::string_view> mistakes;

public:
      explicit Backend(const std::string& path)
        : db {path} {
            question_format = Utils::split_line(db.read_first_line());
      }

      Prompt new_question();

      void                            add_mistake(const std::string_view& word);
      const std::vector<std::string_view>& get_mistakes();
};
