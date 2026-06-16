/*
package KPODOCEXTENSION::Utils

public object MergeUtils inherits KPODOCEXTENSION::KpodocextensionRoot
	function assoc merge( object prgCtx, integer masterID, integer coverID )
		DAPINODE masterNode = DAPI.GetNodeByID( prgCtx.DSession().fSession, DAPI.BY_DATAID, masterID )
		DAPINODE coverNode = DAPI.GetNodeByID( prgCtx.DSession().fSession, DAPI.BY_DATAID, coverID )
		assoc masterData = .getNodeBytes( prgCtx, masterNode )
		if( !masterData.ok )
			return masterData
		end
		assoc coverData = .getNodeBytes( prgCtx, coverNode )
		if( !coverData.ok )
			return  coverData
		end
		
		Bytes masterBytes = masterData.data
		Bytes coverBytes = coverData.data
		
		dynamic masterGUID = masterNode.pGUID
		dynamic coverGUID = coverNode.pGUID
		
		string delSql = "delete from [SAPDM_DOC_TEMP_AUX ] where [Guid] in ( '%1', '%2' ) "
		delSql = str.format( delSql, masterGUID, coverGUID )
		
		string insSql = "insert into [SAPDM_DOC_TEMP_AUX ] ( Guid, Data, CreateDate, Processed, Extension ) " + 
						"values( :A1, :A2, GETDATE(), :A3, :A4 )"
		
		assoc sqlRes = $SSCOMMON.Utils.execSQL( prgCtx, this, insSql, true, {masterGUID, masterBytes, 0, "pdf"} )
		if ( !sqlRes.ok  )
			return sqlRes
		end
		
		prgCtx.fDBConnect.EndTrans(true)
		
		sqlRes = $SSCOMMON.Utils.execSQL( prgCtx, this, insSql, true, {coverGUID, coverBytes, 0, "xlsx"} )
		if ( !sqlRes.ok  )
			$SSCOMMON.Utils.execSQL( prgCtx, this, delSql, true )
			prgCtx.fDBConnect.EndTrans(true)
			return sqlRes
		end
		
		prgCtx.fDBConnect.EndTrans(true)
		
		string serverName
		assoc sN = $SSCommon.TemplateUtils.GetServerName( prgCtx )
		if ( !sN.ok  )
			$SSCOMMON.Utils.execSQL( prgCtx, this, delSql, true )
			prgCtx.fDBConnect.EndTrans(true)
			return sN
		end
		
		serverName = sN.serverName
		
		String url = "/wordtemplatemanager/api/values/MergedDocuments?guid1=%1&guid2=%2" 
		url = str.format( url,  masterGUID, coverGUID )
		String response = $SAPDMUTILS.HttpUtils.HttpRequest( serverName , url, 80 )
		
		if (response == "") || 
		   (Str.Locate(response, "404 Not Found") != undefined) || 
		   (Str.Locate(response, "401 Unauthorize") != undefined) || 
		   (Str.Locate(response, "Internal Server Error") != undefined) || 
		   (Str.Locate(response, "Bad Request") != undefined) ||
		   (Str.Locate(response, "503 Service") != undefined
		)
		   
		    sqlRes = $SSCOMMON.Utils.execSQL( prgCtx, this, delSql, true )
		    prgCtx.fDBConnect.EndTrans(true)
			return assoc{"ok":false, "errMsg" : "Wrong WordTemplateManager application address. Please contact your Administrator."}
		end
		integer i
		string _guid
		for ( i = length(response) - 36; i < length(response); i += 1 )
			_guid += Str.String(response[i]) 
		end
		
		dynamic resultGUID = _guid 
		
		string sqlStr = "select * from [SAPDM_DOC_TEMP_AUX ] where [Guid] = '%1'"
		sqlStr = str.format( sqlStr, resultGUID )
		sqlRes = $SSCOMMON.Utils.execSQL( prgCtx, this, sqlStr )
		if ( !sqlRes.ok )
			$SSCOMMON.Utils.execSQL( prgCtx, this, delSql, true )
			prgCtx.fDBConnect.EndTrans(true)
			return sqlRes
		end
		
		dynamic resultBytes = sqlRes.data[ 1 ].Data
		String verMimeType = $WEBDSP.MIMETypePkg.GetFileExtMIMEType( sqlRes.data[ 1 ].Extension )
		assoc ret = $LLIAPI.NodeUtil.StreamBytesToNode( masterNode, resultBytes, masterNode.pName, verMimeType )
		
		if( ret.OK )
			ret = assoc{"ok":true}
		else
			ret = assoc{"ok":true, "errMsg":ret.errMsg}
		end
		
		$SSCOMMON.Utils.execSQL( prgCtx, this, delSql, true )
		prgCtx.fDBConnect.EndTrans(true)
		return ret
	end
	
	function assoc getNodeBytes( object prgCtx, DAPINODE node )
		
		dynamic dVers = DAPI.GetVersion( node, node.pVersionNum )
		if( isError( dVers ) )
			return assoc{ "ok":false, "errMsg": Error.ErrorToString( dVers ) }
		end
		dynamic llNode = $LLIApi.LLNodeSubsystem.GetItem(node.pSubType)
		if( isError( llNode ) )
			return assoc{ "ok":false, "errMsg": Error.ErrorToString( llNode ) }
		end
		assoc res = llNode.CheckFetchVersion(node, dVers)
		
		if( !res.ok )
			return assoc{ "ok":false, "errMsg": res.errMsg }
		end
		
		node = res.Node
		dVers = res.Version
		
		DAPISTREAM dStream = DAPI.OpenReadVerStream( dVers )
		integer size = dVers.pFileDataSize
		Bytes nodeData = DAPI.VerStreamRead(dStream, size)
		DAPI.VerStreamClose( dVers, dStream )
		return assoc{"ok":true, "data": nodeData}
	end
end
*/

