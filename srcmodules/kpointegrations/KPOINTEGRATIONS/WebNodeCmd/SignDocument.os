package KPOINTEGRATIONS::WebNodeCmd

public Object SignDocument inherits KPOINTEGRATIONS::WebNodeCmd::WebNodeCmd
	override	Boolean	fEnabled = TRUE
	override	Dynamic	fName = "Sign Document"
	override	Integer	fMenuSectionID = 2
	override	String	fQueryString = 'func=kpointegrations.SignDocument&nodeID=%1'
	override	Boolean	fIncludeNextURL = TRUE
	
	override function List _Nodetypes()
	
		return	{ 144 }
	end
	
	override function String _QueryString(\
		Record		args, \
		Dynamic		node )
		
		String		queryString
		
		queryString = Str.Format( .fQueryString, node.dataID )
		
		return queryString
	end
	
	override function Boolean _SubclassIsEnabled(\
		Object	prgCtx,\				//	Program session.
		Dynamic	node,\					//	WebNodes view row.
		Dynamic	parent = Undefined )	//	WebNodes view row.
		
		if( !isDefined( node ) || !isDefined( node.DataID ) )
			return false
		end
		dapinode dNode = DAPI.GetNodeByID(prgCtx.DapiSess(), DAPI.BY_DATAID, node.DataID )
		if( isError( dNode ) )
			return false
		end
		dynamic  settings = CAPI.IniGet( prgCtx.fDbConnect.fLogin, 'KPOINTEGRATIONS', 'EDSSettings' )
		
		if IsUndefined( settings ) or IsError( settings )
			return false
		end
		
		if !((IsFeature(settings, 'SingingAvailability' ) && IsDefined( settings.SingingAvailability )))
			return false
		end
		
		assoc nodeClssifications = $Doctemplates.Util.GetClassifications( prgCtx, dNode, true )
		if ( !nodeClssifications.ok )
			return false
		end
		
		Dynamic	cl
		for cl in nodeClssifications.data
			if ( cl.pID in { settings.SingingAvailability } )
				return true
			end
		end
		return false
	end
end
