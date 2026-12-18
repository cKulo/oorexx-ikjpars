--
--
--    PARSE.CLS 
--
--    Object REXX Class Definition for Parse Service Functions
--    Version 1.00   
-- 
--    (c)  Copyright Christian Kulovits 2002. All Rights Reserved.
-- 
--
--    Ports some of the very useful TSO IKJPARS Functions to Object REXX.
--
--
--::CLASS    PARSE 
--
-- 
-- Using the Parse Class to Define Command Syntax
--
-- A command processor that uses the PARSE Class must build a parameter control 
-- list (PCL. stem) to define the syntax of acceptable command or subcommand 
-- operands. Each acceptable operand is described by a parameter control entry 
-- (PCE) within the PCL. 
-- 
-- The parse service routine compares the operands within the command buffer 
-- against the PCL to determine if valid command or subcommand operands have 
-- been entered. The command processor builds the PCL, and the PCEs within 
-- it, using the parse methods. 
-- 
-- These methods generate the PCL. The parse method returns the parameter 
-- description list (PDL. stem) to the command processor to describe the 
-- results of comparing the operands in the command buffer with the PCL.
-- 
-- The PDL is composed of separate entries (PDEs) for each of the command 
-- operands found in the command buffer. 
-- 
-- The Parse Object Methods
--
--    Method   Function
--
--    INIT     Begins the PCL and establishes a symbolic reference for the PDL. 
--
--    POSIT    Builds a PCE to describe a positional operand that contains 
--             delimiters
--
--    RSVWD    Builds a PCE to describe a reserved word operand.
--
--    IDENT    Builds a PCE that describes a positional operand that does not 
--             depend upon a particular delimiter.
--
--    KEYWD    Builds a PCE that describes a keyword operand. 
--
--    NAME     Builds a PCE that describes the possible names that can be 
--             entered for a keyword or reserved word operand.
--
--    SUBF     Builds a PCE that indicates the beginning of a keyword subfield 
--             description.
--
--    SYNTAX   Adds a syntax description to the PCL.
--
--    ENDP     Indicates the end of the PCL.
--
--    PARSE    Starts parsing the command buffer and builds the PDL.


-- User defined Object Methods

