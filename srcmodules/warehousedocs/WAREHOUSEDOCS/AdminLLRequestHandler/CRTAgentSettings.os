package WAREHOUSEDOCS::AdminLLRequestHandler

public Object CRTAgentSettings inherits WAREHOUSEDOCS::AdminLLRequestHandler::AdminLLRequestHandler
	public		Dynamic	fMMask
	public		Dynamic	fDMask
	public		Dynamic	fHMask
	override	Boolean	fEnabled = TRUE
	override	String	fHTMLFile = 'admin/crtagent.html'
	public		Dynamic	fResponse
	public 		Dynamic fScheduleEnabled

	override function Dynamic Execute( \
		Dynamic		ctxIn, \
		Dynamic		ctxOut, \
		Record		request )
		
		Dynamic		res
		.fResponse = Assoc.CreateAssoc()
		.fResponse.data = Assoc.CreateAssoc()
		Object		prgCtx	 = $sscommon.Utils.GetAdminPrgCtx()
		Object		uSession = prgCtx.uSession()
		Dynamic		capiSession = uSession.fDbConnect.fConnection
		Assoc		retVal
		
		res = CAPI.IniGet( prgCtx.fDbConnect.fLogin, 'WAREHOUSEDOCS', 'CRTAgent' )
		
		if IsUndefined( res ) or IsError( res )
				retVal.ok = false
				retVal.errMsg = "Cannot read settings"
		end
		if IsDefined(res)
			.fResponse.data = res
		end
		
		// get the current settings for the schedule
		Dynamic sched = .GetSchedule( capiSession, request )
		
		if IsDefined( sched )
			// generate a mask based on the current settings to set the checkboxes
			// in the HTML page
			.fDMask = $SSCOMMON.Utils._MakeMask( 7, sched.DayMask )
			.fHMask = $SSCOMMON.Utils._MakeMask( 24, sched.HourMask )
			.fMMask = $SSCOMMON.Utils._MakeMask( 12, sched.MinuteMask )
	
			// get the 'enabled' option
			if sched.Enabled
				.fScheduleEnabled = 'CHECKED'
			end
		else
			.fError = "Unable To Retrieve Default Settings"
		end
		return Undefined
	end
	
	override function SubclassExecuteComponents()
		Object		pageManager = .GetPageManager()
		Object		guiComponents = .fGUIComponents;
		Dynamic		icon = .Img() + "style/images/admin_icon32.png"
		String 		webAdminPrefix = $Kernel.ModuleSubsystem.GetItem( "webadmin" ).HTMLPrefix()
		guiComponents.title.SetPictogram( icon )
		guiComponents.title.SetPictogramAlt( [WebDoc_HTMLLabel.SelectIcon] )
		guiComponents.title.SetTitle1( [WAREHOUSEDOCS_HTML_LABEL.CRTAgentSetting] )
		guiComponents.title.SetUserNameDisplay( false )
		guiComponents.title.SetChickletClickable( false )
		guiComponents.Search.SetIsEnabled( false )
		guiComponents.Menu.SetIsEnabled( true )
		guiComponents.livelink.SetContentHTMLFile( .Module( 'WAREHOUSEDOCS' ).HTMLPrefix(), .fHTMLFile )
		pageManager.SetContentComponents( { guiComponents.livelink } )
		pageManager.SetTitleString( [WAREHOUSEDOCS_HTML_LABEL.CRTAgentSetting] )
		guiComponents.llFooter.fHTMLPath = webAdminPrefix + "adminfoot.html"
	end
	
	
	public function Assoc GetSchedule( Dynamic capiSession, Record Args )
			
				Dynamic 	results
				Assoc		sched	
			
			
				// check to see if a schedule already exists
				results = $AgentUtils.ScheduleGet( \
										capiSession, \
										1000, \
										9040 )
				
				// if this is the first time setting up the schedule, then set some defaults
				if IsDefined( results ) && Length( results )
					sched = Assoc.FromRecord( results[1] )
				else
					sched = $SSCOMMON.Utils.GetDefaultSchedule( \
								1000, \
								9040,\
								"CRT batch to sap" )
				end
				
				return sched		
	end
	
end