package KPODOCEXTENSION::Utils

public object MergeUtils inherits KPODOCEXTENSION::KpodocextensionRoot
	function assoc merge( object prgCtx, integer masterID, integer coverID )
		
		DAPINODE masterNode = DAPI.GetNodeByID( prgCtx.DSession().fSession, DAPI.BY_DATAID, masterID )
		if( isError( masterNode ) )
			return assoc{ "ok":false, "errMsg" : "Error: Incorrect mster nodeID = " + str.string( masterID ) }
		end
		dynamic masterGUID = masterNode.pGUID
		
		string insSql = "insert into [SAPDM_DOC_TEMP_AUX ] ( Guid, Data, CreateDate, Processed, Extension ) " + 
						"values( :A1, convert(binary,:A2,0), GETDATE(), :A3, :A4 )"
		
		assoc sqlRes = $SSCOMMON.Utils.execSQL( prgCtx, this, insSql, true, {masterGUID, "", 0, "pdf"} )
		if ( !sqlRes.ok  ) 
			return assoc{"ok":false, "errMsg":"SQL error"}
		end
		
		prgCtx.fDBConnect.EndTrans(true)
		
		string		serverName
		assoc		sN = $SSCommon.TemplateUtils.GetServerName( prgCtx )
		serverName = sN.serverName
		
		String		url = "/Action/AddCoversheet?masterId=%1&coverId=%2&guid=%3"
		url = str.format( url, masterID, coverID, masterGUID )
		
		
		Dynamic		response, JSONResult
		
		response = $KPOINTEGRATIONS.WebUtils.Request(sN.protocol, serverName, Undefined, url)
		
		if !response.ok
			prgCtx.fDBConnect.EndTrans(true)
			return assoc{"ok":false, "errMsg" : response.errMsg}
		end
		
		//if !(response.data.code == 200)
		if !((response.data.code == 200 && response.data.codeDescr == 'OK') || (response.data.code == 'OK' && response.data.codeDescr == 200))
			prgCtx.fDBConnect.EndTrans(true)
			return assoc{"ok":false, "errMsg" : Str.Format("%1 %2: %3", response.data.code, response.data.codeDescr, response.data.body)}
		end
		
		JSONResult = Web.FromJSON( response.data.body )
		
		if( isFeature( JSONResult, "ok" ) && !JSONResult.ok )
			prgCtx.fDBConnect.EndTrans(true)
			return assoc{"ok":false, "errMsg" : JSONResult.ErrorMessage}
		end
		
		return assoc{"ok":true}
	end
	
	//it looks like outdated
	function Assoc convertWordToPDF( object prgCtx, DAPINODE node )
		
		String		serverName
		Assoc		sN = $SSCommon.TemplateUtils.GetServerName( prgCtx )
		String		url = "/Action/ConvertWordToPdf"
		Assoc		textFields, retVal
		Assoc		nodeInfo = $KPOINTEGRATIONS.Utils.getNodeBytes( node )
		Dynamic		response, JSONResult
		
		serverName = sN.serverName
		textFields.content = Str.String(Bytes.ToBase64( nodeInfo.data.bytes ))
		
		//body = Str.Format( "content=%1", Str.String( Bytes.ToBase64( nodeInfo.data.bytes ) ) )
		
		response = $KPOINTEGRATIONS.WebUtils.Request(sN.protocol, serverName, Undefined, url, "POST", assoc{}, textFields, assoc{})
		
		if !response.ok
			retVal.ok = false
			retVal.errMsg = response.errMsg
			return retVal
		end
		
		//if !(response.data.code == 200)
		if !((response.data.code == 200 && response.data.codeDescr == 'OK') || (response.data.code == 'OK' && response.data.codeDescr == 200))
			retVal.ok = false
			retVal.errMsg = Str.Format("%1 %2: %3", response.data.code, response.data.codeDescr, response.data.body) 
			return retVal
		end
		
		JSONResult = Web.FromJSON( response.data.body )
		
		if( isFeature( JSONResult, "ok" ) && !JSONResult.ok )
			retVal.ok = false
			retVal.errMsg = JSONResult.ErrorMessage
			return retVal
		end
		
		Bytes data = Bytes.FromBase64( JSONResult.Content )
		if IsError(data)
			retVal.ok = false
			retVal.errMsg = "Convert error"
			return retVal
		end
		
		Assoc res = $LLIAPI.NodeUtil.StreamBytesToNode( node, data, 'converted Cover Sheet.pdf', 'application/pdf' )
		
		if(!res.ok)
			retVal.ok = false
			retVal.errMsg = res.errMsg
			return retVal
		end
		
		return assoc{"ok":true}
		
	end
	
	function assoc getNodeBytes( object prgCtx, DAPINODE node )
		
		dynamic dVers = DAPI.GetVersion( node, node.pVersionNum )
		if( isError( dVers ) )
			return assoc{ "ok":false, "errMsg": Error.ErrorToString( dVers ) }
		end
		dynamic llNode = $LLIApi.LLNodeSubsystem.GetItem(node.pSubType)
		if( isError( llNode ) )
			return assoc{ "ok":false, "errMsg": Error.ErrorToString( llNode ) }
		end
		assoc res = llNode.CheckFetchVersion(node, dVers)
		
		if( !res.ok )
			return assoc{ "ok":false, "errMsg": res.errMsg }
		end
		
		node = res.Node
		dVers = res.Version
		
		DAPISTREAM dStream = DAPI.OpenReadVerStream( dVers )
		integer size = dVers.pFileDataSize
		Bytes nodeData = DAPI.VerStreamRead(dStream, size)
		DAPI.VerStreamClose( dVers, dStream )
		return assoc{"ok":true, "data": nodeData}
	end
end

