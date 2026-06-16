package KPONOTIFICATIONS::ServiceSubsystem

public object KPONotificationsServicesSubsystem inherits KERNEL::Subsystem
	public		Boolean	fEnabled = false
	public		Boolean	isExtraExecute = false
	public		String	MethodName = ""
	public		integer methodID
	
	public function Assoc Execute( Object prgCtx, Integer nodeID, Integer ruleID )
	
		list	eList
		//eList = List.SetAdd( eList,  Assoc{ "email":mailAddress, "recipientName": name } )
		return Assoc{"ok":true, "errMsg":"", "data":eList }
	end
	
	public function Assoc ExtraExecute( Object prgCtx, Integer nodeID, Integer RuleID, assoc extraData = assoc{} )
		return .Execute( prgCtx, nodeID, ruleID )
	end
	
	public function String HttpRequest( String host, String url, integer port, String user = undefined, String password = undefined )
		
		Socket		sock = Socket.Create()
					sock.pStreaming = true
		
		List lines
		String result
		
		if Socket.Connect( sock, host, port )
			Socket.Write( sock, "GET " + url + " HTTP/1.1" )
			Socket.Write( sock, Web.CRLF )
			Socket.Write( sock, "Host: " + host )
			
			Socket.Write( sock, Web.CRLF )
			Socket.Write( sock, "Connection: close" )
			
			Socket.Write( sock, Web.CRLF )
			Socket.Write( sock, "User-Agent: Mozilla/5.0 (Windows NT 6.1; WOW64; rv:12.0) Gecko/20100101 Firefox/12.0" )
			
			if isDefined(user) && IsDefined(password)
				String 	userpassword = user+":"+password
				userpassword = Str.ToBase64(userpassword)
				Socket.Write( sock, Web.CRLF )
				Socket.Write( sock, "Authorization: Basic "+ userpassword)
			end
			
			Socket.Write( sock, Web.CRLF )
	 		Socket.Write( sock, Web.CRLF ) 
			Socket.Flush( sock )
			
			Integer limit = 100
				
			while limit>0
				lines = Socket.StreamUntil(sock)
				if IsError(lines)
					if (lines == Socket.E_EndOfFile )
						result += lines[ 2 ]
						break
					end
					break
				end
				if IsError( lines[ 1 ] )
					if (lines[ 1 ] == Socket.E_EndOfFile )
						result += lines[ 2 ]
						break
					end
					break
				end
				result += lines[ 2 ]
				limit = limit - 1
			end
		end
		
		Socket.Close( sock )
		return result
	end
	
	public function Assoc HttpsRequest(	String host="", 
											String url="https://orgcharttst/Int/GetUserById/100000006", 
											String user="KIOAKSAI\\OrgChartService", 
											String password="CQ$9%QNg" )
		
		Socket		sock = Socket.Create()
					sock.pStreaming = true
		
		string errMsg,
			   auth =  "Basic " + Str.ToBase64( user + ":" + password )
		
		JavaObject wsClient;
		wsClient = JavaObject.New( "ru.kpopackage.RestCall", {} )
		if IsError(wsClient)
			errMsg = "JAVA ERROR. " + Str.String( wsClient )
			return Assoc{"ok":false, "errMsg":"JAVA ERROR. " + errMsg }
		end 
		Dynamic jRes = wsClient.InvokeMethod( "call", { url, auth } )
		if IsError(jRes)
			return Assoc{"ok":false, "errMsg":"JAVA ERROR. " + Str.String( jRes ) }
		else
			return Assoc{"ok":true, "errMsg":"", "data": jRes }
		end
	end
	
	public function void __Init()
		
		if ( .fEnabled )
			Object	sys = $KPONOTIFICATIONS.ServiceSubsystem
			Object	obj = OS.NewTemp( this )
			sys.RegisterItem( obj, obj )
		end	
	end
end
