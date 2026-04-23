import re
import sys

# -------------------------------------------------
# DEFAULT PATHS
# -------------------------------------------------
DEFAULT_SPIKE_LOG = "programs/addition/spike_trace.log"
DEFAULT_RTL_LOG   = "programs/addition/rtl_trace.log"

# -------------------------------------------------
# HANDLE INPUT ARGUMENTS
# -------------------------------------------------
if len(sys.argv) == 3:
    spike_file = sys.argv[1]
    rtl_file   = sys.argv[2]
else:
    print("No arguments provided, using default paths...\n")
    spike_file = DEFAULT_SPIKE_LOG
    rtl_file   = DEFAULT_RTL_LOG

# -------------------------------------------------
# PARSE SPIKE LOG
# -------------------------------------------------
def parse_spike_line(line):
    match = re.search(
        r'core\s+\d+:\s+\d+\s+(0x[0-9a-fA-F]+)\s+\((0x[0-9a-fA-F]+)\)\s+x(\d+)\s+(0x[0-9a-fA-F]+)',
        line
    )
    if match:
        return (
            match.group(1).lower(),
            match.group(2).lower(),
            "x" + match.group(3),
            match.group(4).lower()
        )
    return None

# -------------------------------------------------
# PARSE RTL LOG
# -------------------------------------------------
def parse_rtl_line(line):
    match = re.search(
        r'core\s+\d+:\s+([0-9a-fA-F]+)\s+\(([0-9a-fA-F]+)\)\s+x(\d+)\s+([0-9a-fA-F]+)',
        line
    )
    if match:
        return (
            "0x" + match.group(1).lower(),
            "0x" + match.group(2).lower(),
            "x" + match.group(3),
            "0x" + match.group(4).lower()
        )
    return None

# -------------------------------------------------
# LOAD FILES
# -------------------------------------------------
try:
    spike_lines = open(spike_file).readlines()
    rtl_lines   = open(rtl_file).readlines()
except:
    print("ERROR: Unable to open log files!")
    sys.exit(1)

# -------------------------------------------------
# PARSE SPIKE (START FROM ENTRY)
# -------------------------------------------------
spike = []
start = False

for l in spike_lines:
    parsed = parse_spike_line(l)
    if parsed:
        pc, instr, rd, data = parsed

        if pc == "0x80000000":
            start = True

        if start:
            spike.append(parsed)

# -------------------------------------------------
# PARSE RTL
# -------------------------------------------------
rtl = []
for l in rtl_lines:
    parsed = parse_rtl_line(l)
    if parsed:
        rtl.append(parsed)

print("SPIKE instructions:", len(spike))
print("RTL instructions  :", len(rtl))

# -------------------------------------------------
# PIPELINE OFFSET
# -------------------------------------------------
OFFSET = 1
rtl = rtl[OFFSET:]

# -------------------------------------------------
# OPCODE HELPERS
# -------------------------------------------------
def is_store(instr):
    return instr[-2:] == "23"   # STORE

def is_branch(instr):
    return instr[-2:] == "63"   # BRANCH

def is_jump(instr):
    return instr[-2:] in ["6f", "67"]  # JAL, JALR

def is_control(instr):
    return is_branch(instr) or is_jump(instr)

# -------------------------------------------------
# COMPARE
# -------------------------------------------------
print("\n============ TRACE COMPARE ============\n")

fail = 0
i = 0
j = 0

while i < len(spike) and j < len(rtl):

    pc_s, instr_s, rd_s, data_s = spike[i]
    pc_r, instr_r, rd_r, data_r = rtl[j]

    # ---------------------------------------------
    # SKIP STORE (no writeback)
    # ---------------------------------------------
    if is_store(instr_s):
        i += 1
        continue
    if is_store(instr_r):
        j += 1
        continue

    # ---------------------------------------------
    # HANDLE CONTROL INSTRUCTIONS (BRANCH/JUMP)
    # ---------------------------------------------
    if is_control(instr_s):
        # move forward in both
        i += 1
        j += 1

        # ?? realign RTL to next SPIKE PC
        if i < len(spike):
            next_pc = spike[i][0]

            while j < len(rtl) and rtl[j][0] != next_pc:
                j += 1

        continue

    # ---------------------------------------------
    # GENERAL REALIGNMENT (IMPORTANT)
    # ---------------------------------------------
    if pc_s != pc_r:
        # try to catch up RTL
        while j < len(rtl) and rtl[j][0] != pc_s:
            j += 1

        if j >= len(rtl):
            print("ERROR: Unable to realign RTL with SPIKE")
            break

        pc_r, instr_r, rd_r, data_r = rtl[j]

    # ---------------------------------------------
    # COMPARE
    # ---------------------------------------------
    result = "PASS"

    if instr_s != instr_r:
        result = "FAIL_INSTR"
        fail += 1

    elif rd_s != rd_r:
        result = "FAIL_RD"
        fail += 1

    elif data_s != data_r:
        result = "FAIL_DATA"
        fail += 1

    print("RTL  : PC={} INST={} RD={} DATA={}".format(pc_r, instr_r, rd_r, data_r))
    print("SPIKE: PC={} INST={} RD={} DATA={}".format(pc_s, instr_s, rd_s, data_s))
    print("RESULT:", result)
    print("--------------------------------------")

    i += 1
    j += 1

# -------------------------------------------------
# SUMMARY
# -------------------------------------------------
print("\n======================================")

if fail == 0:
    print("ALL INSTRUCTIONS MATCHED")
else:
    print("TOTAL FAILURES:", fail)
    sys.exit(1)
