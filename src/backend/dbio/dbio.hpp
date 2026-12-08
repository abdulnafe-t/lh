#pragma once

#include <cstdlib>
#include <filesystem>
#include <string>
#include <string_view>
#include <utility>
#include <vector>

using namespace std::string_literals;

class DB_IO {
private:
      std::filesystem::path    db_path;
      std::vector<std::string> lines;

public:
      explicit DB_IO(std::filesystem::path path);

      [[nodiscard]] std::pair<std::string_view, std::size_t>
                                     read_random_line() const;
      [[nodiscard]] std::string_view read_first_line() const;

      [[nodiscard]] std::size_t get_db_size() const;
};
