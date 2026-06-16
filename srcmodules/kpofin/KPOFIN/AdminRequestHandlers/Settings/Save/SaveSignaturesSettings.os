package KPOFIN::AdminRequestHandlers::Settings::Save

public object SaveSignaturesSettings inherits KPOFIN::AdminRequestHandlers::AdminRequestHandler
	override	Boolean		fEnabled = true
	override function Dynamic Execute( \
		Dynamic		ctxIn, \
		Dynamic		ctxOut, \
		Record		r )
		
		Object		prgCtx	 = .PrgSession()
		
		Dynamic		dataForSave	=	Web.FromJSON( r.data )
		Assoc		res = Assoc{"ok": true, "errMsg":""}
		
		if(	dataForSave )
			dynamic d
			string sqlStr= "insert into [KPO_FIN_Signatures] ( UserID,	UserName,	SignatureImg ) values ( %1, N'%2', N'%3' )",
				sqlDelStr = "delete from [KPO_FIN_Signatures] where UserID=%1"
			for d in dataForSave
				string	_sqlStr = str.format( sqlStr, d.userID, d.userName, d.signatureImg ), \
						_sqlDelStr = str.format( sqlDelStr, d.userID )
				res = $SSCOMMON.Utils.execSQL( prgCtx, this, _sqlDelStr, true )
				res = $SSCOMMON.Utils.execSQL( prgCtx, this, _sqlStr, true )
			end
			res = Assoc{ 'ok':true, 'errMsg' : '' }
		else
			res = Assoc{ 'ok' : false, 'errMsg' : 'Incorrect data saving.' }
		end
		
		return $SSCOMMON.Utils.sendJSON( ctxOut, this, web.ToJSON( res ) )
	end
end