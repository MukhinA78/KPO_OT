package KPOINTEGRATIONS::Utils

public Object WebUtils inherits KPOINTEGRATIONS::KPOINTEGRATIONSRoot
	function void _test()
		String protocol = 'https'
		String host = 'tstweb14.kio.kz'
		Integer port = 443
		String url = "/api/info/53411506f4d04e8a8463abb842fe8032/print-form"
		String method = 'POST'
		Assoc headers = assoc{"accept": "*/*", "X-API-KEY": "6e69ad8f-41f2-4736-a6a4-533a29838273"}
		Assoc textFields = assoc{}
		Assoc files = assoc{ "SourceFile": "c:\OPENTEXT\temp\eds\TRIP.0000013773 REGISTRATION EMPL.00102806.PDF"	}
		//String body = Undefined
		
		Dynamic res = .Request(protocol, host, port, url, method, headers, textFields, files)
		echo(res)
		//res = .Request2(protocol, host, port, url, method, headers, body)
		echo(res)
	end	
	
	function assoc Request2(String protocol, String host, Integer port, String url, String method = 'GET',
							Assoc headers = assoc{}, String body = Undefined, Assoc textFields = assoc{},	Assoc files = assoc{})
	
		//TODO: all requests with RestClient
		Dynamic res
		//res = .parseUrl(url)
		Dynamic rc = RestClient.NewSecure( host, port, url )
		
		res = rc.Post( textFields, headers )
		return res
	end
	
	
	function assoc Request(String protocol, String host, Integer port, String url, String method = 'GET',
							Assoc headers = assoc{}, Assoc textFields = assoc{}, Assoc files = assoc{})
		
		Assoc res
		
		//checks
		if IsUndefined(protocol) && IsUndefined(host) && IsUndefined(port) && IsDefined(url)
			res = .parseUrl(url)
			if res.ok
				protocol = res.protocol
				host = res.host
				port = res.port
				url = res.url
			else
				return res
			end
		else
							
			//protocol
			if IsUndefined(protocol) || protocol == ''
				protocol = 'http'
			end
			
			protocol = Str.Lower(protocol)
			if !(protocol in {'http', 'https'})
				return assoc{"ok":false, "errMsg": Str.Format("Incorrect protocol '%1'", protocol)}
			end
			
			// host
			if IsUndefined(host) || host == ''
				return assoc{"ok":false, "errMsg": "Host not difined"}
			end
			
			//port
			if IsUndefined(port) || port == 0
				port = (protocol == 'http' ? 80 : 443)
			end
			
			//url
			if IsUndefined(url) || url == ''
				return assoc{"ok":false, "errMsg": "Url not difined"}
			end
		end
		
		//method
		method = Str.Upper(method)
		if !(Str.Upper(method) in {"GET", "POST"}) //todo: add PUT, DELETE, etc
			return assoc{"ok":false, "errMsg": Str.Format("Incorrect method '%1'", method)}
		end

		//do
		if protocol == 'http'
			
				String key,	body = ""
				for key in Assoc.Keys(textFields)
					body += Str.Format("%1=%2&", key, textFields.(key))
				end
				if length(body) > 0
					body = body[:-2]
				end
			
			res = .HttpRequest(host, port, url, method, headers, body)
		else 
			res = .HttpsRequest(host, port, url, method, headers, textFields, files)
		end
		
		return res
	end
	
	
	
	public function Assoc HttpsRequest(	String host,
										integer port,
										String url,
										String method,
										Assoc headers = assoc{},
										Assoc textFields = assoc{},
										Assoc files = assoc{}
										)
		
		Socket		sock = Socket.Create()
					sock.pStreaming = true
			
		JavaObject wsClient
		Dynamic jRes
		string urlStr = Str.Format("https://%1:%2%3", host, port, url)
		if method == "GET"
			wsClient = JavaObject.New( "ru.kpopackage.RestCall", {} )
			if IsError(wsClient)
				return Assoc{"ok":false, "errMsg":"JAVA ERROR. " + Str.String( wsClient ) }
			end 
			jRes = wsClient.InvokeMethod( "call", { urlStr, headers } )
			if IsError(jRes)
				return Assoc{"ok":false, "errMsg":"JAVA ERROR. " + Str.String( jRes ) }
			else
				return jRes
			end
		else
				
			wsClient = JavaObject.New( "ru.kpopackage.HttpsPostMultipart", {} )
			if IsError(wsClient)
				return Assoc{"ok":false, "errMsg":"JAVA ERROR. " + Str.String( wsClient ) }
			end 
			
			jRes = wsClient.InvokeMethod( "call", { urlStr, headers, textFields, files } )
			if IsError(jRes)
				return Assoc{"ok":false, "errMsg":"JAVA ERROR. " + Str.String( jRes ) }
			else
				return jRes
			end
			
		end
	end
	
	
	public function Assoc HttpRequest( String host,
										integer port,
										String url,
										String method,
										Assoc headers = Undefined,
										String body = Undefined )
		
		Socket	sock = Socket.Create()
		List	lines
		String	result
		
		sock.pStreaming = true
		
		if Socket.Connect( sock, host, port )
			Socket.Write( sock, method + " " + url + " HTTP/1.1" )
			Socket.Write( sock, Web.CRLF )
			Socket.Write( sock, "Host: " + host )
			
			Socket.Write( sock, Web.CRLF )
			Socket.Write( sock, "Connection: close" )
			
			if (method == "POST")
				Socket.Write( sock, Web.CRLF )
				Socket.Write( sock, "Content-Type: application/x-www-form-urlencoded; charset=UTF-8")
				
				Socket.Write( sock, Web.CRLF )
				Socket.Write( sock, "Accept-Encoding: gzip, deflate" )
				
				Socket.Write( sock, Web.CRLF )
				Socket.Write( sock, "Content-Length: " + Str.ValueToString(Length(body)))
			end
			
			Socket.Write( sock, Web.CRLF )
			Socket.Write( sock, "User-Agent: Mozilla/5.0 (Windows NT 6.1; WOW64; rv:12.0) Gecko/20100101 Firefox/12.0" )
			
			
			if IsDefined(headers)
				String key
				for key in Assoc.Keys(headers)
					Socket.Write( sock, Web.CRLF )
					Socket.Write( sock, Str.Format("%1: %2", key, headers.(key)))
				end
			end
			
			Socket.Write( sock, Web.CRLF )
	 		Socket.Write( sock, Web.CRLF )
	 		
	 		If IsDefined(body)
	 			Socket.Write( sock, body )
	 			//Socket.Write( sock, Web.CRLF )
	 		end
			Socket.Flush( sock )
			
			Integer limit = 100
			
			while TRUE && limit>0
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
		
		return ._parseResponse(result)
	end
	
	function assoc _parseResponse(String rawResponse)
		Assoc retVal = assoc{"ok":true, "errMsg":Undefined, "data":assoc{}}
		Assoc data = assoc{ "code":Undefined, 
							"codeDescr": Undefined, 
							"contentType":Undefined, 
							"body": Undefined, 
							"contentLength": Undefined,
							"rawHeaders":assoc{}
							}
		List headerAndBody = Str.Elements(rawResponse, Web.CRLF)
		
		if length(headerAndBody) == 0
			return assoc{"ok":false, "errMsg": "Cant parse response"}
		end
		
		List code = Str.Elements(headerAndBody[1], " ")
		if length(code) < 3
			return assoc{"ok":false, "errMsg": "Cant parse response"}
		end
		data.code = Str.StringToInteger(code[2])
		data.codeDescr = Str.Join(code[3:], " ")
		 
		boolean linebreak = false
		integer index = 1
		for (index = 1; index <= length(headerAndBody); index +=1)
			if headerAndBody[index] == ""
				linebreak = true
				continue
			end
			if linebreak
				data.body = Str.Join(headerAndBody[index:], Web.CRLF)
			else
				if Str.Elements(headerAndBody[index], ":")[1] == 'Content-Type'
					data.contentType = Str.Trim(Str.Elements(Str.Elements(headerAndBody[index], ":")[2], ";")[1])
				end
				if Str.Elements(headerAndBody[index], ":")[1] == 'Content-Length'
					data.contentLength = Str.StringToInteger(Str.Trim(Str.Elements(headerAndBody[index], ":")[2]))
				end
				data.rawHeaders.(Str.Elements(headerAndBody[index], ":")[1]) = Str.Trim(Str.Join(Str.Elements(headerAndBody[index], ":")[2:], ":"))
			end
			
		end
		
		retVal.data = data
		return retVal
		
	end
	
	function Assoc ParseURL( String url )

		Assoc		rtnVal
		Integer		port
		List		result
		PatFind		finder
		String		pat
		String		server
		String		path
		Boolean		https
		String		errMsg
		Dynamic		apiError

		Boolean 	ok = TRUE


		if ( IsDefined( url ) )

			if ( url[1:8] == "https://" )

				https = TRUE
				pat = "https://<?[!/]+>:<[0-9]+><[/]*?*>"

			else

				pat = "http://<?[!/]+>:<[0-9]+><[/]*?*>"

			end

			// Check for URL with declared port
			finder = Pattern.CompileFind( pat )
			result = Pattern.Find( url, finder )

			if ( IsDefined( result ) )

				server = result[4]
				port = Str.StringToInteger( result[5] )
				path = result[6]

			else

				if ( https )

					pat = "https://<?[!/]+><[/]*?*>"

				else

					pat = "http://<?[!/]+><[/]*?*>"

				end

				// Check for URL with undeclared port
				finder = Pattern.CompileFind( pat )
				result = Pattern.Find( url, finder )

				if ( IsDefined( result ) )

					server = result[4]
					port = https ? 443 : 80
					path = result[5]

				else

					ok = FALSE
					errMsg = [OTDSINTEGRATION_ERRMSG.URLIsNotWellFormed]

				end

			end

		else

			ok = FALSE
			errMsg = [OTDSINTEGRATION_ERRMSG.URLIsNotWellFormed]

		end

		rtnVal.ok = ok
		rtnVal.errMsg = errMsg
		rtnVal.host = server
		rtnVal.port = port
		rtnVal.url = path
		rtnVal.protocol = https ? 'https' : 'http'

		return rtnVal

	end
end
