.POSIX:
.DELETE_ON_ERROR:
MAKEFLAGS += --warn-undefined-variables
MAKEFLAGS += --no-builtin-rules

.PHONY: clean dev

SRC_DIR        := src
BUILD_DIR      := build
BIN_OUTPUT     := ${BUILD_DIR}/yamaha_dx97.bin
INPUT_ASM      := ${SRC_DIR}/yamaha_dx97.asm
SOURCES        := $(shell find ${SRC_DIR} -name '*.asm')
LISTING_TXT    := listing.txt
SYMBOLS_TXT    := symbols.txt

EPROM_TYPE     := M27128A@DIP28

all: ${BIN_OUTPUT}

DASM_BUILD_COMMAND := dasm ${INPUT_ASM} -f3 -o${BIN_OUTPUT}

# The build directory is order-only, so that its timestamp changing (when
# anything is added to it) doesn't trigger a rebuild.
${BIN_OUTPUT}: ${SOURCES} | ${BUILD_DIR}
	${DASM_BUILD_COMMAND}

dev: ${BUILD_DIR}
	${DASM_BUILD_COMMAND} -v4 -l${LISTING_TXT} -s${SYMBOLS_TXT}

verify_checksum: ${BIN_OUTPUT}
	./etc/get_checksum_remainder_byte

${BUILD_DIR}:
	mkdir -p ${BUILD_DIR}

burn: ${BIN_OUTPUT}
	minipro -p "${EPROM_TYPE}" -w ${BIN_OUTPUT}

burn_pin_test:
	minipro -p "${EPROM_TYPE}" --pin_check

burn_verify:
	minipro -p "${EPROM_TYPE}" --verify ${BIN_OUTPUT}

clean:
	rm -rf ${BUILD_DIR}

lint:
	./etc/lint_all_files
