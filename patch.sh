#!/bin/bash

# Makefile translated from build2 system by Deepseek
cat > Makefile << 'EOF'
# Compiler and flags
CXX      ?= g++
CXXFLAGS  = -Wall -Wextra -Wformat=2 -Wstrict-aliasing=2 -Wold-style-cast \
            -Wconversion -Wundef -Wmissing-declarations -Wredundant-decls \
            -fno-common -fstrict-aliasing -D_FILE_OFFSET_BITS=64 \
            -I. -MMD -MP
CXXFLAGS += -std=c++23

# Dependencies via pkg-config (only libxml2 and zlib)
PKG_CONFIG      ?= pkg-config
LIBXML_CFLAGS   := $(shell $(PKG_CONFIG) --cflags libxml-2.0 2>/dev/null)
LIBXML_LIBS     := $(shell $(PKG_CONFIG) --libs libxml-2.0 2>/dev/null)
ZLIB_CFLAGS     := $(shell $(PKG_CONFIG) --cflags zlib 2>/dev/null)
ZLIB_LIBS       := $(shell $(PKG_CONFIG) --libs zlib 2>/dev/null)

CXXFLAGS += $(LIBXML_CFLAGS) $(ZLIB_CFLAGS)
LDFLAGS   = $(LIBXML_LIBS) $(ZLIB_LIBS)

# Library name
LIB_MCWUTIL      = $(LIB_DIR)/libmcwutil.a

# Directory structure
SRC_DIR   = .
BUILD_DIR = build
OBJ_DIR   = $(BUILD_DIR)/obj
LIB_DIR   = $(BUILD_DIR)/lib
BIN_DIR   = $(BUILD_DIR)/bin

# Source files (exclude test files and main.cpp)
LIB_SOURCES   := $(shell find mcwutil -type f -name "*.cpp" ! -name "main.cpp" ! -name "*.test.cpp")
MAIN_SOURCE   := mcwutil/main.cpp

# Object files
LIB_OBJECTS   := $(addprefix $(OBJ_DIR)/, $(LIB_SOURCES:.cpp=.o))
MAIN_OBJECT   := $(OBJ_DIR)/mcwutil/main.o

# Default target
all: $(BIN_DIR)/mcwutil

# Create build directories
$(OBJ_DIR) $(LIB_DIR) $(BIN_DIR):
	mkdir -p $@

# Main executable
$(BIN_DIR)/mcwutil: $(MAIN_OBJECT) $(LIB_MCWUTIL) | $(BIN_DIR)
	$(CXX) -o $@ $(MAIN_OBJECT) $(LIB_MCWUTIL) $(LDFLAGS)

# Main library
$(LIB_MCWUTIL): $(LIB_OBJECTS) | $(LIB_DIR)
	ar rcs $@ $^

# Pattern rule for compiling any .cpp to .o
$(OBJ_DIR)/%.o: %.cpp | $(OBJ_DIR)
	mkdir -p $(dir $@)
	$(CXX) $(CXXFLAGS) -c $< -o $@

# Clean everything
clean:
	rm -rf $(BUILD_DIR)

# Include auto-generated dependency files
-include $(LIB_OBJECTS:.o=.d) $(MAIN_OBJECT:.o=.d)

.PHONY: all clean
EOF

sed -i '/^void structured_error_handler/ s/xmlError/const xmlError/' mcwutil/util/xml.cpp

echo "Successfully patched!"
