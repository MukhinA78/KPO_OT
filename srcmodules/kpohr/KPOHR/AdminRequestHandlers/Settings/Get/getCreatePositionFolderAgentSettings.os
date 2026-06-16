package KPOHR::AdminRequestHandlers::Settings::Get

public object getCreatePositionFolderAgentSettings inherits KPOHR::#'KPOHR AdminLLRequestHandler'#
	
	override	Boolean	fEnabled = true
	
	override function Dynamic Execute( Dynamic ctxIn, Dynamic ctxOut, Record r )
		Object		prgCtx	 = $sscommon.Utils.GetAdminPrgCtx()
		Object		uSession = prgCtx.uSession()
		Dynamic		capiSession = uSession.fDbConnect.fConnection
		
		assoc ret = assoc{"ok" : true, "errMsg" : "", "data" : assoc.createAssoc(), "settings" : assoc.createAssoc() }
		
		ret.data.logFile = $KPOHR.CreatePositionFoldersAgent.fLogFile
		ret.data.agentID = $KPOHR.CreatePositionFoldersAgent.fAgentID
		
		//get settings
		dynamic res = CAPI.IniGet( prgCtx.fDbConnect.fLogin, 'kpohr', 'CreatePositionFoldersAgent' )
		
		Integer 	rootFolderID, templateFolderID
		DAPINODE 	rootNode, templateNode
		String		rootNodeName, templateNodeName
		if IsNotError( res ) && IsDefined(	res )
			rootFolderID 			= ( type( res.RootFolder ) == IntegerType ) ? res.RootFolder : str.stringToInteger( res.RootFolder )
			templateFolderID		= ( type( res.TemplateFolder ) == IntegerType ) ? res.TemplateFolder : str.stringToInteger( res.TemplateFolder )
		else
			rootFolderID		= Undefined
			templateFolderID	= Undefined
			rootNodeName		= ''
			templateNodeName	= ''
		end 
		// root folder				
		if IsDefined( rootFolderID )
			rootNode = DAPI.GetNodeByID( prgCtx.DapiSess(), DAPI.BY_DATAID, rootFolderID )
			if ( !IsError( rootNode ) )
				res = $LLIAPI.LLNode.NodePath( rootNode )
				if ( res.OK )
					rootNodeName = res.Path
				else
					rootFolderID = Undefined
				end
			else
				rootNodeName = ''
				rootFolderID = Undefined
			end
		end
		// template folder
		if IsDefined( templateFolderID )
			templateNode = DAPI.GetNodeByID( prgCtx.DapiSess(), DAPI.BY_DATAID, templateFolderID )
			if ( !IsError( templateNode ) )
				res = $LLIAPI.LLNode.NodePath( templateNode )
				if ( res.OK )
					templateNodeName = res.Path
				else
					templateFolderID = Undefined
				end
			else
				templateNodeName = ''
				templateFolderID = Undefined
			end
		end
		
		ret.data.rootFolder_ID = rootFolderID
		ret.data.rootFolder_PathSaved = rootNodeName
		ret.data.templateFolder_ID = templateFolderID
		ret.data.templateFolder_PathSaved = templateNodeName
		Dynamic 	defaultSched	= $SSCOMMON.Utils.getDefaultSchedule()
		Dynamic 	agentSched		= $AgentUtils.ScheduleGet( \
											capiSession, \
											$KPOHR.CreatePositionFoldersAgent.fUserID, \
											$KPOHR.CreatePositionFoldersAgent.fAgentID )[1]
		if( defaultSched && defaultSched )
			ret.data.ScheduleEnabled = ( agentSched.Enabled ) ? !!true: !!false
			ret.settings.DMask = (agentSched.DayMask) ? agentSched.DayMask : defaultSched.DayMask
			ret.settings.HMask = (agentSched.HourMask) ? agentSched.HourMask : defaultSched.HourMask
			ret.settings.MMask = (agentSched.MinuteMask) ? agentSched.MinuteMask : defaultSched.MinuteMask
		end
		return $SSCOMMON.Utils.sendJSON( ctxOut, this, Web.ToJSON( ret ) )
	end
end
