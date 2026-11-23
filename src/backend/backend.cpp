#include "backend/backend.hpp"

#include "prompt/prompt.hpp"

#include <cstdlib>
#include <stdexcept>
#include <string>

std::vector<std::string> Backend::split_line(std::string        line,
                                             const std::string& delimiter) {
      std::vector<std::string> fields;
      size_t                   pos {0};
      std::string              token;

      while ((pos = line.find(delimiter)) != std::string::npos) {
            token = line.substr(0, pos);
            fields.push_back(token);
            line = line.substr(pos + delimiter.length());
      }

      if (line.begin() < line.end()) {
            fields.push_back(line);
      }

      return fields;
}

Prompt Backend::new_question() {

      last_fetched_line = split_line(db.read_random_line());

      if (last_fetched_line.size() <= 1) {
            throw std::length_error {
            "Backend::new_question(): Database format appears incorrect.\n"};
      }

      auto answer_list {last_fetched_line};

      Prompt prompt {question_format, answer_list};

      return prompt;
}
