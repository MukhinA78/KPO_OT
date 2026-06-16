package DIGITALCATALOG::AdminRequestHandlers::Settings::save

public Object saveExtSettings inherits DIGITALCATALOG::AdminRequestHandlers::AdminRequestHandler
	
	override function Dynamic Execute( \
		Dynamic		ctxIn, \
		Dynamic		ctxOut, \
		Record		r )
		
		Object		prgCtx	 = .PrgSession()
		
		boolean isAdmin = $LLIAPI.FactoryUtil.IsCreatable( prgCtx, $WebAdmin.WebAdminPrivilege.fID )
		if( !isAdmin )
			return .err( ctxOut, "Sorry, you don't have permissions for this request." )
		end
		Dynamic		dataForSave	=	Web.FromJSON( r.data )
		CAPICONNECT	con = prgCtx.fDbConnect.fConnection
		if(	dataForSave )
			integer i
			CAPI.StartTransaction( con )
			for( i = 1; i <= length( dataForSave ); i+=1 )
				string defValue = Web.ToJSON( dataForSave[ i ].values )
				
				dynamic CategoryID = ( dataForSave[i].CategoryID ) ? dataForSave[i].CategoryID : 'null'
				dynamic AttributeID = ( dataForSave[i].AttributeID ) ? dataForSave[i].AttributeID : 'null'
				dynamic AttributeType = ( dataForSave[i].AttributeType ) ? dataForSave[i].AttributeType : 'null'
				String AttrDefinition  = ( dataForSave[i].Definition ) ? Web.ToJSON( dataForSave[i].Definition ) : ''
				
				string sqlDefValStr = "merge [KPO_DDCatalog_LLAttrDataExtension] as target " + \
					"USING ( select %1 as CatID, %2 as AttrID, NULL as NodeID ) as source " + \
					" ON ( target.CatID = source.CatID and target.AttrID = source.AttrID and target.NodeID IS NULL and source.NodeID IS NULL ) " + \
					" WHEN MATCHED THEN UPDATE SET target.[AttrType]=%3 " + \
					"						,target.[Value]=N'%4'"+ \
					" WHEN NOT MATCHED THEN INSERT " + \
					" ( [CatID], [AttrID], [AttrType], [Value] ) " + \
					" VALUES ( %1, %2, %3, N'%4' );"
					
				string sqlStr = "merge [KPO_DDCatalog_LLAttrDefExtension] as target " + \
					"USING ( select %1 as CatID, %2 as AttrID ) as source " + \
					" ON ( target.AttrID = source.AttrID ) " + \
					" WHEN MATCHED THEN UPDATE SET target.[AttrType]=%3 " + \
					"						,target.[Def]=N'%4'"+ \
					" WHEN NOT MATCHED THEN INSERT " + \
					" ( [CatID], [AttrType], [Def] ) " + \
					" VALUES ( %1, %3, N'%4' );"
				
				sqlDefValStr = str.format( sqlDefValStr, CategoryID, AttributeID, AttributeType, defValue )
				sqlStr = str.format( sqlStr, CategoryID, AttributeID, AttributeType, AttrDefinition )
				assoc res
				
				res = $SSCOMMON.Utils.execSQL( prgCtx, this, sqlStr, true )
				if( !res.ok )
					CAPI.EndTransaction( con, CAPI.rollback )
					return .err( ctxOut, str.format( "RH::saveExtSettings[ Perform SQL ] SQL: ( %1 ) Error: ( %2 )", sqlStr, res.errMsg ) )
				end
				
				if( AttributeID != 'null' )
					res = $SSCOMMON.Utils.execSQL( prgCtx, this, sqlDefValStr, true )
					if( !res.ok )
						CAPI.EndTransaction( con, CAPI.rollback )
						return .err( ctxOut, str.format( "RH::saveExtSettings[ Perform SQL ] SQL: ( %1 ) Error: ( %2 )", sqlDefValStr, res.errMsg ) )
					end
				end
				
			end
			CAPI.EndTransaction( con, CAPI.COMMIT )
			return .ok( ctxOut)
		else
			return .err( ctxOut, "RH::saveExtSettings[ Data Validation ] Error: " + "Incorrect data for save." )
		end
	end
end
