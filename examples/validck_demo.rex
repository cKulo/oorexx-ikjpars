/* Rexx - Demo for Custom Validity Checking (VALIDCK) & Interactive Prompting */
parse arg cmdLine

p = .MyParse~new
p~syntax("")
p~syntax("Syntax:")
p~syntax("  validck_demo <existing-file> [ COUNT( 1..100 ) ]")
p~syntax("")

/* Required positional file operand validated by VerifyFileExists */
p~ident("INFILE first(ANY) other(ANY) asis prompt('Input File') help('Path to an existing file') validck(VerifyFileExists)")

/* Optional keyword with numeric range check validated by VerifyRange */
p~keywd("COUNTKWD")
p~name("COUNT subfield(CNTFLD)")

p~subf("CNTFLD")
p~ident("COUNT first(NUMERIC) other(NUMERIC) prompt('Count (1-100)') validck(VerifyRange)")

p~endp

/* PROMPT enables interactive re-prompting on missing/invalid input */
PDL. = p~parse(cmdLine, 'HELP MSG PROMPT')
if PDL.SYNTAX > 0 then exit PDL.SYNTAX

say "Verified input file:" PDL.INFILE.DATA.1
if wordpos('PRESENT', PDL.COUNT.FLAGS) > 0 then
  say "Verified count:     " PDL.COUNT.DATA.1

exit 0

::requires '../PARSE.CLS'

/* Custom subclass providing validity checking methods */
::class MyParse subclass Parse

::method VerifyFileExists
  use arg PCL., idx, fileName
  if SysFileExists(fileName) then return 0
  return 4 "File '"fileName"' was not found."

::method VerifyRange
  use arg PCL., idx, numVal
  if datatype(numVal, 'W') & numVal >= 1 & numVal <= 100 then return 0
  return 4 "Value '"numVal"' must be an integer between 1 and 100."
