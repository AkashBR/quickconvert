.PHONY: build install uninstall lint test clean

build:
	./src/build.sh

install:
	./install.sh

uninstall:
	./uninstall.sh

lint:
	shellcheck src/build.sh install.sh uninstall.sh

test: build
	./tests/validate.sh

clean:
	rm -rf build
