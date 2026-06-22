#!/usr/bin/env python3

import argparse
import re
import struct
from pathlib import Path


MASK32 = 0xFFFFFFFF

ALU_CTRL = {
    "ADD": "0000",
    "SUB": "0001",
    "SLL": "0010",
    "SLT": "0100",
    "SLTU": "0110",
    "XOR": "1000",
    "SRL": "1010",
    "SRA": "1011",
    "OR": "1100",
    "AND": "1110",
}

RESULT_SRC = {"ALU": "00", "MEM": "01", "PC4": "10"}
SRC_A = {"RS1": "00", "PC": "01", "ZERO": "10"}

TRACE_BEGIN = "    -- CPU TRACE GENERATED BEGIN"
TRACE_END = "    -- CPU TRACE GENERATED END"


def parse_args() -> argparse.Namespace:
    parser = argparse.ArgumentParser(
        description="Generate VHDL constants for the successful RV32I CPU trace."
    )
    parser.add_argument("--bin", required=True, dest="bin_path")
    parser.add_argument("--disasm", required=True, dest="disasm_path")
    parser.add_argument("--package", action="append", required=True, dest="packages")
    return parser.parse_args()


def sign_extend(value: int, bits: int) -> int:
    value &= (1 << bits) - 1
    if value & (1 << (bits - 1)):
        value -= 1 << bits
    return value


def signed32(value: int) -> int:
    return sign_extend(value, 32)


def imm_i(inst: int) -> int:
    return sign_extend(inst >> 20, 12) & MASK32


def imm_s(inst: int) -> int:
    value = ((inst >> 25) << 5) | ((inst >> 7) & 0x1F)
    return sign_extend(value, 12) & MASK32


def imm_b(inst: int) -> int:
    value = (
        (((inst >> 31) & 1) << 12)
        | (((inst >> 7) & 1) << 11)
        | (((inst >> 25) & 0x3F) << 5)
        | (((inst >> 8) & 0xF) << 1)
    )
    return sign_extend(value, 13) & MASK32


def imm_u(inst: int) -> int:
    return inst & 0xFFFFF000


def imm_j(inst: int) -> int:
    value = (
        (((inst >> 31) & 1) << 20)
        | (((inst >> 12) & 0xFF) << 12)
        | (((inst >> 20) & 1) << 11)
        | (((inst >> 21) & 0x3FF) << 1)
    )
    return sign_extend(value, 21) & MASK32


def parse_labels(disasm_path: Path) -> dict[str, int]:
    labels: dict[str, int] = {}
    pattern = re.compile(r"^([0-9a-fA-F]+) <([^>]+)>:$")

    for line in disasm_path.read_text(encoding="utf-8").splitlines():
        match = pattern.match(line.strip())
        if match:
            labels[match.group(2)] = int(match.group(1), 16)

    for required in ("main", "pass"):
        if required not in labels:
            raise SystemExit(f"Missing label '{required}' in {disasm_path}")

    return labels


