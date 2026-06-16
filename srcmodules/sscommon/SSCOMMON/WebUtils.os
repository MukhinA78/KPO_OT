package SSCOMMON

public object WebUtils inherits SSCOMMON::SSCommonRoot
	
	public function List getFields(Dynamic FielduableValue )
		
		switch Type( FielduableValue )
			case Assoc.AssocType
				return Assoc.Keys( FielduableValue )
			end
			
			case RecArray.RecordType
				return RecArray.FieldNames( FielduableValue )
			end
		end
		
		return {}
	end

	
	public function String toJSON( Dynamic val, Boolean eraseNulls = FALSE, Assoc lvals = Assoc.CreateAssoc() )
		
		String retVal = ""
		If Assoc.IsKey(lvals, val )
			
			return '"[' + DataTypeName(Type(val))  + ':?]"' 
		end
		
		switch Type(val)
			
			case RecArray.RecordType, Assoc.AssocType
				
				lvals.(val) = Undefined
				
				retVal += "{"
				
				String ValStr,KeyStr
				String comma = ""
				
				Dynamic Key
				for Key in .getFields( val )
				
					KeyStr = Str.String( key )
					KeyStr = Str.ReplaceAll( KeyStr, '\', '\\' )
					KeyStr = Str.ReplaceAll( KeyStr, '"', '\"' )
					KeyStr = '"' + KeyStr + '"'
					
					ValStr = toJSON ( val.(key) , eraseNulls , lvals)
					
					If IsDefined( ValStr )
					
						retVal += comma + KeyStr + ":" + ValStr
						comma = ", "
					end
				end
				
				retVal += "}"
				 Assoc.Delete( lvals, val )
			end
			
			case RecArray.RecArrayType, ListType
				
				retVal += "["
				
				String ValStr
				String comma = ""
				
				Dynamic e
				for e in val 
				
					ValStr = toJSON ( e , eraseNulls , lvals)
					If IsDefined( ValStr )
					
						retVal += comma +  ValStr
						comma = ", "
					end
				end
				
				retVal += "]"
			end
			
			case StringType
				
				if (val[1] == "&")
					
					retVal = val[2:]
					
				else
					retVal = Str.ReplaceAll( val, '\', '\\' )
					retVal = Str.ReplaceAll( retVal, '"', '\"' )
					retVal = '"' +  retVal + '"'
				end
			end	
			
			case IntegerType, RealType, LongType, BooleanType
				
				retVal = Str.String( val )
			end
			
			case Core.DateType
				
				retVal = '"' + Date.DateToString( val, "%d%m%Y %H:%M" ) + '"'
			end
			
			case UndefinedType
				
				retVal = (eraseNulls)? Undefined : "null"
			end
			
			default //ErrorType
				
				retVal = '"' +  Str.String( val ) + '"'
			end	
		end
		
		return retVal
	end
	
	public function Assoc validateIntegerParam(Assoc request, Assoc mainRetValue,  String paramName, Integer minParamValue = 1)
		
		Assoc retValue = Assoc.CreateAssoc()
		retValue.paramName = paramName
		retValue.ok		= true
		
		integer paramValue
		
		if Assoc.IsKey(request, paramName)
			
			paramValue = Str.StringToInteger(request.(paramName))
			
			if ( isUndefined( paramValue ) or paramValue < minParamValue )
				retValue.ok = false
				mainRetValue.nonValidCounter = mainRetValue.nonValidCounter + 1
				mainRetValue.nonValid.(mainRetValue.nonValidCounter) = Str.Format([SSCOMMON.ErrMsgParamShouldNotBeLessOrEqual], paramName, minParamValue) 								
			end	
		else
			retValue.ok = false
			mainRetValue.notFoundCounter = mainRetValue.notFoundCounter + 1
			mainRetValue.notFound.(mainRetValue.notFoundCounter) = paramName
		end	
		
		if retValue.ok
			retValue.paramValue = paramValue
		else
			mainRetValue.ok = false
			retValue.retValue = mainRetValue
		end
		
		return retValue
	end
	
	public function Assoc validateStringParam(Assoc request, Assoc mainRetValue, String paramName)
		
		Assoc retValue = Assoc.CreateAssoc()
		retValue.paramName = paramName
		retValue.ok		= true
		
		string paramValue
		
		if Assoc.IsKey(request, paramName)
			paramValue = request.(paramName)
			
			if ( isUndefined( paramValue ) or Length( paramValue ) == 0  )
				retValue.ok = false
				mainRetValue.nonValidCounter = mainRetValue.nonValidCounter + 1
				mainRetValue.nonValid.(mainRetValue.nonValidCounter) = Str.Format([SSCOMMON.ErrMsgParamShouldNotBeEmpty], paramName) 								
			end	
		else
			retValue.ok = false
			mainRetValue.notFoundCounter = mainRetValue.notFoundCounter + 1
			mainRetValue.notFound.(mainRetValue.notFoundCounter) = paramName
		end	
		
		if retValue.ok
			retValue.paramValue = paramValue
		else
			mainRetValue.ok = false
			retValue.retValue = mainRetValue
		end
		
		return retValue
	end
	
	public function String HttpRequest( String host,
										String url,
										integer port,
										String requestType = "GET",
										String user = undefined,
										String password = undefined,
										String body = Undefined )
		
		Socket	sock = Socket.Create()
		List	lines
		String	result
		
		sock.pStreaming = true
		
		if Socket.Connect( sock, host, port )
			Socket.Write( sock, requestType + " " + url + " HTTP/1.1" )
			Socket.Write( sock, Web.CRLF )
			Socket.Write( sock, "Host: " + host )
			
			Socket.Write( sock, Web.CRLF )
			Socket.Write( sock, "Connection: close" )
			
			if (requestType == "POST")
				Socket.Write( sock, Web.CRLF )
				Socket.Write( sock, "Content-Type: application/x-www-form-urlencoded; charset=UTF-8")
				
				Socket.Write( sock, Web.CRLF )
				Socket.Write( sock, "Accept-Encoding: gzip, deflate" )
				
				Socket.Write( sock, Web.CRLF )
				Socket.Write( sock, "Content-Length: " + Str.ValueToString(Length(body)))
			end
			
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
		
		return result
	end
end