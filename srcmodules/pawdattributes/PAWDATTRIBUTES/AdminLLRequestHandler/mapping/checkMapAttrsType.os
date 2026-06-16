package PAWDATTRIBUTES::AdminLLRequestHandler::mapping

public object checkMapAttrsType inherits PAWDATTRIBUTES::AdminLLRequestHandler::PAWDAttributesAdminLLRequestHandler
	override	List	fPrototype = { 
		{ 'objAttrId', IntegerType, 'objAttrId', FALSE },
		{ 'objCategoryId', IntegerType, 'objCategoryId', FALSE },
		{ 'attrId', IntegerType, 'attrId', FALSE },
		{ 'categoryId', IntegerType, 'categoryId', FALSE } 
	}
	override function Dynamic Execute( \
		Dynamic		ctxIn, \
		Dynamic		ctxOut, \
		Record		r )
		
		Object		prgCtx	 = .PrgSession()
		Assoc		ret = Assoc{"ok":true, "errMsg":""}
		Assoc		attrs, objattrs
		Dynamic		attr, objattr
		if( r.categoryId &&  r.objCategoryId && r.categoryId > 0 &&  r.objCategoryId > 0 )
			attrs = $SSCOMMON.Utils.GetAttrsOfCategory( prgCtx,  r.categoryId )
			objattrs = $SSCOMMON.Utils.GetAttrsOfCategory( prgCtx,  r.objCategoryId )
			if( attrs.OK && objattrs.OK )
				for attr in attrs.value
					for objattr in objattrs.value
						if( attr.ID == r.attrId && objattr.ID == r.objAttrId )
							if( attr.Type != objattr.Type )
								ret = Assoc{ "ok":false, "errMsg":[PAWDATTRIBUTES_HTML_LABEL.NotSelectDifferentType] }
							end
							break
						end
					end
				end
			end
		end
		return $SSCOMMON.Utils.sendJSON( ctxOut, this, $SSCOMMON.Utils.toJSON( ret ) )
	end
end
