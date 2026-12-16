# Assignment 1: Numeric Data Inspector (x86-64 NASM)

**Student:** Omarova Zhanel
**Group:** IT-2605

---

## A. Project Overview

This assignment practises the basics of x86-64 assembly: data declaration, data representation, data transfer and arithmetic.

The **Numeric Data Inspector** is a small program that shows how values of different sizes are stored in memory and how the processor works with them in registers.

Implemented functionality:

- declares 1, 2, 4 and 8 byte variables and one constant;
- loads variables from memory into registers with `MOV` and `MOVZX`;
- copies the loaded values into new memory locations;
- performs addition, subtraction, multiplication and unsigned division;
- performs one signed addition with a negative number;
- stores every result in memory.

The program has no input or output. Its correctness is checked in the SASM debugger.

## B. Environment and Program Structure

### Development environment

| Item | Value |
|---|---|
| IDE | SASM |
| Assembler | NASM |
| Architecture | x86-64 |
| Syntax | Intel (NASM) |

### Program sections

| Section | Purpose in this program |
|---|---|
| `section .data` | Variables that have an initial value (`byte_value`, `first_number`, ...) |
| `section .bss` | Reserved space without an initial value (copies and results) |
| `section .text` | The instructions of the program |

The constant `MULTIPLIER equ 3` is written outside the sections because it takes no memory.

### Entry point

`global main` makes the label `main` visible to the linker. `main:` marks the first instruction of the program. The first line, `mov rbp, rsp`, helps the SASM debugger. At the end, `xor eax, eax` sets the return value to 0 and `ret` returns from `main`.

`default rel` tells NASM to address variables relative to the instruction pointer, which is the usual way in 64-bit code.

### Registers and memory

Memory holds the variables. Registers are small, fast storage inside the CPU where the work is done. The program loads a value from memory into a register, calculates, and writes the result back to memory.

| Register | Use |
|---|---|
| `R8`, `R9`, `R10`, `R11` | loaded byte, word, doubleword and quadword values |
| `RAX` | first operand and result; quotient after `DIV` |
| `RCX` | second number (8) |
| `RDX` | high half of the dividend; remainder after `DIV` |

## C. Data Representation

### Data types and sizes

| Name | Directive | Size in bytes | Size in bits | Value |
|---|---|---|---|---|
| `byte_value` | `db` | 1 | 8 | `0x2A` |
| `word_value` | `dw` | 2 | 16 | `0x1234` |
| `dword_value` | `dd` | 4 | 32 | `0x12345678` |
| `qword_value` | `dq` | 8 | 64 | `0x1122334455667788` |
| `first_number` | `dq` | 8 | 64 | 125 |
| `second_number` | `dq` | 8 | 64 | 8 |
| `signed_number` | `dq` | 8 | 64 | -37 |

**`db`, `dw`, `dd`, `dq`** mean *define byte, word, doubleword, quadword*. They reserve 1, 2, 4 and 8 bytes and give them an initial value. In `.bss`, the matching directives `resb`, `resw`, `resd`, `resq` reserve space without a value.

**Variable and constant.** A variable occupies memory, has an address and can be changed while the program runs. A constant created with `equ` is only a name for a number: NASM replaces it during assembly, so it has no memory, no address and cannot change. `MULTIPLIER` is declared as the assignment requires; none of the required operations needs it.

### Binary and hexadecimal representation

| Value | Decimal | Hexadecimal | Binary |
|---|---|---|---|
| `byte_value` | 42 | `0x2A` | `0010 1010` |
| `word_value` | 4660 | `0x1234` | `0001 0010 0011 0100` |
| `dword_value` | 305419896 | `0x12345678` | `0001 0010 0011 0100 0101 0110 0111 1000` |
| `first_number` | 125 | `0x7D` | `0111 1101` |
| `second_number` | 8 | `0x08` | `0000 1000` |

### Signed integer representation

Negative numbers are stored in **two's complement**. For -37 (shown with 8 bits):

| Step | Bits |
|---|---|
| 37 in binary | `0010 0101` |
| Invert all bits | `1101 1010` |
| Add 1 | `1101 1011` = `0xDB` |

