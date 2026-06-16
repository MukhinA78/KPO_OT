package KPOINTEGRATIONS::NodeCallbacks::Signing

public Object Signing inherits KPOINTEGRATIONS::NodeCallbacks
	override 	Boolean fEnabled = true
	override	List fApplTypes = {144}
	override function Assoc CBDeleteInfo(\
		dapinode	node,\
		dynamic		deleteInfo,\
		dynamic		context = undefined )
		
		object		prgCtx = $sscommon.Utils.GetAdminPrgCtx()
		dapisession	dSession = prgCtx.DapiSess()
		dynamic		settings = CAPI.IniGet( prgCtx.fDbConnect.fLogin, 'KPOINTEGRATIONS', 'EDSSettings' )
		if IsUndefined( settings ) or IsError( settings )
			return assoc{"ok":true,"status":DAPI.OK, "errMsg":"", "apiError":""}
		end
		assoc proceedData = .proceed( prgCtx, node, settings )
		if( !proceedData.ok || length( proceedData.data ) <= 0 ) 
			return assoc{"ok":true,"status":DAPI.OK, "errMsg":"", "apiError":""}
		end
		
		Dynamic res
		record		xrefData
		dapinode	xNode,	xPNode
		object llnode = $LLIAPI.LLNodeSubsystem.GetItem( 144 )
		object llfolder = $LLIAPI.LLNodeSubsystem.GetItem( 0 )
		
		RecArray	historyData = RecArray.Create( {"DeletedNodeID", "DeletedNodeName", "LinkedNodeID", "LinkedNodeName", "AttachFolderID", "AttachFolderName", "Comment" } )
		for xrefData in proceedData.data
			xNode = DAPI.GetNodeByID( dSession, DAPI.BY_DATAID, xrefData.xDataID )
			if ( IsError( xNode ) )
				return assoc{"ok":true,"status":DAPI.OK, "errMsg":"", "apiError":""}
			end
			
			xPNode= DAPI.GetNodeByID( dSession, DAPI.BY_DATAID, xNode.pParentID )
			if ( IsError( xPNode ) )
				return assoc{"ok":true,"status":DAPI.OK, "errMsg":"", "apiError":""}
			end
						
			RecArray.AddRecord( historyData, { node.pID, node.pName, xNode.pID, xNode.pName, xPNode.pID, xPNode.pName, xrefData.DocXRefComment } )
			res = $KPOINTEGRATIONS.SignUtils.delXRef( deleteInfo.DapiCtx.fPrgCtx, node.pID, xNode.pID )
			
			if( res.ok )
				llnode.NodeDelete( xNode )
			end
		end
		
		string getChild = "select DataID from DTree where ParentID = %1"
		getChild = str.format( getChild, xPNode.pID )
		res = $SSCOMMON.Utils.execSQL( prgCtx, this, getChild )
		
		if( res.ok && length( res.data ) == 0 )
			llfolder.NodeDelete( xPNode )
		end
		
		if( Length( historyData ) > 0 )
			String sqlIns = "insert into [KPO_SignDelete_History] ( [DeletedNodeID], [DeletedNodeName], [LinkedNodeID], [LinkedNodeName], [AttachFolderID], [AttachFolderName], [Comment] ) values ( :A1, :A2, :A3, :A4, :A5, :A6, :A7 )";
			$SSCOMMON.Utils.execSQLN( prgCtx, this, sqlIns, historyData, true );
		end
		
		return assoc{"ok":true,"status":DAPI.OK, "errMsg":"", "apiError":""}
	end
	
	function assoc proceed( object prgCtx, dapinode node, dynamic settings )
		string sqlStr = "select * from RM_DocXRef " + \
			"where DataID = %1 and DocXRefTyp=N'SIGN_ORIGINAL' " + \
			"and XDataID in ( select DataID from DTreeAncestors where AncestorID = %2 )"
		sqlStr = str.format( sqlStr, node.pID, settings.rootfolder_ID )
		return $SSCOMMON.Utils.execSQL( prgCtx, this, sqlStr )
	end



	override function Assoc CBRestorePost(\
		Object			dapiCtx,\
		DAPINODE		node,\
		Assoc			restoreInfo,\
		Dynamic			context )

		Object		prgCtx	= $sscommon.utils.GetAdminPrgCtx()//PrgSession()
		Dynamic		settings, linkedNode,  item
		Assoc		res, ret = Assoc{"ok":true,"errMsg":""}
		String		summError = "",
					sqlGetResoreData = "select * from [KPO_SignDelete_History] where DeletedNodeID = " + Str.String( node.pID )
		res	=		$SSCOMMON.Utils.execSQL( prgCtx, this, sqlGetResoreData )
		
		if!( res.ok && Length( res.data ) > 0 )
			// true - this node don`t have signatures
			return assoc{"ok":true,"errMsg":"No finding objects for restore."}
		end
		
		settings = CAPI.IniGet( prgCtx.fDbConnect.fLogin, 'KPOINTEGRATIONS', 'EDSSettings' )
		if( isError( settings ) )
			return assoc{"ok":false,"errMsg":"Module KPOINTEGRATIONS isn't configured."}
		end
		
		dynamic names, llnode = $LLIApi.LLNodeSubsystem.GetItem( 0 )
		integer id = res.data[1].AttachFolderID
		dapinode _node = DAPI.GetRecycledNodeByID( prgCtx.DapiSess(), DAPI.BY_DATAID, id )
		if( isError( _node ) )
			return assoc{"ok":false,"errMsg":"Error getting recycled node."}
		end
		assoc rNamesData = $LLIAPI.DeletedItemsUtils.GetRestoreNames( prgCtx, _node )
		if ( rNamesData.ok == true )
			names = rNamesData.multiLingualNames
		else
			return assoc{"ok":false,"errMsg":"Error getting restored node names."}
		end
		
		assoc _res = llnode.NodeRestore( _node, undefined, undefined, names )
		
		if( !_res.ok )
			return _res
		end
		// restore files
		llnode = $LLIApi.LLNodeSubsystem.GetItem( 144 )
		for item in res.data
			
			id = item.LinkedNodeID 
			_node = DAPI.GetRecycledNodeByID( prgCtx.DapiSess(), DAPI.BY_DATAID, id )
			if( IsError( node ) )
				continue
			end
			rNamesData = $LLIAPI.DeletedItemsUtils.GetRestoreNames( prgCtx, _node )
			if ( rNamesData.ok == true )
				names = rNamesData.multiLingualNames
			else
				return assoc{"ok":false,"errMsg":"Error getting restored node names."}
			end
			_res = llnode.NodeRestore( _node, undefined, undefined, names )
		end
		
		Dynamic tmp
		for item in res.data
			
			linkedNode = DAPI.GetNodeByID( prgCtx.DapiSess(), item.LinkedNodeID )
			if( IsError( linkedNode ) )
				continue
			end
			// Restore XRef
			tmp = $KPOINTEGRATIONS.SignUtils.CreateXReference( prgCtx, node.pID, linkedNode.pID, "SIGN_ORIGINAL", item.Comment )
			if( !tmp.ok )
				summError += " </br> " +  tmp.errMsg
			else
				// clear history data
				String sqlDelHistory = "delete from [KPO_SignDelete_History] where abs( LinkedNodeID ) = abs( " + Str.String( linkedNode.pID ) + ")"
				res	= 	$SSCOMMON.Utils.execSQL( prgCtx, this, sqlDelHistory, true )
				if( !res.ok )
					summError += " </br> " + res.errMsg
				end
			end
		end
		
		if( summError != "" )
			ret = Assoc{"ok":false,"errMsg":summError}
		end

		return ret

	end

	override function Assoc CBPurgePre(\
		DAPINODE		node,\
		Dynamic			deleteInfo		= UNDEFINED,\
		Dynamic			context			= UNDEFINED )

		Assoc   rtnVal
		String  errMsg
		Dynamic apiError

		Integer status = DAPI.OK
		Boolean ok = TRUE

		Object		prgCtx	= $sscommon.utils.GetAdminPrgCtx()//PrgSession()
		// clear history data
		String sqlDelHistory = "delete from [KPO_SignDelete_History] where abs( DeletedNodeID ) = abs( " + Str.String( node.pID ) + ")"
		$SSCOMMON.Utils.execSQL( prgCtx, this, sqlDelHistory, true )

		rtnVal.OK = ok
		rtnVal.ErrMsg = errMsg
		rtnVal.ApiError = apiError
		rtnVal.Status = status

		return rtnVal

	end

end
