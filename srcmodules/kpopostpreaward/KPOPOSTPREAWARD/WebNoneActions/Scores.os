package KPOPOSTPREAWARD::WebNoneActions

public Object Scores inherits KPOPOSTPREAWARD::WebNoneActions::WebNodeAction
	
	override	Boolean		fEnabled = true
	override	string		fWebScript = "ScoresTab/index.html"
	
	override function List _Nodetypes()
		return	{ $TypePostAwardFeedBack }
	end
	
	override function Assoc _SubclassExecute(\
			Object	webNode,\
			Record	request )
		
		dynamic		prgCtx = request.prgctx
		assoc		response = ._NewResponse()
		
		assoc rs = $KPOPostPreAward.Utils.getRequiredSettings( prgCtx )
		dynamic requireSettings = ( rs.ok ) ? rs.data : Assoc.createAssoc()
		assoc cs = $KPOPostPreAward.Utils.getCommonSettings( prgCtx )
		
		dapinode	node = request.node
		response.data = Assoc{}
		response.data.nodeRec = $WebNode.WebNodeUtils.NodeToWebNode( node )
		response.data.fRequireSettings = requireSettings
		string POAttrValue = "", ContractNumber = ""
		
		response.data.fCommonSettings = cs
		
		object llnode = $LLIAPI.LLNodeSubsystem.GetItem( node.pSubType )
		assoc nodeData = llnode.NodeCategoriesGet( node )
		if( !nodeData.ok )
			return nodeData
		end
		
		POAttrValue = $SSCOMMON.Utils.GetAttributeValueFromCategory(
			nodeData.attrData,
			cs.AttributesCategoryID,
			cs.AgreementTypeAttributeID )[ 1 ]
		response.data.POAttrValue = POAttrValue
		
		ContractNumber = $SSCOMMON.Utils.GetAttributeValueFromCategory(
			nodeData.attrData,
			cs.AttributesCategoryID,
			cs.ContractNumberAttributeID )[ 1 ]
		response.data.ContractNumber = ContractNumber
		
		boolean isWFAdmin = $KPOPostPreAward.Utils.checkUserInGroup( prgCtx, prgCtx.fUserID, cs.WFAdminRoleID )
		response.data.isWFAdmin = isWFAdmin
		
		webNode._Location( prgCtx, request, response )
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
		guiComponents.title.SetPictogramAlt( Str.Format( [WebNode_AltTextLabel.Properties1], status.name ) )
		guiComponents.title.SetBGImage( webNode.BGImage() )
		guiComponents.title.SetTitle1( Str.Format( [WebNode_HTMLLabel.Properties1_], status.name ) )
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
	
	function RecArray _GetTaskSubWorkInfo( \
		Object		prgCtx, \
		Integer		workID, \
		Integer		subWorkID, \
		Integer		taskID )
		
		RecArray	stmtData
		String		stmt
		
		Object		session = prgCtx.WSession()
		Object		connect = session.fDbConnect
		
		stmt = 'select SubWork_SubWorkID, SubWork_Title from WSubWork where ' + \
				'SubWork_WorkID=%1 and SubWork_ReturnSubWorkID=%2 and ' + \
				'SubWork_ReturnTaskID=%3 order by SubWork_DateInitiated'
		
		stmt = Str.Format( stmt, workID, subWorkID, taskID )
		
		stmtData = connect.Exec( stmt )
		
		if ( IsError( stmtData ) )
			stmtData = Undefined
		end
		
		return( stmtData )
	end
end
