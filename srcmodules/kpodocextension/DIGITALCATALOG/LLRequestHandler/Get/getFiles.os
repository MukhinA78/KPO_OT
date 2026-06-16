package DIGITALCATALOG::LLRequestHandler::Get

public Object getFiles inherits DIGITALCATALOG::LLRequestHandler::LLRequestHandler
	override	Boolean	fEnabled = true
	override	List fPrototype =\
			{\
				{ "parentID", IntegerType, "parentID", false }
			}
	override function Dynamic Execute(\
			Dynamic		ctxIn,\
			Dynamic		ctxOut,\
			Record		r )
		
		object		prgCtx = .PrgSession()
		dynamic		cs = $DIGITALCATALOG.DCUtils.getCommonSettings( prgCtx )
		if( !isFeature( cs, "SupportingMaterialsFolderName") || isUndefined( cs.SupportingMaterialsFolderName ) )
			return .err( ctxOut, "RH::getFiles[ getCommonSettings ] Error: " + "Incorrect settings. Field 'SupportingMaterialsFolderName' not filled." )
		end
		/*
		assoc smFolder = $DIGITALCATALOG.Utils.getFolder( prgCtx, r.parentID, cs.SupportingMaterialsFolderName )
		if( !smFolder.ok )
			return .err( ctxOut, "Error getting supporting materials folder." )
		end
		*/
		integer parentID = r.parentID//smFolder.data.pID
		
		string strSql = "select DataID, SubType, Name, null Img from DTree where ParentID = %1 and SubType in( 144, 0 )"
		strSql = str.format( strSql, parentID )
		assoc res = $SSCOMMON.Utils.execSQL( prgCtx, this, strSql, true )
		if( res.ok && length( res.data ) > 0 )
			dynamic rec 
			for rec in res.data
				dynamic node = DAPI.GetNodeByID(prgCtx.DapiSess(), DAPI.BY_DATAID, rec.DataID )
				dynamic webNode = $WebNode.WebNodes.GetItem( node.pSubType )
				record nodeRec =  $WebNode.webNodeUtils.NodeToWebNode( node )
				dynamic imgStr = webNode.IMG( nodeRec )
				rec.Img = imgStr
			end
		elseif( !res.ok )
			
			return .err( ctxOut, str.format( "RH::getFiles[ run SQL ] SQL:( %1 ) Error: ( %2 )", strSql, "Incorrect settings. Field 'SupportingMaterialsFolderName' not filled." ) )
		end
		
		return .ok( ctxOut, res.data )
	end
end