def decode(inst: int, pc: int, registers: list[int]) -> dict[str, int | str]:
    opcode = inst & 0x7F
    rd = (inst >> 7) & 0x1F
    funct3 = (inst >> 12) & 0x7
    rs1 = (inst >> 15) & 0x1F
    rs2 = (inst >> 20) & 0x1F
    funct7 = (inst >> 25) & 0x7F

    case: dict[str, int | str] = {
        "name": "UNKNOWN",
        "rs1": rs1,
        "rs2": rs2,
        "rd": rd,
        "imm": imm_i(inst),
        "alu": "ADD",
        "result_src": "ALU",
        "alu_src": 0,
        "src_a": "RS1",
        "reg_write": 0,
        "mem_write": 0,
        "funct3": funct3,
    }

    if opcode == 0x33:
        operations = {
            0: "SUB" if funct7 & 0x20 else "ADD",
            1: "SLL",
            2: "SLT",
            3: "SLTU",
            4: "XOR",
            5: "SRA" if funct7 & 0x20 else "SRL",
            6: "OR",
            7: "AND",
        }
        case.update(name=operations[funct3], alu=operations[funct3], reg_write=1)
    elif opcode == 0x13:
        operations = {
            0: "ADD",
            1: "SLL",
            2: "SLT",
            3: "SLTU",
            4: "XOR",
            5: "SRA" if funct7 & 0x20 else "SRL",
            6: "OR",
            7: "AND",
        }
        operation = operations[funct3]
        case.update(
            name=operation + "I",
            alu=operation,
            alu_src=1,
            reg_write=1,
        )
    elif opcode == 0x03:
        names = {0: "LB", 1: "LH", 2: "LW", 4: "LBU", 5: "LHU"}
        case.update(
            name=names.get(funct3, "LOAD"),
            alu_src=1,
            reg_write=1,
            result_src="MEM",
        )
    elif opcode == 0x23:
        names = {0: "SB", 1: "SH", 2: "SW"}
        case.update(
            name=names.get(funct3, "STORE"),
            imm=imm_s(inst),
            alu_src=1,
            mem_write=1,
        )
    elif opcode == 0x63:
        names = {0: "BEQ", 1: "BNE", 4: "BLT", 5: "BGE", 6: "BLTU", 7: "BGEU"}
        case.update(name=names.get(funct3, "BRANCH"), imm=imm_b(inst), alu="SUB")
    elif opcode == 0x6F:
        case.update(
            name="JAL",
            imm=imm_j(inst),
            alu_src=1,
            src_a="PC",
            reg_write=1,
            result_src="PC4",
        )
    elif opcode == 0x67:
        case.update(
            name="JALR",
            alu_src=1,
            reg_write=1,
            result_src="PC4",
        )
    elif opcode == 0x37:
        case.update(
            name="LUI",
            imm=imm_u(inst),
            alu_src=1,
            src_a="ZERO",
            reg_write=1,
        )
    elif opcode == 0x17:
        case.update(
            name="AUIPC",
            imm=imm_u(inst),
            alu_src=1,
            src_a="PC",
            reg_write=1,
        )
    elif opcode == 0x0F:
        case["name"] = "FENCE"
    elif opcode == 0x73:
        case["name"] = "SYSTEM"

    rd1 = registers[rs1] & MASK32
    rd2 = registers[rs2] & MASK32
    src_a_name = str(case["src_a"])
    alu_in1 = rd1 if src_a_name == "RS1" else pc if src_a_name == "PC" else 0
    alu_in2 = int(case["imm"]) if int(case["alu_src"]) else rd2
    operation = str(case["alu"])

    if operation == "ADD":
        alu_result = alu_in1 + alu_in2
    elif operation == "SUB":
        alu_result = alu_in1 - alu_in2
    elif operation == "SLL":
        alu_result = alu_in1 << (alu_in2 & 0x1F)
    elif operation == "SLT":
        alu_result = int(signed32(alu_in1) < signed32(alu_in2))
    elif operation == "SLTU":
        alu_result = int((alu_in1 & MASK32) < (alu_in2 & MASK32))
    elif operation == "XOR":
        alu_result = alu_in1 ^ alu_in2
    elif operation == "SRL":
        alu_result = (alu_in1 & MASK32) >> (alu_in2 & 0x1F)
    elif operation == "SRA":
        alu_result = signed32(alu_in1) >> (alu_in2 & 0x1F)
    elif operation == "OR":
        alu_result = alu_in1 | alu_in2
    elif operation == "AND":
        alu_result = alu_in1 & alu_in2
    else:
        raise SystemExit(f"Unsupported ALU operation {operation}")

    alu_result &= MASK32
    case.update(
        rd1=rd1,
        rd2=rd2,
        alu_in1=alu_in1 & MASK32,
        alu_in2=alu_in2 & MASK32,
        alu_result=alu_result,
        store_data=rd2,
        zero=int(alu_result == 0),
        lt=int(signed32(alu_in1) < signed32(alu_in2)),
        ltu=int((alu_in1 & MASK32) < (alu_in2 & MASK32)),
    )
    return case


