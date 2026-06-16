package DIGITALCATALOG::LLRequestHandler::Settings::save

public Object saveDCSettings inherits DIGITALCATALOG::LLRequestHandler::LLRequestHandler
	override	List fPrototype =\
		{\
			{ "dataForSave", StringType, "Data For Save", true } \
		}
	override function Dynamic Execute( \
		Dynamic		ctxIn, \
		Dynamic		ctxOut, \
		Record		r )
		
		Object		prgCtx	 = .PrgSession()
		
		dynamic cs = $DIGITALCATALOG.DCUtils.getCommonSettings( prgCtx )
		if!( cs && cs.MDRCompaundTemplateID )
			return .err( ctxOut, "RH::getDCSettings[ getCommonSettings ] Error: " + "Parametr 'MDRCompaundTemplateID' in Common settings was skipped. " )
		end
		
		boolean isAdmin = $LLIAPI.FactoryUtil.IsCreatable( prgCtx, $WebAdmin.WebAdminPrivilege.fID )
		if( !isAdmin )
			boolean isWHAdmin = $DIGITALCATALOG.Utils.checkUserInGroup( prgCtx, prgCtx.fUserID, cs.adminsGroupID )
			if( !isWHAdmin )
				return .err( ctxOut, "Sorry, you don't have permissions for this request." )
			end
		end
		assoc res
		string sqlRawStr, sqlStr, strDataForSave = Web.Unescape( r.dataForSave )
		dynamic item, dataForSave = Web.FromJSON( strDataForSave )
		sqlRawStr = "merge [KPO_DDCatalog_Types] as target " + \
						"USING (select %1 as TypeDataID, %2 as DisciplineDataID, %3 as DocumentDataID) as source " + \
						" ON (target.TypeDataID = source.TypeDataID and target.DisciplineDataID = source.DisciplineDataID and target.DocumentDataID = source.DocumentDataID ) " + \
						" WHEN MATCHED THEN UPDATE SET target.[TypeDataID]=source.[TypeDataID] " + \
						"						,target.[DisciplineDataID]=source.[DisciplineDataID]"+ \
						"						,target.[DocumentDataID]=source.[DocumentDataID]"+ \
						"						,target.[Rule]=N'%4' " + \
						" WHEN NOT MATCHED THEN INSERT " + \
						" ( [TypeDataID], [DisciplineDataID], [DocumentDataID], [Rule] ) " + \
						" VALUES ( %1, %2, %3, N'%4' );"
		CAPICONNECT	con = prgCtx.fDbConnect.fConnection
		CAPI.StartTransaction( con )
		for item in dataForSave
			sqlStr = str.format( sqlRawStr, item.projectType, item.discipline, item.document, "" )
			res = $SSCOMMON.Utils.execSQL( prgCtx, this, sqlStr, true )
			if( !res.ok )
				CAPI.EndTransaction( con, CAPI.rollback )
				return .err( ctxOut, "RH::saveDCSettings[ Perform SQL ] Error performing SQL : " + sqlStr )
			end
		end
		CAPI.EndTransaction( con, CAPI.COMMIT )
		return .ok( ctxOut )
	end
end
