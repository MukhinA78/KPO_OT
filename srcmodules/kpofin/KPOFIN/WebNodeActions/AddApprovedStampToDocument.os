package KPOFIN::WebNodeActions

public object AddApprovedStampToDocument inherits WEBNODE::WebNodeAction
	
	override	Boolean	fEnabled = true
	override	string		fWebScript = "AddApprovedStampToDocument/index.html"
	
	override function List _Nodetypes()
		return	{144}
	end
	
	override function Assoc _SubclassExecute(\
			Object	webNode,\
			Record	request )
		
		Assoc		response = ._NewResponse()
		Assoc 		data = Assoc.CreateAssoc()
		DAPINODE	node = request.node
		
		data.nodeRec = $WebNode.WebNodeUtils.NodeToWebNode( node )
			
		Object		prgCtx	= request.prgctx
		
		string sqlStr = Str.Format("select SignatureImg from [KPO_FIN_Signatures] where UserID = %1", prgCtx.fUserID)
		assoc res = $SSCOMMON.Utils.execSQL( prgCtx, this, sqlStr, true )
		if !res.ok
			response.error.message = res.errMsg
			return response
		end
		
		if length(res.data) == 0
			response.error.message = "You have not any signatures. Please contact ECM support."
			return response
		end
		
		data.SignatureImg = res.data[1].SignatureImg
		
		response.data = data
		assoc availableStatusesData = .getAvailableStatuses( prgCtx )
		response.statuses = availableStatusesData.data
		return response
	end
	
	override function Assoc _SubclassExecuteComponents(\
			Dynamic	request,\
			Dynamic	response )
		
		Assoc	guiComponents = request.guiComponents
		Object	pageManager = request.pageManager
		Object	livelink = guiComponents.livelink
		Object	webNode			= request.WebNode
		Assoc	status			= $LLIApi.NodeUtil.GetNodeTypeName( request.node, true )
		guiComponents.LocationDisplay.SetIsEnabled( true )
		guiComponents.title.SetPictogram( webNode.GifProperty() )
		guiComponents.title.SetPictogramAlt( Str.Format( str.format("Add approve stamp to document: %1"), status.name ) )
		guiComponents.title.SetBGImage( webNode.BGImage() )
		guiComponents.title.SetTitle1( Str.Format( str.format("Add approve stamp to document: %1"), status.name ) )
		guiComponents.title.SetTitle2( request.node.pName )
		
		livelink.SetContentHTMLFile ( .WebScriptPrefix( .Module() ), .fWebscript )
		
		pageManager.SetTitleString( Str.Format( [WebNode_HTMLLabel.Properties12_], status.name, request.node.pName ) ) 
		pageManager.SetContentComponents( { livelink } )
		
		// Don't overwrite [legacy] work done by _SubclassExecute
		if ( IsFeature( response, 'data' ) )
			if ( ! IsFeature( response.data, 'guiComponents') )
				response.data.guiComponents = guiComponents
			else
				guiComponents = response.data.guiComponents
			end
			
			if ( ! IsFeature( response.data, 'pageManager') )
				response.data.pageManager = pageManager
			end
		end
		
		return guiComponents
	end
	
	function assoc getAvailableStatuses( object prgCtx )
		
		recarray userG = UAPI.RightsListByID( prgCtx.USession().fSession, prgCtx.USession().fUserID )
		boolean isAdmin = $LLIAPI.FactoryUtil.IsCreatable( prgCtx, $WebAdmin.WebAdminPrivilege.fID )
		list	groupsList
		dynamic ugr
		if( Length( userG ) > 0 )
			for ugr in userG
				groupsList = list.setAdd( groupsList, ugr.ID )
			end
		end
		string sqlStr = "WITH " +
			"KPO_DictsRecordsRights_tmp as ( " +
				"select * from KPO_DictsRecordsRights where DictionaryID = (select top 1 [ID] from PMEDocs_DictionariesList where TableName = N'KPO_FIN_InvoiceStatuses' ) " +
			") " +
			"select distinct t.[Attr_RecordID] id, t.[Attr_Status] name from KPO_FIN_InvoiceStatuses t "
		if( !isAdmin )
			sqlStr += "inner join [KPO_DictsRecordsRights_tmp] as r on " +
				"r.RecordID = t.[Attr_RecordID] " +
				"and r.RoleID in ( " + str.join( groupsList, ', ') + " ) " + 
			"inner join [KPO_DictsRecordsRights_tmp] as r1 on " +
				"r1.RecordID = t.[Attr_RecordID] "
		end
		sqlStr += "where ( 1 = 1 ) and t.showInAttr = 1 "
		if( !isAdmin )
			sqlStr += "and (	r.RecordID is not null " +
				"or r1.RecordID is null and  r.RecordID is null " +
			")"
		end
		assoc res = $SSCOMMON.Utils.execSQL( prgCtx, this, sqlStr, true )
		return res
	end

end
