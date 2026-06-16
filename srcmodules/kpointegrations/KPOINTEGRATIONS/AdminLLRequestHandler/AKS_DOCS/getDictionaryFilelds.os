package KPOINTEGRATIONS::AdminLLRequestHandler::AKS_DOCS

public object getDictionaryFilelds inherits KPOINTEGRATIONS::AdminLLRequestHandler::AdminLLRequestHandler
	override	List	fPrototype = { { 'CatID', 2, 'CatID', FALSE },
									   { 'AttrID', 2, 'AttrID', FALSE } }
	override function Dynamic Execute( \
		Dynamic		ctxIn, \
		Dynamic		ctxOut, \
		Record		r )
		
		Object		prgCtx	 = $sscommon.Utils.GetAdminPrgCtx()
		
		boolean		attrIsFind = false
  		Assoc AttrDef, AttrData = $LLIAPI.AttrUtil.AttrDefGet( prgCtx, r.CatID )
  		Dynamic item
  		if ( AttrData.OK )
			AttrDef = AttrData.Definition
			for item in AttrDef.Children
				if( item.ID == r.AttrID )
					attrIsFind = true
					break 
				end
			end
  		else
  			return Assoc{"ok":false, "errMsg": "Getting definition of category (" + str.string( r.CatID ) + ") error."}
  		end
  		if( !attrIsFind )
  			return Assoc{"ok":false, "errMsg": "Specified attribute (" + str.string( r.AttrID ) + ") was not find in categoty (" + str.string( r.CatID ) + ") error."}
  		end
  		
  		if( item.Type != 600 )
  			return Assoc{"ok":false, "errMsg": "Specified attribute (" + str.string( r.AttrID ) + ") for categoty (" + str.string( r.CatID ) + ") has invalid type."}
  		end
  		
  		integer	DictID = item.DictionaryID 
  		string	dTableName = item.DictionaryTableName
  		if( !DictID || Length(dTableName) == 0 )
  			return Assoc{"ok":false, "errMsg": "Specified attribute (" + str.string( r.AttrID ) + ") categoty (" + str.string( r.CatID ) + ") has not full settings."}
  		end
  		
  		Assoc ret = $KPODICTIONARIES.Utils.GetDictionaryFields( prgCtx, DictID )	
		return $SSCOMMON.Utils.sendJSON( ctxOut, this, Web.ToJSON( ret ) )  
	end
end
