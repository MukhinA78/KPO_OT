package PAWDATTRIBUTES::AdminLLRequestHandler::mapping

public object saveDataAttrMapRow inherits PAWDATTRIBUTES::AdminLLRequestHandler::PAWDAttributesAdminLLRequestHandler
	override function Dynamic Execute( \
		Dynamic		ctxIn, \
		Dynamic		ctxOut, \
		Record		r )
		
		Object		prgCtx	 = .PrgSession()
		Dynamic		attr, savedData = Web.FromJSON( r.data )
		Assoc		ret = Assoc{ "ok" : true }
		RecArray	savedDBData = RecArray.Create( {"ClassID", "AttrID", "CatID", "ObjAttrID", "ObjCatID"} )
		Integer		classid	= savedData.classification
		String		delsql = "delete from [PAWDAttributesSAPAttrMapping] where [ClassID] = " + Str.String( savedData.classification )
		String		sqlStr = "insert into [PAWDAttributesSAPAttrMapping] ( [ClassID], [AttrID], [CatID], [ObjAttrID], [ObjCatID] ) values( :A1, :A2, :A3, :A4, :A5 )"
		if( IsNotError( savedData ) && savedData )
			if( Length( savedData.attrs ) > 0 )
				for attr in savedData.attrs
					RecArray.AddRecord( savedDBData, { classid, attr.attrId, attr.categoryId, attr.objAttrId, attr.objCategoryId } )
				end
				ret = $SSCOMMON.Utils.execSQL( prgCtx, this, delsql, true )
				if( ret.ok )
					ret = $SSCOMMON.Utils.execSQLN( prgCtx, this, sqlStr, savedDBData, true )
				end
			else
				ret = Assoc{"ok":false, "errMsg": [PAWDATTRIBUTES_HTML_LABEL.AttrsSetIsEmptyXLATEMsg]}
			end
		else
			ret = Assoc{"ok":false, "errMsg": [PAWDATTRIBUTES_HTML_LABEL.IncorrectInputDataXLATEMsg]}
		end
		return $SSCOMMON.Utils.sendJSON( ctxOut, this, $SSCOMMON.Utils.toJSON( ret ) )
	end
end