def read_word(memory: bytearray, address: int) -> int:
    base = address & 0xFFC
    return int.from_bytes(memory[base : base + 4], byteorder="little")


def load_value(memory: bytearray, address: int, funct3: int) -> int:
    raw_word = read_word(memory, address)
    byte_shift = (address & 0x3) * 8
    half_shift = (address & 0x2) * 8
    byte_value = (raw_word >> byte_shift) & 0xFF
    half_value = (raw_word >> half_shift) & 0xFFFF

    if funct3 == 0:
        return sign_extend(byte_value, 8) & MASK32
    if funct3 == 1:
        return sign_extend(half_value, 16) & MASK32
    if funct3 == 2:
        return raw_word
    if funct3 == 4:
        return byte_value
    if funct3 == 5:
        return half_value
    return raw_word


def store_value(memory: bytearray, address: int, value: int, funct3: int) -> None:
    address &= 0xFFF
    if funct3 == 0:
        memory[address] = value & 0xFF
    elif funct3 == 1:
        memory[address : address + 2] = (value & 0xFFFF).to_bytes(2, "little")
    else:
        memory[address : address + 4] = (value & MASK32).to_bytes(4, "little")


def execute_trace(binary: bytes, labels: dict[str, int]) -> list[dict[str, int | str]]:
    words = [
        struct.unpack_from("<I", binary, offset)[0]
        for offset in range(0, len(binary), 4)
    ]
    registers = [0] * 32
    memory = bytearray(4096)
    trace: list[dict[str, int | str]] = []
    seen: set[int] = set()
    pc = 0
    pass_visits = 0

    for _ in range(200_000):
        if pc // 4 >= len(words):
            raise SystemExit(f"PC 0x{pc:08X} is outside the firmware binary")

        inst = words[pc // 4]
        case = decode(inst, pc, registers)
        opcode = inst & 0x7F
        funct3 = int(case["funct3"])
        rd = int(case["rd"])
        next_pc = (pc + 4) & MASK32
        writeback = int(case["alu_result"])

        if opcode == 0x03:
            writeback = load_value(memory, int(case["alu_result"]), funct3)
        elif opcode == 0x23:
            address = int(case["alu_result"])
            if address <= 0xFFF:
                store_value(memory, address, int(case["store_data"]), funct3)
        elif opcode == 0x63:
            lhs = registers[int(case["rs1"])] & MASK32
            rhs = registers[int(case["rs2"])] & MASK32
            taken = {
                0: lhs == rhs,
                1: lhs != rhs,
                4: signed32(lhs) < signed32(rhs),
                5: signed32(lhs) >= signed32(rhs),
                6: lhs < rhs,
                7: lhs >= rhs,
            }[funct3]
            if taken:
                next_pc = (pc + signed32(int(case["imm"]))) & MASK32
        elif opcode == 0x6F:
            writeback = (pc + 4) & MASK32
            next_pc = (pc + signed32(int(case["imm"]))) & MASK32
        elif opcode == 0x67:
            writeback = (pc + 4) & MASK32
            next_pc = int(case["alu_result"]) & ~1

        case["writeback"] = writeback & MASK32

        if pc >= labels["main"] and pc not in seen:
            seen.add(pc)
            trace.append({"pc": pc, "inst": inst, **case})

        if int(case["reg_write"]) and rd != 0:
            registers[rd] = writeback & MASK32
        registers[0] = 0

        if pc == labels["pass"]:
            pass_visits += 1
            if pass_visits == 2:
                return trace

        pc = next_pc

    raise SystemExit("Execution did not reach the pass loop")


def bit(value: int) -> str:
    return f"'{value}'"


def hex32(value: int) -> str:
    return f'x"{value & MASK32:08X}"'


def vector(value: int, width: int) -> str:
    return f'"{value:0{width}b}"'


def render_trace_block(trace: list[dict[str, int | str]]) -> str:
    lines = [
        TRACE_BEGIN,
        "    type cpu_trace_case_t is record",
        "        name           : string(1 to 8);",
        "        pc             : std_logic_vector(31 downto 0);",
        "        inst           : std_logic_vector(31 downto 0);",
        "        rs1_addr       : std_logic_vector(4 downto 0);",
        "        rs2_addr       : std_logic_vector(4 downto 0);",
        "        rd_addr        : std_logic_vector(4 downto 0);",
        "        imm_ext        : std_logic_vector(31 downto 0);",
        "        alu_control    : std_logic_vector(3 downto 0);",
        "        alu_src        : std_logic;",
        "        src_a_select   : std_logic_vector(1 downto 0);",
        "        result_src     : std_logic_vector(1 downto 0);",
        "        reg_write      : std_logic;",
        "        mem_write      : std_logic;",
        "        mem_funct3     : std_logic_vector(2 downto 0);",
        "        rd1            : std_logic_vector(31 downto 0);",
        "        rd2            : std_logic_vector(31 downto 0);",
        "        alu_in1        : std_logic_vector(31 downto 0);",
        "        alu_in2        : std_logic_vector(31 downto 0);",
        "        alu_result     : std_logic_vector(31 downto 0);",
        "        writeback      : std_logic_vector(31 downto 0);",
        "        store_data     : std_logic_vector(31 downto 0);",
        "        zero           : std_logic;",
        "        lt             : std_logic;",
        "        ltu            : std_logic;",
        "    end record;",
        "",
        "    type cpu_trace_case_array_t is array (natural range <>) of cpu_trace_case_t;",
        f"    constant CPU_TRACE_CASE_COUNT_C : natural := {len(trace)};",
        "    constant CPU_TRACE_CASES_C : cpu_trace_case_array_t(0 to CPU_TRACE_CASE_COUNT_C - 1) := (",
    ]

    for index, case in enumerate(trace):
        name = str(case["name"])[:8].ljust(8)
        terminator = "," if index < len(trace) - 1 else ""
        lines.append(
            f'        {index} => ("{name}", {hex32(int(case["pc"]))}, '
            f'{hex32(int(case["inst"]))}, {vector(int(case["rs1"]), 5)}, '
            f'{vector(int(case["rs2"]), 5)}, {vector(int(case["rd"]), 5)}, '
            f'{hex32(int(case["imm"]))}, "{ALU_CTRL[str(case["alu"])]}", '
            f'{bit(int(case["alu_src"]))}, "{SRC_A[str(case["src_a"])]}", '
            f'"{RESULT_SRC[str(case["result_src"])]}", {bit(int(case["reg_write"]))}, '
            f'{bit(int(case["mem_write"]))}, {vector(int(case["funct3"]), 3)}, '
            f'{hex32(int(case["rd1"]))}, {hex32(int(case["rd2"]))}, '
            f'{hex32(int(case["alu_in1"]))}, {hex32(int(case["alu_in2"]))}, '
            f'{hex32(int(case["alu_result"]))}, {hex32(int(case["writeback"]))}, '
            f'{hex32(int(case["store_data"]))}, {bit(int(case["zero"]))}, '
            f'{bit(int(case["lt"]))}, {bit(int(case["ltu"]))}){terminator}'
        )

    lines.extend(["    );", TRACE_END])
    return "\n".join(lines)


def update_package(package_path: Path, block: str) -> None:
    text = package_path.read_text(encoding="utf-8")
    start = text.find(TRACE_BEGIN)
    end = text.find(TRACE_END)

    if start < 0 or end < 0 or end < start:
        raise SystemExit(f"Trace markers not found in {package_path}")

    end += len(TRACE_END)
    package_path.write_text(text[:start] + block + text[end:], encoding="utf-8")
    print(f"Updated: {package_path}")


def main() -> int:
    args = parse_args()
    binary = Path(args.bin_path).resolve().read_bytes()
    labels = parse_labels(Path(args.disasm_path).resolve())
    trace = execute_trace(binary, labels)
    block = render_trace_block(trace)

    for package in args.packages:
        update_package(Path(package).resolve(), block)

    print(f"Generated {len(trace)} unique successful-path instruction cases.")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
