# oorexx-ikjpars (`PARSE.CLS`)

A declarative command-line and subcommand parser for **Open Object Rexx (ooRexx)**, inspired by IBM's **TSO/E `IKJPARS`** service routine.

`PARSE.CLS` allows ooRexx scripts and CLI tools to define complex command grammars—including positional parameters, keywords, abbreviations, aliases, defaults, subcommands, ranges, lists, interactive two-level prompting, and custom validity-checking methods—and returns the parsed results in a structured REXX stem (`PDL.`).

---

## Features

* **TSO/E `IKJPARS` Macro Equivalents:** Build Parameter Control Lists (PCL) using familiar methods (`posit`, `rsvwd`, `ident`, `keywd`, `name`, `subf`, `syntax`, `endp`).
* **Automatic Abbreviation & Ambiguity Detection:** Keywords, reserved words, and aliases are automatically shortened to their shortest unambiguous prefix—just like in TSO.
* **Subcommands & Nested Subfields:** Branch into subcommand grammars via `subcmd(...)` and `subfield(...)`.
* **Rich Operand Types:** Supports character identifiers (`ALPHA`, `ALPHANUM`, `NUMERIC`, `HEX`, `ANY`), delimited strings (`STRING`, `QSTRING`, `DSTRING`, `PSTRING`), parenthesized lists (`LIST`), value ranges (`RANGE`, e.g., `10:20`), and `*` (`ASTERISK`).
* **Interactive Prompting & Two-Level Help:** Automatically prompts the user for missing or invalid required operands (`PROMPT`) and supports `?` for multi-level contextual help and syntax diagrams (`HELP`).
* **Object-Oriented Validity Checking (`VALIDCK`):** Subclass `Parse` and attach custom validation methods to positional or identifier operands.
* **Pure ooRexx:** Zero external dependencies; runs out of the box on Windows, Linux, macOS, and BSD.

---

## Quick Start

1. Place `PARSE.CLS` in your project directory (or anywhere in your `REXX_PATH`).
2. Include it via `::requires 'PARSE.CLS'`.

### Basic Example (`demo.rex`)

```rexx
/* Rexx - Example demonstrating subcommands, keywords, and subfields */
parse arg cmdLine

p = .Parse~new
p~syntax("Syntax:")
p~syntax("  demo EXEC [ QUEUE( queue-name ) ]")
p~syntax("  demo CMD  RESET | STATUS | STOP [ QUEUE( queue-name ) ]")

/* Top-level reserved word (processing mode) */
p~rsvwd("MODE default(EXEC) help('Processing Mode')")
p~name("EXEC alias('RUN, START') subcmd(EXECMODE)")
p~name("CMD alias(COMMAND) subcmd(CMDMODE)")

/* Subcommand: EXECMODE */
p~subf('EXECMODE')
p~keywd('QNKEYWD')
p~name('QUEUE subfield(QNFLD)')

/* Subcommand: CMDMODE */
p~subf('CMDMODE')
p~rsvwd("REQUEST prompt('Command String') help('Command to Execute')")
p~name("RESET")
p~name("STATUS")
p~name("STOP")
p~keywd('QNKEYWD')
p~name('QUEUE subfield(QNFLD)')

/* Subfield: QNFLD */
p~subf('QNFLD')
p~ident("QUEUE first(ALPHA) other(ANY) prompt('Queue Name') help('Name of REXX Queue')")

p~endp

/* Parse input */
PDL. = p~parse(cmdLine, 'HELP MSG')
if PDL.SYNTAX > 0 then exit PDL.SYNTAX

say "Mode: " PDL.MODE.DATA
if wordpos('PRESENT', PDL.QUEUE.FLAGS) > 0 then
  say "Queue:" PDL.QUEUE.DATA.1
else
  say "Queue: (default)"

if PDL.MODE.DATA = 'CMD' then
  say "Cmd:  " PDL.REQUEST.DATA

exit 0

::requires 'PARSE.CLS'
```

### Example Runs

```text
rexx demo.rex ?
-> Displays the syntax diagram and exits with PDL.SYNTAX = 4

rexx demo.rex run q(MY.QUEUE)
-> Mode:  EXEC
-> Queue: MY.QUEUE

rexx demo.rex cmd st queue(LOGQ)
-> Mode:  CMD
-> Queue: LOGQ
-> Cmd:   STATUS
```

---

## Custom Validity Checking (`VALIDCK`)

To perform custom validation on an operand (such as checking whether a file exists), create a subclass of `Parse` and reference your validation method in `validck(...)`:

