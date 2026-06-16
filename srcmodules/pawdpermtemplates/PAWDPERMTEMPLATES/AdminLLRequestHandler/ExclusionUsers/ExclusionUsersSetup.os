package PAWDPERMTEMPLATES::AdminLLRequestHandler::ExclusionUsers

public object ExclusionUsersSetup inherits SSCOMMON::AdminRequestHandlers::AgentScheduleSetup

	override	Boolean	fEnabled = TRUE

	override	Dynamic	fHTMLFile = "ExclusionUsers\Setup.html"
	override	String	fFuncPrefix = 'PAWDPERMTEMPLATES'
	
	override function Dynamic Execute( Dynamic ctxIn, Dynamic ctxOut, Record request )
		
		Object		prgCtx			 = .PrgSession()
		.fAgentID = $PAWDPERMTEMPLATES.ExclusionUsersAgent.fAgentID
		.fLogFile = $PAWDPERMTEMPLATES.ExclusionUsersAgent.fLogFile
		.fUserID = $PAWDPERMTEMPLATES.ExclusionUsersAgent.fUserID
		//Object		prgCtx	 = $sscommon.Utils.GetAdminPrgCtx()	
		//Assoc		ret				 = Assoc{ "OK": true, "errMsg": Undefined }
		Object		uSession		 = prgCtx.uSession()
		Dynamic		capiSession		 = uSession.fDbConnect.fConnection
		.fResponse = Assoc.CreateAssoc()
		.fResponse.data = Assoc.CreateAssoc()
		
		Assoc dbinfo  = Assoc{}
		dbinfo.scriptsFolderPath = Str.CString($Kernel.ModuleSubsystem.GetItem('PAWDPERMTEMPLATES').PathPrefix() + 'dbschema' + File.Separator() + 'sql' + File.Separator())
		Integer i = 1
		dbinfo.( i ) = Assoc.CreateAssoc()
		dbinfo.( i ).DBObjectName = "KUAFChildren_KPOExt"
		dbinfo.( i ).DBObjectType = "table"
		dbinfo.( i ).isExists = $SSCOMMON.Utils.getInstallObjectStatus( prgCtx, dbinfo.( i ) )
		dbinfo.( i ).isAbsent = !dbinfo.( i ).isExists
		dbinfo.( i ).InstallScriptName = "Install_KUAFChildren_KPOExt.sql"
		dbinfo.( i ).DeleteScriptName = "Delete_KUAFChildren_KPOExt.sql"
		.fResponse.data.dbinfo = dbinfo
		
		//.fLogFile = $KPOHR.CreatePositionFoldersAgent.fLogFile
		//.fAgentID = $KPOHR.CreatePositionFoldersAgent.fAgentID
		//get settings
		//res = CAPI.IniGet( prgCtx.fDbConnect.fLogin, 'kpohr', 'CreatePositionFoldersAgent' )
		.fSchedule = .GetSchedule(capiSession, .fUserID, .fAgentID, "Exclusion Users Agent")
		if IsDefined( .fSchedule )
		// generate a mask based on the current settings to set the checkboxes
		// in the HTML page
				.fSchedule.fDMask = ._MakeMask( 7, 	.fSchedule.DayMask )
				.fSchedule.fHMask = ._MakeMask( 24, .fSchedule.HourMask )
				.fSchedule.fMMask = ._MakeMask( 12, .fSchedule.MinuteMask )
			
				// get the 'enabled' option
				if .fSchedule.Enabled
					.fSchedule.fScheduleEnabled = 'CHECKED'
				end
			else
				.fError = [PAWDPERMTEMPLATES_ERRORS.UnableToRetrieveDefaultSettings]
			end
		return Undefined
	end
end

