/* Rexx */

parse source Src
TRXid = .AOMrsTRX~new(Src)
rc = trace(TRXid~TraceOpt)
MyQueue = .AOMrsQueue~new(TRXid,)
RXQ = GetSettings('RexxQueuePrefix')

QueueList = .QList~new
QueueList~insert(RXQ'LOG')
QueueList~insert(RXQ'EVENTS')
QueueList~insert(RXQ'OPERATIONS_MANAGER')

QueueList~insert(RXQ'SPEAKER')

QueueList~insert(RXQ'P2P_SY1')
QueueList~insert(RXQ'P2P_SY2')
QueueList~insert(RXQ'P2P_SY3')
QueueList~insert(RXQ'P2P_SY4')
QueueList~insert(RXQ'P2P_SY5')

QueueList~insert(RXQ'SMTP')

QueueList~insert(RXQ'SNPP')
QueueList~insert(RXQ'SNPP_A1SMS')
QueueList~insert(RXQ'SNPP_CALLME')

QueueList~insert(RXQ'IMAGE_CPCA_PRODA')
QueueList~insert(RXQ'IMAGE_CPCA_R3A')
QueueList~insert(RXQ'IMAGE_CPCA_TESTA')
QueueList~insert(RXQ'IMAGE_CPCA_CFA1')
QueueList~insert(RXQ'IMAGE_CPCA_CFA2')

QueueList~insert(RXQ'IMAGE_CPCB_PRODB')
QueueList~insert(RXQ'IMAGE_CPCB_R3B')
QueueList~insert(RXQ'IMAGE_CPCB_TESTB')
QueueList~insert(RXQ'IMAGE_CPCB_CFB1')
QueueList~insert(RXQ'IMAGE_CPCB_CFB2')

QueueList~insert(RXQ'CC')

mParm = .QParse~new(QueueList~makestring)

mParm~syntax("")
mParm~syntax("  Syntax:")
mParm~syntax("")
mParm~syntax("  AOMrsQueue   queue-name | (queue-name1, queue-name2, ...) | *")
mParm~syntax("")
mParm~syntax("               STATUS")
mParm~syntax("               CLEAR   [LIST | NOLIST]")
mParm~syntax("               DELETE")
mParm~syntax("")
mParm~syntax("               QUEUE   CMD( Data )")
mParm~syntax("                       DATA( Data )")
mParm~syntax("                       TIMEOUT( secs )")
mParm~syntax("")

mParm~ident("QUEUENAME first(ALPHANUM) other(ANY) ASTERISK UPPERCASE LIST validck(VerifyQueueName) prompt('Queue Name') help('Name of Queue')")

mParm~rsvwd("REQUEST default(STATUS) prompt('Request') help('Request Type')")
mParm~name("STATUS")
mParm~name("CLEAR subcommand(CLEARMODE)")
mParm~name("DELETE")
mParm~name("QUEUE alias(PUT) subcommand(QUEUEMODE)")

mParm~subf('CLEARMODE')
mParm~keywd('LISTKWD default(LIST)')
mParm~name('LIST')
mParm~name('NOLIST')

mParm~subf('QUEUEMODE')
mParm~keywd('CMDKWD ')
mParm~name('CMD subfield(CMDSF)')
mParm~keywd('DATAKWD ')
mParm~name('DATA subfield(DATASF)')
mParm~keywd('TIMEOUTKWD default(TIMEOUT)')
mParm~name('TIMEOUT subfield(TIMEOUTSF)')

mParm~subf('CMDSF')
mParm~posit("CMD QSTRING ASIS LIST prompt('Command') default() help('Command to be queued to REXX queue')")

mParm~subf('DATASF')
mParm~posit("DATA QSTRING ASIS LIST prompt('Data') default() help('Data text to be queued to REXX queue')")

mParm~subf('TIMEOUTSF')
mParm~ident("TIMEOUT integ default(60) help('a time-out value in seconds')")
mParm~endp

--mParm~PrintPCL

PDL. = mParm~parse(arg(1), 'NOTRACE PROMPT MSG HELP')

select
	when PDL.SYNTAX = 0 then nop
	when PDL.SYNTAX = 4 then do
		-- ? entered 
		return
		end
	otherwise
	say 'Parse failed with return code' PDL.SYNTAX
	return
	end

--mParm~PrintPCL
--mParm~PrintPDL

ReqType = PDL.REQUEST.DATA

--signal on halt
--signal on syntax

