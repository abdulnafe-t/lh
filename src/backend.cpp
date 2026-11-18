#include "backend.hpp"

#include "prompt.hpp"
#include "results.hpp"

#include <algorithm>
#include <cstdlib>
#include <ranges>
#include <stdexcept>
#include <string>
#include <string_view>

using namespace std::string_literals;

Results Backend::test_answer(const std::string& ans) {
      auto is_right {
      std::ranges::contains(
      real_answer
      | std::ranges::views::split(',')
      | std::views::transform([](auto field) { return std::string_view(field); }),
      ans),
      };

      if (is_right) {
            return {.is_good_answer = is_right, .real_answer = {}};
      }

      return {.is_good_answer = false, .real_answer = real_answer};
}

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

      last_fetched_fields = split_line(db.read_random_line());

      if (last_fetched_fields.size() <= 1) {
            throw std::length_error {
            "Backend::new_question(): Database format appears incorrect.\n"};
      }

      auto chosen_field {
      1 + (static_cast<size_t>(std::rand()) % (last_fetched_fields.size() - 1))};

      real_answer = last_fetched_fields[chosen_field];

      field_format[0] = last_fetched_fields[0];

      Prompt::next_question = chosen_field;

      return {&field_format};
}
