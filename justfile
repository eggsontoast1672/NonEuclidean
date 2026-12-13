default: build-odin

build:
  cmake -S cpp -B build/cpp -DCMAKE_CXX_COMPILER=g++ -DCMAKE_EXPORT_COMPILE_COMMANDS=ON
  # I would rather just do this than configure my language server to search in a different
  # directory...
  ln -s {{justfile_directory()}}/build/cpp/compile_commands.json {{justfile_directory()}}/build
  cmake --build build/cpp

run: build
  cd {{justfile_directory()}} && ./build/cpp/non-euclidean

build-odin:
  mkdir --parents build/odin
  odin build odin -out:build/odin/non-euclidean

run-odin: build-odin
  cd {{justfile_directory()}} && ./build/odin/non-euclidean
