package KPOPOSTPREAWARD::WebNoneCmds

public Object OpenPostAwardFeddBacksFolder inherits KPOPOSTPREAWARD::WebNoneCmds::WebNoneCmds

	override	Boolean	fEnabled = true
	override	String	fName = "Open PostAward FeedBack Folder"
	override	Integer	fMenuSectionID = 1
	override	String	fQueryString = 'func=ll&objId=%1&objAction=browse&viewType=1'
	override	Boolean	fIncludeNextURL = true
	
	override function List _Nodetypes()
		
		return	{ 848 }
	end
	
	override function Boolean _SubclassIsEnabled(\
			Object	prgCtx,\
			Dynamic	node,\
			Dynamic	parent = Undefined )
			
		dynamic	cs = $KPOPostPreAward.Utils.getCommonSettings( prgCtx )
		
		if( !isDefined( cs ) || isError( cs ) )
			return false
		end
		
		if( !isDefined( node ) || !isDefined( node.DataID ) )
			return false
		end
		dapinode dNode = DAPI.GetNodeByID(prgCtx.DapiSess(), DAPI.BY_DATAID, node.DataID )
		if( isError( dNode ) )
			return false
		end
		return .availabilityDocCheck( prgCtx, dNode, cs )
	end
	
	function boolean availabilityDocCheck( object prgCtx, dapinode node, assoc settings )
		
		if IsError( settings ) || IsUnDefined( settings )
			return false
		end
		assoc nodeClssifications = $Doctemplates.Util.GetClassifications( prgCtx, node, true )
		if ( !nodeClssifications.ok )
			return false
		end
		dynamic cl, scl
		integer i
		for( i = 1; i <= length( settings.nInhClassifications ); i +=1 )
			scl = settings.nInhClassifications[ i ].ClassID
			for cl in nodeClssifications.data
				if ( cl.pID == scl )
					
					return true
				end
			end
		end
		
		return false
	end
	
	override function String _QueryString(\
			Record		args,\
			Dynamic		node )
		
		String		queryString
		dynamic		cs = $KPOPostPreAward.Utils.getCommonSettings( args.prgCtx )
		
		queryString = Str.Format( .fQueryString, cs.feedBackRootFolderID )
		
		return queryString
	end
end