package KPOINTEGRATIONS::AdminLLRequestHandler::PSR

public object PermissionsByerAgentSetup inherits KPOINTEGRATIONS::AdminLLRequestHandler::AdminLLRequestHandler
	public		Dynamic	fMMask
	public		Dynamic	fDMask
	public		Dynamic	fHMask
	override	String	fHTMLFile = 'PSR/PermissionBayerAgent/index.html'
	public		Dynamic	fResponse
	public 		Dynamic fScheduleEnabled
	
	override function Dynamic Execute(\
		Dynamic		ctxIn, \
		Dynamic		ctxOut, \
		Record		request)
		
		Assoc		ret 
		ret.OK = true 
		ret.errmsg = undefined
		Dynamic		res
		
		Object		prgCtx	 = $sscommon.Utils.GetAdminPrgCtx()
		Object		uSession = prgCtx.uSession()
		Dynamic		capiSession = uSession.fDbConnect.fConnection
		
		.fResponse = Assoc.CreateAssoc()
		.fResponse.data = Assoc.CreateAssoc()
		.fResponse.data.agentID = $KPOINTEGRATIONS.PermissionsByerAgent.fAgentID
		.fResponse.data.scriptsFolderPath = Web.Escape($Kernel.ModuleSubsystem.GetItem('PAWDPATCHES').PathPrefix() + 'dbschema' + File.Separator() + 'sql' + File.Separator())
		.fResponse.data.Install_KPO_PA_BuyersPermsQueue	= "Install_KPO_PA_BuyersPermsQueue.sql"
		.fResponse.data.isInstalledKPO_PA_BuyersPermsQueue = .CheckExistingTable(prgCtx, "KPO_PA_BuyersPermsQueue")
		
		//get settings
		res = CAPI.IniGet(prgCtx.fDbConnect.fLogin, 'PAWDPATCHES', 'PermissionsByerAgent')
		
		if IsNotError(res) && IsDefined(res)
			
			.fResponse.data.EnableLogging = res.EnableLogging
			.fResponse.data.logFile = res.logFile
		end
		
		// get the current settings for the schedule
		Dynamic sched = .GetSchedule(capiSession, request)
		
		if IsDefined(sched)
			// generate a mask based on the current settings to set the checkboxes
			// in the HTML page
			.fDMask = ._MakeMask(7, sched.DayMask)
			.fHMask = ._MakeMask(24, sched.HourMask)
			.fMMask = ._MakeMask(12, sched.MinuteMask)
			
			// get the 'enabled' option
			if sched.Enabled
				.fScheduleEnabled = 'CHECKED'
			end
		else
			.fError = [PAWDPATCHES_ERRORS.UnableToRetrieveDefaultSettings]
		end
		
		return Undefined
	end
	
	public function Assoc GetSchedule(Dynamic capiSession, Record Args)
		
		Dynamic	results
		Assoc	sched
		
		// check to see if a schedule already exists
		results = $AgentUtils.ScheduleGet(\
								capiSession, \
								$KPOINTEGRATIONS.PermissionsByerAgent.fUserID, \
								$KPOINTEGRATIONS.PermissionsByerAgent.fAgentID)
		
		// if this is the first time setting up the schedule, then set some defaults
		if IsDefined(results) && Length(results)
			sched = Assoc.FromRecord(results[1])
		else
			sched = .GetDefaultSchedule(\
					$KPOINTEGRATIONS.PermissionsByerAgent.fUserID, \
					$KPOINTEGRATIONS.PermissionsByerAgent.fAgentID, \
					"PAWDPATCHES Update permissions for buyers agent")
		end
		
		return sched
	end
	
	function boolean CheckExistingTable(Object prgCtx, String tableName)
		Dynamic			dbResults
		String			sqlStatement
		Object			dbConnect = prgCtx.fDbConnect
		CAPICONNECT 	LLConnect = dbConnect.fConnection
		
		sqlStatement = 	"SELECT * FROM sys.objects WHERE object_id = OBJECT_ID(:A1) AND type = 'U'"
		dbResults = CAPI.Exec(LLConnect, sqlStatement, tableName)
		
		if IsError(dbResults)
			return false
		end	
		if Length(dbResults) == 0
			return false
		end
		
		return true
	end
end
