package KPOTRANSMITTALEXTENSION::WebNodeCmd

public object CollectFinalDocuments inherits KPOTRANSMITTALEXTENSION::WebNodeCmd::WebNodeCmd
	
	override boolean fEnabled = True 
	override string fName = 'EDPM Collect Final Documents'
	override string fQueryString ='func=ll&objID=%1&objAction=CollectFinalDocumentsAction&nextURL=%2'
	override integer fMenuSectionID = 8
	

	override function list _Nodetypes()
		
		return {136}
	end
	
	override function boolean _SubclassIsEnabled(object prgCtx, dynamic node, dynamic parent = Undefined)
		Dynamic		settings	=	$KPOTRANSMITTALEXTENSION.Utils.getSettings( prgCtx )
		dapinode DapNode = DAPI.GetNodeByID( prgCtx.DapiSess(), DAPI.BY_DATAID, node.DataID )
		assoc 		nodeClssifications = $Doctemplates.Util.GetClassifications( prgCtx, DapNode, true )
		if !(	settings.WPClassificationsID in nodeClssifications.classids) && isDefined(nodeClssifications.classids )
			return false
		end	
			return true
	end
	
	override function string _QueryString(record args, dynamic node)
		String		queryString
		queryString = Str.Format(.fQueryString, node.DataID, Web.Escape(args.nextUrl))
		return queryString
	end

end