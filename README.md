# Assignment 1: Numeric Data Inspector (x86-64 NASM)

**Student:** Omarova Zhanel

**Group:** IT-2605

---

## A. Project Overview

In this assignment, I worked with the basics of x86-64 assembly, including variables, data representation, moving values and basic calculations.

I created a small program called the **Numeric Data Inspector** to see how different values are stored in memory and how they are used in CPU registers.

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

I also declared a constant called `MULTIPLIER` with the value 3. It does not take up space in memory.

### Entry point

`global main` makes the label `main` visible to the linker. `main:` marks the first instruction of the program. The first line, `mov rbp, rsp`, helps the SASM debugger. At the end, `xor eax, eax` sets the return value to 0 and `ret` returns from `main`.

`default rel` tells NASM to address variables relative to the instruction pointer, which is the usual way in 64-bit code.

### Registers and memory

Variables are stored in memory, while registers are used by the CPU to work with these values. The program loads a value from memory into a register, calculates, and writes the result back to memory.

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
They are different number systems. Binary uses only the digits 0 and 1 (base 2), decimal uses digits 0-9 (base 10), and hexadecimal uses digits 0-9 and A-F (base 16). Computers work with binary, but hexadecimal is often easier for people to read.

**2. Convert 42 to binary and hexadecimal.**
To convert 42 to binary, I divide it by 2 and write down the remainders. Reading the remainders from the last to the first gives `101010`, or `00101010` in 8 bits. To get hexadecimal, I divide 42 by 16: 42 = 2 × 16 + 10, and 10 is A in hexadecimal, so the result is `0x2A`.

**3. How many bits are in a byte, word, doubleword and quadword?**
A byte has 8 bits, a word has 16 bits, a doubleword has 32 bits, and a quadword has 64 bits.

**4. What is the difference between signed and unsigned integers?**
Unsigned integers can only have zero or positive values. Signed integers can also be negative. For example, with 8 bits, an unsigned number can be from 0 to 255, while a signed number can be from -128 to 127.

**5. How is a negative integer represented using two's complement?**
First, I write the positive number in binary. Then I change all 0s to 1s and all 1s to 0s, and add 1 to the result. For example, -37 is represented as `11011011` using 8 bits.

**6. Why does x86-64 use little-endian byte ordering?**
In little-endian format, the least significant byte (the smallest part) of a number is stored first, at the lowest address. For example, the value `0x1122334455667788` is stored as `88 77 66 55 44 33 22 11`. This format is used by x86-64 processors because of compatibility with earlier Intel processors.

**7. What is the difference between a CPU register and a memory location?**
Registers are small storage places inside the CPU. They are very fast and are used when the processor needs to work with data. Memory stores variables and other information. It has much more space than registers, but accessing it is slower.

**8. What happens when a value is loaded into a 64-bit register using `MOVZX`?**
`MOVZX` copies a smaller value into a bigger register and fills the remaining bits with zeros. For example, if I load `0x2A` using `MOVZX`, the full 64-bit register will contain `0x000000000000002A`.

**9. What is the difference between `MOV` and `MOVZX`?**
`MOV` simply copies a value from one place to another, and both operands have the same size. `MOVZX` also copies a value, but the source is smaller than the destination, so the extra bits are filled with zeros. For example, `MOVZX` can load an 8-bit or 16-bit value into a 64-bit register.

**10. What is the role of the instruction pointer and general-purpose registers?**
The instruction pointer (`RIP`) keeps the address of the next instruction that the CPU needs to execute. General-purpose registers, such as `RAX` and `RCX`, are used to store values, addresses and calculation results while the program is running.

## D. Implementation and Results

### Data transfer instructions

| Instruction | What it does |
|---|---|
| `movzx r8, byte [byte_value]` | loads 1 byte and zero-extends it to 64 bits |
| `movzx r9, word [word_value]` | loads 2 bytes and zero-extends them to 64 bits |
| `mov r10d, dword [dword_value]` | loads 4 bytes; the upper half of `R10` becomes 0 |
| `mov r11, qword [qword_value]` | loads 8 bytes |
| `mov byte [stored_byte], r8b` | stores the low byte of `R8` in memory |

A **register operand** (`r8b`, `rax`) is located inside the CPU. When I use square brackets around a variable name (`[stored_byte]`), I am accessing its value in memory, which is a **memory operand**. `MOV` cannot copy directly from memory to memory, so a register is used in between.

### Arithmetic instructions

| Operation | Instruction | Explanation |
|---|---|---|
| Addition | `add rax, rcx` | `RAX = RAX + RCX` |
| Subtraction | `sub rax, rcx` | `RAX = RAX - RCX` |
| Multiplication | `imul rax, rcx` | `RAX = RAX * RCX` (signed multiply, correct here because the values are small and positive) |
| Unsigned division | `div rcx` | divides `RDX:RAX` by `RCX`; quotient in `RAX`, remainder in `RDX` |
| Signed addition | `add rax, rcx` | -37 + 8 = -29 |

Before using `DIV`, I had to clear `RDX` with `XOR EDX, EDX`, because `DIV` divides the 128-bit value `RDX:RAX` and `RDX` is its upper half. If it contains a leftover value, the result is wrong or the program can crash.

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

This was my first time working with assembly language. Before this assignment, I had studied Python and C++, so I was more used to writing code where many things happen automatically. In assembly, I had to control almost every step myself. I learned how memory stores variables, how registers hold values temporarily, and how instructions like `MOV` copy data from memory to registers so the CPU can work with it. After calculations, the results are stored back in memory. The most difficult part for me was understanding how everything worked together, especially when using the SASM debugger and checking the values in registers and memory.

Compared to Python and C++, assembly requires much more attention to details. For example, I had to choose the correct register size, use `MOVZX` for smaller values and clear `RDX` before division. In Python or C++, I can simply write a calculation, but in assembly I need to tell the processor exactly which operations to perform and where to store the results. During this assignment, I also learned how negative numbers are represented using two's complement and how little-endian stores bytes in memory. At first, these concepts were confusing, but checking them in the debugger helped me understand them better.