--    Your command processor can provide validity checking methods to do additional 
--    checking on a positional operand. Each positional operand can have a unique 
--    validity checking method. Indicate the presence of a validity checking method
--    by coding the name of the method as the VALIDCK() operand in the POSIT or IDENT
--    method parameter.
--    Parse passes control to the validity checking method after it has determined
--    that the operand is non-null and syntactically correct. If the terminal user 
--    enters a list, the validity checking method is run as each element in the
--    list is parsed. If a range is entered, parse runs the validity checking method 
--    only after both items of the range are parsed.
--
--    The Validity Check Method Parameters
--
--       - A stem containing the PCL 
--       - The index of the current PCE
--       - The data entered for this operand
--
--    Return Codes from Validity Checking Methods
--
--       Your validity checking methods must return a code and optionally a message
--       to the parse service. These code inform the parse service of the RESULT of
--       the validity check and determine the action that parse should take.
--         
--       Return Code          Meaning
--
--         0                  Input is valid.
--         
--         4                  Input is not valid. The parse service routine writes
--                            the error message returned from the validity check
--                            method and prompts for a valid operand.
--
--         8                  Input is not valid. The validity checking method has issued
--                            an error message; parse prompts for a valid operand.
--
--        12                  The operand is not valid; syntax checking cannot continue.
--                            The parse service stops all further syntax checking, sets
--                            a return code of 12, and returns to the caller.
--
--
--       To use validity ckecking methodes, define a new CLASS as SUBCLASS of parse
--       with your validity checking methods and reference this methods in the VALIDCK()
--       operand in the POSIT or IDENT method parameter.
--       
--       Code example:
--
--                        mParm = .MyParse~new
--                        mParm~ident("ATTACH CHAR validck(VerifyFileName) ....")
--                        mParm~endp
--                        PDL. = mParm~parse(arg(1), 'NOTRACE PROMPT MSG HELP')
--                        
--                        ::REQUIRES 'PARSE.CLS'
--                        
--                        ::CLASS MyParse SUBCLASS parse
--                        ::METHOD init
--                         self~init:super
--                         
--                        ::METHOD VerifyFileName
--                         use arg PCL., x, argFileName
--                            
--                         if .... then return 0
--                                 else return 4 'Invalid ......'
--
--::METHOD   INIT
--
-- Use the INIT method to perform any required object initialization and 
-- begin the parameter control list (PCL). 
--
--
-- Syntax -
--
--    parse~new(" [ TRACE | NOTRACE ]
--                [ COMMAND | ARG ]  " 
--                [ , PCL. ] )
--
--
--   Required - none
--   
--   Default  - NOTRACE
--              COMMAND
--
--
-- Operands -
--
--    TRACE       Activate the REXX 'trace i' during execution of class methods. 
--    NOTRACE     Deactivates the REXX trace.
--
--    COMMAND     The method operands are passed as command string.
--    ARG         The method operands are passed as positional operands.
--
--    PCL.        REXX stem which defines a predefined parameter control list
--                (PCL) for this parse run.
----
--::METHOD   POSIT
--
-- Use the POSIT method to describe the following delimiter-dependent
-- positional operands:
--
--    STRING         A STRING is the group of characters between delimiter
--                   characters (such as ,();/'"= and blank).
--
--    DSTRING        A DSTRING is the group of characters between two alike 
--                   self-defining delimiter characters, such as
--
--                      /string/
--
--                   or, the group of characters between a self-defining 
--                   delimiter character and the end of a logical line, such as
--
--                      /string
--
--                   The same self-defining delimiter character can be used to
--                   delimit two contiguous strings, such as
--
--                      /string/string/
--
--                   or
--
--                      /string/string
--
--                   A null string, which indicates that a positional operand
--                   has not been entered, is defined as two contiguous 
--                   delimiters or a delimiter and the end of the logical line.
--                   If the missing string is a required operand, the null 
--                   string must be entered as two contiguous delimiters. 
--                   Note that a string received from a prompt or a default
--                   must not include the delimiters.
--
--    PSTRING        A parenthesized string is a string of characters enclosed
--                   within a set of parentheses, such as:
--
--                      (string)
--
--                   The string can consist of any combination of characters 
--                   of any length, with one restriction; if it includes 
--                   parentheses, they must be balanced. However, the enclosing
--                   right parenthesis of a PSTRING can be omitted if the
--                   string ends at the end of a logical line. A null PSTRING
--                   is defined as a left parenthesis followed by either a 
--                   right parenthesis or the end of a logical line.
--
--    QSTRING        A quoted string is a string of characters enclosed within
--                   apostrophes, such as:
--
--                      'string' or "string"
--
--                   The string can consist of a combination of characters, 
--                   of any length, with one restriction: if the user wants
--                   to enter apostrophes within the string, two successive 
--                   apostrophes must be entered for each single apostrophe
--                   desired. One of the apostrophes is removed by the parse
--                   method. The ending apostrophe is not required if the
--                   string ends at the end of the logical line. A null 
--                   quoted string is defined as two contiguous apostrophes
--                   or an apostrophe at the end of the logical line.
--    
-- Use the IDENT method to describe other delimiter-dependent positional
-- operands.
--
-- The order in which you code the methods for positional operands is the
-- order in which the parse method expects to find the positional operands
-- in the command string.
--
--
-- Syntax -
--
--    parse~POSIT("label-name       STRING | DSTRING | PSTRING | QSTRING
--                                [ LIST ]
--                                [ ASIS | UPPERCASE ]
--                                [ VALIDCK('validity checking method') ]
--                                [ PROMPT('prompt data') ]
--                                [ DEFAULT(default data) ]
--                                [ HELP('help data','help data',...) ]  ")
--
--   Required - label-name
--              STRING | DSTRING | PSTRING | QSTRING   
--   
--   Default  - ASIS
--
--   Abbreviations and Synonyms
--      NOTE - in addition to normal short forms these are accepted
--
--      ASIS         ANYCASE, MIXEDCASE
--
--
--
-- Operands -
--
--    label       This name is used as the symbolic name within the PCL. and 
--                PDL. stems for the operand described by this method.
--
--    LIST        The command operands can be entered by the user as a list:
--                   commandname (operand,operand, ...)
--
--    ASIS        The operand is to be left as it was entered by the user.
--    UPPERCASE   The operand is to be translated to uppercase.
--
--    VALIDCK('validity checking method')
--                Supply the name of a validity checking method if you want to
--                perform additional validity checking on this operand. Parse runs 
--                this method after first determining that the operand is 
--                syntactically correct.
--                  
--    PROMPT ('prompt data')
--                The operand is required; the prompting data is the message
--                to be issued if the operand is not entered by the user. 
--                If prompting is necessary and prompt mode is on, the 
--                parse method adds the word ENTER to the beginning of this
--                message before writing it to the user. If prompting is 
--                necessary but no-prompt mode is on, the parse method adds
--                the word MISSING to the beginning of this message before
--                writing it to the user.
--
--    DEFAULT ('default value')
--                The operand is required, but the user need not enter it.
--                If the operand is not entered, the value specified as the
--                default value is used.
--                Note: If neither PROMPT nor DEFAULT is specified, the
--                operand is optional. The parse method takes no action if
--                the operand specified by this method is not present in
--                the command buffer.
--
--    HELP ('help data', 'help data',...)
--                You can provide one or more second-level messages.
--                Specify each message as quoted string. These messages are
--                issued one at a time after each question mark is entered 
--                by the user in response to a prompting message from the 
--                parse method. Parse adds the word ENTER (in prompt mode)
--                or MISSING (in no-prompt mode) to the beginning of each
--                message before writing it to the user.
----
--::METHOD   RSVWD
--
-- Use the RSVWD method to define a positional reserved word operand. 
-- To identify the possible reserved words that can be entered, specify a
-- list of NAME methods that immediately follow the RSVWD method.
--
-- If a reserved word operand is defined in a PCL before the first SUBF operand,
-- different subcommand syntax description can be used by defining the SUBCMD
-- option on the NAME methods that immediately follow the RSVWD method.
-- 
--
-- Syntax -
--
--    parse~RSVWD("label-name     [ PROMPT('prompt data') ]
--                                [ DEFAULT(default data) ]
--                                [ HELP('help data','help data',...) ]  ")
--
--   Required - label-name
--   Default  - none
--
--
-- Operands -
--
--    label       This name is used as the symbolic name within the PCL. and 
--                PDL. stems for the operand described by this method.
--
--    PROMPT ('prompt data')
--                The operand is required; the prompting data is the message
--                to be issued if the operand is not entered by the user. 
--                If prompting is necessary and prompt mode is on, the 
--                parse method adds the word ENTER to the beginning of this
--                message before writing it to the user. If prompting is 
--                necessary but no-prompt mode is on, the parse method adds
--                the word MISSING to the beginning of this message before
--                writing it to the user.
--
--    DEFAULT ('default value')
--                The operand is required, but the user need not enter it.
--                If the operand is not entered, the value specified as the
--                default value is used.
--                Note: If neither PROMPT nor DEFAULT is specified, the
--                operand is optional. The parse method takes no action if
--                the operand specified by this method is not present in
--                the command buffer.
--
--    HELP ('help data', 'help data',...)
--                You can provide one or more second-level messages.
--                Specify each message as quoted string. These messages are
--                issued one at a time after each question mark is entered 
--                by the user in response to a prompting message from the 
--                parse method. Parse adds the word ENTER (in prompt mode)
--                or MISSING (in no-prompt mode) to the beginning of each
--                message before writing it to the user.
----
--::METHOD   IDENT
--
-- Use the IDENT method to describe a positional operand that does not depend 
-- upon a particular delimiter for its syntactical definition. These positional
-- operands must be in the form of a character string, with restrictions on the 
-- beginning character, additional characters, and length, decimal integers, or 
-- hexadecimal characters. 
--
-- The order in which you code the methods for positional operands is the 
-- order in which the parse method expects to find the positional operands
-- in the command string. 
--
--
-- Syntax -
--
--    parse~IDENT("label-name   [ LIST ]
--                              [ RANGE ]
--                              [ ASTERISK ]
--                              [ ASIS | UPPERCASE ]
--                              [ MAXLEN(number) ]
--                              [ FIRST( ALPHA | NUMERIC | ALPHANUM | HEX | ANY ) ] 
--                              [ OTHER( ALPHA | NUMERIC | ALPHANUM | HEX | ANY ) ]
--                              [ CHAR | INTEG | HEX ]
--                              [ VALIDCK('validity checking method') ]
--                              [ PROMPT('prompt data') ] 
--                              [ DEFAULT('default value') ]
--                              [ HELP('help data', 'help data',...) ]
--
--   Required - label-name
--   Default  - ASIS
--              FIRST(ALPHA)
--              OTHER(ALPHA)
--              CHAR
--
--
-- Operands -
--
--    label       This name is used as the symbolic name within the PCL. and 
--                PDL. stems for the operand described by this method.
--
--    LIST        The command operands can be entered by the user as a list:
--                   commandname (operand,operand, ...)
--
--    RANGE       This positional operand can be entered by the terminal user
--                as a range, that is, in the form:
--                   commandname operand:operand
--
--    ASTERISK    An asterisk can be substituted for this positional operand.
--                Note: ASTERISK and INTEG are mutually exclusive. 
--
--    ASIS        The operand is to be left as it was entered by the user.
--    UPPERCASE   The operand is to be translated to uppercase.
--
--    FIRST       Specify the character type restriction on the first character
--                of the string.
--
--    OTHER       Specify the character type restriction on the characters
--                of the string other than the first character.
--
--    Specify the restrictions on the characters of the string by coding one
--    of the following character types after the FIRST and the OTHER operands.
--    This is true unless HEX, INTEG, or CHAR is specified; FIRST and OTHER
--    serve no purpose in these cases.
--    
--    ALPHA       An alphabetic character or one of the special characters
--                $, #, §. ALPHA is the default value for both the FIRST and
--                the OTHER operands.
--                
--    NUMERIC     A digit, 0-9.
--    
--    ALPHANUM    An alphabetic character, one of the special characters
--                $, #, @, or a number 0-9.
--
--    HEX         A hexadecimal digit, 0-9 a-f A-F.
--    
--    ANY         Any character other than a blank, comma, tab, or semicolon.
--                Parentheses must be balanced.
--
--    VALIDCK('validity checking method')
--                Supply the name of a validity checking method if you want to
--                perform additional validity checking on this operand. Parse runs 
--                this method after first determining that the operand is 
--                syntactically correct.
--                  
--    PROMPT ('prompt data')
--                The operand is required; the prompting data is the message
--                to be issued if the operand is not entered by the user. 
--                If prompting is necessary and prompt mode is on, the 
--                parse method adds the word ENTER to the beginning of this
--                message before writing it to the user. If prompting is 
--                necessary but no-prompt mode is on, the parse method adds
--                the word MISSING to the beginning of this message before
--                writing it to the user.
--
--    DEFAULT ('default value')
--                The operand is required, but the user need not enter it.
--                If the operand is not entered, the value specified as the
--                default value is used.
--                Note: If neither PROMPT nor DEFAULT is specified, the
--                operand is optional. The parse method takes no action if
--                the operand specified by this method is not present in
--                the command buffer.
--
--    HELP ('help data', 'help data',...)
--                You can provide one or more second-level messages.
--                Specify each message as quoted string. These messages are
--                issued one at a time after each question mark is entered 
--                by the user in response to a prompting message from the 
--                parse method. Parse adds the word ENTER (in prompt mode)
--                or MISSING (in no-prompt mode) to the beginning of each
--                message before writing it to the user.
----
--::METHOD   KEYWD 
--
-- To describe a keyword operand, use the KEYWD method immediately followed
-- by a series of NAME methods that indicate the possible names for the 
-- keyword operand. 
-- Keyword operands can appear in any order in the command but must follow all 
-- positional operands. A user is never required to enter a keyword operand;
-- if he does not, the default value you supply, if you choose to supply one,
-- is used. 
-- Keywords can consist of any combination of alphanumeric characters, the
-- first of which must be an alphabetic character.
--
-- Syntax -
--
--    parse~KEYWD("label-name     [ DEFAULT(default value) ]  ")
--
--
--   Required - label-name
--   Default  - none
--
--
-- Operands -
--
--    label       This name is used as the symbolic name within the PCL. and 
--                PDL. stems for the operand described by this method.
--
--    DEFAULT ('default value')
--                The default value you specify is the value that is used if
--                this keyword is not present in the command buffer. Specify
--                the valid keyword names with NAME methods following this
--                KEYWD method run.
----
--::METHOD   NAME
--
--   Use the NAME method to do the following:
--     - Define keyword operand names. In this case, use the NAME method
--       together with the KEYWD method.
--     - Define reserved word operand names. In this case, use the NAME method
--       together with the RSVWD method.
--
--   Defining Keyword Operand Names
--
--   Use a series of NAME method runs to indicate the possible names for a
--   keyword operand. One NAME method run is needed for each possible
--   keyword name. Code the NAME method run immediately following the
--   KEYWD method run to which they pertain.
--
--
-- Syntax -
--
--    parse~NAME("keyword-name    [ ALIAS('name','name',...) ]
--                                [ INSERT('keyword-string') ]
--                                [ SUBFLD(subfield-name)    ]    ")
--
--   Required - keyword-name
--   Default  - none
--
--   Abbreviations and Synonyms
--   
--      NOTE - in addition to normal short forms these are accepted
--
--      SUBFLD       SUBFIELD, SUBCOMMAND, SUBCMD
--
--
-- Operands -
--
--    name        One of the valid keyword operands for the KEYWD method or
--                RSVWD method that precedes this NAME method. 
--
--    SUBFLD (subfield-name)
--                This option indicates that this keyword name has other 
--                operands associated with it. Use the subfield-name as the
--                label field of the SUBF method that begins the description
--                of the possible operands in the subfield.
--
--                Use the subfield parameter to define different subcommand
--                syntax descriptions if the NAME methods immediately follow
--                the RSVWD method describing the first positional operand.
--
--    INSERT ('keyword-string')
--                The use of some keyword operands implies that other keyword
--                operands are required. The parse method inserts the keyword
--                string specified into the command string just as if it had
--                been entered as part of the original command string. 
--
--    ALIAS ('name', 'name',...)
--                specifies one or more alias names for a keyword. Each name
--                represents a valid abbreviation or alternate name and must
--                be enclosed in quotes. All abbreviations or names must be
--                enclosed in a single set of parentheses. Parse automatically
--                accepts a keyword abbreviation if the abbreviation is 
--                distinguishable from the other keywords of the command
--                or subcommand. Therefore, parse does not require you to
--                code unambiguous abbreviations as alias names.
----
--::METHOD   SUBF
--
-- Keyword operands can have subfields associated with them. A subfield
-- consists of a parenthesized list of operands (either positional or keyword 
-- types) which directly follows the keyword.
-- Use the SUBF method to indicate the beginning of a subfield description. The 
-- SUBF method ends the main part of the command description or the previous 
-- subfield description, and begins a new subfield description. All subfield 
-- descriptions must occur after the main part of the parameter control list.
-- 
-- The SUBF method is used only to begin the subfield description; 
-- the subfield is described using the POSIT, IDENT, RSVWD, and KEYWD methods, 
-- depending upon the type of operands within the subfield.
-- The label of this method must be the same name as the SUBFLD operand of the 
-- NAME method that you coded to describe the keyword name.
--
--
-- Syntax -
--
--    parse~SUBF(" label-name ")
--
--   Required - label-name 
--   Default  - none
--
--
-- Operands -
--
--    label       The name you supply as the label of this macro instruction 
--                must be the same name you have coded as the SUBFLD operand of 
--                the NAME method describing the keyword name that takes this 
--                subfield.
----
--::METHOD   SYNTAX
--
--
-- If a question mark is entered and no second-level messages were provided,
-- or they have all been issued in response to previous question marks, parse
-- displays the command syntax to provide the user with additional 
-- information.
-- This information is displayed only once during a prompting sequence for a
-- given operand. If the user enters another question mark after viewing the
-- on-line usage information, the NO INFORMATION AVAILABLE message is issued.
--
-- You can run the SYNTAX method anywhere between the INIT and the PARSE method.
-- There is no limit on the number of method runs.
-- 
-- 
-- Syntax -
--
--    parse~SYNTAX('help data' )
----
--::METHOD   ENDP
--
-- Use the ENDP method to inform the parse method that it has reached the
-- end of the parameter control list built for this command.
-- 
--
-- Syntax -
--
--    parse~ENDP
----
--::METHOD   PARSE
--
-- The function of the parse method is to syntax check command operands within
-- the command buffer against the PCL, and build a PDL containing the results 
-- of the syntax check. In addition, the parse method provides the following 
-- services that can be selected by the calling routine:
-- 
--    -  It prompts the user if required operands are missing or incorrect.
--    
--    -  It issues messages for certain error conditions.
--    
--    -  It appends second-level messages, supplied by the calling program, to
--       prompting messages.
--       
--    -  It translates the command operands to uppercase.
--    
--    -  It substitutes default values for missing operands.
--    
--    -  It inserts implied keywords.
--    
-- Prompting the User for Missing or Required Operands
-- 
-- The parse method prompts the user if the command operands found are 
-- incorrect or if required operands are missing. It allows the user to enter
-- a missing operand or correct an incorrect one without having to reenter the
-- entire command. 
-- The parse method prompts, and the user must respond, in the following
-- situations:
--
--    -  An operand is syntactically not valid.
--
--    -  A keyword is ambiguous, that is, it is not clear to the parse
--       method which keyword of several similar ones is being entered.
--
--    -  A required positional operand is missing. The requirement for a
--       particular positional operand and the prompting message to be issued
--       if that operand is not present, are specified to the parse method 
--       through the PROMPT operand of the POSIT, RSVWD, and IDENT methods.
--       The parse method issues the prompting message supplied to these
--       methods.
--
--
-- Syntax -
--
--    parse~PARSE(command-string, " [ HELP | NOHELP ]
--                                  [ MSG | NOMSG ]
--                                  [ PROMPT | NOPROMPT ]
--                                  [ TRACE | NOTRACE ]  ")
--
--
--   Required - command-string
--   
--   Default  - HELP
--              MSG
--              NOTRACE
--              PROMPT
--
--
-- Operands -
--
--    command     Command buffer the parse method is to syntax check.
--
--    HELP        Displays the syntax definition of the PCL and terminates
--                parse processing with PDL.SYNTAX=4 if the command string 
--                is one of the following:
--                   ?
--                   -h
--                   /h
--                   -?
--                   /?
--    NOHELP      Disables HELP mode.
--
--    MSG         Displays error messages.
--    NOMSG       Suppress error messages.
--
--    PROMPT      Enables prompt mode for invalid or missing operands.
--    NOPROMPT    Disables prompt mode.
--
--    TRACE       Activates the REXX 'trace i' during execution of class methods. 
--    NOTRACE     Deactivates the REXX trace.
--
----
--    Example Using The Parse Class
--
--      mTrap = .PARSE~new
--      mTrap~rsvwd("Request prompt(Action) help('Type of Request')")
--
--      mTrap~name("ADD       alias(DEFINE)  subcmd(ADDCMD)")
--      mTrap~name("CHANGE    alias(ALTER)   subcmd(CHANGECMD)")
--      mTrap~name("DELETE                   subcmd(IDONLY)")
--      mTrap~name("DISABLE                  subcmd(IDONLY)")
--      mTrap~name("ENABLE                   subcmd(IDONLY)")
--      mTrap~name("SHOW      alias(DISPLAY) subcmd(SHOWCMD)")
--      
--      mTrap~subf('ADDCMD')
--      mTrap~keywd('IDKEYWD default(ID)')
--      mTrap~name('ID subfield(IDFLD)')
--      mTrap~keywd('MASKKEYWD default(MASK)')
--      mTrap~name('MASK subfield(MASKFLD)')
--      mTrap~keywd('ACTIONKEYWD default(ACTION)')
--      mTrap~name('ACTION subfield(ACTIONFLD)')
--      mTrap~keywd('PARMKEYWD')
--      mTrap~name('PARM alias(PARAMETER) subfield(PARMFLD)')
--      mTrap~keywd('SYSIDKEYWD default(SYSID)')
--      mTrap~name('SYSID alias(SYSTEMS) subfield(SYSIDFLD)')
--      mTrap~keywd('STATUS default(ENABLE)')
--      mTrap~name('ENABLE')
--      mTrap~name('DISABLE')
--      mTrap~subf('IDFLD')
--      mTrap~ident("ID first(ALPHA) other(ANY) prompt('Trap Identifier') help('Name of Trap')")
--      mTrap~subf('ACTIONFLD')
--      mTrap~posit("ACTION QSTRING ASIS prompt('Action String') help('Action String to Execute if a Message matches a Trap')")
--      mTrap~subf('PARMFLD')
--      mTrap~posit("PARM QSTRING ASIS prompt('Parameter') help('Parameter to be passed')")
--      mTrap~subf('MASKFLD')
--      mTrap~posit("MASK QSTRING ASIS prompt('Mask Pattern') help('Mask Pattern to define')")
--      mTrap~subf('SYSIDFLD')
--      mTrap~ident("SYSID first(ALPHA) other(ANY) maxlen(8) LIST ASTERISK prompt('System Name') default('*') help('System Name where Trap should match')")
--      
--      mTrap~subf('CHANGECMD')
--      mTrap~keywd('IDKEYWD default(ID)')
--      mTrap~name('ID subfield(IDFLD)')
--      mTrap~keywd('MASKKEYWD')
--      mTrap~name('MASK subfield(MASKFLD)')
--      mTrap~keywd('ACTIONKEYWD')
--      mTrap~name('ACTION subfield(ACTIONFLD)')
--      mTrap~keywd('PARMKEYWD')
--      mTrap~name('PARM alias(PARAMETER) subfield(PARMFLD)')
--      mTrap~keywd('SYSIDKEYWD')
--      mTrap~name('SYSID alias(SYSTEMS) subfield(SYSIDFLD)')
--      mTrap~keywd('STATUS default(ENABLE)')
--      mTrap~name('ENABLE')
--      mTrap~name('DISABLE')
--      mTrap~subf('IDFLD')
--      mTrap~ident("ID first(ALPHA) other(ANY) prompt('Trap Identifier') help('Name of Trap')")
--      mTrap~subf('ACTIONFLD')
--      mTrap~posit("ACTION QSTRING ASIS prompt('Action String') help('Action String to Execute if a Message matches a Trap')")
--      mTrap~subf('PARMFLD')
--      mTrap~posit("PARM QSTRING ASIS prompt('Parameter') help('Parameter to be passed')")
--      mTrap~subf('MASKFLD')
--      mTrap~posit("MASK QSTRING ASIS prompt('Mask Pattern') help('Mask Pattern to define')")
--      mTrap~subf('SYSIDFLD')
--      mTrap~ident("SYSID first(ALPHA) other(ANY) maxlen(8) LIST ASTERISK prompt('System Name') default('*') help('System Name where Trap should match')")
--      
--      mTrap~subf('IDONLY')
--      mTrap~keywd('IDKEYWD default(ID)')
--      mTrap~name('ID subfield(IDFLD)')
--      mTrap~subf('IDFLD')
--      mTrap~ident("ID first(ALPHA) other(ANY) prompt('Trap Identifier') help('Name of Trap')")
--      
--      mTrap~subf('SHOWCMD')
--      mTrap~keywd('IDKEYWD default(ID)')
--      mTrap~name('ID subfield(IDFLD)')
--      mTrap~keywd('STATUS')
--      mTrap~name('ENABLE')
--      mTrap~name('DISABLE')
--      mTrap~subf('IDFLD')
--      mTrap~ident("ID first(ALPHA) other(ANY) prompt('Trap Identifier') help('Name of Trap')")
--      
--      mTrap~endp
--      
--      mTrap~syntax("")
--      mTrap~syntax("  Syntax:")
--      mTrap~syntax("")
--      mTrap~syntax("  TRAP ---- ADD ----- ID( trap-id ) --- MASK('mask string') ----------->>")
--      mTrap~syntax("            CHANGE")
--      mTrap~syntax("            DELETE")
--      mTrap~syntax("            DISABLE")
--      mTrap~syntax("            ENABLE")
--      mTrap~syntax("            SHOW")
--      mTrap~syntax("")
--      mTrap~syntax("    >>----- ACTION('action') ---- PARM('parm list') ------------------->>")
--      mTrap~syntax("")
--      mTrap~syntax("")
--      mTrap~syntax("    >>----- SYSID(name, name, ..) ----  ENABLE --------><")
--      mTrap~syntax("                                        DISABLE")
--      mTrap~syntax("")
--
::CLASS Parse PUBLIC

::METHOD init

	expose PCL. SUBF. GLB. mInit. mPosit. mRsvwd. mIdent. mKeywd. mName. mSubf. mParse.

	use arg argOptions, PCL.
	
	-- set hardcoded defaults
	GLB.TraceOpt = 'o'
	rc = trace(GLB.TraceOpt)

--	GLB.ParseOptions = 'TRACE NOPROMPT'
	GLB.ParseOptions = 'NOPROMPT'

	GLB.CommandMode = 1
	GLB.RecursiveMode = 0
	
	if arg(1, 'Exists') then do
		-- process option string
		do until argOptions~length = 0
			parse var argOptions Option argOptions
			select
				when 'RECURSIVE'~abbrev(Option)	then GLB.RecursiveMode = 1
				when 'TRACE'~abbrev(Option)		then GLB.TraceOpt = 'i'
				when 'NOTRACE'~abbrev(Option)		then GLB.TraceOpt = 'o'
				when 'COMMAND'~abbrev(Option)		then GLB.CommandMode = 1
				when 'ARG'~abbrev(Option)			then GLB.CommandMode = 0
				otherwise
				end
			end
		end

	HT = '09'x
	CR = '0D'x
	
	GLB.Alpha = xrange('a','z') || xrange('A','Z') || '$#§'
	GLB.Numeric = xrange('0','9')
	GLB.Alphanum = GLB.Alpha || GLB.Numeric
	GLB.Any = GLB.Alphanum || '@!§$%&/()<>=?*+#-_.'
	GLB.Hexadecimal = xrange('0','9')xrange('a','f')xrange('A','F')
	
	GLB.CMDDelimiter = HT' ,'CR'.()&;-/''='
	GLB.Delimiter = CR',();/''"='
	GLB.Specialx = '$#@'
	GLB.Special = '.&*-<+|!^%?:"'
	GLB.Separator = HT' ,'

	if \GLB.RecursiveMode & GLB.CommandMode then do
		-- build PCL. for method operands
		PCL.PROMPT = 1
		PCL.MSG = 1

      mPosit = .PARSE~new('ARG') /* ~posit */
      mPosit~ident('LABEL', 'ALPHA', 'ALPHANUM', , 'UPPERCASE', 'Label Name')
      mPosit~rsvwd('TYPE', 'TYPE',, 'Type of String')
      mPosit~name('STRING')
      mPosit~name('DSTRING')
      mPosit~name('QSTRING')
      mPosit~name('PSTRING')
      mPosit~keywd('LIST')
      mPosit~name('LIST')
      mPosit~keywd('ASIS', 'ASIS')
      mPosit~name('ASIS', 'ANYCASE MIXEDCASE')
      mPosit~name('UPPERCASE')
      mPosit~keywd('PROMPTKWD')
      mPosit~name('PROMPT',,,'PROMPTFLD')
      mPosit~keywd('DEFAULTKWD')
      mPosit~name('DEFAULT',,,'DEFAULTFLD')
      mPosit~keywd('HELPKWD')
      mPosit~name('HELP',,,'HELPFLD')
      mPosit~keywd('VALIDCKKWD')
      mPosit~name('VALIDCK',,,'VALIDCKFLD')
      mPosit~subf('PROMPTFLD')
      mPosit~posit('PROMPT', 'QSTRING', 'ASIS',,,'Prompt Value')
      mPosit~subf('DEFAULTFLD')
      mPosit~posit('DEFAULT', 'QSTRING', 'ASIS',,,'Default Value')
      mPosit~subf('HELPFLD')
      mPosit~posit('HELP', 'QSTRING', 'ASIS LIST',,,'Help Value')
      mPosit~subf('VALIDCKFLD')
      mPosit~ident('VALIDCK', 'ALPHA', 'ANY',,,'Validity Check Method')
      mPosit. = mPosit~endp
      
      mRsvwd = .PARSE~new('ARG') /* ~rsvwd */
      mRsvwd~ident('LABEL', 'ALPHA', 'ALPHANUM', , 'UPPERCASE', 'Label Name')
      mRsvwd~keywd('PROMPTKWD')
      mRsvwd~name('PROMPT',,,'PROMPTFLD')
      mRsvwd~keywd('DEFAULTKWD')
      mRsvwd~name('DEFAULT',,,'DEFAULTFLD')
      mRsvwd~keywd('HELPKWD')
      mRsvwd~name('HELP',,,'HELPFLD')
      mRsvwd~subf('PROMPTFLD')
      mRsvwd~posit('PROMPT', 'QSTRING', 'ASIS',,,'Prompt Value')
      mRsvwd~subf('DEFAULTFLD')
      mRsvwd~posit('DEFAULT', 'QSTRING', 'ASIS',,,'Default Value')
      mRsvwd~subf('HELPFLD')
      mRsvwd~posit('HELP', 'QSTRING', 'ASIS LIST',,,'Help Value')
      mRsvwd. = mRsvwd~endp
      
      mIdent = .PARSE~new('ARG') /* ~ident */
      mIdent~ident('LABEL', 'ALPHA', 'ALPHANUM', , 'UPPERCASE', 'Label Name')
      mIdent~keywd('FIRSTKWD', 'FIRST')
      mIdent~name('FIRST',,,'FIRSTFLD')
      mIdent~keywd('OTHERKWD', 'OTHER')
      mIdent~name('OTHER',,,'OTHERFLD')
      mIdent~keywd('MAXLENKWD')
      mIdent~name('MAXLEN',,,'MAXLENFLD')
      mIdent~keywd('ASTERISK')
      mIdent~name('ASTERISK')
      mIdent~keywd('LIST')
      mIdent~name('LIST')
      mIdent~keywd('RANGE')
      mIdent~name('RANGE')
      mIdent~keywd('ASIS', 'ASIS')
      mIdent~name('ASIS', 'ANYCASE MIXEDCASE')
      mIdent~name('UPPERCASE')
      mIdent~keywd('STRING')
      mIdent~name('CHAR')
      mIdent~name('INTEG')
      mIdent~name('HEX')
      mIdent~keywd('PROMPTKWD')
      mIdent~name('PROMPT',,,'PROMPTFLD')
      mIdent~keywd('DEFAULTKWD')
      mIdent~name('DEFAULT',,,'DEFAULTFLD')
      mIdent~keywd('HELPKWD')
      mIdent~name('HELP',,,'HELPFLD')
      mIdent~keywd('VALIDCKKWD')
      mIdent~name('VALIDCK',,,'VALIDCKFLD')
      mIdent~subf('FIRSTFLD')
      mIdent~keywd('FIRST', 'ALPHA')
      mIdent~name('ALPHA')
      mIdent~name('ALPHANUM')
      mIdent~name('NUMERIC')
      mIdent~name('HEX')
      mIdent~name('ANY')
      mIdent~subf('OTHERFLD')
      mIdent~keywd('OTHER', 'ALPHA')
      mIdent~name('ALPHA')
      mIdent~name('ALPHANUM')
      mIdent~name('NUMERIC')
      mIdent~name('HEX')
      mIdent~name('ANY')
      mIdent~subf('MAXLENFLD')
      mIdent~ident('MAXLEN', 'NUMERIC', 'NUMERIC','0',,'Maximum Length')
      mIdent~subf('PROMPTFLD')
      mIdent~posit('PROMPT', 'QSTRING', 'ASIS',,,'Prompt Value')
      mIdent~subf('DEFAULTFLD')
      mIdent~posit('DEFAULT', 'QSTRING', 'ASIS',,,'Default Value')
      mIdent~subf('HELPFLD')
      mIdent~posit('HELP', 'QSTRING', 'ASIS LIST',,,'Help Value')
      mIdent~subf('VALIDCKFLD')
      mIdent~ident('VALIDCK', 'ALPHA', 'ANY',,,'Validity Check Method')
      mIdent. = mIdent~endp
      
      mKeywd = .PARSE~new('ARG') /* ~keywd */
      mKeywd~ident('LABEL', 'ALPHA', 'ALPHANUM', , 'UPPERCASE', 'Label Name')
      mKeywd~keywd('DEFAULTKWD')
      mKeywd~name('DEFAULT',,,'DEFAULTFLD')
      mKeywd~subf('DEFAULTFLD')
      mKeywd~posit('DEFAULT', 'QSTRING', 'ASIS',,,'Default Value')
      mKeywd. = mKeywd~endp
      
      
      mName = .PARSE~new('ARG') /* ~name */
      mName~ident('NAME', 'ALPHA', 'ALPHANUM', , 'UPPERCASE', 'Keyword Name')
      mName~keywd('ALIASKWD')
      mName~name('ALIAS',,,'ALIASFLD')
      mName~keywd('INSERTKWD')
      mName~name('INSERT',,,'INSERTFLD')
      mName~keywd('SUBFIELDKWD')
      mName~name('SUBFIELD','SUBFLD SUBCOMMAND SUBCMD',,'SUBFIELDFLD')
      mName~subf('ALIASFLD')
      mName~posit('ALIAS', 'QSTRING', 'UPPERCASE LIST',,,'Keyword Alias')
      mName~subf('INSERTFLD')
      mName~posit('INSERT', 'QSTRING', 'UPPERCASE',,,'Insert Keyword')
      mName~subf('SUBFIELDFLD')
      mName~posit('SUBFIELD', 'QSTRING', 'UPPERCASE',,,'Subfield Name')
      mName. = mName~endp
      
      mSubf = .PARSE~new('ARG') /* ~subf */
      mSubf~ident('LABEL', 'ALPHA', 'ALPHANUM',,, 'SubField Label Name')
      mSubf. = mSubf~endp
      
      mParse = .PARSE~new('ARG') /* ~parse */
      mParse~keywd('HELP', 'HELP')
      mParse~name('HELP')
      mParse~name('NOHELP')
      mParse~keywd('TRACE', 'NOTRACE')
      mParse~name('TRACE')
      mParse~name('NOTRACE')
      mParse~keywd('PROMPT', 'PROMPT')
      mParse~name('PROMPT')
      mParse~name('NOPROMPT')
      mParse~keywd('MSG', 'MSG')
      mParse~name('MSG')
      mParse~name('NOMSG')
      mParse. = mParse~endp
     	
      end

	if arg(2, 'Exists') then do x1 = 1 to PCL.0
		-- reset flags in PCL
		PCL.x1.FLAGS = ''
		if PCL.x1.PCE = 'RSVWD' | PCL.x1.PCE = 'KEYWD' then do
			do y1 = 1 to PCL.x1.KEYWD.0
				PCL.x1.KEYWD.y1.FLAGS = ''
				end
			end
		end

	else do
		drop PCL.

		PCL.0 = 0
		PCL.SYNTAX = 0
		PCL.SYNTAX.0 = 0
		PCL.POSPARM = 0
		PCL.SUBF = 0
		PCL.FLAGS = ''
		PCL.PROMPT = 1
		PCL.MSG = 1
		end
	
--
::METHOD posit

	expose PCL. SUBF. GLB. mPosit.

	rc = trace(GLB.TraceOpt)

	x1 = PCL.0 + 1
	PCL.0 = x1
	self~SetSubFieldPCEs(x1)
	PCL.x1.PCE = 'POSIT'
	PCL.x1.FLAGS = ''
	if PCL.SUBF = 0 then PCL.POSPARM = x1

   if GLB.CommandMode then do
		-- process command buffer
		mPosit = .PARSE~new('RECURSIVE', mPosit.)
		dPosit. = mPosit~parse(arg(1), GLB.ParseOptions)
		if min(wordpos('TRACE', GLB.ParseOptions),1) then mPosit~PrintPDL('mPosit')

		PCL.x1.ASIS = min(wordpos('ASIS', dPosit.ASIS.DATA),1)

		PCL.x1.ID = dPosit.LABEL.DATA.1
		PCL.x1.TYPE = dPosit.TYPE.DATA
		PCL.x1.LIST = min(wordpos('PRESENT', dPosit.LIST.FLAGS),1)

		if min(wordpos('PRESENT', dPosit.PROMPTKWD.FLAGS),1) then do
			PCL.x1.PROMPT = dPosit.PROMPT.DATA.1
			end
		else do
			PCL.x1.PROMPT = ''
			end

		if min(wordpos('PRESENT', dPosit.DEFAULTKWD.FLAGS),1) then do
			PCL.x1.DEFAULT = dPosit.DEFAULT.DATA.1
			end
		else do
			PCL.x1.DEFAULT = ''
			end

		if min(wordpos('PRESENT', dPosit.HELPKWD.FLAGS),1) then do
			PCL.x1.HELP.0 = dPosit.HELP.DATA.0
			do x2 = 1 to PCL.x1.HELP.0
				PCL.x1.HELP.x2 = dPosit.HELP.DATA.x2
				end
			end
		else do
			PCL.x1.HELP.0 = 0
			end

		if min(wordpos('PRESENT', dPosit.VALIDCK.FLAGS),1) then do
			PCL.x1.VALIDCK = dPosit.VALIDCK.DATA.1
			end
		else do
			PCL.x1.VALIDCK = ''
			end
		end

	else do
   	-- process positional parms
		use arg argId, argType, argOptions, argPrompt, argDefault, argHelp, argValidCK

   	if arg() < 2 then raise syntax 93.901 array ( '2-7' )
	   if arg() > 7 then raise syntax 93.902 array ( '2-7' )
   	if arg(1,'Omitted') then raise syntax 93.903 array ( 'Name' )
   	if arg(2,'Omitted') then raise syntax 93.903 array ( 'Type' )

		PCL.x1.ID = argId

		select
			when argType = 'STRING'  then PCL.x1.TYPE = argType
			when argType = 'DSTRING' then PCL.x1.TYPE = argType
			when argType = 'PSTRING' then PCL.x1.TYPE = argType
			when argType = 'QSTRING' then PCL.x1.TYPE = argType
			otherwise
			raise syntax 93.914 array ('STRING DSTRING PSTRING QSTRING', argType)
			end
	
		if arg(3, 'Exists') then do
			PCL.x1.ASIS = min(wordpos('ASIS', argOptions),1)
			PCL.x1.LIST = min(wordpos('LIST', argOptions),1)
			end
		else do
			PCL.x1.ASIS = 0
			PCL.x1.LIST = 0
			PCL.x1.RANGE = 0
			end

		if arg(4, 'Exists') then PCL.x1.PROMPT = argPrompt
	                       else PCL.x1.PROMPT = ''

		if arg(5, 'Exists') then PCL.x1.DEFAULT = argDefault
	                       else PCL.x1.DEFAULT = ''

		if arg(6, 'Exists') then do
			PCL.x1.HELP.0 = 1
			PCL.x1.HELP.1 = argHelp
			end
		else do
			PCL.x1.HELP.0 = 0
			PCL.x1.HELP = ''
			end

		if arg(7, 'Exists') then do
			PCL.x1.VALIDCK = argValidCK
			end
		else do
			PCL.x1.VALIDCK = ''
			end
		end

	if PCL.x1.VALIDCK \= '' then do
		if self~hasmethod(PCL.x1.VALIDCK) = 0 then do
			raise syntax 93.917 array (PCL.x1.VALIDCK)
			end
		end

--
::METHOD term PRIVATE
::METHOD oper PRIVATE

--
::METHOD rsvwd

	expose PCL. SUBF. GLB. mRsvwd.

	rc = trace(GLB.TraceOpt)

	x1 = PCL.0 + 1
	PCL.0 = x1
	self~SetSubFieldPCEs(x1)
	PCL.x1.PCE = 'RSVWD'
	PCL.x1.FLAGS = ''
	PCL.x1.KEYWD.0 = 0
	if PCL.SUBF = 0 then PCL.POSPARM = x1

   if GLB.CommandMode then do
		-- process command buffer
		mRsvwd = .PARSE~new('RECURSIVE', mRsvwd.)
		dRsvwd. = mRsvwd~parse(arg(1), GLB.ParseOptions)
		if min(wordpos('TRACE', GLB.ParseOptions),1) then mRsvwd~PrintPDL('mRsvwd')

		PCL.x1.ID = dRsvwd.LABEL.DATA.1

		if min(wordpos('PRESENT', dRsvwd.PROMPTKWD.FLAGS),1) then do
			PCL.x1.PROMPT = dRsvwd.PROMPT.DATA.1
			end
		else do
			PCL.x1.PROMPT = ''
			end

		if min(wordpos('PRESENT', dRsvwd.DEFAULTKWD.FLAGS),1) then do
			PCL.x1.DEFAULT = dRsvwd.DEFAULT.DATA.1
			end
		else do
			PCL.x1.DEFAULT = ''
			end

		if min(wordpos('PRESENT', dRsvwd.HELPKWD.FLAGS),1) then do
			PCL.x1.HELP.0 = dRsvwd.HELP.DATA.0
			do x2 = 1 to PCL.x1.HELP.0
				PCL.x1.HELP.x2 = dRsvwd.HELP.DATA.x2
				end
			end
		else do
			PCL.x1.HELP.0 = 0
			end
		end

	else do
   	-- process positional parms
		use arg argId, argPrompt, argDefault, argHelp

		if arg() < 1 then raise syntax 93.901 array ( '1-4' )
		if arg() > 4 then raise syntax 93.902 array ( '1-4' )
		if arg(1,'Omitted') then raise syntax 93.903 array ( 'Name' )

		PCL.x1.ID = argId

		if arg(2, 'Exists') then PCL.x1.PROMPT = argPrompt
	                       else PCL.x1.PROMPT = ''

		if arg(3, 'Exists') then PCL.x1.DEFAULT = argDefault
	                       else PCL.x1.DEFAULT = ''

		if arg(4, 'Exists') then do
			PCL.x1.HELP.0 = 1
			PCL.x1.HELP.1 = argHelp
			end
		else do
			PCL.x1.HELP.0 = 0
			PCL.x1.HELP = ''
			end
		end
		
--
::METHOD ident

	expose PCL. SUBF. GLB. mIdent.

	rc = trace(GLB.TraceOpt)

	x1 = PCL.0 + 1
	PCL.0 = x1
	self~SetSubFieldPCEs(x1)
	PCL.x1.PCE = 'IDENT'
	PCL.x1.FLAGS = ''
	if PCL.SUBF = 0 then PCL.POSPARM = x1

   if GLB.CommandMode then do
		-- process command buffer
		mIdent = .PARSE~new('RECURSIVE', mIdent.)
		dIdent. = mIdent~parse(arg(1), GLB.ParseOptions)
		if min(wordpos('TRACE', GLB.ParseOptions),1) then mIdent~PrintPDL('mIdent')

		PCL.x1.ID = dIdent.LABEL.DATA.1

		if min(wordpos('PRESENT', dIdent.FIRST.FLAGS),1) then do
   		select
				when dIdent.FIRST.DATA = 'HEX' 		then PCL.x1.FIRST = GLB.Hexadecimal
   			when dIdent.FIRST.DATA = 'ALPHA'    then PCL.x1.FIRST = GLB.Alpha
   			when dIdent.FIRST.DATA = 'NUMERIC'  then PCL.x1.FIRST = GLB.Numeric
   			when dIdent.FIRST.DATA = 'ALPHANUM' then PCL.x1.FIRST = GLB.Alphanum
   			when dIdent.FIRST.DATA = 'ANY'      then PCL.x1.FIRST = GLB.Any
   			end
   		end
   	else do
   		PCL.x1.FIRST = ''
   		end
	
		if min(wordpos('PRESENT', dIdent.OTHER.FLAGS),1) then do
   		select
				when dIdent.OTHER.DATA = 'HEX' 		then PCL.x1.OTHER = GLB.Hexadecimal
   			when dIdent.OTHER.DATA = 'ALPHA'    then PCL.x1.OTHER = GLB.Alpha
   			when dIdent.OTHER.DATA = 'NUMERIC'  then PCL.x1.OTHER = GLB.Numeric
   			when dIdent.OTHER.DATA = 'ALPHANUM' then PCL.x1.OTHER = GLB.Alphanum
   			when dIdent.OTHER.DATA = 'ANY'      then PCL.x1.OTHER = GLB.Any
   			end
   		end
   	else do
   		PCL.x1.OTHER = ''
   		end

		if min(wordpos('PRESENT', dIdent.MAXLEN.FLAGS),1) then do
			PCL.x1.MAXLEN = dIdent.MAXLEN.DATA.1
			end
		else do
			PCL.x1.MAXLEN = 0
			end

		PCL.x1.ASIS = min(wordpos('ASIS', dIdent.ASIS.DATA),1)
		PCL.x1.ASTERISK  = min(wordpos('PRESENT', dIdent.ASTERISK.FLAGS),1)
		PCL.x1.LIST = min(wordpos('PRESENT', dIdent.LIST.FLAGS),1)
		PCL.x1.RANGE = min(wordpos('PRESENT', dIdent.RANGE.FLAGS),1)

		PCL.x1.STRING = dIdent.STRING.DATA

		if min(wordpos('PRESENT', dIdent.STRING.FLAGS),1) then do
			PCL.x1.STRING = dIdent.STRING.DATA
			end
		else do
			PCL.x1.STRING = ''
			end

		if min(wordpos('PRESENT', dIdent.PROMPTKWD.FLAGS),1) then do
			PCL.x1.PROMPT = dIdent.PROMPT.DATA.1
			end
		else do
			PCL.x1.PROMPT = ''
			end

		if min(wordpos('PRESENT', dIdent.DEFAULTKWD.FLAGS),1) then do
			PCL.x1.DEFAULT = dIdent.DEFAULT.DATA.1
			end
		else do
			PCL.x1.DEFAULT = ''
			end

		if min(wordpos('PRESENT', dIdent.HELPKWD.FLAGS),1) then do
			PCL.x1.HELP.0 = dIdent.HELP.DATA.0
			do x2 = 1 to PCL.x1.HELP.0
				PCL.x1.HELP.x2 = dIdent.HELP.DATA.x2
				end
			end
		else do
			PCL.x1.HELP.0 = 0
			end

		if min(wordpos('PRESENT', dIdent.VALIDCK.FLAGS),1) then do
			PCL.x1.VALIDCK = dIdent.VALIDCK.DATA.1
			end
		else do
			PCL.x1.VALIDCK = ''
			end

		end

	else do
   	-- process positional parms
		use arg argId, argFirst, argOther, argMaxLength, argOptions, argPrompt, argDefault, argHelp, argValidCK

	   if arg() < 1 then raise syntax 93.901 array ( '1-9' )
	   if arg() > 9 then raise syntax 93.902 array ( '1-9' )
	   if arg(1,'Omitted') then raise syntax 93.903 array ( 'Name' )

		PCL.x1.ID = argId

		if arg(2, 'Exists') then do
			select
				when argFirst = 'HEX' then PCL.x1.FIRST = GLB.Hexadecimal
				when argFirst = 'ALPHA' then PCL.x1.FIRST = GLB.Alpha
				when argFirst = 'NUMERIC' then PCL.x1.FIRST = GLB.Numeric
				when argFirst = 'ALPHANUM' then PCL.x1.FIRST = GLB.Alphanum
				when argFirst = 'ANY' then PCL.x1.FIRST = GLB.Any
				otherwise
				PCL.x1.FIRST = argFirst
				end
			end
		else PCL.x1.FIRST = GLB.Alpha
	
		if arg(3, 'Exists') then do
			select
				when argOther = 'HEX' then PCL.x1.OTHER = GLB.Hexadecimal
				when argOther = 'ALPHA' then PCL.x1.OTHER = GLB.Alpha
				when argOther = 'NUMERIC' then PCL.x1.OTHER = GLB.Numeric
				when argOther = 'ALPHANUM' then PCL.x1.OTHER = GLB.Alphanum
				when argOther = 'ANY' then PCL.x1.OTHER = GLB.Any
				otherwise
				PCL.x1.OTHER = argOther
				end
			end
		else PCL.x1.OTHER = GLB.Alpha
	
		if arg(4, 'Exists') then PCL.x1.MAXLEN = argMaxLength
		                    else PCL.x1.MAXLEN = 0

		if arg(5, 'Exists') then do
			PCL.x1.ASTERISK = min(wordpos('ASTERISK', argOptions),1)
			PCL.x1.ASIS = min(wordpos('ASIS', argOptions),1)
			PCL.x1.LIST = min(wordpos('LIST', argOptions),1)
			PCL.x1.RANGE = min(wordpos('RANGE', argOptions),1)
			PCL.x1.STRING = word('CHAR',2 - min(wordpos('CHAR', argOptions),1))
			PCL.x1.STRING = word('INTEG',2 - min(wordpos('INTEG', argOptions),1))
			PCL.x1.STRING = word('HEX',2 - min(wordpos('HEX', argOptions),1))
			end
		else do
			PCL.x1.ASTERISK = 0
			PCL.x1.ASIS = 1
			PCL.x1.LIST = 0
			PCL.x1.RANGE = 0
			PCL.x1.STRING = 0
			end

		if arg(6, 'Exists') then PCL.x1.PROMPT = argPrompt
		                    else PCL.x1.PROMPT = ''

		if arg(7, 'Exists') then PCL.x1.DEFAULT = argDefault
		                    else PCL.x1.DEFAULT = ''

		if arg(8, 'Exists') then do
			PCL.x1.HELP.0 = 1
			PCL.x1.HELP.1 = argHelp
			end
		else do
			PCL.x1.HELP.0 = 0
			PCL.x1.HELP = ''
			end

		if arg(9, 'Exists') then do
			PCL.x1.VALIDCK = argValidCK
			end
		else do
			PCL.x1.VALIDCK = ''
			end
		end

	if PCL.x1.VALIDCK \= '' then do
		if \self~hasmethod(PCL.x1.VALIDCK) then do
			raise syntax 93.917 array (PCL.x1.VALIDCK)
			end
		end


--
::METHOD keywd

	expose PCL. SUBF. GLB. mKeywd.

	rc = trace(GLB.TraceOpt)

	x1 = PCL.0 + 1
	PCL.0 = x1
	self~SetSubFieldPCEs(x1)
	PCL.x1.PCE = 'KEYWD'
	PCL.x1.KEYWD.0 = 0
	PCL.x1.FLAGS = ''

   if GLB.CommandMode then do
		-- process command buffer
		mKeywd = .PARSE~new('RECURSIVE', mKeywd.)
		dKeywd. = mKeywd~parse(arg(1), GLB.ParseOptions)
		if min(wordpos('TRACE', GLB.ParseOptions),1) then mKeywd~PrintPDL('mKeywd')

		PCL.x1.ID = dKeywd.LABEL.DATA.1
		if min(wordpos('PRESENT', dKeywd.DEFAULTKWD.FLAGS),1) then do
			PCL.x1.DEFAULT = dKeywd.DEFAULT.DATA.1
			end
		else do
			PCL.x1.DEFAULT = ''
			end
		end
		
	else do
   	-- process positional parms
		use arg argId, argDefault
	
		if arg() < 1 then raise syntax 93.901 array ( '1-2' )
		if arg() > 2 then raise syntax 93.902 array ( '1-2' )
		if arg(1,'Omitted') then raise syntax 93.903 array ( 'Name' )

		PCL.x1.ID = argId
		if arg(2, 'Exists') then PCL.x1.DEFAULT = argDefault
	                       else PCL.x1.DEFAULT = ''
		end
	
	
--
::METHOD name

	expose PCL. SUBF. GLB. mName.

	rc = trace(GLB.TraceOpt)

	x1 = PCL.0
	if PCL.x1.PCE \= 'KEYWD' & PCL.x1.PCE \= 'RSVWD' then do 
		say 'Invalid sequence detected, preceeding KEYWD or RSVWD required'
		raise syntax 93
		end
	 
	x2 = PCL.x1.KEYWD.0 + 1
	PCL.x1.KEYWD.0 = x2

   if GLB.CommandMode then do
		-- process command buffer
		mName = .PARSE~new('RECURSIVE', mName.)
		dName. = mName~parse(arg(1), GLB.ParseOptions)
		if min(wordpos('TRACE', GLB.ParseOptions),1) then mName~PrintPDL('mName')

		PCL.x1.KEYWD.x2.NAME = dName.NAME.DATA.1
		PCL.x1.KEYWD.x2.FLAGS = ""
		PCL.x1.KEYWD.x2.MINLEN = length(PCL.x1.KEYWD.x2.NAME)

		if min(wordpos('PRESENT', dName.ALIASKWD.FLAGS),1) then do
			PCL.x1.KEYWD.x2.ALIAS.0 = dName.ALIAS.DATA.0
			do x3 = 1 to PCL.x1.KEYWD.x2.ALIAS.0
				PCL.x1.KEYWD.x2.ALIAS.x3.NAME = dName.ALIAS.DATA.x3
				PCL.x1.KEYWD.x2.ALIAS.x3.MINLEN = length(PCL.x1.KEYWD.x2.ALIAS.x3.NAME)
				end
			end
		else do
			PCL.x1.KEYWD.x2.ALIAS.0 = 0
			end

		if min(wordpos('PRESENT', dName.INSERTKWD.FLAGS),1) then do
			PCL.x1.KEYWD.x2.INSERT = dName.INSERT.DATA.1
			end
		else do
			PCL.x1.KEYWD.x2.INSERT = ''
			end

		if min(wordpos('PRESENT', dName.SUBFIELDKWD.FLAGS),1) then do
			PCL.x1.KEYWD.x2.SUBFLD = dName.SUBFIELD.DATA.1
			argSubField = PCL.x1.KEYWD.x2.SUBFLD
			if var('SUBF.'argSubField) then SUBF.argSubField = SUBF.argSubField '('x1 x2')'
			                           else SUBF.argSubField = '('x1 x2')'
			end
		else do
			PCL.x1.KEYWD.x2.SUBFLD = ''
			end
		PCL.x1.KEYWD.x2.SUBFLDID = 0

		end
		
	else do
   	-- process positional parms
		use arg argName, argAlias, argInsert, argSubField

		if arg() < 1 then raise syntax 93.901 array ( '1-4' )
		if arg() > 4 then raise syntax 93.902 array ( '1-4' )
		if arg(1,'Omitted') then raise syntax 93.903 array ( 'Name' )

		PCL.x1.KEYWD.x2.NAME = argName
		PCL.x1.KEYWD.x2.FLAGS = ""
		PCL.x1.KEYWD.x2.MINLEN = length(PCL.x1.KEYWD.x2.NAME)
	
		if arg(2, 'Exists') then do
			PCL.x1.KEYWD.x2.ALIAS.0 = words(arg(2))
			do x3 = 1 to PCL.x1.KEYWD.x2.ALIAS.0
				PCL.x1.KEYWD.x2.ALIAS.x3.NAME = word(arg(2),x3)
				PCL.x1.KEYWD.x2.ALIAS.x3.MINLEN = length(PCL.x1.KEYWD.x2.ALIAS.x3.NAME)
				end
			end
		else do
			PCL.x1.KEYWD.x2.ALIAS.0 = 0
			end

		if arg(3, 'Exists') then do
			PCL.x1.KEYWD.x2.INSERT = argInsert
			end
		else do
			PCL.x1.KEYWD.x2.INSERT = ''
			end

		if arg(4, 'Exists') then do
			PCL.x1.KEYWD.x2.SUBFLD = argSubField
			SUBF.argSubField = '('x1 x2')'
			end
		else do
			PCL.x1.KEYWD.x2.SUBFLD = ''
			end
		PCL.x1.KEYWD.x2.SUBFLDID = 0

   	end
		
--
::METHOD subf

	expose PCL. SUBF. GLB. mSubf.

	rc = trace(GLB.TraceOpt)

	x1 = PCL.0
	if x1 = 0 | PCL.x1.PCE = 'SUBF' then do
		say 'Invalid Syntax, Sequence error'
		raise syntax 93
		end
	 
	x1 = x1 + 1
	PCL.0 = x1
	PCL.x1.PCE = 'SUBF'
	PCL.x1.FLAGS = ''
	PCL.x1.PCES = 0
	if PCL.SUBF = 0 then PCL.SUBF = x1
	SUBF.0 = x1

   if GLB.CommandMode then do
		-- process command buffer
		mSubf = .PARSE~new('RECURSIVE', mSubf.)
		dSubf. = mSubf~parse(arg(1), GLB.ParseOptions)
		if min(wordpos('TRACE', GLB.ParseOptions),1) then mSubf~PrintPDL('mSubf')

		PCL.x1.ID = dSubf.LABEL.DATA.1
		end
		
	else do
   	-- process positional parms
		use arg argId
	
   	if arg() < 1 then raise syntax 93.901 array ( '1' )
   	if arg() > 1 then raise syntax 93.902 array ( '1' )

		PCL.x1.ID = argId
		end

	SubfId = PCL.x1.ID
	if SUBF.SubfId = '' then do
		say 'Invalid Syntax, Subfield' SubfId 'is not referenced'
		raise syntax 93
		end
		
	do until length(SUBF.SubfId) = 0
		parse var SUBF.SubfId '(' n1 n2 ')' SUBF.SubfId
		PCL.n1.KEYWD.n2.SUBFLDID = x1
		end
	drop SUBF.SubfId
	
--
::METHOD syntax

	expose PCL. GLB.
	use arg argLine

	rc = trace(GLB.TraceOpt)

   if arg() \= 1 then raise syntax 93.901 array ( '1' )

	x = PCL.SYNTAX.0 + 1
	PCL.SYNTAX.0 = x
	PCL.SYNTAX.x = argLine
	
--
::METHOD endp

	expose PCL. SUBF. GLB.

	rc = trace(GLB.TraceOpt)

	PCL.FLAGS = PCL.FLAGS || 'E'
	
	drop SUBF.0
	do i over SUBF.
		say 'Invalid Syntax, Subfield' i 'not referenced'
		raise syntax 93
		PCL.SYNTAX = 8
		end

	do x1 = 1 to PCL.0
		x1 = self~PrepareKeyWords(x1)
		if PCL.x1.PCE = 'SUBF' then iterate
		end

	return PCL.

--
::METHOD parse

	expose PCL. GLB. PDL. CBUF. mParse.

	rc = trace(GLB.TraceOpt)

	signal on halt name Attention
	
	if GLB.RecursiveMode then do
		-- recursive call
		PCL.PROMPT = 0
--		GLB.TraceOpt = 'o'
		GLB.HelpOpt = 0
		end
		
	else do
		-- no recursive call
      if GLB.CommandMode then do
   		-- process command buffer
   		if arg(2, 'Exists') then argOptions = arg(2)
   		                    else argOptions = ''
   		mParse = .PARSE~new('RECURSIVE', mParse.)
   		dParse. = mParse~parse(arg(2), GLB.ParseOptions)
   
   		if dParse.TRACE.DATA = 'TRACE' then do
   			GLB.TraceOpt = 'i'
   			mParse~PrintPDL('mParse')
   			end
   		else GLB.TraceOpt = 'o'
   
   		if dParse.PROMPT.DATA = 'PROMPT' then PCL.PROMPT = 1
   		                                 else PCL.PROMPT = 0
   
   		if dParse.MSG.DATA = 'MSG' then PCL.MSG = 1
   		                           else PCL.MSG = 0
   
   		if dParse.HELP.DATA = 'HELP' then GLB.HelpOpt = 1
   		                             else GLB.HelpOpt = 0
   		end
   		
   	else do
      	-- process positional parms
   		use arg argCBUF, argOptions, argPCL.
   
   	   if arg() < 1 then raise syntax 93.902 array ( '1-3' )
   	   if arg() > 3 then raise syntax 93.902 array ( '1-3' )
   
   		if arg(3, 'Exists') then PCL. = argPCL.
   		
   		if arg(2, 'Exists') then do
   			PCL.PROMPT = \min(wordpos('NOPROMPT', argOptions),1)
   			PCL.MSG = \min(wordpos('NOMSG', argOptions),1)
   			GLB.TraceOpt = left('i', min(wordpos('TRACE', argOptions),1))
   			GLB.HelpOpt = min(wordpos('HELP', argOptions),1)
   			end
   		else do
   			PCL.PROMPT = 0
   			PCL.MSG = 0
   			GLB.TraceOpt = 'o'
   			GLB.HelpOpt = 0
   			end
   		end
   	end
		
	rc = trace(GLB.TraceOpt)

	drop PDL.
	do i = 1 to PCL.0
		-- reset any flags from prior parse method invocation
		PCL.i.FLAGS = ''
		end
		
	PDL.SYNTAX = 0

	CBUF.0 = 1
	CBUF.1 = strip(arg(1), 'L')

	if GLB.HelpOpt then do
		parse upper var CBUF.1 HelpReq .
		if HelpReq == '?',
		 | HelpReq == '/H',
		 | HelpReq == '-H',
		 | HelpReq == '/?',
		 | HelpReq == '-?' then do
		 	PDL.MSG.0 = 0
		 	self~PrintSyntax
		 	PDL.SYNTAX = 4
		 	return PDL.
		 	end
		end

	self~ParseCommandBuffer(1, 1)
   self~ScanParms(1)

	return PDL.

Attention:
   drop PDL.
	PDL.SYNTAX = 8
	PDL.MSG.0 = 1
	PDL.MSG.1 = 'Parse terminated due to attention'
	return PDL.

--
::METHOD trace

	expose GLB.

	use arg GLB.TraceOpt

	return trace(GLB.TraceOpt)


--
::METHOD DisableKeyWordName

	expose PCL. GLB.

	rc = trace(GLB.TraceOpt)

	use arg argID, argNAME

	if arg() < 2 then raise syntax 93.901 array ( '2' )
   if arg() > 2 then raise syntax 93.902 array ( '2' )
	if arg(1,'Omitted') then raise syntax 93.903 array ( 'Keyword ID' )
	if arg(2,'Omitted') then raise syntax 93.903 array ( 'Name' )

   do x1 = 1 to PCL.0
   	if PCL.x1.ID = argID then do
   		do y1 = 1 to PCL.x1.KEYWD.0
   			if PCL.x1.KEYWD.y1.NAME = argNAME then PCL.x1.KEYWD.y1.FLAGS = 'D'
   			end
   		leave
   		end
   	end
   

--
::METHOD PrepareKeyWords PRIVATE

	expose PCL. GLB.
	use arg argx1

	rc = trace(GLB.TraceOpt)

	do x1 = argx1 to PCL.0 until PCL.x1.PCE = 'SUBF'
		select
			when PCL.x1.PCE = 'RSVWD' then do
				Keylist = self~BuildKeyList('', x1)
				self~SetMinLength(KeyList, x1)
				end
			when PCL.x1.PCE = 'KEYWD' then do
				KeyList = ''
				do x2 = x1 to PCL.0 while PCL.x2.PCE \= 'SUBF'
					KeyList = self~BuildKeyList(KeyList, x2)
					end
				do x1 = x1 to PCL.0 while PCL.x1.PCE \= 'SUBF'
					self~SetMinLength(KeyList, x1)
					end
				end
			otherwise
			end
		end
	return x1

::METHOD BuildKeyList PRIVATE

	expose PCL. GLB.
	use arg KeyList, x1
	
	rc = trace(GLB.TraceOpt)

	do y1 = 1 to PCL.x1.KEYWD.0
		KeyList = KeyList PCL.x1.KEYWD.y1.NAME
		do z1 = 1 to PCL.x1.KEYWD.y1.ALIAS.0
			KeyList = KeyList PCL.x1.KEYWD.y1.ALIAS.z1.NAME
			end
		end

	return KeyList
	
::METHOD SetMinLength PRIVATE

	expose PCL. GLB.
	use arg KeyList, x1
	
	rc = trace(GLB.TraceOpt)

	do y1 = 1 to PCL.x1.KEYWD.0
		do i = 1 to length(PCL.x1.KEYWD.y1.NAME)
			if countstr(' 'left(PCL.x1.KEYWD.y1.NAME, i), KeyList) = 1 then do
				-- valid keyword abbreviation
				PCL.x1.KEYWD.y1.MINLEN = i
				leave
				end
			end
		do z1 = 1 to PCL.x1.KEYWD.y1.ALIAS.0
			do i = 1 to length(PCL.x1.KEYWD.y1.ALIAS.z1.NAME)
				if countstr(' 'left(PCL.x1.KEYWD.y1.ALIAS.z1.NAME, i), KeyList) = 1 then do
					-- valid keyword abbreviation
					PCL.x1.KEYWD.y1.ALIAS.z1.MINLEN = i
					leave
					end
				end
			end
		end

::METHOD SetSubFieldPCEs PRIVATE

	expose PCL. SUBF. GLB.
	use arg x1
	
	rc = trace(GLB.TraceOpt)

	if PCL.SUBF = 0 then return
	
	if x1 > PCL.SUBF then do
		x2 = SUBF.0
		PCL.x2.PCES = PCL.x2.PCES + 1
		end
		
::METHOD IndexOfKeywordPCE PRIVATE
	
	expose PCL. GLB.
	use arg argx1

	do x1 = argx1 to PCL.0
		if PCL.x1.PCE = 'KEYWD' then leave
		if PCL.x1.PCE = 'SUBF' then do
			x1 = 0
			leave
			end
		end
	if x1 > PCL.0 then x1 = 0
	return x1
--
::METHOD ScanParms PRIVATE

	expose PCL. GLB. PDL.
	use arg x0, argOptions
	
	rc = trace(GLB.TraceOpt)

	signal on halt name Attention

	if PDL.SYNTAX > 0 then return
	
	do x1 = x0 to PCL.0
		select
			when PCL.x1.PCE = 'POSIT',
			   | PCL.x1.PCE = 'IDENT', 
			   | PCL.x1.PCE = 'RSVWD' then do
				if pos('P', PCL.x1.FLAGS) = 0 then do
					-- positional parameter not specified
					VarName = PCL.x1.ID
					PDL.VarName.DATA.0 = 0
					PDL.VarName.DATA.1 = ''
					PDL.VarName.FLAGS = 'NOTPRESENT'
					end
				end
			when PCL.x1.PCE = 'KEYWD' then do
				if pos('P', PCL.x1.FLAGS) = 0 then do
					-- keyword not specified
					if pos(argOptions, 'NODEFAULT') = 0 & PCL.x1.DEFAULT \= '' then do
						-- enter default value in CBUF
						-- get y1
						do y1 = 1 to PCL.x1.KEYWD.0
							if abbrev(PCL.x1.KEYWD.y1.NAME, PCL.x1.DEFAULT, PCL.x1.KEYWD.y1.MINLEN) then do
								-- keyword found
								leave y1
								end
							end
						if PCL.x1.KEYWD.y1.SUBFLDID \= 0 then do
							-- keyword has subfield defined
							-- stack CBUF with 'KEYWD()' to check for required parameters
							s = self~StackCommandBuffer(PCL.x1.DEFAULT'()')
							end
						else do
							-- keyword has no subfield defined
							-- stack CBUF with 'KEYWD'
							s = self~StackCommandBuffer(PCL.x1.DEFAULT)
							end
						self~ParseCommandBuffer(s, self~IndexOfKeywordPCE(x0))
						end
					else do
						-- no default for keyword defined
						VarName = PCL.x1.ID
						PDL.VarName.DATA = ''
						PDL.VarName.FLAGS = 'NOTPRESENT'
						do y1 = 1 to PCL.x1.KEYWD.0
   						if PCL.x1.KEYWD.y1.SUBFLDID \= 0 then do
   							-- keyword has subfield defined
   							-- build PDL for subfield
   						   self~ScanParms(PCL.x1.KEYWD.y1.SUBFLDID + 1, 'NODEFAULT')
   						   end
							end
						end
					end
				end
			when PCL.x1.PCE = 'SUBF' then leave
			otherwise
			end
		end
	return

	Attention: raise propagate


::METHOD CreateCommandBuffer PRIVATE

	expose PCL. GLB. CBUF.
	use arg c
	
	rc = trace(GLB.TraceOpt)

	CBUF.c = strip(CBUF.c, 'L')
	dlm = left(CBUF.c,1)

	if dlm = '(' then do
		BB = 0
		do i = 1 to length(CBUF.c)
			if substr(CBUF.c,i,1) = '(' then BB = BB + 1
			if substr(CBUF.c,i,1) = ')' then BB = BB - 1
			if BB = 0 then leave
			end
		qString = substr(CBUF.c, 2, min(length(CBUF.c), i)-1)
		if right(qString, 1) = ')' then qString = left(qString, length(qString)-1)
		CBUF.c = strip(substr(CBUF.c, i+1), 'L')
		end
	else do
		qString = ''
		end
	
	s = self~StackCommandBuffer(qString)
	return s

::METHOD StackCommandBuffer PRIVATE

	expose GLB. CBUF.
	use arg argString, argMode

	rc = trace(GLB.TraceOpt)

	if arg(2, 'Omitted') then argMode = 'STACK'
	else do
		if argMode = '' then argMode = 'STACK'
		end
	
	select
		when argMode = 'STACK' then do
			s = CBUF.0 + 1
			CBUF.0 = s
			CBUF.s = argString
			end
		when argMode = 'NOSTACK' then do
			s = CBUF.0
			CBUF.s = argString CBUF.s
			end
		end
		
	return s
	
::METHOD UnstackCommandBuffer PRIVATE

	expose GLB. CBUF.

	rc = trace(GLB.TraceOpt)

	c = CBUF.0
	CBUF.0 = CBUF.0 - 1
	drop CBUF.c
	
::METHOD ParseCommandBuffer PRIVATE

	expose PCL. GLB. PDL. CBUF.
	use arg c, x0, argMode

	rc = trace(GLB.TraceOpt)

	signal on halt name Attention

	if arg(3, 'Omitted') then argMode = 'STACK'
	else do
		if argMode = '' then argMode = 'STACK'
		end
	
	if PDL.SYNTAX > 0 then return
	
	CBUF.c = strip(CBUF.c, 'L')

--	if CBUF.c \= '' then do
   	do x1 = x0 to PCL.0
   		if pos('P', PCL.x1.FLAGS) > 0 then iterate
   		select
   			when PCL.x1.PCE = 'POSIT' then self~ParsePosit(c, x0, x1)
   			when PCL.x1.PCE = 'IDENT' then self~ParseIdent(c, x0, x1)
   			when PCL.x1.PCE = 'RSVWD' then self~ParseRsvwd(c, x0, x1)
   			otherwise
   			leave
   			end
   		if PDL.SYNTAX > 0 then return
   		end
   
   	do while length(CBUF.c) > 0
   		self~ParseKeywd(c, x0, x1)
   		if PDL.SYNTAX > 0 then return
   		end
--		end
	
	if argMode \= 'NOSTACK' then self~UnstackCommandBuffer

	return

	Attention: raise propagate
	
::METHOD ParsePosit PRIVATE

	expose PCL. GLB. PDL. CBUF.
	use arg c, x0, x1
	
	rc = trace(GLB.TraceOpt)

--if \GLB.RecursiveMode then trace 'I'

	signal on halt name Attention

	CBUF.c = strip(CBUF.c, 'L')
	dlm = left(CBUF.c, 1)

	VarName = PCL.x1.ID
	PDL.VarName.DATA.0 = 0

	select
		when dlm = '' then do
			if PCL.x1.DEFAULT \= '' then do
				-- set default value
				PDL.VarName.DATA.0 = 1
				PDL.VarName.DATA.1 = PCL.x1.DEFAULT
				end
			else do
				-- no default available
				-- if prompt is specified then pos parm is required
				if PCL.x1.PROMPT \= '' then do
					-- pos parm is required, prompt user
					self~PromptUser(x0, x1)
					end
				else do
					-- this pos parameter is optional (no prompt and no default value)
					PDL.VarName.DATA.0 = 0
					PDL.VarName.DATA.1 = ''
					end
				end
			end
			
		when dlm = '(' then do
			-- '(' found in CBUF
			if PCL.x1.TYPE = 'PSTRING' then do
				-- PSTRING, maybe with LIST
				lst = self~CreateCommandBuffer(c)
				PDL.VarName.DATA.0 = 0
				do while length(CBUF.lst) > 0
					o = PDL.VarName.DATA.0 + 1
					if \PCL.x1.LIST then do
						-- list not specified in PCL
						if o > 1 then do
						-- list found, but not valid
							Msg = PCL.x1.ID 'List not valid'
							self~PromptUser(x0, x1,, Msg)
							end
						end
					PDL.VarName.DATA.0 = o
					PDL.VarName.DATA.o = self~BuildString(lst, x0, x1)
					end
				self~UnstackCommandBuffer
				end
			else do
				-- list of STRINGs, QSTRINGs, or DSTRINGs
				-- Build new Command buffer
				if PCL.x1.LIST then do
					-- LIST is a valid option
					lst = self~CreateCommandBuffer(c)
					PDL.VarName.DATA.0 = 0
					do while length(CBUF.lst) > 0
						o = PDL.VarName.DATA.0 + 1
						PDL.VarName.DATA.0 = o
						PDL.VarName.DATA.o = self~BuildString(lst, x0, x1)
						if PCL.x1.TYPE = 'DSTRING' then if length(CBUF.lst) > 0 then do
							-- if Type DSTRING then add 1st dlm to CBUF again
							CBUF.lst = dlm || CBUF.lst
							end
						end
					self~UnstackCommandBuffer
					end
				else do
					-- list found, but not defined in PCL
					-- this may be an invalid specification or another parameter.
					-- check if this pos parm is required
					-- or has a default value available
					if PCL.x1.DEFAULT \= '' then do
						-- set default value
						PDL.VarName.DATA.0 = 1
						PDL.VarName.DATA.1 = PCL.x1.DEFAULT
						end
					else do
						-- no default available
						-- if prompt is specified then pos parm is required
						if PCL.x1.PROMPT \= '' then do
							-- pos parm is required, prompt user
							self~PromptUser(x0, x1)
							end
						else do
							-- this pos parameter is optional (no prompt and no default value)
							PDL.VarName.DATA.0 = 0
							PDL.VarName.DATA.1 = ''
							end
						end
					end
				end
			end
			
		otherwise do
			-- dlm other than '(' found in CBUF
			-- no PSTRING and no list of STRINGs, QSTRINGs, or DSTRINGs
			PDL.VarName.DATA.1 = self~BuildString(c, x0, x1)
			if PDL.VarName.DATA.1 = '' then do
				-- pos parm not found in CBUF
				if PCL.x1.DEFAULT \= '' then do
					-- set default value
					PDL.VarName.DATA.0 = 1
					PDL.VarName.DATA.1 = PCL.x1.DEFAULT
					end
				else do
					-- no default available
					-- if prompt is specified then pos parm is required
					if PCL.x1.PROMPT \= '' then do
						-- pos parm is required, prompt user
						self~PromptUser(x0, x1)
						end
					else do
						-- this pos parameter is optional (no prompt and no default value)
						PDL.VarName.DATA.0 = 0
						PDL.VarName.DATA.1 = ''
						end
					end
				end
			else do
				-- pos parm found in CBUF
				PDL.VarName.DATA.0 = 1
				end
			end
		end
	if PDL.VarName.DATA.0 \= 0 then do
		PCL.x1.FLAGS = PCL.x1.FLAGS || 'P'
		PDL.VarName.FLAGS = 'PRESENT'
		end
--	else PCL.x1.Flags = ''

	return

	Attention: raise propagate
	
::METHOD ParseIdent PRIVATE

	expose PCL. GLB. PDL. CBUF.
	use arg c, x0, x1
	
	rc = trace(GLB.TraceOpt)

	signal on halt name Attention

	CBUF.c = strip(CBUF.c, 'L')
	dlm = left(CBUF.c,1)

	if dlm = '(' then do
		-- list found in CBUF
		if PCL.x1.LIST then do
			-- Build new Command buffer
			l = self~CreateCommandBuffer(c)
			Operand. = self~BuildList(l)
			self~UnstackCommandBuffer
			end
		else do
			-- list specified, but not defined in PCL
			-- this may be an invalid specification or another parameter.
			-- check if this pos parm is required
			-- or has a default value available
			if PCL.x1.DEFAULT \= '' then do
				-- set default value
				Operand.0 = 1
				Operand.1 = PCL.x1.DEFAULT
				end
			else do
				-- no default available
				-- if prompt is specified then pos parm is required
				if PCL.x1.PROMPT \= '' then do
					-- pos parm is required, prompt user
					Msg = PCL.x1.ID 'List not valid'
					self~PromptUser(x0, x1,, Msg)
					Operand.0 = 0
					end
				else do
					-- this pos parameter is optional (no prompt and no default value)
					Operand.0 = 0
					end
				end
			end
		end

	else do
		-- no list dlm found in CBUF
		Operand.0 = 0
		if PCL.x1.LIST then do
			-- List specified in PCE
			if (x1 = 1 & PCL.0 = 1) then do
				-- first and only PCE in PCL
				Operand. = self~BuildList(c)
				end
			else do
				if (x1 > PCL.SUBF & PCL.SUBF \= 0) then do
   				-- ident in subfield, CBUF contains only subfield operands
     				x2 = x1 - 1
   				if PCL.x2.PCE = 'SUBF' then do
   					if PCL.x2.PCES = 1 then do
   						-- no ( required for LIST
   						Operand. = self~BuildList(c)
   						end
   					end
   				end
   			else do
					parse var CBUF.c Operand.1 CBUF.c
					if Operand.1 \= '' then Operand.0 = 1
					end
				end
			end
		else do
			-- no list found in CBUF
			parse var CBUF.c Operand.1 CBUF.c
			if Operand.1 \= '' then Operand.0 = 1
			end
		end

	VarName = PCL.x1.ID
	PDL.VarName.DATA.0 = 0
	
	if Operand.0 = 0 then do
		-- nothing found
		if PCL.x1.DEFAULT \= '' then do
			-- set default value
			Operand.0 = 1
			Operand.1 = PCL.x1.DEFAULT
			end
		end

	if Operand.0 > 0 then do
		PDL.VarName.FLAGS = 'PRESENT'
		if PCL.x1.LIST & Operand.0 > 1 then PDL.VarName.FLAGS = PDL.VarName.FLAGS 'LIST'
		do i = 1 to Operand.0
			if \PCL.x1.RANGE then do
				-- build PDL for operand with LIST and without RANGE
				--  PDL.VarName.FLAGS
				--  PDL.VarName.DATA.0 \= 0
				--  PDL.VarName.DATA.1 - n
				Operand = self~ValidateIdentValue(x0, x1, Operand.i)
				if Operand \= '' then do
					PDL.VarName.DATA.0 = PDL.VarName.DATA.0 + 1
					PDL.VarName.DATA.i = Operand
					end
				end
			else do
				-- build PDL for operand with LIST and RANGE
				--  PDL.VarName.FLAGS
				--  PDL.VarName.DATA.0 \= 0
				--  PDL.VarName.DATA.n.1
				--  PDL.VarName.DATA.n.2
				PDL.VarName.FLAGS = PDL.VarName.FLAGS 'RANGE'
				parse var Operand.i Operand.A ':' Operand.B
				Operand.A = self~ValidateIdentValue(x0, x1, Operand.A)
				Operand.B = self~ValidateIdentValue(x0, x1, Operand.B)
				if Operand.A \= '' | Operand.B \= '' then do
					PDL.VarName.DATA.0 = PDL.VarName.DATA.0 + 1
					PDL.VarName.DATA.i.1 = Operand.A
					PDL.VarName.DATA.i.2 = Operand.B
					end
				end
			end
		end
	else do
		-- nothing found
		-- check if pos parm is required
		if PCL.x1.PROMPT \= '' then do
			-- prompt for required options
			self~PromptUser(x0, x1)
			end
		end

	if PDL.VarName.DATA.0 \= 0 then PCL.x1.FLAGS = PCL.x1.FLAGS || 'P'
--	                           else PCL.x1.Flags = ''

	return

	Attention: raise propagate
		
::METHOD ParseRsvwd PRIVATE

	expose PCL. GLB. PDL. CBUF.
	use arg c, x0, x1
	
	rc = trace(GLB.TraceOpt)

	signal on halt name Attention

	CBUF.c = strip(CBUF.c, 'L')

	ReservedWord = ''
	do i = 1 to length(CBUF.c)
		Char = substr(CBUF.c,i,1)
		if \verify(Char, GLB.Alphanum, 'Match') then leave
		ReservedWord = ReservedWord || Char
		end
	ReservedWord = translate(ReservedWord)
	Ambiguous = ''

	if ReservedWord \= '' then do y1 = 1 to PCL.x1.KEYWD.0
		-- compare with reserved words
		if abbrev(PCL.x1.KEYWD.y1.NAME, ReservedWord, PCL.x1.KEYWD.y1.MINLEN) then do
			-- keyword found
			leave y1
			end
		else do z1 = 1 to PCL.x1.KEYWD.y1.ALIAS.0
			-- compare with alias for reserved words
			if abbrev(PCL.x1.KEYWD.y1.ALIAS.z1.NAME, ReservedWord, PCL.x1.KEYWD.y1.ALIAS.z1.MINLEN) then do
				-- alias found
				leave y1
				end
			if abbrev(PCL.x1.KEYWD.y1.ALIAS.z1.NAME, ReservedWord, length(ReservedWord)) then do
				-- A reserved word is ambiguous
				Ambiguous = Ambiguous '('x1','y1','z1')'
				end
			end
		if abbrev(PCL.x1.KEYWD.y1.NAME, ReservedWord, length(ReservedWord)) then do
			-- A reserved word is ambiguous
			Ambiguous = Ambiguous '('x1','y1',0)'
			end
		end
	else y1 = 0

	if y1 > PCL.x1.KEYWD.0 then y1 = 0
			
	if y1 > 0 then do
		-- valid reserved word found
		CBUF.c = strip(substr(CBUF.c, length(ReservedWord)+1), 'L')
		PCL.x1.FLAGS = PCL.x1.FLAGS || 'P'
		VarName = PCL.x1.ID
		PDL.VarName.DATA = PCL.x1.KEYWD.y1.NAME
		PDL.VarName.FLAGS = 'PRESENT'

		if PCL.x1.KEYWD.y1.SUBFLDID \= 0 then do
--		if x1 < PCL.SUBF then if PCL.x1.KEYWD.y1.SUBFLDID \= 0 then do
--		if x1 = 1 then if PCL.x1.KEYWD.y1.SUBFLDID \= 0 then do
			-- subfield defined, process CBUF as subcommand
			s = self~StackCommandBuffer(CBUF.c)
			CBUF.c = ''
			self~ParseCommandBuffer(s, PCL.x1.KEYWD.y1.SUBFLDID + 1)
		   self~ScanParms(PCL.x1.KEYWD.y1.SUBFLDID + 1)
			end

		if PCL.x1.KEYWD.y1.INSERT \= '' then do
			-- insert keyword if requested
			s = self~StackCommandBuffer(PCL.x1.KEYWD.y1.INSERT)
			self~ParseCommandBuffer(s, x1)
			end
		end
	else do
		-- reserved word not found, or ambiguous
		if words(Ambiguous) > 0 then do
			-- A reserved word is ambiguous
			CBUF.c = strip(substr(CBUF.c, length(ReservedWord)+1), 'L')
			if PCL.x1.PROMPT \= '' then PromptId = PCL.x1.PROMPT
				                    else PromptId = PCL.x1.ID
			Msg = ReservedWord 'is an ambiguous' PromptId 'value'
			self~PromptUser(x0, x1,, Msg)
			end
		else do
			-- reserved word not found
			if PCL.x1.PROMPT \= '' then do
				-- reserved word is required, prompt user for it
				self~PromptUser(x0, x1)
				end
			else do
				-- reserved word is not required
				if PCL.x1.DEFAULT \= '' then do
					-- but has a default value specified
--					PCL.x1.FLAGS = PCL.x1.FLAGS || 'P'
--					VarName = PCL.x1.ID
--					PDL.VarName.DATA = PCL.x1.DEFAULT
--					PDL.VarName.FLAGS = 'PRESENT'
--					return
					s = self~StackCommandBuffer(PCL.x1.DEFAULT, 'NOSTACK')
					self~ParseCommandBuffer(s, x1, 'NOSTACK')
					end
				end
			end
		end

	return

	Attention: raise propagate
	
::METHOD ParseKeywd PRIVATE

	expose PCL. GLB. PDL. CBUF.
	use arg c, x0, argx1

	rc = trace(GLB.TraceOpt)

	signal on halt name Attention

	CBUF.c = strip(CBUF.c,'L')

	pKeyword = ''
	do i = 1 to length(CBUF.c)
		Char = substr(CBUF.c,i,1)
		if verify(Char, GLB.Alphanum, 'Nomatch') then do
			if pKeyword = '' then do
				-- nonblank value is no valid keyword
				parse var CBUF.c noKeyword .
				self~PromptUser(x0, 0, noKeyword)
				i = i + length(noKeyword)
				CBUF.c = overlay(' ', CBUF.c, 1,length(noKeyword))
				iterate
				end
			else leave
			end
		pKeyword = pKeyword || Char
		end
	CBUF.c = strip(substr(CBUF.c, i), 'L')

	if pKeyword = '' then return
	
	Keyword = translate(pKeyword)
	Ambiguous = ''
	
	do x1 = argx1 to PCL.0
		if PCL.x1.PCE = 'SUBF' then do
			-- end of subfield definition
			x1 = PCL.0 +1
			leave
			end
-- if x1 = 0 then SysDumpVariables()
		if PCL.x1.PCE = 'KEYWD' then do y1 = 1 to PCL.x1.KEYWD.0
			-- compare with keywords
			if pos('D', PCL.x1.KEYWD.y1.FLAGS) > 0 then do
				-- keyword is disabled
				iterate
				end
			if abbrev(PCL.x1.KEYWD.y1.NAME, Keyword, PCL.x1.KEYWD.y1.MINLEN) then do
				-- keyword found
				leave x1
				end
			else do z1 = 1 to PCL.x1.KEYWD.y1.ALIAS.0
				-- compare with alias for keywords
				if abbrev(PCL.x1.KEYWD.y1.ALIAS.z1.NAME, Keyword, PCL.x1.KEYWD.y1.ALIAS.z1.MINLEN) then do
					-- alias found
					leave x1
					end
				if abbrev(PCL.x1.KEYWD.y1.ALIAS.z1.NAME, Keyword, length(Keyword)) then do
					-- A keyword alias is ambiguous
					Ambiguous = Ambiguous '('x1','y1','z1')'
					end
				end
			if abbrev(PCL.x1.KEYWD.y1.NAME, Keyword, length(Keyword)) then do
				-- A Keyword is ambiguous
				Ambiguous = Ambiguous '('x1','y1',0)'
				end
			end
	   end
	
	if x1 > PCL.0 then x1 = 0

	if x1 > 0 then do
		-- valid keyword found
		PCL.x1.FLAGS = PCL.x1.FLAGS || 'P'
		VarName = PCL.x1.ID
		PDL.VarName.DATA = PCL.x1.KEYWD.y1.NAME
		PDL.VarName.FLAGS = 'PRESENT'

		if PCL.x1.KEYWD.y1.SUBFLDID \= 0 then do
			-- subfield defined
			s = self~CreateCommandBuffer(c)
			self~ParseCommandBuffer(s, PCL.x1.KEYWD.y1.SUBFLDID + 1)
		   self~ScanParms(PCL.x1.KEYWD.y1.SUBFLDID + 1)
			end

		if PCL.x1.KEYWD.y1.INSERT \= '' then do
			-- insert keyword if requested
			s = self~StackCommandBuffer(PCL.x1.KEYWD.y1.INSERT)
			self~ParseCommandBuffer(s, x1)
			end
		end
	else do
		-- invalid keyword found, or ambiguous
		if words(Ambiguous) > 0 then do
			-- A keyword is ambiguous
			Msg = pKeyword 'is ambiguous'
			self~PromptUser(x0, 0,, Msg)
			end
		else do
			--invalid Keyword found
			self~PromptUser(x0, 0, pKeyword)
			end
		end

	return

	Attention: raise propagate
	
::METHOD BuildList PRIVATE

	expose GLB. CBUF.
	use arg c
	
	rc = trace(GLB.TraceOpt)

	CBUF.c = space(CBUF.c)
	Operand.0 = 0
	Operand.1 = ''

	if CBUF.c \= '' then do
		b = 1
		do i = 1 to length(CBUF.c)
			Char = substr(CBUF.c, i, 1)
			if verify(Char, ' ,', 'Nomatch') then do
				Operand.b = Operand.b || Char
				end
			else do
				if length(Operand.b) > 0 then do
					b = b + 1
					Operand.b = ''
					end
				end
			end
		CBUF.c = strip(substr(CBUF.c, i), 'L')
		end
	else b = 0
	
	Operand.0 = b

	return Operand.

::METHOD BuildString PRIVATE

	expose PCL. PDL. GLB. CBUF.
	use arg c,  x0, x1
	
	rc = trace(GLB.TraceOpt)

	signal on halt name Attention

	dlm = left(CBUF.c,1)
	
	PCETYPE = PCL.x1.TYPE
	if PCETYPE = 'DSTRING' & (dlm = '"' | dlm = "'") then PCETYPE = 'QSTRING'
	if PCETYPE = 'STRING'  & (dlm = '"' | dlm = "'") then PCETYPE = 'QSTRING'
	if PCETYPE = 'QSTRING' & verify(dlm, GLB.Alphanum, 'Match') then PCETYPE = 'STRING'
	
	String = ''
	select
		when PCETYPE = 'STRING' then do
			do i = 1 to length(CBUF.c)
				if verify(substr(CBUF.c,i,1), GLB.Delimiter, 'Nomatch') then do
					PCL.x1.FLAGS = PCL.x1.FLAGS || 'P'
					String = String || substr(CBUF.c, i, 1)
					end
				else leave
				end
			CBUF.c = strip(substr(CBUF.c, i+1), 'L')
-- ?		if pos('P', PCL.x1.FLAGS) then self~PromptUser(x1)
			end

		when PCETYPE = 'DSTRING' then do
			do i = 2 to length(CBUF.c)
				if substr(CBUF.c,i,1) \= dlm then do
					PCL.x1.FLAGS = PCL.x1.FLAGS || 'P'
					String = String || substr(CBUF.c, i, 1)
					end
				else leave
				end
			CBUF.c = strip(substr(CBUF.c, i+1), 'L')
			end

		when PCETYPE = 'PSTRING' then do
			if dlm = '(' then do
				PCL.x1.FLAGS = PCL.x1.FLAGS || 'P'
				BB = 0
				do i = 1 to length(CBUF.c)
					if substr(CBUF.c,i,1) = '(' then BB = BB + 1
					if substr(CBUF.c,i,1) = ')' then BB = BB - 1
					if BB = 0 then leave
					end
				String = substr(CBUF.c, 2, min(length(CBUF.c), i)-1)
				if right(String, 1) = ')' then String = left(String, length(String)-1)
				CBUF.c = strip(substr(CBUF.c, i+1), 'L')
				end
			else do
				self~PromptUser(x0, x1)
				end
			end

		when PCETYPE = 'QSTRING' then do
			if dlm = "'" | dlm = '"' then do
				dlm1 = .FALSE
				PCL.x1.FLAGS = PCL.x1.FLAGS || 'P'
				do i = 2 to length(CBUF.c)
					if substr(CBUF.c,i,1) = dlm then do
						if \dlm1 then do
							dlm1 = .TRUE
							iterate
							end
						end
					else do
						if dlm1 then leave
						end
					String = String || substr(CBUF.c, i, 1)
					dlm1 = .FALSE
					end
				CBUF.c = strip(substr(CBUF.c, i+1), 'L')
				end
			else do
				self~PromptUser(x0, x1)
				end
			end

		otherwise
		say 'Invalid PCE Type' PCETYPE
		raise syntax 93
		end
	
	if \PCL.x1.ASIS then String = translate(String)

	return String

	Attention: raise propagate
	
::METHOD ValidateIdentValue PRIVATE

	expose PCL. GLB.
	use arg x0, x1, argValue

	rc = trace(GLB.TraceOpt)

	signal on halt name Attention

--	if argValue = '' then return
	pValue = argValue
	do forever
		-- until validity check method verification is done
		sValue = pValue
		if PCL.x1.ASTERISK then if sValue = '*' then leave

		if PCL.x1.MAXLEN \= 0 then do
			if length(sValue) > PCL.x1.MAXLEN then do
				Msg = 'Length of Value exceeds maximum length of' PCL.x1.MAXLEN
				pValue = self~PromptUser(x0, x1,, Msg, 'NOPARSE')
				iterate
				end
			end

		select
			when PCL.X1.STRING = 'CHAR' then do
				-- check for string of characters
--				PCL.x1.FLAGS = PCL.x1.FLAGS || 'V'
--				leave
				end
			when PCL.X1.STRING = 'INTEG' then do
				if verify(sValue, GLB.Numeric, 'Nomatch') then do
      			if PCL.x1.PCE = 'KEYWD' then PromptId = PCL.x1.ID
      			                        else if PCL.x1.PROMPT \= '' then PromptId = PCL.x1.PROMPT
      				                                                 else PromptId = PCL.x1.ID
      			Msg = 'Invalid' PromptId','
      			pValue = self~PromptUser(x0, x1, pValue, Msg, 'NOPARSE')
      			iterate
					end
				else do
--   				PCL.x1.FLAGS = PCL.x1.FLAGS || 'V'
--					leave
					end
				end
			when PCL.X1.STRING = 'HEX' then do
--				PCL.x1.FLAGS = PCL.x1.FLAGS || 'V'
--				leave
				end
			otherwise
			-- process FIRST, OTHER
  			if verify(substr(sValue, 1, 1), PCL.x1.FIRST, 'Nomatch') > 0,
  			 | verify(substr(sValue, 2), PCL.x1.OTHER, 'Nomatch') > 0 then do
     			if PCL.x1.PCE = 'KEYWD' then PromptId = PCL.x1.ID
     			                        else if PCL.x1.PROMPT \= '' then PromptId = PCL.x1.PROMPT
     				                                                 else PromptId = PCL.x1.ID
  				Msg = 'Invalid' PromptId','
  				pValue = self~PromptUser(x0, x1, pValue, Msg, 'NOPARSE')
     			iterate
  			 	end
			end
--   		else PCL.x1.FLAGS = PCL.x1.FLAGS || 'V'
     			 	

		if \PCL.x1.ASIS then sValue = translate(sValue)

		if PCL.x1.VALIDCK \= '' then do
			-- invoke validity checking routine
			VCKmsg = .message~new(self, PCL.x1.VALIDCK, 'I', PCL., x1, sValue)
			parse value VCKmsg~send with RC ValMsg

      	select
      		when RC = 0 then do
      			-- input is valid
   				PCL.x1.FLAGS = PCL.x1.FLAGS || 'V'
      			leave
      			end
      		when RC = 4 then do
      			-- input not valid
      			-- issue msg and prompt user
      			if ValMsg \= '' then pValue = self~PromptUser(x0, x1,, ValMsg, 'NOPARSE')
      			                else pValue = self~PromptUser(x0, x1, pValue,, 'NOPARSE')
      			iterate
      			end
      		when RC = 8 then do
      			-- input not valid
      			-- Msg issued by validity checking routine
      			-- prompt user
      			pValue = self~PromptUser(x0, x1, pValue,, 'NOPARSE')
      			iterate
      			end
      		when RC = 12 then do
      			-- input not valid
      			-- syntax checking cannot continue
      			PDL.SYNTAX = 12
      			PDL.MSG.0 = 1
  		    		PDL.MSG.1 = 'Command parsing stopped after Validity checking routine 'PCL.x1.VALIDCK
      			leave
      			end
      		otherwise
      		say 'Invalid return code from validity checking routine, rc = 'RC
      		PDL.SYNTAX = 20
      		PDL.MSG.0 = 1
      		PDL.MSG.1 = 'Invalid return code from validity checking routine 'PCL.x1.VALIDCK', rc = 'RC
      		leave
      		end
      	end
      else do
			-- no validity checking routine defined
			PCL.x1.FLAGS = PCL.x1.FLAGS || 'V'
      	leave
      	end

   	end
	
	return sValue

	Attention: raise propagate
	
::METHOD PromptUser PRIVATE

	expose PCL. GLB. PDL. CBUF.
--	use arg x1, argMsg, argOptions
	use arg x0, x1, argValue, argErrorText, argOptions, arg

	rc = trace(GLB.TraceOpt)
	
	signal on halt name Attention
	
	PCL.0.ID = 'Keyword'
	PCL.0.PCE = 'KEYWD'
	PCL.0.PROMPT = ''
	PCL.0.DEFAULT = ''

	if PCL.x1.PCE = 'KEYWD' then PromptId = PCL.x1.ID
	                        else if PCL.x1.PROMPT \= '' then PromptId = PCL.x1.PROMPT
		                                                 else PromptId = PCL.x1.ID

	if arg(3, 'Exists') then do
		if argValue = '' then ErrorMsg = 'Missing' PromptId
		                 else ErrorMsg = 'Invalid' PromptId',' argValue
  		end
  	else ErrorMsg = ''

	if arg(4, 'Exists') then do
		ErrorMsg = argErrorText
		if arg(3, 'Exists') then ErrorMsg = ErrorMsg argValue
		end

	if PCL.PROMPT then do
		if x1 = 0 then PromptMsg = 'Reenter this operand'
		          else PromptMsg = 'Enter' PromptId
	   end
	else PromptMsg = 'Missing' PromptId
  		
	if PCL.MSG then say ' '
	if ErrorMsg \= '' then if PCL.MSG then say ErrorMsg
	if PCL.MSG then say PromptMsg

	if \PCL.PROMPT then do
		-- raise syntax 93
		PDL.SYNTAX = 8
		PDL.MSG.0 = 1
		PDL.MSG.1 = PromptMsg
		return 8
		end

	if arg(5, 'Exists') then do
		OptionNoParse = min(wordpos('NOPARSE', argOptions), 1)
		end
	else do
		OptionNoParse = 0
		end

	iHelp = 0
	Input = ''
	do until Input \= ''
		parse pull Input
		if Input = '?' then do
			iHelp = iHelp + 1
			self~PrintHelp(x1, iHelp)
			Input = ''
			iterate
			end
		iHelp = 0
		if Input = '' then do
			-- nothing entered by user
			if pos('P', PCL.x1.FLAGS) > 0 then do
				-- ignore this invalid list entry
				leave
				end
			if PCL.x1.DEFAULT \= '' then do
				-- enter default value into CBUF
				Input = PCL.x1.DEFAULT
				leave
				end
			-- done if parm is optional 
			if PCL.x1.PROMPT = '' then leave
			say PromptMsg
			end
		end

	if OptionNoParse then do
		-- return input as value to caller
		return Input
		end
	else do
		-- build command buffer from input and parse it
		if Input \= '' then do
			if PCL.x1.PCE = 'KEYWD' then do
				s = self~StackCommandBuffer(Input)
				self~ParseCommandBuffer(s, x0)
				end
			else do
				s = self~StackCommandBuffer(Input, 'NOSTACK')
				self~ParseCommandBuffer(s, x1, 'NOSTACK')
				end
			end
		return
		end


	Attention: raise propagate
			
::METHOD	PrintHelp PRIVATE

	expose PCL. GLB.
	use arg x1, i

	rc = trace(GLB.TraceOpt)
	
	if x1 = 0 then do
		-- no PCE assigned, print syntax diagram
		if i = 1 then self~PrintSyntax
		         else say 'No Information available'
		end
	else do
		-- PCE assigned, print help if available
		select
			when i-1 = PCL.x1.HELP.0 then self~PrintSyntax
			when i > PCL.x1.HELP.0 then say 'No Information available'
			when i = 1 then say 'Enter' PCL.x1.HELP.i
			otherwise
			say PCL.x1.HELP.i
			end
		end

::METHOD	PrintSyntax PRIVATE

	expose PCL. GLB. PDL.
	
	rc = trace(GLB.TraceOpt)

	if PCL.SYNTAX.0 > 0 then do x = 1 to PCL.SYNTAX.0
		if PCL.MSG then say PCL.SYNTAX.x
		           else PDL.MSG.x = PCL.SYNTAX.x
		end
	else do
		if PCL.MSG then say 'No Information available'
		else do
			PDL.MSG.0 = 1
			PDL.MSG.1 = 'No Information available'
			end
		end

	if \PCL.MSG then PDL.MSG.0 = PCL.SYNTAX.0

		
::METHOD	PrintPDL

	expose PDL.
	use arg argPDL, argOffset
	
	if arg(1, 'Omitted') then PDL = 'PDL'
	                     else PDL = argPDL
	
	say ''
	do i over PDL.
		say PDL'.'left(i, 18) '>>'PDL.i'<<'
		end

::METHOD	PrintPCL

	expose PCL. GLB.
	use arg PCL, argOffset
	
	if arg(1, 'Omitted') then PCL = 'PCL'
	if arg(2, 'Exists') then o = copies(' ',argOffset)
	                    else o = ''
	
	say ''
	say o || PCL'.0          = "'PCL.0'"'
	say o || PCL'.POSPARM    = "'PCL.POSPARM'"'
	say o || PCL'.SUBF       = "'PCL.SUBF'"'
	say o || PCL'.PROMPT     = "'PCL.PROMPT'"'
	say o || PCL'.FLAGS      = "'PCL.FLAGS'"'
	say o || PCL'.SYNTAX     = "'PCL.SYNTAX'"'
		
	say o || PCL'.SYNTAX.0   = "'PCL.SYNTAX.0'"'
	do x1 = 1 to PCL.SYNTAX.0
		say o || PCL'.SYNTAX.'x1'    = "'PCL.SYNTAX.x1'"'
		end

	do x1 = 1 to PCL.0
		select
			when PCL.x1.PCE = 'POSIT' then do
				say
				say o || PCL'.'x1'.ID       = "'PCL.x1.ID'"'
				say o || PCL'.'x1'.PCE      = "'PCL.x1.PCE'"'
				say o || PCL'.'x1'.FLAGS    = "'PCL.x1.FLAGS'"'
				say o || PCL'.'x1'.TYPE     = "'PCL.x1.TYPE'"'
				say o || PCL'.'x1'.ASIS     = "'PCL.x1.ASIS'"'
				say o || PCL'.'x1'.LIST     = "'PCL.x1.LIST'"'
				say o || PCL'.'x1'.PROMPT   = "'PCL.x1.PROMPT'"'
				say o || PCL'.'x1'.DEFAULT  = "'PCL.x1.DEFAULT'"'
				say o || PCL'.'x1'.HELP.0   = "'PCL.x1.HELP.0'"'
				do y1 = 1 to PCL.x1.HELP.0
					say o || PCL'.'x1'.HELP.'y1'   = "'PCL.x1.HELP.y1'"'
					end
				end
			when PCL.x1.PCE = 'IDENT' then do
				say
				say o || PCL'.'x1'.ID       = "'PCL.x1.ID'"'
				say o || PCL'.'x1'.PCE      = "'PCL.x1.PCE'"'
				say o || PCL'.'x1'.FLAGS    = "'PCL.x1.FLAGS'"'
				select 
					when PCL.x1.FIRST = GLB.Alpha    then say o || PCL'.'x1'.FIRST    = GLB.Alpha'
					when PCL.x1.FIRST = GLB.Alphanum then say o || PCL'.'x1'.FIRST    = GLB.Alphanum'
					when PCL.x1.FIRST = GLB.Numeric  then say o || PCL'.'x1'.FIRST    = GLB.Numeric'
					when PCL.x1.FIRST = GLB.Any      then say o || PCL'.'x1'.FIRST    = GLB.Any'
					otherwise
					say o || PCL'.'x1'.FIRST    = "'PCL.x1.FIRST'"'
					end
				select 
					when PCL.x1.OTHER = GLB.Alpha    then say o || PCL'.'x1'.OTHER    = GLB.Alpha'
					when PCL.x1.OTHER = GLB.Alphanum then say o || PCL'.'x1'.OTHER    = GLB.Alphanum'
					when PCL.x1.OTHER = GLB.Numeric  then say o || PCL'.'x1'.OTHER    = GLB.Numeric'
					when PCL.x1.OTHER = GLB.Any      then say o || PCL'.'x1'.OTHER    = GLB.Any'
					otherwise
					say o || PCL'.'x1'.OTHER    = "'PCL.x1.OTHER'"'
					end
				say o || PCL'.'x1'.MAXLEN   = "'PCL.x1.MAXLEN'"'
				say o || PCL'.'x1'.ASTERISK = "'PCL.x1.ASTERISK'"'
				say o || PCL'.'x1'.ASIS     = "'PCL.x1.ASIS'"'
				say o || PCL'.'x1'.LIST     = "'PCL.x1.LIST'"'
				say o || PCL'.'x1'.RANGE    = "'PCL.x1.RANGE'"'
				say o || PCL'.'x1'.STRING   = "'PCL.x1.STRING'"'
				say o || PCL'.'x1'.PROMPT   = "'PCL.x1.PROMPT'"'
				say o || PCL'.'x1'.DEFAULT  = "'PCL.x1.DEFAULT'"'
				say o || PCL'.'x1'.HELP.0   = "'PCL.x1.HELP.0'"'
				do y1 = 1 to PCL.x1.HELP.0
					say o || PCL'.'x1'.HELP.'y1'   = "'PCL.x1.HELP.y1'"'
					end
				end
			when PCL.x1.PCE = 'RSVWD' then do
				say
				say o || PCL'.'x1'.ID       = "'PCL.x1.ID'"'
				say o || PCL'.'x1'.PCE      = "'PCL.x1.PCE'"'
				say o || PCL'.'x1'.FLAGS    = "'PCL.x1.FLAGS'"'
				say o || PCL'.'x1'.KEYWD.0  = "'PCL.x1.KEYWD.0'"'
				say o || PCL'.'x1'.PROMPT   = "'PCL.x1.PROMPT'"'
				say o || PCL'.'x1'.DEFAULT  = "'PCL.x1.DEFAULT'"'
				say o || PCL'.'x1'.HELP.0   = "'PCL.x1.HELP.0'"'
				do y1 = 1 to PCL.x1.HELP.0
					say o || PCL'.'x1'.HELP.'y1'   = "'PCL.x1.HELP.y1'"'
					end
				do x2 = 1 to PCL.x1.KEYWD.0
					say o || PCL'.'x1'.KEYWD.'x2'.NAME     = "'PCL.x1.KEYWD.x2.NAME'"'
					say o || PCL'.'x1'.KEYWD.'x2'.FLAGS    = "'PCL.x1.KEYWD.x2.FLAGS'"'
					say o || PCL'.'x1'.KEYWD.'x2'.MINLEN   = "'PCL.x1.KEYWD.x2.MINLEN'"'
					say o || PCL'.'x1'.KEYWD.'x2'.ALIAS.0  = "'PCL.x1.KEYWD.x2.ALIAS.0'"'
					do x3 = 1 to PCL.x1.KEYWD.x2.ALIAS.0
						say o || PCL'.'x1'.KEYWD.'x2'.ALIAS.'x3'.NAME    = "'PCL.x1.KEYWD.x2.ALIAS.x3.NAME'"'
						say o || PCL'.'x1'.KEYWD.'x2'.ALIAS.'x3'.MINLEN  = "'PCL.x1.KEYWD.x2.ALIAS.x3.MINLEN'"'
						end
					say o || PCL'.'x1'.KEYWD.'x2'.INSERT   = "'PCL.x1.KEYWD.x2.INSERT'"'
					say o || PCL'.'x1'.KEYWD.'x2'.SUBFLD   = "'PCL.x1.KEYWD.x2.SUBFLD'"'
					say o || PCL'.'x1'.KEYWD.'x2'.SUBFLDID = "'PCL.x1.KEYWD.x2.SUBFLDID'"'
					end
				end
			when PCL.x1.PCE = 'KEYWD' then do
				say
				say o || PCL'.'x1'.ID       = "'PCL.x1.ID'"'
				say o || PCL'.'x1'.PCE      = "'PCL.x1.PCE'"'
				say o || PCL'.'x1'.FLAGS    = "'PCL.x1.FLAGS'"'
				say o || PCL'.'x1'.KEYWD.0  = "'PCL.x1.KEYWD.0'"'
				say o || PCL'.'x1'.DEFAULT  = "'PCL.x1.DEFAULT'"'
				do x2 = 1 to PCL.x1.KEYWD.0
					say o || PCL'.'x1'.KEYWD.'x2'.NAME     = "'PCL.x1.KEYWD.x2.NAME'"'
					say o || PCL'.'x1'.KEYWD.'x2'.FLAGS    = "'PCL.x1.KEYWD.x2.FLAGS'"'
					say o || PCL'.'x1'.KEYWD.'x2'.MINLEN   = "'PCL.x1.KEYWD.x2.MINLEN'"'
					say o || PCL'.'x1'.KEYWD.'x2'.ALIAS.0  = "'PCL.x1.KEYWD.x2.ALIAS.0'"'
					do x3 = 1 to PCL.x1.KEYWD.x2.ALIAS.0
						say o || PCL'.'x1'.KEYWD.'x2'.ALIAS.'x3'.NAME    = "'PCL.x1.KEYWD.x2.ALIAS.x3.NAME'"'
						say o || PCL'.'x1'.KEYWD.'x2'.ALIAS.'x3'.MINLEN  = "'PCL.x1.KEYWD.x2.ALIAS.x3.MINLEN'"'
						end
					say o || PCL'.'x1'.KEYWD.'x2'.INSERT   = "'PCL.x1.KEYWD.x2.INSERT'"'
					say o || PCL'.'x1'.KEYWD.'x2'.SUBFLD   = "'PCL.x1.KEYWD.x2.SUBFLD'"'
					say o || PCL'.'x1'.KEYWD.'x2'.SUBFLDID = "'PCL.x1.KEYWD.x2.SUBFLDID'"'
					end
				end
			when PCL.x1.PCE = 'SUBF' then do
				say
				say o || PCL'.'x1'.ID       = "'PCL.x1.ID'"'
				say o || PCL'.'x1'.PCE      = "'PCL.x1.PCE'"'
				say o || PCL'.'x1'.FLAGS    = "'PCL.x1.FLAGS'"'
				say o || PCL'.'x1'.PCES     = "'PCL.x1.PCES'"'
				end
			otherwise
			say 'Invalid PCE type='PCL.x1.PCE
			end
		end