In 64 bits all the upper bits are 1, so `signed_number` is `0xFFFFFFFFFFFFFFDB`. The result -29 is `0xFFFFFFFFFFFFFFE3`.

### Little-endian representation of `qword_value`

`qword_value = 0x1122334455667788` is stored with the **least significant byte first**:

| Address | +0 | +1 | +2 | +3 | +4 | +5 | +6 | +7 |
|---|---|---|---|---|---|---|---|---|
| Byte | `88` | `77` | `66` | `55` | `44` | `33` | `22` | `11` |

## Data Representation Analysis

**1. What is the difference between binary, decimal, and hexadecimal?**
They differ in their base. Binary has base 2 (digits 0-1) and matches how the hardware stores bits. Decimal has base 10 (digits 0-9) and is what people normally use. Hexadecimal has base 16 (digits 0-9 and A-F). One hex digit equals exactly 4 bits, so it is a short way to write binary.

**2. Convert 42 to binary and hexadecimal.**
Divide by 2 and keep the remainders: 42→21 (0), 21→10 (1), 10→5 (0), 5→2 (1), 2→1 (0), 1→0 (1). Read from the last remainder to the first: `101010`, or `0010 1010` as a byte. For hexadecimal, 42 = 2×16 + 10, so it is `0x2A`.

**3. How many bits are in a byte, word, doubleword and quadword?**
8, 16, 32 and 64 bits.

**4. What is the difference between signed and unsigned integers?**
Unsigned integers are zero or positive. Signed integers can also be negative, and the highest bit shows the sign. With 8 bits, unsigned values are 0 to 255 and signed values are -128 to 127. The bits in memory can be the same; the instructions decide how to read them (for example `DIV` is unsigned and `IDIV` is signed).

**5. How is a negative integer represented using two's complement?**
Write the positive number in binary, invert every bit and add 1. For example, -37 becomes `1101 1011`. The advantage is that the same `ADD` and `SUB` instructions work for positive and negative numbers.

**6. Why does x86-64 use little-endian byte ordering?**
Mainly for compatibility with earlier Intel processors, which already used it. It also has a practical benefit: the address of a value is also the address of its lowest part, so the lowest byte, word or doubleword can be read from the same address. For `qword_value`, the bytes in memory are `88 77 66 55 44 33 22 11`.

**7. What is the difference between a CPU register and a memory location?**
A register is inside the CPU, has a name (`RAX`, `R8`), is very fast, and there are only a few of them. A memory location is in RAM, is identified by an address, is slower, and there are billions of them.

**8. What happens when a value is loaded into a 64-bit register using `MOVZX`?**
The smaller value is copied into the low bits of the register and all the upper bits are filled with zeros. After `movzx r8, byte [byte_value]`, `R8` is `0x000000000000002A`.

**9. What is the difference between `MOV` and `MOVZX`?**
`MOV` copies data between operands of the same size. `MOVZX` copies a smaller operand (8 or 16 bits) into a larger register and adds zeros. There is no `MOVZX` from 32 to 64 bits because writing a 32-bit register with `MOV` (such as `R10D`) already clears the upper 32 bits.

**10. What is the role of the instruction pointer and general-purpose registers?**
The instruction pointer `RIP` holds the address of the next instruction. The CPU fetches that instruction, decodes it, executes it and moves `RIP` forward (jumps, calls and returns change it to another address). General-purpose registers hold the data, addresses and results that the instructions work with.

## D. Implementation and Results

### Data transfer instructions

| Instruction | What it does |
|---|---|
| `movzx r8, byte [byte_value]` | loads 1 byte and zero-extends it to 64 bits |
| `movzx r9, word [word_value]` | loads 2 bytes and zero-extends them to 64 bits |
| `mov r10d, dword [dword_value]` | loads 4 bytes; the upper half of `R10` becomes 0 |
| `mov r11, qword [qword_value]` | loads 8 bytes |
| `mov byte [stored_byte], r8b` | stores the low byte of `R8` in memory |

