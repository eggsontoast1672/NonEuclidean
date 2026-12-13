default: build-odin

build:
  cmake -S cpp -B build/cpp -DCMAKE_CXX_COMPILER=g++
  cmake --build build/cpp

run: build
  cd {{justfile_directory()}} && ./build/cpp/non-euclidean

build-odin:
  mkdir --parents build/odin
  odin build odin -out:build/odin/non-euclidean

run-odin: build-odin
  cd {{justfile_directory()}} && ./build/odin/non-euclidean
