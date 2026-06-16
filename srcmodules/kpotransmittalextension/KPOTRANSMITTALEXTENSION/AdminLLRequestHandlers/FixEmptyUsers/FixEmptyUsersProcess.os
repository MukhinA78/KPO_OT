package KPOTRANSMITTALEXTENSION::AdminLLRequestHandlers::FixEmptyUsers

public object FixEmptyUsersProcess inherits KPOTRANSMITTALEXTENSION::AdminLLRequestHandler
	
	override function Dynamic Execute(Dynamic ctxIn, Dynamic ctxOut, Record r)
		
		$KPOTRANSMITTALEXTENSION.Utils.fixEmptyUsers()
		return $SSCOMMON.Utils.sendJSON(ctxOut, this, Web.ToJSON(Assoc{"ok": true}))
	end
end
