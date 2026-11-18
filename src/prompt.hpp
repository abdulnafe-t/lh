#pragma once

#include <string>
#include <vector>

struct Prompt {
      std::vector<std::string>* successive_questions;

      inline static size_t next_question {0};
};
