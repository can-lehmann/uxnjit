CFLAGS := $(shell llvm-config --cflags --libs)

GENERATED := jitir.hpp jitir_llvmapi.hpp genext.hpp generated.inc.hpp
HEADER_FILES := \
	$(wildcard modules/metajit.cpp/*.hpp) \
	$(addprefix modules/metajit.cpp/,$(GENERATED)) \
	modules/lwir.cpp/lwir_utils.hpp

all: bin/main bin/uxn.ll

run: bin/main bin/uxn.ll
	$^

bin/main: src/main.cpp src/uxn.h ${HEADER_FILES} | bin
	clang++ -o $@ $< ${CFLAGS}

.PHONY: headers
$(addprefix modules/metajit.cpp/,$(GENERATED)): headers

headers:
	$(MAKE) -C modules/metajit.cpp $(GENERATED)

bin/uxn.ll: src/uxn.c src/uxn.h | bin
	clang -O2 -S -emit-llvm -o $@ $<
	opt -S --passes=lower-switch $@ -o $@

bin:
	mkdir -p bin

clean:
	-rm -rf bin/*
	mkdir bin
