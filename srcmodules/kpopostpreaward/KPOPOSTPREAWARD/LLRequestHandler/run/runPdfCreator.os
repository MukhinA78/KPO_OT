package KPOPOSTPREAWARD::LLRequestHandler::run

public Object runPdfCreator inherits KPOPOSTPREAWARD::LLRequestHandler::LLRequestHandler
	override	Boolean	fEnabled = true
	override	List fPrototype = \
			{\
				{ "templateId", IntegerType, "templateId", false },
				{ "convertToPdf", BooleanType, "convertToPdf", false },
				{ "attributes", StringType, "attributes", false },
				{ "nodeID", IntegerType, "nodeID", false }
			}
	override function Dynamic Execute(\
			Dynamic		ctxIn,\
			Dynamic		ctxOut,\
			Record		r )
		
		string FPALSStr, fpalID, fpalDescr, fpal
		List FPALSList, FPALSRes
		dynamic attributes = Web.FromJSON( Web.Unescape( r.attributes ) )
		if( isNotError( attributes ) && isDefined( attributes ) && Type( attributes ) == assoc.AssocType )
			FPALSStr = attributes.FPAL_Classifications
			FPALSList = Str.Elements( FPALSStr, Str.CRLF )
			for fpal in FPALSList
				list fpalList = Str.Elements( fpal, ':' )
				fpalID = Str.Trim( fpalList[ 1 ] )
				fpalDescr = Str.Trim( fpalList[ 2 ] )
				FPALSRes = List.SetAdd( FPALSRes, {fpalID, fpalDescr } )
			end
		end
		Object	prgCtx = .PrgSession()
		dynamic cs	= $KPOPostPreAward.Utils.getCommonSettings( prgCtx )
		
		string protocol, host, url	= cs.ServiceURLForPDFReport
		integer port
		assoc urlPartsData = $KPOINTEGRATIONS.WebUtils.parseUrl( url )
		if urlPartsData.ok
			protocol = urlPartsData.protocol
			host = urlPartsData.host
			port = urlPartsData.port
			url = urlPartsData.url
		else
			return .err( ctxOut, urlPartsData.errMsg )
		end
		/* function assoc Request(String protocol, String host, Integer port, String url, String method = 'GET',
							Assoc headers = assoc{}, String body = Undefined, Assoc textFields = assoc{},	Assoc files = assoc{}) */
		
		dynamic response
		string _attrs = r.attributes
		Assoc headers = assoc{"accept": "*/*"}
		string _guid
		
		assoc serviceResult
		assoc fields = assoc{ "templateID" : str.String( r.templateID ), "convertToPdf" : "true" , "attributes" : _attrs }
		response = $KPOINTEGRATIONS.WebUtils.Request( protocol, host, port, url, 'POST', headers, fields, assoc{} )
		if ( !response.ok )
			return .err( ctxOut,"Executing request error: " + response.errMsg )
		end
		if ( response.ok )
			if( response.data.contentType == "text/html" && response.data.code in { 301 } )
				return .err( ctxOut,"Executing request error: " + response.data.codeDescr )
			end
			if( response.data.contentType == "application/json" && response.data.code in { 200 } )
				serviceResult = Web.FromJSON( response.data.body )
				if( !serviceResult.ok )
					return .err( ctxOut,"Executing request error: " + serviceResult.errorMessage )
				else
					_guid = serviceResult.Result
				end
			end
		end
		
		if( _guid == undefined || _guid == "" )
			return .err( ctxOut, "Wrong GUID")
		end
		//check exist report
		string sqlCheck = "select DataID from DTree where ParentID = %1 and SubType = 144 and Name=N'%2'"
		sqlCheck = str.format( sqlCheck, r.nodeID, cs.PDFReportFileName )
		assoc	createInfo, res	= $SSCOMMON.Utils.execSQL( prgCtx, this, sqlCheck )
		integer repNodeID
		dapinode inheritNode,	repNode,	parentNode = DAPI.GetNodeByID( prgCtx.DapiSess(), DAPI.BY_DATAID, r.nodeID )
		
		string nodeName = cs.PDFReportFileName
		Object llnode = $LLIAPI.LLNodeSubsystem.GetItem( 144 )
		
		if( res.ok && length( res.data ) > 0 )
			
			repNodeID = res.data[ 1 ].DataID
			repNode = DAPI.GetNodeByID( prgCtx.DapiSess(), DAPI.BY_DATAID, repNodeID )
		else
			// Allocate the node
			Assoc allocInfo = Assoc.CreateAssoc()
			allocInfo.inheritNode = parentNode
			
			res = llnode.NodeAlloc( parentNode, nodeName, allocInfo, undefined )
			
			if (res.ok)
				repNode = res.node
				inheritNode = res.inheritNode
			else
				return .err( ctxOut, res.errMsg )
			end
			createInfo.InheritNode = inheritNode
			
			// Create the node (finally!)
			res = llnode.NodeCreate( repNode, parentNode, createInfo, FALSE, undefined )
			if (!res.ok)
				return .err( ctxOut, "Error creating report node." )
			end
		end
		
		// Now node is exist and we will add new version
		
		string sqlCont = "select Data from SAPDM_DOC_TEMP_AUX where Guid = '%1'"
		sqlCont = str.format( sqlCont, _guid )
		res	= $SSCOMMON.Utils.execSQL( prgCtx, this, sqlCont )
		if( !( res.ok && length( res.data ) > 0 ) )
			return .err( ctxOut, "Error getting result content." )
		end
		dynamic fContent = res.data[1].Data
		//create tmp file
		string	tempDir = $KERNEL.SystemPreferences.GetPathGeneral( 'UploadDirectory' )
		string	filename ="mivq_report_" + Str.ValueToString( Date.Systime() ) + ".pdf"
		File.Create( tempDir + filename )
		object fileHandle = File.Open(  tempDir + filename, File.WriteBinMode )
		if ( IsNotError( fileHandle ) )
			if ( File.WriteBytes( fileHandle, fContent ) )
				
				File.Close( fileHandle )
			end
		end
		Assoc versionInfo  = Assoc.CreateAssoc()
		versionInfo.filename = filename
		versionInfo.mimeType = "application/pdf"
		versionInfo.VersionFile =  tempDir + filename
		versionInfo.platform = DAPI.PLATFORM_WINDOWS
		
		res = llnode.NodeAddVersion( repNode, versionInfo )
		if (!res.ok)
			File.Delete( tempDir + filename )
			return .err( ctxOut, res.errMsg )
		end
		File.Delete( tempDir + filename )
		
		//Put data to history
		
		string sqlStr, _sqlStr = "insert into KPO_PPA_ReportsHistory( UserID, NodeID, VersionNum, FPAL, FPAL_Description ) Values ( %1, %2, %3, N'%4', N'%5')"
		dynamic fp
		for fp in FPALSRes
			sqlStr = str.format( _sqlStr, prgCtx.fUserID, repNode.pID, repNode.pVersionNum, fp[ 1 ], fp[ 2 ] )
			$SSCOMMON.Utils.execSQL( prgCtx, this, sqlStr, true )
		end
		
		return .ok( ctxOut, repNode.pID )
	end
end
