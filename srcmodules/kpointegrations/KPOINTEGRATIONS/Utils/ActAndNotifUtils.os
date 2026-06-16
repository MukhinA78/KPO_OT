package KPOINTEGRATIONS::Utils


public Object ActAndNotifUtils inherits KPOINTEGRATIONS::KPOINTEGRATIONSRoot
	
	public function void testGetOwnersForDocument()
		
		assoc res = .getOwnersForDocument( $SSCOMMON.Utils.getAdminPrgCtx(), 3453367 )
		echo(1) 
	end
	
	function Assoc getOwnersForDocument( Object prgCtx, Integer nodeID )
	
		dynamic	settings	=	CAPI.IniGet( prgCtx.fDbConnect.fLogin, 'KPOINTEGRATIONS', 'Aks_Docs_Settings' )
		integer catId, attrId, dictFieldId
		string	urlOwners \
				, login \
				, password
				//, urlManagers
		if( settings && settings.DocumentOwner )
			catId = settings.DocumentOwner.CategoryID
			attrId = settings.DocumentOwner.AttributeID
			dictFieldId = settings.DocumentOwner.DictField
			urlOwners = settings.urlOwners
			//urlManagers = settings.urlManagers
			login = settings.login
			password = settings.password
		end	
		
		List eList, defineDocCategories
		DAPINODE node
		Dynamic llnode, attrData, fAttrData, cat, attr, attrValue
		Assoc nodeData
		integer attrType
		if( catId && attrId && dictFieldId && urlOwners && login && password ) 
			node = DAPI.GetNodeById( prgCtx.DSession().fSession, DAPI.BY_DATAID, nodeID )
			if ( IsNotError( node ) && IsDefined( node ) )			
				llnode = $LLIAPI.LLNodeSubsystem.GetItem( node.pSubType )
				nodeData = llnode.NodeCategoriesGet( node )		
			end
			if( nodeData.OK )
				attrData = nodeData.AttrData
				fAttrData = attrData.fData
				defineDocCategories  = nodeData.AttrData.AttrGroupList()
			else
				return Assoc{"ok":true, "errMsg":"", "data":eList }
			end
		else
			return Assoc{"ok":true, "errMsg":"", "data":eList }	
		end
		
		boolean attrIsFind = false
		for cat in defineDocCategories
			if ( IsDefined( fAttrData.( cat ) ) && catID == cat[1] )
				attrIsFind = false
				for attr in  fAttrData.( cat ).Values[1]
					if( attr.ID == attrID )
						attrValue = attr.Values[1]
						attrIsFind = true
						break
					end
				end
				if( attrIsFind )
					break
				end
			end
		end
		//integer dictionaryId
		string	dictionaryTableName, pk
		
		if( attrIsFind )
			List attrDefs = attrData.fDefinitions.( cat ).Children
			for attr in  attrDefs
				if( attr.ID == attrID )
					attrType = attr.Type
					break
				end
			end
		end
		dynamic	serviceParameter
		if( attrType == 600 )
			//dictionaryId = attr.DictionaryID 
			pk = attr.CurrentPrimaryKey
			dictionaryTableName = attr.DictionaryTableName
			string sqlGetValueField = "select [InternalAttrName] from [PMEDocs_DictionariesAttrs] where ID = %1"
			sqlGetValueField = str.format( sqlGetValueField, dictFieldId )
			Assoc res = $SSCOMMON.Utils.execSQL( prgCtx, this, sqlGetValueField, true )
			if( res.ok && Length( res.data ) > 0 )
				string sqlGetValue = " select %1 fieldName from [%2] where %3=%4"
				sqlGetValue = str.format( sqlGetValue, res.data[1].InternalAttrName, dictionaryTableName, pk, attrValue )
				res = $SSCOMMON.Utils.execSQL( prgCtx, this, sqlGetValue, true )
				if( res.ok && Length( res.data ) > 0 )
					serviceParameter =  res.data[1].fieldName
				end
			end
		else
			return Assoc{"ok":true, "errMsg":"", "data":eList }	
		end
		
		if( serviceParameter )
			Dynamic serviceRes	= .HttpsRequest(	"", //host 
													urlOwners + "/" + str.string( serviceParameter ), //url 
													login, 
													password	)
			if( serviceRes.ok ) 
				string resultStr = serviceRes.data
				dynamic emailsData = web.fromJSON( resultStr )
				if( Type( emailsData ) == Assoc.AssocType )
					integer i
					for( i = 1; i<=Length( emailsData.Result ); i+=1 )
						eList = List.SetAdd( eList,  Assoc{ "email":emailsData.Result[i], "recipientName": 'user of service' } )
					end
				end
			end
		end
		return Assoc{"ok":true, "errMsg":"", "data":eList }
	end
	
	function Assoc getOwnersByID( Object prgCtx, Integer ownerID )
	
		dynamic	settings	=	CAPI.IniGet( prgCtx.fDbConnect.fLogin, 'KPOINTEGRATIONS', 'Aks_Docs_Settings' )
		string	urlOwners \
				, login \
				, password
				
		if( settings && settings.DocumentOwner )
			urlOwners = settings.urlOwners
			login = settings.login
			password = settings.password
		end
		list eList
		
		if ( ownerID )
			string sqlStm = "select top 1 Attr_PositionDocnum from KPO_Docs_DocOwners where Attr_RecordID = %1"
			sqlStm = str.format( sqlStm, ownerID )
			Assoc res = $SSCOMMON.Utils.execSQL( prgCtx, this, sqlStm, true )
			if( res.ok && length( res.data ) > 0 )
				if( type( res.data[1].Attr_PositionDocnum ) == stringType )
					ownerID = Str.StringToInteger( res.data[1].Attr_PositionDocnum )
				else
					ownerID = res.data[1].Attr_PositionDocnum
				end
			end
		end
		Dynamic serviceRes	= .HttpsRequest(	"", //host 
												urlOwners + "/" + str.string( ownerID ), //url 
												login, 
												password	)
		if( serviceRes.ok ) 
			string resultStr = serviceRes.data
			dynamic emailsData = web.fromJSON( resultStr )
			if( Type( emailsData ) == Assoc.AssocType )
				integer i
				for( i = 1; i<=Length( emailsData.Result ); i+=1 )
					eList = List.SetAdd( eList,  Assoc{ "email":emailsData.Result[i], "recipientName": 'user of service' } )
				end
			end
		end
	
		return Assoc{"ok":true, "errMsg":"", "data":eList }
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
end