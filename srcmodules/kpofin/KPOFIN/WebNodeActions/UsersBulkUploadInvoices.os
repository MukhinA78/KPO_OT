package KPOFIN::WebNodeActions

public object UsersBulkUploadInvoices inherits WEBNODE::WebNodeAction
	
	override	Boolean	fEnabled = true
	string		fHTML = "BulkUpload/UsersBulkUploadInvoices/index.html"
	
	override function List _Nodetypes()
		return	{0}
	end
	
	override function Assoc _SubclassExecute(\
			Object	webNode,\
			Record	request )
		
		Assoc	response = ._NewResponse()
		response.departmentName = request.node.pNAME
		response.departmentNodeID = request.node.pID
		
		Object	prgCtx = $SSCOMMON.Utils.getAdminPrgCtx()
		string sqlStr = "select Attr_RecordID [ID], Attr_MemoType [Type] from KPO_FIN_Memo_Types"
		assoc res = $SSCOMMON.Utils.execSQL( prgCtx, this, sqlStr, false )
		response.AvailableDocTypes = res.data
		
		sqlStr = "select Attr_RecordID ID, '(' + Attr_MemoType + ') ' + Attr_MemoCategory [Category] from KPO_FIN_CategoriesOfMemo"
		res = $SSCOMMON.Utils.execSQL( prgCtx, this, sqlStr, false )
		response.AvailableCatTypes = res.data
		
		return response
	end
	
	override function Assoc _SubclassExecuteComponents(\
			Dynamic	request,\
			Dynamic	response )
		
		Assoc	guiComponents	= request.guiComponents
		Object	pageManager		= request.pageManager
		Object	livelink		= guiComponents.livelink
		Object	webNode			= request.WebNode
		Assoc	status			= $LLIApi.NodeUtil.GetNodeTypeName( request.node, true )
		guiComponents.LocationDisplay.SetIsEnabled( true )
		guiComponents.title.SetPictogram( webNode.GifProperty() )
		guiComponents.title.SetPictogramAlt( Str.Format( "Urgent bulk upload for %1", status.name ) )
		guiComponents.title.SetBGImage( webNode.BGImage() )
		guiComponents.title.SetTitle2( "Urgent bulk upload for " + request.node.pName )
		
		livelink.SetContentHTMLFile ( .WebScriptPrefix( .Module() ), .fHTML )
		
		pageManager.SetContentComponents( { livelink } )
		
		if ( IsFeature( response, 'data' ) )
			if ( ! IsFeature( response.data, 'guiComponents') )
				response.data.guiComponents = guiComponents
			else
				guiComponents = response.data.guiComponents
			end
			
			if ( ! IsFeature( response.data, 'pageManager' ) )
				response.data.pageManager = pageManager
			end
		end
		return guiComponents
	end
	
	function void _DestroyPageManager( Object pageManager )
		
		if ( IsDefined( pageManager ) )
			
			if ( OS.IsObject( pageManager ) && OS.IsTemp( pageManager ) )
				
				OS.Delete( pageManager )
			end
		end
	end
end
