/* Rexx - Demo for PARSE.CLS (Subcommands, Keywords, Aliases, Subfields, Ranges) */
parse arg cmdLine

p = .Parse~new
p~syntax("")
p~syntax("Syntax:")
p~syntax("  demo EXEC [ QUEUE( queue-name ) ] [ PORTS( range-list ) ]")
p~syntax("  demo CMD  RESET | STATUS | STOP [ QUEUE( queue-name ) ]")
p~syntax("")

/* Top-level reserved word with default and subcommand branching */
p~rsvwd("MODE default(EXEC) help('Processing mode: EXEC or CMD')")
p~name("EXEC alias('RUN, START') subcmd(EXECMODE)")
p~name("CMD alias(COMMAND) subcmd(CMDMODE)")

/* Subcommand: EXECMODE */
p~subf('EXECMODE')
p~keywd('QNKEYWD')
p~name('QUEUE subfield(QNFLD)')
p~keywd('PORTKWD')
p~name('PORTS subfield(PORTFLD)')

/* Subcommand: CMDMODE */
p~subf('CMDMODE')
p~rsvwd("REQUEST prompt('Command String') help('Command to execute (RESET, STATUS, STOP)')")
p~name("RESET")
p~name("STATUS")
p~name("STOP")
p~keywd('QNKEYWD')
p~name('QUEUE subfield(QNFLD)')

/* Subfield: QNFLD */
p~subf('QNFLD')
p~ident("QUEUE first(ALPHA) other(ANY) prompt('Queue Name') help('Name of the REXX Queue')")

/* Subfield: PORTFLD (demonstrates LIST + RANGE, e.g. PORTS(80 8000:8080)) */
p~subf('PORTFLD')
p~ident("PORTS first(NUMERIC) other(NUMERIC) list range prompt('Port or Range') help('Port number or range (e.g. 80 or 8000:8080)')")

p~endp

/* Parse command line */
PDL. = p~parse(cmdLine, 'HELP MSG')
if PDL.SYNTAX > 0 then exit PDL.SYNTAX

say "Mode:   " PDL.MODE.DATA

if wordpos('PRESENT', PDL.QUEUE.FLAGS) > 0 then
  say "Queue:  " PDL.QUEUE.DATA.1
else
  say "Queue:   (not specified)"

if PDL.MODE.DATA = 'EXEC' then do
  if wordpos('PRESENT', PDL.PORTS.FLAGS) > 0 then do
    say "Ports:  " PDL.PORTS.DATA.0 "entry/entries"
    do i = 1 to PDL.PORTS.DATA.0
      if PDL.PORTS.DATA.i.2 \= '' then
        say "  - Range:" PDL.PORTS.DATA.i.1 "to" PDL.PORTS.DATA.i.2
      else
        say "  - Port: " PDL.PORTS.DATA.i.1
    end
  end
end

if PDL.MODE.DATA = 'CMD' then
  say "Command:" PDL.REQUEST.DATA

exit 0

::requires '../PARSE.CLS'