do q = 1 to PDL.QUEUENAME.DATA.0
   if PDL.QUEUENAME.DATA.q = '*' then do
   	qSupp = QueueList~supplier
   	do while qSupp~available
   		call ProcessQueue ReqType, qSupp~item, PDL.TIMEOUT.DATA.1
   		qSupp~next
   		end
   	leave
   	end
   else call ProcessQueue ReqType, PDL.QUEUENAME.DATA.q, PDL.TIMEOUT.DATA.1
   end

return


ProcessQueue: procedure	expose MyQueue PDL.

	use arg Action, QueueName, TimeOut
	
	previousQueueName = RxQueue('Set', QueueName)
	currentQueueName = RxQueue('Get')
	if QueueName = currentQueueName then do
		select
			when 'STATUS' = Action then do
				say right(queued(),9) 'Message(s) on Queue' QueueName
				end

			when 'CLEAR' = Action then do
				say 'Clearing' right(queued(),9) 'Message(s) from Queue' QueueName
				if PDL.LISTKWD.DATA = 'LIST' then do queued()
					say linein("QUEUE:")
					end
				else do queued()
					line = linein("QUEUE:")
					end
				end

			when 'DELETE' = Action then do
				say right(queued(),9) 'Message(s) on Queue' QueueName
				RC = RxQueue('Delete', QueueName)
				select 
					when RC = 0 then say 'Queue' QueueName 'has been deleted'
					when RC = 10 then say 'Queue' QueueName 'is busy; wait is active'
					otherwise
					say 'Delete of Queue' QueueName 'has failed, RC='RC
					end
				previousQueueName = RxQueue('Set', previousQueueName )
				end

			when 'QUEUE' = Action then do
				do i = 1 to PDL.DATA.DATA.0
					QueueData.i = PDL.DATA.DATA.i
					end
				QueueData.0 = PDL.DATA.DATA.0
				AOQCMD = PDL.CMD.DATA.1
            MyQueue~QueueAOMrsQueue(QueueName, 0, MyQueue~Name, QueueData.,AOQCMD)
            q. = MyQueue~PullAOMrsQueue(TimeOut, 'A Timeout has occurred !')
            
            parse value SysTextScreensize() with rows cols
            
            say copies('_', cols)
            do i = 1 to q.AOQLINE.0
            	say q.AOQLINE.i
            	end
            say copies('_', cols)
				end

			when 'COMMAND' = Action then do
				AOQCMD = PDL.DATA.DATA.1
            MyQueue~QueueAOMrsQueue(QueueName, 0, MyQueue~Name,,AOQCMD)
            q. = MyQueue~PullAOMrsQueue(TimeOut, 'A Timeout has occurred !')
            
            parse value SysTextScreensize() with rows cols
            
            say copies('_', cols)
            do i = 1 to q.AOQLINE.0
            	say q.AOQLINE.i
            	end
            say copies('_', cols)
				end

			otherwise
			end
		end
	else say 'Queue' QueueName 'not available'
	return
	


Halt:
Syntax:
 	Say 'Terminated by user interrupt'
	Condition.Type        = condition("c")                               
	Condition.Description = condition("d")                               
	Condition.State       = condition("s")                               
	Condition.Location    = SIGL                                         
	Condition.Source      = strip(sourceline(SIGL),"t")                  
                                                                     
	Say 'Invocation Mode' Mode                         
	Say 'Exception type' Condition.Type                
	Say 'Exception state' Condition.State              
	Say 'Source line #' Condition.Location             
	Say 'Source' Condition.Source                      

	return

::REQUIRES 'winsystm.cls'
::REQUIRES 'AOMRS.CLS'
::REQUIRES 'PARSE.CLS'


::CLASS QList SUBCLASS List
::METHOD makestring

	String = ''
	Supp = self~supplier
	do while Supp~available
		String = String Supp~item
		Supp~next
		end
	return String

::CLASS QParse SUBCLASS parse

::METHOD init

	expose GLB. QueueList
	use arg QueueList

	GLB.TraceOpt = 'O'
	self~init:super
	
::METHOD VerifyQueueName

	expose GLB. QueueList

	RC = trace(GLB.TraceOpt)
	
	use arg PCL., x, argQueueName
	
	if argQueueName~left(1) = 'S' | argQueueName = '*' | QueueList~wordpos(argQueueName) > 0 then return 0
		
	ValMsg = "Queue Name " argQueueName "is invalid"
	return 4 ValMsg
