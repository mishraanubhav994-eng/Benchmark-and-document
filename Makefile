CXX ?= g++
CXXFLAGS = -O2 -std=c++17 -Wall -Wextra -pedantic
ARGS = data/practice-data.csv data/synthetic_vehicles.csv output

allocator: src/main.cpp
	$(CXX) $(CXXFLAGS) $< -o $@

run: allocator
	mkdir -p output
	./allocator $(ARGS)

test: allocator
	bash tests/run_tests.sh

clean:
	rm -f allocator

bench: allocator
	bash bench/run_benchmark.sh
