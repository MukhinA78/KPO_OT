package DIGITALCATALOG::LLRequestHandler::Settings::save

public Object dcSaveSettings inherits DIGITALCATALOG::LLRequestHandler::LLRequestHandler
	
	override	List fPrototype =\
		{\
			{ "nodeID", IntegerType, "nodeID", true }, \
			{ "dataObj", StringTYpe, "dataObj", true }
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
		
		string	sqlStr = "merge [KPO_DDCatalog_Settings] as target " + \
			"using ( select %1 as NodeID ) as source " + \
			" on (target.NodeID = source.NodeID ) " + \
			" when matched then update set " + \
			"						target.[NodeID]=source.[NodeID] " + \
			"						,target.[Settings]=N'%2' " + \
			" when not matched then insert " + \
			" ( [NodeID], [Settings] ) values ( %1, N'%2');" 
		
		string data = Web.DecodeForURL( r.dataObj );
		sqlStr = str.format( sqlStr, r.nodeID, data )
		assoc res = $SSCOMMON.Utils.execSQL( prgCtx, this, sqlStr, true )
		if( !res.ok )
			return .err( ctxOut, "RH::dcSaveSettings[ Perform SQL ] Error: " + res.errMsg )
		end
		return .ok( ctxOut )
	end
end
