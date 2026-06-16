package PAWDPATCHES::AdminLLRequestHandler::HideDescription

public object HideDescriprionDetailsForAllUsers inherits PAWDPATCHES::AdminLLRequestHandler::AdminLLRequestHandler

	override	Boolean	fEnabled = true
	
	override function Dynamic Execute( \
		Dynamic		ctxIn, \
		Dynamic		ctxOut, \
		Record		r )
		
		Object			prgCtx		= $sscommon.Utils.GetAdminPrgCtx()
		UAPISESSION		uSession	= prgCtx.fUSession.fSession
		RecArray		users;
		Dynamic			uSettings, user, status;
		String			okStr = "true", errMsg = ""
		
		users = UAPI.UserList( uSession )
		for user in users
			uSettings = UAPI.PrefsGet( uSession, user.ID, 'General' );
			if( uSettings )
				uSettings.itemDescription = false;
				status = UAPI.PrefsPut( uSession, user.ID, 'General', uSettings );
				if IsError( status )
					okStr = "false";
					errMsg += Error.ErrorToString( status ) + "===>";
				end
			else
				okStr = "false";
				errMsg += "Settings ( general ) for user '" + user.Name + "' is undefined. " + ":::";
			end
		end		
		return $SSCOMMON.Utils.sendJSON(ctxOut, this, "{'ok': "+ okStr +", 'errMsg':'" + errMsg + "'}");
	end

end