```rexx
mParm = .MyParse~new
mParm~ident("FILE first(ALPHA) other(ANY) prompt('File Name') validck(VerifyFile)")
mParm~endp

PDL. = mParm~parse(arg(1), 'PROMPT MSG HELP')
if PDL.SYNTAX = 0 then say "Valid file:" PDL.FILE.DATA.1
exit

::requires 'PARSE.CLS'

::class MyParse subclass Parse
::method VerifyFile
  use arg PCL., idx, fileName
  if SysFileExists(fileName) then return 0
  return 4 "File '"fileName"' does not exist."
```

### Validity Check Return Codes

| Return Code | Meaning |
| :--- | :--- |
| **`0`** | Input is valid. |
| **`4`** | Input is invalid. Parser displays the returned error message and prompts the user again. |
| **`8`** | Input is invalid (error message already issued by validation method). Parser prompts the user again. |
| **`12`** | Input is invalid; abort parsing immediately (`PDL.SYNTAX = 12`). |

---

## API Reference

### PCL Definition Methods

| Method | TSO Equivalent | Description |
| :--- | :--- | :--- |
| `posit(...)` | `IKJPOSIT` | Defines a positional operand based on delimiters (`STRING`, `QSTRING`, `DSTRING`, `PSTRING`). Options: `LIST`, `ASIS`, `UPPERCASE`, `PROMPT(...)`, `DEFAULT(...)`, `HELP(...)`, `VALIDCK(...)`. |
| `ident(...)` | `IKJIDENT` | Defines a positional identifier/value operand. Options: `FIRST(ALPHA\|ALPHANUM\|NUMERIC\|HEX\|ANY)`, `OTHER(...)`, `MAXLEN(n)`, `ASTERISK`, `LIST`, `RANGE`, `ASIS`, `UPPERCASE`, `CHAR\|INTEG\|HEX`, `PROMPT(...)`, `DEFAULT(...)`, `HELP(...)`, `VALIDCK(...)`. |
| `rsvwd(...)` | `IKJRSVWD` | Defines a positional reserved word (followed by one or more `name(...)` calls). Options: `PROMPT(...)`, `DEFAULT(...)`, `HELP(...)`. |
| `keywd(...)` | `IKJKEYWD` | Defines a keyword operand (followed by one or more `name(...)` calls). Options: `DEFAULT(...)`. |
| `name(...)` | `IKJNAME` | Defines a valid keyword or reserved word name. Options: `ALIAS(...)`, `INSERT(...)`, `SUBFIELD(...)` / `SUBCMD(...)`. |
| `subf(label)` | `IKJSUBF` | Begins the operand definitions for a referenced `SUBFIELD` or `SUBCMD`. |
| `syntax(line)` | — | Appends a line to the help syntax diagram printed on `?` or `/H`. |
| `endp` | `IKJENDP` | Finalizes the PCL, validates subfield references, and computes minimum keyword abbreviations. |

### Parsing & Utility Methods

| Method | Description |
| :--- | :--- |
| `parse(cmdString [, options])` | Parses `cmdString` and returns the `PDL.` stem. Options: `HELP` / `NOHELP`, `PROMPT` / `NOPROMPT`, `MSG` / `NOMSG`, `TRACE` / `NOTRACE`. |
| `DisableKeyWordName(id, name)` | Dynamically disables a specific keyword name before calling `parse`. |
| `PrintPDL([stemName])` | Prints all entries of the resulting `PDL.` stem for debugging. |
| `PrintPCL([stemName [, offset]])` | Prints all entries of the resulting `PCL.` stem for debugging. |
---

## PDL Return Structure

* `PDL.SYNTAX` — Return code (`0` = success, `4` = help displayed, `8` = syntax error / missing required operand / user halt, `12` = aborted by `VALIDCK`).
* `PDL.<LABEL>.FLAGS` — Contains `PRESENT` or `NOTPRESENT` (plus `LIST` / `RANGE` where applicable).
* `PDL.<LABEL>.DATA` — Selected keyword or reserved word name (for `KEYWD` and `RSVWD`).
* `PDL.<LABEL>.DATA.0` — Count of parsed values (for `IDENT` and `POSIT`).
* `PDL.<LABEL>.DATA.n` — `n`-th parsed value (or `.n.1` and `.n.2` when `RANGE` is active).

---
## Running the Test Suite

The repository includes a self-contained unit test suite (`tests/test_parse.rex`) with zero external dependencies that verifies positional arguments, keywords, abbreviations, aliases, subcommands, ranges, lists, help output, and custom `VALIDCK` methods.

To run all tests:

```bash
cd tests
rexx test_parse.rex
```

The script outputs a pass/fail summary for each test case and exits with return code `0` if all tests succeed (or `1` if any assertion fails).

## Author & License

* **Author:** Christian Kulovits
* **License:** See `LICENSE` file in this repository.
