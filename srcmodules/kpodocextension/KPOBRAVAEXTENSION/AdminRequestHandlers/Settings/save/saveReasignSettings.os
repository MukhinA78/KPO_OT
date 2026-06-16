package KPOBRAVAEXTENSION::AdminRequestHandlers::Settings::save

public Object saveReasignSettings inherits KPOBRAVAEXTENSION::AdminRequestHandlers::AdminRequestHandler
	
	override function Dynamic Execute( \
		Dynamic		ctxIn, \
		Dynamic		ctxOut, \
		Record		r )
		
		Object		prgCtx	 = .PrgSession()
		
		
		Dynamic		dataForSave	=	Web.FromJSON( r.data )
		if(	dataForSave )
			CAPI.IniPut( prgCtx.fDbConnect.fLogin, 'KPOBRAVAEXTENSION', 'ReasignSettings', dataForSave )
			dynamic u
			string sqlStr
			for u in dataForSave.usersInfo
				sqlStr = str.format( "update [KPO_BravaExt_UseHistory] set [NoDeleted]=%2 where [UserID]=%1",
					u.id, ( u.notDeleted ) ? 1 : 0 )
				$SSCOMMON.Utils.execSQL( prgCtx, this, sqlStr )
			end
			return .ok( ctxOut)
		else
			return .err( ctxOut, "RH::saveReasignSettings[ IniPut ] Error: " + 'Incorrect data saving.' )
		end
	end
end
