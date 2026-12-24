#pragma once

#include "backend/dbio/dbio.hpp"
#include "results/results.hpp"

#include <cstddef>
#include <filesystem>
#include <optional>
#include <string_view>
#include <vector>

class Backend {
private:
      DB_IO db;

      std::vector<std::string_view> round_format;
      std::vector<std::size_t>      all_fetched_indices;

      std::vector<std::string_view> current_round;
      std::size_t                   current_round_line_index {};
      std::size_t                   last_asked_question {};

      std::vector<std::string_view> mistakes;

      void add_mistake(std::string_view word);

      void throw_if_db_invalid() const;

public:
      explicit Backend(const std::filesystem::path& path);

      ~Backend()                                     = default;
      Backend(Backend& other)                        = delete;
      Backend operator = (Backend& other)            = delete;
      Backend(Backend&& other) noexcept              = default;
      Backend& operator = (Backend&& other) noexcept = default;

      std::optional<std::string_view> new_round();

      std::optional<std::string_view> get_next_question();
      Results                         test_answer(std::string_view ans);
      [[nodiscard]] std::string_view  get_round_word() const;
      [[nodiscard]] const std::vector<std::string_view>& get_mistakes() const;
};
