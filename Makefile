XLEN ?= 32
TEST ?= addition
SPIKE_RUN ?= 1

# -------------------------------------------------

# Paths

# -----------------------------------------------------

ROOT        = /home/sgeuser36/Desktop/spike/spike_basic44
RTL_DIR     =$(ROOT)/RTL
VERIF_DIR   = $(ROOT)/VERIFICATION
FW_DIR      = $(VERIF_DIR)/firmware
PROG_DIR    =/home/sgeuser36/Desktop/spike/spike_basic44//VERIFICATION/firmware/programs/$(TEST)

STARTUP     = /home/sgeuser36/Desktop/spike/spike_basic44/VERIFICATION/firmware/startup.s
LINKER      =/home/sgeuser36/Desktop/spike/spike_basic44/VERIFICATION/firmware/linker.ld
PROGRAM     =/home/sgeuser36/Desktop/spike/spike_basic44/VERIFICATION/firmware/programs/addition/addition.c

ELF         = $(PROG_DIR)/$(TEST).elf
BIN         = $(PROG_DIR)/$(TEST).bin
HEX         = $(PROG_DIR)/$(TEST).hex

RTL_LOG     = /home/sgeuser36/Desktop/spike/spike_basic44/RTL/rtl_trace.log
SPIKE_LOG   = $(PROG_DIR)/spike_trace.log

# -------------------------------------------------

# Toolchain

# -------------------------------------------------

RISCV_PREFIX =/home/vv2trainee8/Desktop/Sourabh/review/spike/firmware/riscv64im/bin/riscv64-unknown-elf

RISCV_GCC     = $(RISCV_PREFIX)-gcc
RISCV_LD             = $(RISCV_PREFIX)-ld
RISCV_READELF        = $(RISCV_PREFIX)-readel
RISCV_OBJDUMP = $(RISCV_PREFIX)-objdump
RISCV_OBJCOPY = $(RISCV_PREFIX)-objcopy
RISCV_AR             = $(RISCV_PREFIX)-ar
PK_EXEPATH =/home/vv2trainee8/Desktop/Sourabh/review/spike/firmware/riscv64im/risc64-unknown-elf/bin


ARCH = -march=rv32i
ABI  = -mabi=ilp32

CFLAGS = $(ARCH) $(ABI) -O0 -static -nostdlib -Wall

# -------------------------------------------------

# Build

# -------------------------------------------------

all: build rtl spike compare

build:


	@echo "Building program..."

	$(RISCV_GCC) $(STARTUP)	$(PROGRAM) $(CFLAGS) -T $(LINKER) -o $(ELF)

	$(RISCV_OBJDUMP) -d $(ELF) > $(PROG_DIR)/$(TEST).objdump	

	$(RISCV_OBJCOPY) -O binary $(ELF) $(BIN)

	hexdump -v -e '1/4 "%08x\n"' $(BIN) > $(HEX)

	cp $(HEX) /home/sgeuser36/Desktop/spike/spike_basic44/RTL/addition.hex


# -------------------------------------------------

# Run RTL

# -------------------------------------------------

rtl:


	@echo "Running RTL simulation..."

	cd $(RTL_DIR) && \
	xrun -access +rwc -f compile.f

	cp $(RTL_LOG) $(PROG_DIR)/rtl_trace.log
	
# -------------------------------------------------

# Run Spike

# -------------------------------------------------

spike:


	@echo "Running Spike..."
	env LD_LIBRARY_PATH=$(HOME)/gcc-10-install/lib64:$$LD_LIBRARY_PATH \
	~/riscv-isa-sim/build/spike --log-commits --isa=RV32IC $(ELF) > $(SPIKE_LOG) 2>&1
	
	cp $(SPIKE_LOG) /home/sgeuser36/Desktop/spike/spike_basic44/VERIFICATION/firmware/spike_trace.log
	@echo "Run completed Spike..."

# -------------------------------------------------

# Compare logs

# -------------------------------------------------


compare:
	@echo "Running Spike vs RTL comparison..."
	@python compare.py
# -------------------------------------------------

# Clean

# -------------------------------------------------

clean:

	rm -f $(PROG_DIR)/*.elf
	rm -f $(PROG_DIR)/*.bin
	rm -f $(PROG_DIR)/*.hex
	rm -f $(PROG_DIR)/*.objdump
	rm -f $(SPIKE_LOG)

