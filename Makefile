APP := AssemblyTicTacToe.app
CONTENTS := $(APP)/Contents
BINARY := $(CONTENTS)/MacOS/AssemblyTicTacToe
SOURCE := tic_tac_toe.s
PLIST := Info.plist

.PHONY: all run clean

all: $(BINARY)

$(BINARY): $(SOURCE) $(PLIST)
	mkdir -p "$(CONTENTS)/MacOS"
	xcrun --sdk macosx clang \
		-arch arm64 \
		-mmacosx-version-min=14.0 \
		-Wl,-no_warn_duplicate_libraries \
		-framework AppKit \
		-framework Foundation \
		"$(SOURCE)" -o "$(BINARY)"
	cp "$(PLIST)" "$(CONTENTS)/Info.plist"
	codesign --force --sign - "$(APP)"

run: all
	open "$(APP)"

clean:
	rm -rf "$(APP)"
