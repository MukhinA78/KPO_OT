package KPOINTEGRATIONS::LLRequestHandlers::pawdlinks

public object ShowActivityData inherits KPOINTEGRATIONS::LLRequestHandlers::#'KPOINTEGRATIONS LLRequestHandler'#

	override	Boolean	fEnabled = true
	override	String	fFuncPrefix = 'Pawdlinks'
	override	Dynamic	fHTMLFile = 'pawdlinks/ShowActivityData.html'
				Assoc	fReturn
	
	override function Dynamic Execute( \
		Dynamic		ctxIn, \
		Dynamic		ctxOut, \
		Record		request )
		
		Object		prgCtx	= .PrgSession()
		Integer		nodeID, bwID
		Dynamic		dNode, bwNode, settings, sqlRet
		Boolean		ok = TRUE
		String		nextUrl, errMsg = ''
		
		settings = CAPI.IniGet( prgCtx.fDbConnect.fLogin, 'PAWDLINKS', 'PAWDLINKSSETTINGS' )
		
		if IsError( settings ) || !IsDefined( settings )
			
			ok = FALSE
			errMsg = [PAWDLINKS.CannotGetSettings]
		else
		
			if !IsFeature( settings, 'classForDoc' )
			
				ok = FALSE
				errMsg = [PAWDLINKS.CannotGetSettings]
			end
		end	
		
		if ( ok == TRUE )
		
			if IsFeature( request, 'objid' )
			
				nodeID = Str.StringToInteger( request.objid )
				
				if isError( nodeID ) || !isDefined( nodeID )
				
					ok = FALSE
					errMsg = [PAWDLINKS.CannotGetActivityNodeId]
				end 
			else
			
				ok = FALSE
				errMsg = [PAWDLINKS.CannotGetActivityNodeId]
			end
		end
		
		if ( ok == TRUE )
		
			dNode = DAPI.GetNodeByID( prgCtx.fDSession.fSession, nodeID )
				
			if !isError( dNode ) && isDefined( dNode )
			
				bwID = dNode.pVOLUMEID
				
				bwNode = DAPI.GetNodeByID( prgCtx.fDSession.fSession, bwID )
				
				if isError( bwNode ) || !isDefined( bwNode )
				
					ok = FALSE
					errMsg = [PAWDLINKS.CannotGetBusinessWorkspaceNode]
				end
			else
			
				ok = FALSE
				errMsg = [PAWDLINKS.CannotGetActivityNodeId]
			end
		end
		
		if ( ok == TRUE )
		
			if IsFeature( request, 'nexturl' )
			
				nextUrl = request.nexturl
				
				if isError( nexturl ) || !isDefined( nexturl )
				
					ok = FALSE
					errMsg = [PAWDLINKS.CannotGetActivityNextUrl]
				end 
			else
			
				ok = FALSE
				errMsg = [PAWDLINKS.CannotGetActivityNextUrl]
			end
		end
		
		if ( ok == TRUE )
			
			RecArray	dt = RecArray.Create({'DataID', 'Name'}) 
			
			String sqlStm
			
			sqlStm = Str.Format(	"SELECT DTree.* FROM LLClassify " +\
									"INNER JOIN DTree ON DTree.DataID=LLClassify.ID " +\
									"WHERE DTree.OwnerID=ABS(%1) "+\
									"AND DTree.SubType=0 "+\
									"AND LLClassify.CID=%2 AND LLClassify.Status='accepted' ORDER BY DTree.Name", bwID, settings.classMain )
			
			sqlRet = $SSCommon.Utils.execSQL( prgCtx, this, sqlStm )
			
			if( sqlRet.ok == TRUE )
				
				Dynamic item, iNode
				Boolean	stat
				
				for item in sqlRet.data
					
					iNode = DAPI.GetNodeByID( prgCtx.fDSession.fSession, item.DataID )
					
					if IsNotError( iNode )
						
						stat = $LLIapi.NodeUtil.CheckPermissions( iNode, { $PSee } )
						
						if ( stat == TRUE )
							
							RecArray.AddRecord( dt, {item.DataID, item.Name} )
						end
					end
				end
				
				.fReturn.data = dt
				.fReturn.retID = nodeID
			else
				
				ok = FALSE
				errMsg = sqlRet.errMsg
			end
		end
		
		if ( ok == FALSE )
			
			.fError = errMsg
		end
		
		.fReturn.ok = ok
		
		return Undefined
	end
	
	override function SubclassExecuteComponents()
		
		Object  pageManager = .GetPageManager()
		Object  guiComponents = .fGUIComponents
		
		guiComponents.title.SetTitle1( [PAWDLINKS.SelectRelatedActivity] )
		guiComponents.title.SetUserNameDisplay( TRUE )
		guiComponents.title.SetChickletClickable( FALSE )  
		guiComponents.Search.SetIsEnabled( FALSE )
		guiComponents.Menu.SetIsEnabled( TRUE )	
		guiComponents.livelink.SetContentHTMLFile( .Module( 'KPOINTEGRATIONS' ).HTMLPrefix(), .fHTMLFile )
		pageManager.SetContentComponents( { guiComponents.livelink } )
		pageManager.SetTitleString( [PAWDLINKS.CreateRelatedActivity] )
		
	end
end
