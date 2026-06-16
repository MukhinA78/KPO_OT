package DIGITALCATALOG::Utils

public Object ExtUtils inherits DIGITALCATALOG::DIGITALCATALOGRoot
	
	function assoc getAttrsOfExtCategory( object prgCtx, integer CatID, integer AttrID = -1 )
		string sqlStr = "select def.AttrID AttributeID, def.AttrID [ID],  def.[AttrName] DisplayName, def.AttrType AttributeType, 1 IsExtensionAttr from [KPO_DDCatalog_LLAttrDefExtension] def " + \
		"where def.CatID = %1"
		if( AttrID )
			sqlStr += " and def.AttrID != %2"
		end
		sqlStr = str.format( sqlStr, CatID, AttrID )
		assoc res = $SSCOMMON.Utils.execSQL( prgCtx, this, sqlStr, false )
		if( !res.ok )
			return .err( str.format( "DIGITALCATALOG::Utils::ExtUtils::getAttrsOfExtCategory->Error executing SQL ( %1 )", sqlStr ) )
		end
		return .ok( res.data )
	end
	
	function assoc getExtSettings( object prgCtx )
		
		string sqlStr = "select def.CatID CategoryID, def.AttrID AttributeID, def.AttrType AttributeType, def.Def Definition, vals.[Value] [values] from [KPO_DDCatalog_LLAttrDefExtension] def " + \
		"left join [KPO_DDCatalog_LLAttrDataExtension] vals on vals.[CatID] = def.[CatID] and vals.[AttrID] = def.[AttrID] and vals.[NodeID] is null"
		assoc res = $SSCOMMON.Utils.execSQL( prgCtx, this, sqlStr, false )
		if( !res.ok )
			return .err( str.format( "DIGITALCATALOG::Utils::ExtUtils::getExtSettings->Error executing SQL ( %1 )", sqlStr ) )
		end
		return .ok( res.data )
	end
	
	function assoc deleteExtDefenition( object prgCtx, integer attrID )
		string sqlStr = "delete from [KPO_DDCatalog_LLAttrDefExtension] where AttrID = %1"
		string sqlStr1 = "delete from [[KPO_DDCatalog_LLAttrDataExtension]] where AttrID = %1"
		sqlStr = str.format( sqlStr, attrID )
		assoc res = $SSCOMMON.Utils.execSQL( prgCtx, this, sqlStr, false ),
			  res1 = $SSCOMMON.Utils.execSQL( prgCtx, this, sqlStr1, false )
		if( !res.ok || !res1.ok )
			return .err( str.format( "DIGITALCATALOG::Utils::ExtUtils::deleteExtDefenition->Error executing SQL ( %1 )", sqlStr ) )
		end
		return .ok( res.data )
	end
	
	function assoc getExtDef( object prgCtx, integer catID, integer attrID )
		string sqlStr = "select [Def], [Value] [values] from [KPO_DDCatalog_LLAttrDefExtension] def " + \
			"left join [KPO_DDCatalog_LLAttrDataExtension] vals on vals.[CatID] = def.[CatID] and vals.[AttrID] = def.[AttrID] and vals.[NodeID] is null " + \
			"where def.[CatID]=%1 and def.[AttrID]=%2"
		sqlStr = str.format( sqlStr, catID, attrID )
		assoc res = $SSCOMMON.Utils.execSQL( prgCtx, this, sqlStr, false )
		if( !res.ok )
			return .err( str.format( "DIGITALCATALOG::Utils::ExtUtils::getExtDef( %1, %2 )->Error executing SQL ( %3 ). Error: %4", catID, attrID, sqlStr, res.errMsg ) )
		end
		return .ok( res.data )
	end
	
	function assoc getNodeExtDef( object prgCtx, integer catID, integer nodeID )
		
		string sqlStr = str.format( "select * from [KPO_DDCatalog_LLAttrDataExtension] where [NodeID] = %1", nodeID )
		assoc res = $SSCOMMON.Utils.execSQL( prgCtx, this, sqlStr, false )
		if( !res.ok )
			return .err( str.format( "DIGITALCATALOG::Utils::ExtUtils::getNodeExtDef( %1, %2 )->Error executing SQL ( %3 ). Error: %4", catID, nodeID, sqlStr, res.errMsg ) )
		end
		if( length( res.data ) > 0 )
			sqlStr = "select [Def] Definition, def.[CatID] CategoryID, def.[AttrID] AttributeID, def.[AttrType] AttributeType, [Value] [values] from [KPO_DDCatalog_LLAttrDefExtension] def " + \
				"left join [KPO_DDCatalog_LLAttrDataExtension] vals on vals.[CatID] = def.[CatID] and vals.[AttrID] = def.[AttrID] and vals.[NodeID] = %2 " + \
				"where def.[CatID]=%1"
		else
			sqlStr = "select [Def] Definition, def.[CatID] CategoryID, def.[AttrID] AttributeID, def.[AttrType] AttributeType, [Value] [values] from [KPO_DDCatalog_LLAttrDefExtension] def " + \
				"left join [KPO_DDCatalog_LLAttrDataExtension] vals on vals.[CatID] = def.[CatID] and vals.[AttrID] = def.[AttrID] and vals.[NodeID] is null " + \
				"where def.[CatID]=%1"
		end
		sqlStr = str.format( sqlStr, catID, nodeID )
		res = $SSCOMMON.Utils.execSQL( prgCtx, this, sqlStr, false )
		if( !res.ok )
			return .err( str.format( "DIGITALCATALOG::Utils::ExtUtils::getNodeExtDef( %1, %2 )->Error executing SQL ( %3 ). Error: %4", catID, nodeID, sqlStr, res.errMsg ) )
		end
		return .ok( res.data )
	end
end