A **register operand** (`r8b`, `rax`) is a value inside the CPU. A **memory operand** is written in square brackets (`[stored_byte]`) and means "the data at this address". `MOV` cannot copy directly from memory to memory, so a register is used in between.

### Arithmetic instructions

| Operation | Instruction | Explanation |
|---|---|---|
| Addition | `add rax, rcx` | `RAX = RAX + RCX` |
| Subtraction | `sub rax, rcx` | `RAX = RAX - RCX` |
| Multiplication | `imul rax, rcx` | `RAX = RAX * RCX` (signed multiply, correct here because the values are small and positive) |
| Unsigned division | `div rcx` | divides `RDX:RAX` by `RCX`; quotient in `RAX`, remainder in `RDX` |
| Signed addition | `add rax, rcx` | -37 + 8 = -29 |

Before `DIV`, `RDX` must be cleared with `xor edx, edx`, because it is the upper half of the dividend. A wrong value there gives a wrong result or a divide error.

### Expected and actual results

| Check | Memory variable | Expected | Actual |
|---|---|---|---|
| Stored byte | `stored_byte` | `0x2A` | `0x2A` |
| Stored word | `stored_word` | `0x1234` | `0x1234` |
| Stored doubleword | `stored_dword` | `0x12345678` | `0x12345678` |
| Stored quadword | `stored_qword` | `0x1122334455667788` | `0x1122334455667788` |
| Stored first number | `stored_first` | 125 | 125 |
| Stored second number | `stored_second` | 8 | 8 |
| Addition | `sum_result` | 133 | 133 |
| Subtraction | `difference_result` | 117 | 117 |
| Multiplication | `product_result` | 1000 | 1000 |
| Division quotient | `quotient_result` | 15 | 15 |
| Division remainder | `remainder_result` | 5 | 5 |
| Signed addition | `signed_result` | -29 | -29 (`0xFFFFFFFFFFFFFFE3`) |

### Screenshots

**Registers after loading the values**
![Registers after loading](docs/screenshots/01-registers-loaded.png)

**Quotient in RAX and remainder in RDX**
![Registers after division](docs/screenshots/02-division.png)

**Stored values and results in memory**
![Memory values](docs/screenshots/03-memory.png)

**Negative result in RAX**
![Signed result](docs/screenshots/04-signed-result.png)

**Little-endian bytes of qword_value**
![Little-endian bytes](docs/screenshots/05-little-endian.png)

## E. Instructions to Assemble and Run

Source file: `src/numeric_inspector.asm`

1. Install SASM.
2. Open **Settings → Settings → Build**, choose assembler **NASM** and mode **x64**.
3. Open `src/numeric_inspector.asm`.
4. Choose **Build and run**. The program prints nothing and finishes normally.
5. To verify, set breakpoints by clicking next to line numbers **62**, **88** and **96**, then start **Debug**.
6. Turn on the register and memory windows from the **Debug** menu.
7. In the memory window, add the variable names with the matching size (`b`, `w`, `d`, `q`). To see the byte order, add `qword_value` as hexadecimal, size `b`, array size 8.
8. Use **Continue** to move between breakpoints.

| Breakpoint | What to check |
|---|---|
| Line 62 | `R8`-`R11`, `RAX`, `RCX` hold the loaded values |
| Line 88 | `RAX` = 15, `RDX` = 5 |
| Line 96 | all memory variables; `RAX` = -29 |

## F. Reflection

This was my first time working with assembly language. Before this, I studied Python in computer science lessons at school and C++ in the first trimester. In this assignment I learned that assembly works in very small steps. The processor takes a value from memory into a register, calculates with it and puts the result back into memory. I think of memory as a cupboard where the data is kept and of registers as the hands of the processor. Instructions such as `MOV` and `ADD` say what to do with the values.

At first it was hard for me to understand what was happening, especially in the debugger and the memory window, where I had to set breakpoints and choose the size and format of each variable. There I could see the registers change, -29 written as `0xFFFFFFFFFFFFFFE3` and the bytes of `qword_value` stored in reverse order. The main difference from Python and C++ is that in those languages one line is enough to add two numbers, but in assembly I need several instructions and have to choose the registers and sizes myself.
