package KPOPOSTPREAWARD::LLRequestHandler::get

public Object getReportsHistoryData inherits KPOPOSTPREAWARD::LLRequestHandler::LLRequestHandler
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
		string strSql = "select  dv.FileName, dv.VersionID, dv.Version, h.UserID, " + \
						"h.NodeID,  ( isNull(ku.LastName,'') + ' ' + isNull(ku.FirstName,'') + ' (' + isNull(ku.Name,'') +')' ) UserName," + \
						"STRING_AGG(CONCAT(h.FPAL, ' : ', h.FPAL_Description), ', ') FPALS, max(h.CreateDate) CreateDate from KPO_PPA_ReportsHistory h " + \
						"left join DVersData dv on dv.DocID = NodeID and dv.Version = h.VersionNum and isnull(dv.VerType,'') != 'otthumb' " + \
						"left join KUAF ku on ku.ID = h.UserID " + \
						"where h.NodeID = ( select DataID from DTree where ParentID=%1 and SubType=144 and Deleted=0 and Name=N'report.pdf' ) " + \
						"group by dv.FileName, dv.VersionID, dv.Version, h.UserID, ku.LastName, ku.FirstName, ku.Name, h.NodeID, h.VersionNum"
		
		strSql = str.format( strSql, r.parentID )
		assoc res = $SSCOMMON.Utils.execSQL( prgCtx, this, strSql )
		if( res.ok && length( res.data ) > 0 )
			dynamic rec 
			RecArray.AddField(res.data, "Img")
			for rec in res.data
				dynamic node = DAPI.GetNodeByID(prgCtx.DapiSess(), DAPI.BY_DATAID, rec.NodeID )
				dynamic webNode = $WebNode.WebNodes.GetItem( node.pSubType )
				record nodeRec =  $WebNode.webNodeUtils.NodeToWebNode( node )
				dynamic imgStr = webNode.IMG( nodeRec )
				rec.Img = imgStr
				rec.CreateDate = Date.DateToString( rec.CreateDate,"%d-%m-%Y %H:%M:%S" )
			end
		end
		//--https://tstdoc04.kio.kz/otcs/cs.exe?func=ll&objId=9359736&objAction=download&vernum=4
		return .ok( ctxOut, res.data )
	end
end