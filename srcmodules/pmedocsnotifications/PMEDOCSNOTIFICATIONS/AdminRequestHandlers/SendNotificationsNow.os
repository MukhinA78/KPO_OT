package PMEDOCSNOTIFICATIONS::AdminRequestHandlers

public object SendNotificationsNow inherits PMEDOCSNOTIFICATIONS::#'PMEDocsNotifications ADminRequestHandlers'#

	// Function: SendNotificationsNow
	// Purpose:  Send document notifications in admin settings page.
	// Parameters:  <ctxIn> - Dynamic incoming paramters; 
	//				<ctxOut> - Dynamic outgoing paramters;
	//				<request> - Incoming record paramters.	
	// Return: Assoc with fields:
	//				<ok> - FALSE if an error occurred; TRUE otherwise; 
	//				<errMsg> - Error message if an error occurred.
	// Remark: 
	//
	override function Dynamic Execute( \
								Dynamic		ctxIn, \
								Dynamic		ctxOut, \
								Record		request )
								
			Assoc result
			result.OK = TRUE
			result.errMsg = ""
			String	headerString = "Pragma: no-cache" + Web.CRLF + \
										"Cache-Control: no-cache" + Web.CRLF + \
										"Content-Type: text/html" + \
										( Web.CRLF + Web.CRLF )
										
			Dynamic	loginInfo
			    		
			if ( IsFeature( .fCookieData, 'LLCookie' ) )
				
				loginInfo = $WebLL.WebUtils.GetLoginInfoFromCookie( .fArgs, .fCookieData )
			end			 		
										
			$PMEDOCSNOTIFICATIONS.Utils.MonitoringTask( request, loginInfo )
			
			Web.Write( ctxOut, headerString + Web.ToJSON( result ) + ( Web.CRLF + Web.CRLF ) )
			
			if ( Type( ctxOut ) == Socket.SocketType )
					
				Socket.Close( ctxOut )
				.fSocketClosed = TRUE	
			end
	
			return Undefined
		end

end
