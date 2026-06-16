package DIGITALCATALOG::AdminRequestHandlers::Settings::save

public Object saveItemExtSettings inherits DIGITALCATALOG::AdminRequestHandlers::AdminRequestHandler
	override	List fPrototype =\
			{\
				{ "CatID", IntegerType, "CatID", false },
				{ "AttrID", IntegerType, "AttrID", false },
				{ "AttrType", IntegerType, "AttrType", false },
				{ "Definition", StringType, "Definition", false },
				{ "AttributeName", StringType, "AttributeName", false }
			}
	override function Dynamic Execute( \
		Dynamic		ctxIn, \
		Dynamic		ctxOut, \
		Record		r )
		
		Object		prgCtx	 = .PrgSession()
		
		boolean isAdmin = $LLIAPI.FactoryUtil.IsCreatable( prgCtx, $WebAdmin.WebAdminPrivilege.fID )
		if( !isAdmin )
			return .err( ctxOut, "Sorry, you don't have permissions for this request." )
		end
		
		string sqlStr = "merge [KPO_DDCatalog_LLAttrDefExtension] as target " + \
			"USING ( select %1 as CatID, %2 as AttrID ) as source " + \
			" ON ( target.CatID = source.CatID and target.AttrID = source.AttrID ) " + \
			" WHEN MATCHED THEN UPDATE SET target.[AttrType]=%3 " + \
			"						,target.[Def]=N'%4'"+ \
			"						,target.[AttrName]=N'%5'"+ \
			" WHEN NOT MATCHED THEN INSERT " + \
			" ( [CatID], [AttrType], [Def], [AttrName] ) " + \
			" VALUES ( %1, %3, N'%4', N'%5' );"
		
		sqlStr = str.format( sqlStr, r.CatID, r.AttrID, r.AttrType, Str.ReplaceAll( r.Definition, "'", "''"),  Str.ReplaceAll( r.AttributeName, "'", "''") )
		assoc res = $SSCOMMON.Utils.execSQL( prgCtx, this, sqlStr, true )
		if( !res.ok )
			return .err( ctxOut, str.format( "RH::saveItemExtSettings[ Perform SQL ] SQL: ( %1 ) Error: ( %2 )", sqlStr, res.errMsg ) )
		end
		return .ok( ctxOut )
	end
end
