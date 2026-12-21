CXXFLAGS = -std=c++17 -Wall -Wextra -pedantic
CPPFLAGS = -I$(shell pg_config --includedir)
LDLIBS = -lpq

autoservice: src/main.cpp
	$(CXX) $(CPPFLAGS) $(CXXFLAGS) $< -o $@ $(LDLIBS)

.PHONY: clean
clean:
	rm -f autoservice
