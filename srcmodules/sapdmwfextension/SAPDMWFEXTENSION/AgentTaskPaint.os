package SAPDMWFEXTENSION

public object AgentTaskPaint inherits WEBWFP::WFTask

	override	String	fSmallGif = '16agenttask.gif'
	override	Integer	fSubType = 10
	override	String	fTaskGif = 'agenttask.gif'
	override	Integer	fType = 1015


	// Return information about a single task, to be used by the 
	// HTML-based map painter.
	
	override function Assoc GetMapData( \
		Object		prgCtx, \
		Integer		mapID, \
		Integer		taskID, \
		Record		mapRec, \
		Record		request )
	
		Assoc		a
		Assoc		paneData
		Assoc		retVal
		Assoc		tabPaneInfo
		Dynamic		tmp
		Integer		whichTab
		Object		obj
		Record		p
	
		Integer		i = 1
		Integer		truncLen = $WFMain.WFConst.kWFTruncLen
		Record		taskInfo = mapRec.TASKS[ taskID ]
		String		objName = .OSName
		String		title = taskInfo.TITLE
	
	
		if ( Length( title ) > truncLen )
			title = Str.Format( [WebWork_HTMLLabel.TruncateTitle_], title[ : truncLen ] )
		end
	
		whichTab = ( RecArray.IsColumn( request, 'PaneIndex' ) ) ? Str.StringToInteger( request.PaneIndex ) : 1
	
		retVal.HTMLFile = "commonedittask.html"
		retVal.ModuleName = 'webwfp'
		
		retVal.Data = Assoc.CreateAssoc()
		retVal.Data.MapID = mapID
		retVal.Data.TaskID = taskID
		retVal.Data.NextURL = request.NextURL
		
		// Use the new HTML infrastructure but only request the header information
			
		Assoc guiInfo = $WebWork.WFPkg.GetGUIComponents(						\
							UNDEFINED,											\
							UNDEFINED,											\
							"PAINT",											\
							$WebWork.WFPkg.GetMapName( prgCtx, mapID, mapRec ), \
							"",													\
							"",													\
							UNDEFINED,											\
							TRUE )		
							
		retVal.Data.HeaderArgs = guiInfo.headerArg													
		retVal.Data.HeaderArgs.Gif = $Kernel.ModuleSubsystem.GetItem( 'webwork' ).SupportPrefix() + .fTaskGif
		retVal.Data.HeaderArgs.NameLabel = retVal.Data.HeaderArgs.Name + ':'
		retVal.Data.HeaderArgs.Name = taskInfo.TITLE
	
		// Set up the tab info for the first tab
		
		tmp = Assoc.CreateAssoc()
		tmp.Label = [WebWork_HTMLLabel.General]
		tmp.URL = $WebWork.WFPkg.SetPaneIndexArg( $WebDSP.HTMLPkg.ArgsToURL( request ), i )
		tmp.HelpKey = objName
		tmp.Active = FALSE
		
		tabPaneInfo.TabList = { tmp }
		
		a = Assoc.CreateAssoc()
		a.TaskInfo = taskInfo
		a.MapID = mapID
		a.TaskID = taskID - 1
		a.NextURL = request.NextURL
		a.AgentData = taskInfo.EXATTS.SAPDMAGENT
		
		tmp = Assoc.CreateAssoc()
		tmp.ModuleName = 'sapdmwfextension'
		tmp.HTMLFile = 't_agentstep.html'	
		tmp.Data = a
		
		retVal.Data.HeaderLabel = 'Process Step Definition'
		
		tabPaneInfo.PaneList = { tmp }
		i += 1
	
		//Create the Permissions tab that appears on the Custom Display
		//Step Definition page for this step type.
	
		tmp = Assoc.CreateAssoc()
		tmp.Label = [WebWFP_Label.Permissions]
		tmp.URL = $WebWork.WFPkg.SetPaneIndexArg( \
		$WebDSP.HTMLPkg.ArgsToURL( request ), i )
		tmp.HelpKey = objName + "." + 'Permissions' // do not XLATE
		tmp.Active = FALSE
	
		tabPaneInfo.TabList = { @tabPaneInfo.TabList, tmp }	
		
		// Setup any data type information
		//Create an Assoc named tmp that stores the name of your custom
		//module, the HTML file to display, and the data that appears on
		//the Permissions tab.
	
		tmp = Assoc.CreateAssoc()
		tmp.ModuleName = 'webwfp'
		tmp.HTMLFile = 't_perms.html'
		tmp.Data = a
	
		tabPaneInfo.PaneList = { @tabPaneInfo.PaneList, tmp }
		i += 1	
				
		for p in mapRec.WORK_PACKAGES	
			obj = $WebWFP.WFPackageSubsystem.GetItem( { p.TYPE, p.SUBTYPE } )
			
			if ( IsDefined( obj ) && IsDefined( p.USERDATA ) )
				a = obj.GetTabInfo( prgCtx, request, p.USERDATA, i )
				a.Active = FALSE
				if IsDefined( a.HelpKey )
					a.HelpKey = objName + "." + a.HelpKey
				else
					a.HelpKey = objName
				end
				
				paneData = obj.GetProcessTaskData( prgCtx, taskInfo, request, p.USERDATA, ( whichTab == i ) )
				
				if ( IsDefined( paneData ) )
					i += 1
				
					tabPaneInfo.TabList = { @tabPaneInfo.TabList, a }
					tabPaneInfo.PaneList = { @tabPaneInfo.PaneList, paneData }
				end
			end
		end
		
		i = Length( tabPaneInfo.TabList ) + 1
		
		//
		// Display any event trigger scripts if applicable
		//
		
		Assoc	eventInfo
		
		List	fields = { 'READYCB', 'DONECB' }
		List	events = {	[WebWFP_HTMLLabel.StepBecomesReady], \
							[WebWFP_HTMLLabel.StepIsDone] }
		
		eventInfo.Events = events
		eventInfo.FieldNames = fields
		
		eventInfo = $WFMain.WFMapPkg.GetValidEvents( prgCtx, eventInfo )
		
		if ( eventInfo.NumberOfEvents > 0 )
			tmp = Assoc.CreateAssoc()
			tmp.Label = [WebWFP_HTMLLabel.EventScripts]
			tmp.URL = $WebWork.WFPkg.SetPaneIndexArg( $WebDSP.HTMLPkg.ArgsToURL( request ), i )
			tmp.HelpKey = objName + "." + 'EventScripts' // do not XLATE
			tmp.Active = FALSE
			
			tabPaneInfo.TabList = { @tabPaneInfo.TabList, tmp }
			
			a = Assoc.CreateAssoc()
			
			a.EventInfo = eventInfo
			a.DataRec = taskInfo
			
			if ( whichTab == i )
				a.MultiData = $WebWFP.WFPkg.GetEventData( prgCtx, taskInfo, fields, request )
			end
			
			tmp = Assoc.CreateAssoc()
			tmp.ModuleName = 'webwfp'
			tmp.HTMLFile = 't_events.html'	
			tmp.Data = a
			
			tabPaneInfo.PaneList = { @tabPaneInfo.PaneList, tmp }
		end
		
		// Store the pane information in the data Assoc
		
		if ( !IsDefined( whichTab ) || ( whichTab < 2 ) || ( whichTab > Length( tabPaneInfo.TabList ) ) )
			whichTab = 1
		end
		
		tabPaneInfo.TabList[ whichTab ].Active = True
	
		retVal.Data.TabInfo = tabPaneInfo
		retVal.Data.Tab = whichTab
		
		retVal.Data.LocationGIF = $Kernel.ModuleSubsystem.GetItem( 'webwork' ).SupportPrefix() + .fSmallGif
		retVal.Data.LocationAltImage =  [WebWFP_AltTag.StepProcess]
		
		return( retVal )
	end
	
	
	

	override function assoc PutMapData( \
		Object		prgCtx, \
		Record		mapRec, \
		Record		taskInfo, \
		Record		r )
	
		Assoc		paneData
		Assoc		retVal
		Integer		i
		Object		obj
		Record		p
		
		
		//
		// All we need to do here is massage the fields of
		// r into taskInfo... Sometimes we need to convert
		// a string to a date, but pretty simple really.
		//
		
		retVal.OK = TRUE
		
		if ( ( r.PaneIndex == 1 ) || ( r.PaneIndex == 0 ) )
	
			//
			// Save the step name
			//
			if ( RecArray.IsColumn( r, 'Title' ) )
				taskInfo.Title = $LLIAPI.FormatPkg.ValToString( r.title )
			end	
	
			if(IsDefined(taskInfo.EXATTS.SAPDMAGENT) == FALSE)
				taskInfo.EXATTS.SAPDMAGENT = Assoc.CreateAssoc()
			end
			
			Assoc agentData = taskInfo.EXATTS.SAPDMAGENT
			$Sapdmwfextension.AgentDataUtils.FromRecArray(r, agentData)
			
			
			//Set Instarction
			taskInfo.INSTRUCTIONS = $Sapdmwfextension.AgentDataUtils.GetXML(agentData)
	
		else		
			//
			// Save the packages stuff	
			//
			
			i = 2
			
			for p in mapRec.WORK_PACKAGES			
				obj = $WebWFP.WFPackageSubsystem.GetItem( { p.TYPE, p.SUBTYPE } )
				
				if ( IsDefined( obj ) && IsDefined( p.USERDATA ) )
					Boolean		activePane = ( r.PaneIndex == i )
					
					paneData = obj.GetProcessTaskData( prgCtx, taskInfo, r, p.USERDATA, activePane )
					
					if ( IsDefined( paneData ) )
						if ( i == r.PaneIndex )
							retVal = obj.PutProcessTaskData( prgCtx, taskInfo, p.USERDATA, r )
							
							break
						else
							i += 1
						end
					end
				end
			end
			
			// Save any callback data
			$WEBWFP.WFPkg.StoreCallbackData( taskInfo, r )
		end
	
		return retVal
	end
	
	

end
