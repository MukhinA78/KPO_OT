package KPOFIN::AdminRequestHandlers::Settings::get

public object getSignaturesSettings inherits KPOFIN::AdminRequestHandlers::AdminRequestHandler
	override	Boolean	fEnabled = true
	override function Dynamic Execute( \
		Dynamic		ctxIn, \
		Dynamic		ctxOut, \
		Record		r )
		
		Object		prgCtx	= .PrgSession()
		
		string sqlStr= "select s.UserID, s.UserName, s.SignatureImg, k.Deleted as UserDeleted from KPO_FIN_Signatures s left join KUAF k on k.ID = s.UserID"
		assoc res = $SSCOMMON.Utils.execSQL( prgCtx, this, sqlStr, true )
		return $SSCOMMON.Utils.sendJSON( ctxOut, this, web.ToJSON( res ) )
	end
end