#pragma once

#include <cstdlib>
#include <fstream>
#include <iostream>
#include <string>
#include <vector>

using namespace std::string_literals;

class DB_IO {
      std::string              db_path;
      std::vector<std::string> lines;

public:
      explicit DB_IO(std::string path);

      std::string              read_random_line() const;
      std::vector<std::string> read_all() const;

      void add_entry(const std::string& new_entry);
      void remove_entry(const std::string& entry);
};
