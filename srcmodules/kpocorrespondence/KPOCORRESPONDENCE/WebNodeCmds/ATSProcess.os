package KPOCORRESPONDENCE::WebNodeCmds

public object ATSProcess inherits KPOCORRESPONDENCE::WebNodeCmds::CorrMenu
	override	Boolean	fEnabled = true
	override	String	fName = [KPOCORRESPONDENCE.CreateATSProcess]
	override	String	fQueryString = 'func=kpocorrespondence.atsProcess&nodeId=%1'
	override	Boolean	fOpenInNewTab = TRUE
	override	Boolean	fIncludeNextURL = FALSE
	
	override function String _QueryString(\
		Record		args, \
		Dynamic		node )
		
		//Assoc		ret
		String		queryString
		
		queryString = Str.Format( .fQueryString, node.dataID )
		/*
		Object prgCtx = $sscommon.Utils.GetAdminPrgCtx()
		Dynamic res
		//read settings
		res = CAPI.IniGet( prgCtx.fDbConnect.fLogin, 'kpocorrespondence', 'CorrSettings' )
			
		if IsUndefined( res ) or IsError( res )
			queryString = "/OTCS/cs.exe?func=llworkspace"
			return queryString
		end
		
		.fQueryString = res.ATSHost
		Integer categoryID 	= res.categoryID
		Integer ATSProcessAttrID 	= res.ATSProcessAttrID
		
		//read category "correspondence profile"
		res = $PAWDATTRIBUTES.Utils.getAttrValue (prgCtx, node.DataID, categoryID, ATSProcessAttrID )
		
		if !(res.ok && Length(res.value) > 0 && res.value[1] != Undefined && res.value[1] != 0)
			queryString = .fQueryString + "ProcessDetails.aspx?id=0&docnum=" + Str.String(node.DataID) + "&system=1&verify=no"
		else
			queryString = .fQueryString + "Processes.aspx?id=" + Str.String(res.value[1]) + "&mode=1"
		end
		
		// Check if node is still indexing
		ret = $KPOCORRESPONDENCE.Utils.IsNodeIndexing (prgCtx, node.DataID)
		if ret.ok
			if ret.value == TRUE
				queryString = "javascript:alert('Test');"
				.fOpenInNewTab = FALSE
			else
				.fOpenInNewTab = TRUE
			end
		else
		
		end
		*/
		return queryString
	end

/*
	override function String URL( \
		Record	args, \										//	RequestHandler.fArgs.
		Dynamic	node, \										//	WebNodes view row.
		String	nextURL = Undefined )						//	URL to redirect to.
					
		String	queryString = ._QueryString( args, node )	//	The URL's query string.
		
		return queryString
	end
*/
end