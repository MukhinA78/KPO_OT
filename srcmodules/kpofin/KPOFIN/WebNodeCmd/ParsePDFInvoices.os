package KPOFIN::WebNodeCmd

public Object ParsePDFInvoices inherits WEBNODE::WebNodeCmd
	override	Boolean	fEnabled = true
	override	String	fName = "Parse PDF Invoices"
	//override	Boolean	fDataOnlyCommand = true
	override	Integer	fMenuSectionID = 3
	override	String	fQueryString = 'func=kpofin.ParsePDFInvoices&dataID=%1&rootId=%2&testMode=true'
	override	Boolean	fIncludeNextURL = TRUE
				Assoc	fSettings
	
	override function List _Nodetypes()
	
		return	{ 144 }
	end
	
	override function Boolean _SubclassIsEnabled(\
			Object	prgCtx,\
			Dynamic	node,\
			Dynamic	parent = Undefined )
		Assoc	settings = $KPOFIN.Utils.getSettings( prgCtx )
		.fSettings = settings
		
		if( !isDefined( node ) || !isDefined( node.DataID ) )
			return false
		end
		dapinode dNode = DAPI.GetNodeByID(prgCtx.DapiSess(), DAPI.BY_DATAID, node.DataID )
		if( isError( dNode ) )
			return false
		end
		return .availabilityDocCheck( prgCtx, dNode, settings )
	end
	
	function boolean availabilityDocCheck( object prgCtx, dapinode node, assoc settings )
		
		if IsError( settings ) || IsUnDefined( settings )	
			return false
		end
		
		if !((IsFeature(settings, 'FinanceParseInvoicesClassificationID' ) && IsDefined( settings.FinanceParseInvoicesClassificationID )))
			
			return false
		end
		assoc nodeClssifications = $Doctemplates.Util.GetClassifications( prgCtx, node, true )
		if ( !nodeClssifications.ok )
			return false
		end
		
		Dynamic	cl
		for cl in nodeClssifications.data
			if ( cl.pID in {settings.FinanceParseInvoicesClassificationID} )
				return true
			end
		end
		
		
		return false
		
	end


	/*
	 * Generate the query string part of the URL for this WebNodeCmd.  If any values
	 * need to be percent-encoded, use Web.EncodeForURL in this function. See RFC 3986
	 * <URL:http://www.ietf.org/rfc/rfc3986.txt> for details about percent-encoding.
	 * 
	 * @param {Record} args		Request parameters
	 * @param {Dynamic} node		WebNodes view row
	 * 
	 * @return {String}
	 * 
	 * @protected
	 */
	override function String _QueryString(\
			Record		args,\
			Dynamic		node )

		String		queryString
		Assoc settings = .fSettings
		
		queryString = Str.Format( .fQueryString, node.DataID, settings.pdfParsingTempFolderID )
		

		return queryString

	end
end
