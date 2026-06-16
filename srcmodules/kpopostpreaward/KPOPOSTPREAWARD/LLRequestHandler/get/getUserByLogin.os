package KPOPOSTPREAWARD::LLRequestHandler::get

public Object getUserByLogin inherits KPOPOSTPREAWARD::LLRequestHandler::LLRequestHandler
	override	Boolean	fEnabled = true
	override	List fPrototype =\
		{\
			{ "login", StringType, "Login", true } \
		}
	override function Dynamic Execute(\
			Dynamic		ctxIn,\
			Dynamic		ctxOut,\
			Record		r )
		
		Object		prgCtx = $SSCommon.Utils.getAdminPrgCtx()
		String stmt = Str.Format("select k.Name, k.ID  from KUAF k where UPPER(k.Name) = UPPER('%1') and k.Type = 0 and k.Deleted = 0", r.login )
		Assoc result = $SSCOMMON.Utils.execSQL( prgCtx, this, stmt, false)
				
		if result.ok && length(result.data) > 0
			return .ok( ctxOut, result.data[1].ID )
		else	
			return .err( ctxOut, str.format( "User with login [%1] isn't exist.", r.login ) )
		end
	end
end
