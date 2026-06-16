package KPODOCEXTENSION::WebNodeCmd

public object EdpmSupersedCmd inherits KPODOCEXTENSION::WebNodeCmd::WebNodeCmd
	
	override boolean fEnabled = False
	override string fName = 'EDPM Make Superseded'
	override string fQueryString = ''
	override boolean fIsPromoteable = false
	override integer fMenuSectionID = 8
	
	override function list _Nodetypes()
		
		return { $TypeCompoundDoc }
	end
	
	string fDocumentName
	
	override function boolean _SubclassIsEnabled(object prgCtx, dynamic node, dynamic parent = Undefined)
		
		if node.ExAtt1 == 'R'
			return false
		end
		
		assoc res = KPODOCEXTENSION::Utils::SysUtils.isControlledByType(prgCtx, node.DataID, {"CON1", "CON2", "CON3", "VEN", "KPO"})
		if !res.ok or !res.value
			return false
		end
		
		DAPINODE n = DAPI.getNodeById(prgCtx.DSession().fSession, node.DataID)
		if isError(n)
			prgCtx.DSession().checkError(n)
			return false
		end
		
		.fDocumentName = n.pName
		
		if isUndefined(.fDocumentName)
			.fCurrentRevision = 'unknown'
		end
		
		return true
	end
	
	override function string URL( \
			record	args, \										//	RequestHandler.fArgs.
			dynamic	node, \										//	WebNodes view row.
			string	nextURL = Undefined )						//	URL to redirect to.
		
		string	pathInfo = ._PathInfo( args, node )			//	The URL's path info.
		string	queryString = ._QueryString( args, node )	//	The URL's query string.
		string	url = args.SCRIPT_NAME
		
		// Do not use nexURL in an error state, let it recalculate below	
		if IsError(nextURL) 
			nextURL = Undefined
		end
		
		// Include path info?
		if IsDefined(pathInfo)
			url += "/" + pathInfo
		end
		
		// Include query string?
		if IsDefined(queryString)
			
			url += "?" + queryString
			
			// If the viewType is present and valid, include it
			if IsFeature(args, "viewType") && IsDefined(args.viewType) && $WebNode.WebNodeUtils.CheckViewType(args.viewType)
				
				url += Str.Format("&viewType=%1", args.viewType)
			end
			
			// Include next URL?
			if (.fIncludeNextURL)
				
				url += "&nexturl=" + Web.Escape( IsDefined( nextURL ) ? nextURL : ._NextURL( args ) )
			end
			
		// Include next URL?
		elseif (.fIncludeNextURL)
			
			url += "?nexturl=" + Web.Escape( IsDefined( nextURL ) ? nextURL : ._NextURL( args ) )
		end
		
		// url
		if isDefined(.fDocumentName)
			return str.format('javascript:openSupersedDlg(%1, "%2")', node.DataID, .fDocumentName)
		else
			return url
		end
	end
	
	override function String _QueryString(\
			Record		args, \
			Dynamic		node )
			
		string queryString = Str.Format(.fQueryString, .fDocumentName) 
		return queryString
	end
	
end

