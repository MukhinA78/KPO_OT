package PMEDOCSNOTIFICATIONS::AdminRequestHandlers::settings

public object forcedSendNotificationsNow inherits PMEDOCSNOTIFICATIONS::#'PMEDocsNotifications ADminRequestHandlers'#

	override function Dynamic Execute( \
		Dynamic		ctxIn, \
		Dynamic		ctxOut, \
		Record		r ) 
		
		Object		prgCtx		= $sscommon.Utils.GetAdminPrgCtx();
		Assoc 		ret = Assoc{"ok":true, "errMsg":""}
		Date		startDate, startDate1
		Boolean		go = true
		Dynamic		sData, settings
		if( r.initialDate )
			startDate = Date.StringToDate( r.initialDate, "%Y-%m-%d" )
			startDate1 = startDate
		else
			go = false
			ret = Assoc{"ok":false, "errMsg":[PMEDOCSNOTIFICATIONS_LABEL.MissingStartDate]}
		end
		if( go )
			Integer iter = 1
			sData = CAPI.IniGet( prgCtx.fDbConnect.fLogin, 'PMEDOCSNOTIFICATIONSAGENT', 'ExtendetAgentsData');
			if( sData )  
				settings = sData;				
				$PMEDOCSNOTIFICATIONS.Utils.putRecordToErrorLogData( prgCtx, " ----------------- Info. Forced sent notifications begin: ( start date ) =  " + Date.DateToString( startDate, "%Y-%m-%d" ) + " ----------------- " )
				while( startDate <= Date.Now() && iter <= 365 )
					startDate1 = startDate
					$PMEDOCSNOTIFICATIONS.Utils.putRecordToErrorLogData( prgCtx, "Info. Forced sent notifications by " + Date.DateToString( startDate, "%Y-%m-%d" ) + ". Begin." )
					String DOC_URL = .Url()
					DOC_URL = ((r.HTTPS == 'off')? "http://" : "https://") + r.HTTP_HOST + DOC_URL
					$PMEDOCSNOTIFICATIONS.Utils.SendNotificationsNew( settings, undefined, undefined, startDate, DOC_URL, true )
					startDate = Date.DateInteger( startDate, Date.DateInteger( startDate ) + 1	)
					$PMEDOCSNOTIFICATIONS.Utils.putRecordToErrorLogData( prgCtx, "Info. Forced sent notifications. End." )
					iter += 1
				end
			end
		end
		$PMEDOCSNOTIFICATIONS.Utils.putRecordToErrorLogData( prgCtx, " ----------------- Info. Forced sent notifications end: ( last date ) =  " + Date.DateToString( startDate1, "%Y-%m-%d" ) + " ----------------- " )
		$SSCOMMON.Utils.sendJSON( ctxOut, this, Web.ToJSON( ret ) ); 
		return undefined
	end
end
