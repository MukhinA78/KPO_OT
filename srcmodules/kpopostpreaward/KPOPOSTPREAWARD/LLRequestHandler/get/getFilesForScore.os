package KPOPOSTPREAWARD::LLRequestHandler::get

public Object getFilesForScore inherits KPOPOSTPREAWARD::LLRequestHandler::LLRequestHandler
	override	Boolean	fEnabled = true
	override	List fPrototype =\
			{\
				{ "parentID", IntegerType, "parentID", false },
				{ "scoreId", IntegerType, "scoreId", false }
			}
	override function Dynamic Execute(\
			Dynamic		ctxIn,\
			Dynamic		ctxOut,\
			Record		r )
		
		object		prgCtx = .PrgSession()
		string strSql = "select DataID, Name, null Img from DTree where ParentID = ( " +\
			"select top 1 AttachID from KPO_PPA_ScoresData where NodeID = %1 and ItemID = %2 ) and SubType = 144 "
		strSql = str.format( strSql, r.parentID, r.scoreId )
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
		end
		return .ok( ctxOut, res.data )
	end
end