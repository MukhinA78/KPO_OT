package PAWDATTRIBUTES::AdminLLRequestHandler::mapping

public object getDataAttrMapRow inherits PAWDATTRIBUTES::AdminLLRequestHandler::PAWDAttributesAdminLLRequestHandler
	override	List	fPrototype = { { 'currentPage', 2, 'currentPage', FALSE } }
	override function Dynamic Execute( \
		Dynamic		ctxIn, \
		Dynamic		ctxOut, \
		Record		r )
		
		Object		prgCtx	= .PrgSession()
		Assoc		ret
		Integer		currentPage = 1, countRecordOnPage = 4
		if( IsFeature( r, 'currentPage' ) && IsDefined( r.currentPage ) )
			currentPage = r.currentPage
		else
			currentPage = 1
		end
		
		Integer		startRow = 1, endRow = countRecordOnPage
		
		startRow = ( currentPage - 1) * countRecordOnPage + 1
		endRow = startRow + countRecordOnPage - 1
		
		String		sqlStr = "with AllRecords as "
					sqlStr += "( " 
					sqlStr += "select DENSE_RANK() OVER ( ORDER BY ClassID ) AS GroupID, * from [PAWDAttributesSAPAttrMapping]"
					sqlStr += ") "		
					sqlStr += "select * from AllRecords as t  "
					sqlStr += "where GroupID BETWEEN " + Str.String( startRow )+ " AND " + Str.String( endRow )+ " "
					sqlStr += "order by t.GroupID asc "
		ret = $SSCOMMON.Utils.execSQL( prgCtx, this, sqlStr, true )
		return $SSCOMMON.Utils.sendJSON( ctxOut, this, $SSCOMMON.Utils.toJSON( ret ) )
	end
end
