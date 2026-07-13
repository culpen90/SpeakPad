.PHONY: project build test run install clean

project:
	xcodegen generate

build:
	./Scripts/build.sh

test:
	./Scripts/test.sh

run:
	./Scripts/run.sh

install:
	./Scripts/install.sh

clean:
	rm -rf .build
