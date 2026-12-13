build:
  cmake -S cpp -B build/cpp -DCMAKE_CXX_COMPILER=g++
  cmake --build build/cpp

run: build
  cd {{justfile_directory()}} && ./build/cpp/non-euclidean
