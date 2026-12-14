CXX ?= x86_64-w64-mingw32-g++
FLEX ?= win_flex
BISON ?= win_bison

ifeq ($(OS),Windows_NT)
	EXE := .exe
	MKDIR := powershell.exe -NoProfile -NonInteractive -Command "New-Item -ItemType Directory -Force -Path build | Out-Null"
	RMDIR := powershell.exe -NoProfile -NonInteractive -Command "if (Test-Path build) { Remove-Item -Recurse -Force build }"
else
	EXE :=
	MKDIR := mkdir -p build
	RMDIR := rm -rf build
endif

CXXFLAGS := -std=c++17 -O2 -Wall -Wextra -Wpedantic -Isrc -Ibuild
TARGET := build/cfg2toml$(EXE)

GEN_LEX := build/lex.yy.cpp
GEN_PAR := build/parser.tab.cpp
GEN_HDR := build/parser.tab.hpp

SRCS := \
	src/main.cpp \
	src/evaluator.cpp \
	src/toml_serializer.cpp

OBJS := $(SRCS:src/%.cpp=build/%.o) build/lex.yy.o build/parser.tab.o

.PHONY: all test clean

all: $(TARGET)

$(TARGET): $(OBJS)
	$(CXX) $(CXXFLAGS) -o $@ $^ -lm

build:
	$(MKDIR)

$(GEN_HDR) $(GEN_PAR): src/parser.y | build
	$(BISON) -d -o $(GEN_PAR) src/parser.y

$(GEN_LEX): src/lexer.l $(GEN_HDR) | build
	$(FLEX) -o $(GEN_LEX) src/lexer.l

build/parser.tab.o: $(GEN_PAR) $(GEN_HDR)
	$(CXX) $(CXXFLAGS) -Wno-unused-function -Wno-unused-but-set-variable -c -o $@ $<

build/lex.yy.o: $(GEN_LEX) $(GEN_HDR)
	$(CXX) $(CXXFLAGS) -Wno-unused-function -c -o $@ $<

build/%.o: src/%.cpp $(GEN_HDR) | build
	$(CXX) $(CXXFLAGS) -c -o $@ $<

test: $(TARGET)
	bash tests/run_tests.sh "$(TARGET)"

clean:
	$(RMDIR)