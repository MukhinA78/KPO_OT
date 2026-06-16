package DIGITALCATALOG::Utils

public Object DCUtils inherits DIGITALCATALOG::DIGITALCATALOGRoot
	function assoc getDocumentZIPID( object prgCtx, integer compaundID, dynamic cs )
		if( !isFeature( cs, "SupportingMaterialsFolderName" ) || isUndefined( cs.SupportingMaterialsFolderName ) )
			return .err( str.format( "DIGITALCATALOG::Utils::DCUtils::getDocumentZIPID->Error: ( %1 ) ",
							"Incorrect settings. Field 'SupportingMaterialsFolderName' not filled." ) )
		end
		if( !isFeature( cs, "DocListZIPFileName" ) || isUndefined( cs.DocListFileName ) )
			return .err( str.format( "DIGITALCATALOG::Utils::DCUtils::getDocumentZIPID->Error: ( %1 ) ", 
							"Incorrect settings. Field 'Documents ZIP File Name' not filled." ) )
			
		end
		assoc smFolder = $DIGITALCATALOG.Utils.getFolder( prgCtx, compaundID, cs.SupportingMaterialsFolderName )
		if( !smFolder.ok )
			return .err( str.format( "DIGITALCATALOG::Utils::DCUtils::getDocumentZIPID->Error: ( %1 ) ",
							"Error getting supporting materials folder." ) )
		end
		
		integer parentID = smFolder.data.pID
		
		string sqlCheck = "select DataID from DTree where ParentID = %1 and Name = N'%2'"
		sqlCheck = str.format( sqlCheck, parentID, cs.DocListZIPFileName )
		assoc res	= $SSCOMMON.Utils.execSQL( prgCtx, this, sqlCheck )
		if( res.ok )
			if( length( res.data ) > 0 )
				return .ok( res.data[ 1 ].DataID )
			else
				return .err( str.format( "DIGITALCATALOG::Utils::DCUtils::getDocumentZIPID->Error: ( %1 ) ",
							"The document has not yet been created." ) )
			end
		else
			return .err( res.errMsg )
		end
	end
	function assoc getDocumentListID( object prgCtx, integer compaundID, dynamic cs )
		if( !isFeature( cs, "SupportingMaterialsFolderName" ) || isUndefined( cs.SupportingMaterialsFolderName ) )
			return .err( str.format( "DIGITALCATALOG::Utils::DCUtils::getDocumentListID->Error: ( %1 ) ",
							"Incorrect settings. Field 'SupportingMaterialsFolderName' not filled." ) )
		end
		if( !isFeature( cs, "DocListFileName" ) || isUndefined( cs.DocListFileName ) )
			return .err( str.format( "DIGITALCATALOG::Utils::DCUtils::getDocumentListID->Error: ( %1 ) ",
							"Incorrect settings. Field 'Document List XLSX File Name' not filled." ) )
		end
		assoc smFolder = $DIGITALCATALOG.Utils.getFolder( prgCtx, compaundID, cs.SupportingMaterialsFolderName )
		if( !smFolder.ok )
			return .err( str.format( "DIGITALCATALOG::Utils::DCUtils::getDocumentListID->Error: ( %1 ) ",
							"Error getting supporting materials folder." ) )
		end
		
		integer parentID = smFolder.data.pID
		
		string sqlCheck = "select DataID from DTree where ParentID = %1 and Name = N'%2'"
		sqlCheck = str.format( sqlCheck, parentID, cs.DocListFileName )
		assoc res	= $SSCOMMON.Utils.execSQL( prgCtx, this, sqlCheck )
		if( res.ok )
			if( length( res.data ) > 0 )
				return .ok( res.data[ 1 ].DataID )
			else
				return .err( str.format( "DIGITALCATALOG::Utils::DCUtils::getDocumentListID->Error: ( %1 ) ",
							"The document has not yet been created." ) )
			end
		else
			return .err( str.format( "DIGITALCATALOG::Utils::DCUtils::getDocumentListID->Error: ( %1 ) ",
							res.errMsg ) )
		end
	end
	
	script generateDocsXLSXList
		
		function assoc execute( object prgCtx, integer prCompaundID, integer templateID, dynamic cs )
			
			assoc res = generateDocsXLSXList( prgCtx, prCompaundID, templateID, cs )
			if( res.ok )
				$DIGITALCATALOG.CompletionUtils.setStatus( prgCtx, prCompaundID, 3 )
			else
				$DIGITALCATALOG.CompletionUtils.setStatus( prgCtx, prCompaundID, 6, res.errMsg )
			end
			
			return res
		end
		
		function assoc generateDocsXLSXList( object prgCtx, integer compaundID, integer templateID, dynamic cs )
			
			if( !isFeature( cs, "SupportingMaterialsFolderName" ) || isUndefined( cs.SupportingMaterialsFolderName ) )
				return .err( str.format( "DIGITALCATALOG::Utils::DCUtils::generateDocsXLSXList->Error: ( %1 ) ",
							"Incorrect settings. Field 'SupportingMaterialsFolderName' not filled." ) )
			end
			if( !isFeature( cs, "DocListFileName" ) || isUndefined( cs.DocListFileName ) )
				return .err( str.format( "DIGITALCATALOG::Utils::DCUtils::generateDocsXLSXList->Error: ( %1 ) ",
							"Incorrect settings. Field 'Document List XLSX File Name' not filled." ) )
			end
			assoc smFolder = $DIGITALCATALOG.Utils.getFolder( prgCtx, compaundID, cs.SupportingMaterialsFolderName )
			if( !smFolder.ok )
				return .err( str.format( "DIGITALCATALOG::Utils::DCUtils::generateDocsXLSXList->Error: ( %1 ) ",
							"Error getting supporting materials folder." ) )
			end
			
			integer parentID = smFolder.data.pID
			
			DAPINODE parentNode = DAPI.GetNodeById( 	prgCtx.DapiSess(),\
														DAPI.BY_DATAID,\
														parentID )
													
			if IsError(parentNode) || IsUndefined(parentNode)
				return .err( str.format( "DIGITALCATALOG::Utils::DCUtils::generateDocsXLSXList->Error: ( %1 ) ",
							"Can't find parent node by ID:" + Str.String( parentNode ) ) )
			end
			
			dynamic node = DAPI.GetNodeByID( prgCtx.DapiSess(), templateID )
			if( isError( node ) )
				
				return .err( str.format( "DIGITALCATALOG::Utils::DCUtils::generateDocsXLSXList->Error: ( %1 ) ",
							Error.ErrorToString( node ) ) )
			end
			dynamic	version = DAPI.GetVersion( node, DAPI.VERSION_GET_CURRENT  )
			if IsError( version )
				
				return .err( str.format( "DIGITALCATALOG::Utils::DCUtils::generateDocsXLSXList->Error: ( %1 ) ",
							Error.ErrorToString( version ) ) )
			end
			
			assoc dlNodeData = .getDocumentsListNode( prgCtx, parentID, cs )
			if( !dlNodeData.ok )
				return .err( str.format( "DIGITALCATALOG::Utils::DCUtils::generateDocsXLSXList->Error: ( %1 ) ",
							dlNodeData.errMsg ) )
			end
			dynamic dlNode = dlNodeData.data
			if( !isDefined( dlNode ) )
				
				return .err( str.format( "DIGITALCATALOG::Utils::DCUtils::generateDocsXLSXList->Error: ( %1 ) ",
							"Cant't get (Document List) node." ) )
			end
			
			String wNValue = "-"
			assoc	wNresData = $PAWDATTRIBUTES.Utils.getAttrValue(
					prgCtx,
					compaundID, cs.MDRGeniralID,
					cs.WellNumberAttributeID )
			if( wNresData.ok )
				wNValue = wNresData.value[ 1 ]
			end
			assoc XLSXdata = .getDataForXLSXList( prgCtx, compaundID )
			if( !XLSXdata.ok )
				//OS.Delete(wb)
				//File.Delete(File.StringToFile(filePath))
				return .err( str.format( "DIGITALCATALOG::Utils::DCUtils::generateDocsXLSXList->Error: ( %1 ) ",
							XLSXdata.errMsg ) )
			end
			list fieldNames = RecArray.FieldNames( XLSXdata.data )
			String jsonData = 
			"{ ""data"" : { " + \
			"""convertToPdf"" : { " + \
				"""yes"" : false, " + \
				"""sheetNumber"":0 " + \
			"}, " + \
			"""distanation"" : { " + \
				"""type"" : ""download"", " + \/*otDocument*/
				"""resultFileName"" : ""DocumentsList"", " + \
				"""otDistanationID"" : 0, " + \
				"""otParentID"" : " + str.string( parentID )+ ", " + \
				"""addNewVersion"" : true " + \
			"}, " + \
			"""sheets"":[ { " + \
				"""settings"":{ " + \
					"""name"" : ""Master Document Register"" " + \
				"}, " + \
				"""header"": { " + \
					"""style"":{ " + \
						"""height"" : 720 " + \
					"}, " + \
					"""additionalMergedRows"":[ " + \
						"{""text"": ""MASTER DOCUMENT REGISTER"", ""firstCell"":0, ""lastCell"":" + str.string( length( fieldNames ) - 1 ) + ", ""height"" : 432, ""backgroundColor"":""255,255,255"", ""align"":""center"", ""valign"":""middle"", ""border"":0, ""font-bold"":true, ""font-family"": ""Arial"", ""font-size"": 14 }, " + \
						"{""text"": ""Document Distribution Matrix"", ""firstCell"":0, ""lastCell"":" + str.string( length( fieldNames ) - 1 ) + ", ""height"" : 432, ""backgroundColor"":""255,255,255"", ""align"":""center"", ""valign"":""middle"", ""border"":0, ""font-bold"":true, ""font-family"": ""Arial"", ""font-size"": 14 }, " + \
						"{""text"": ""Project Name: Well " + wNValue + ". Hook Up and Connection"", ""firstCell"":0, ""lastCell"":" + str.string( length( fieldNames ) -1 ) + ", ""height"" : 432, ""backgroundColor"":""255,255,255"", ""align"":""center"", ""valign"":""middle"", ""border"":0, ""font-bold"":false, ""font-family"": ""Arial"", ""font-size"": 9 } " + \
					"], " + \
					"""data"":[ "
			
			integer i = 1
			
			String jsonHeaderData = ""
			for( i = 1; i <= length( fieldNames ); i+=1 )
				integer	columnWidth = 6*1440,/*inch*/
						border = 1,
						fontSize = 9
				string	columnBGColor = "255,255,255",
						align = "center",
						valign = "middle",
						cellValue = ( i == 1 )? "Hyperlink" : ( ( i == 2 )? "Book №" : fieldNames[ i ] ),
						fontFamily = "Arial"
				boolean fontBold = true
				switch ( i )
					case 1
						columnWidth = 8*1440/*inch*/
					end
					case 2
						columnWidth = 8*1440/*inch*/
					end
					default
						
					end
				end
				jsonHeaderData += str.format( "{ ""name"" : ""%5"", ""width"" : %1,""backgroundColor"":""%2"", ""align"":""%3"", ""valign"":""%4"", ""border"":%6, ""font-bold"":%7, ""font-family"": ""%8"", ""font-size"": %9 }%(10) ",
					columnWidth,
					columnBGColor,
					align,
					valign,
					cellValue,
					border,
					fontBold,
					fontFamily,
					fontSize,
					( i < length( fieldNames ) ? ", " : " " )
				)
			end
			
			jsonData += jsonHeaderData + "] }, " + \
				"""content"":[ "
			string url = $Kernel.SystemPreferences.GetPref( 'kponotifications', 'frontURL', undefined )
			for( i = 1; i <= length( XLSXdata.data ); i += 1 )
				integer j = 1
				string	rowBGColor = "255,255,255"
				if!( i % 2 == 0 )
					rowBGColor = "217,225,242"
				end
				jsonData += "["
				for( j = 1; j <= length( fieldNames ); j += 1 )
					dynamic cN, _cellValue = XLSXdata.data[ i ].( fieldNames[ j ] ),
						_cellLink="",
						_align = "left",
						_valign = "middle",
						_border = 1,
						_fontBold = false,
						_fontFamily = "Arial",
						_fontSize = 8
					switch j
						case 1
							_align = "center"
							cN = DAPI.GetNodeByID( prgCtx.DapiSess(), DAPI.BY_DATAID, _cellValue )
							_cellLink = str.format("%1/otcs/cs.exe?func=ll&objaction=download&objid=%2&viewType=1", url, _cellValue )
							if( isError( cN ) )
								_cellValue = "Link"
							else
								_cellValue = cN.pName
							end
						end
						case 2
							_align = "center"
							cN = DAPI.GetNodeByID( prgCtx.DapiSess(), DAPI.BY_DATAID, _cellValue )
							_cellLink = str.format("%1/otcs/cs.exe?func=ll&objaction=browse&objid=%2&viewType=1", url, _cellValue )
							if( isError( cN ) )
								_cellValue = "BookLink"
							else
								_cellValue = cN.pName
							end
						end
					end
					
					integer height=0.28*1440
					jsonData += str.format( "{ ""data"" : ""%1"", ""hiperlink"" : ""%2"",""backgroundColor"":""%3"", ""height"":%(11), ""align"":""%4"", ""valign"":""%5"", ""border"":%6, ""font-bold"":%7,""font-family"": ""%8"", ""font-size"": %9  }%(10) ",
						_cellValue,
						_cellLink,
						rowBGColor,
						_align,
						_valign,
						_border,
						_fontBold,
						_fontFamily,
						_fontSize,
						( j < length( fieldNames ) ? "," : "" ),
						height
					)
				end
				jsonData += "] "
				jsonData += ( i < length( XLSXdata.data ) ? ", " : " " )
			end
			jsonData += "] } ] " //Sheet and Sheets
			jsonData += "} }" 
			
			assoc authData = $DIGITALCATALOG.HarvesterUtils.getAuthToken( prgCtx, cs.DocHarvesterUserID, cs.DocHarvesterUserSecret )
			
			assoc createData = $DIGITALCATALOG.HarvesterUtils.createXLSX( prgCtx, authData.data.Authorization, jsonData )
			//dynamic __check = Web.FromJSON( jsonData )
			if !createData.ok
					return .err( str.format( "DIGITALCATALOG::Utils::DCUtils::generateDocsXLSXList->Error: Service respond ( %1 ) ",
							createData.errMsg ) )
				end
			//String filePath = createData.data.filePath
			Bytes data = Bytes.FromBase64( createData.data.fileBytes )
			
			string extension = Str.Elements( cs.DocListFileName, "." )[ length( Str.Elements( cs.DocListFileName, "." ) ) ]
			dynamic mimeType = $WebDsp.MimeTypePkg.GetFileExtMimeType( extension )
			mimeType = Str.Trim( mimeType )
			
			assoc res = .CreateAttachment(	prgCtx,
								parentID,
								"DocumentsList.xlsx",
								"application/vnd.openxmlformats-officedocument.spreadsheetml.sheet",
								data )
			if( !res.ok )
				return .err( str.format( "DIGITALCATALOG::Utils::DCUtils::generateDocsXLSXList->Error: ( %1 ) ",
							"Can't get Create Attachment node." ) )
			end
			
			return .ok()
		end
		
	endscript
	
	function Assoc CreateAttachment( Object prgCtx,
									 Dynamic parent,
									 String name,
									 String mimeType,
									 Bytes data 
									 )
									 
		Dynamic res
		
		Object	dapiCtx = prgCtx.DSession()
		Dynamic parentNode
		
		If Type(parent) == IntegerType
			parentNode = DAPI.GetNodeByID( dapiCtx.fSession, DAPI.BY_DATAID, parent )
		else		
			parentNode = parent
		end
		
		if IsUndefined(parentNode) || IsError(parentNode)
			return assoc{ "ok":false, "errMsg": str.format( "Can`t get parent node. Error: %1", Error.ErrorToString( parentNode ) ) }
		end
		
		Dynamic newNode = DAPI.GetNode( name, parentNode, false)
		
		if( isUndefined( newNode) || isError( newNode ) || newNode.pSUBTYPE == 136 )
			// add first version
			Assoc fileInfo = Assoc.CreateAssoc()
			
			fileInfo.file_filename = name
			fileInfo.file_content_type = mimeType
			
			res = .bytesToTempFile(data)
			if !res.ok
				return res
			end
			
			fileInfo.file = res.data
			
			res = $KPOFIN.Utils.CreateNode(prgCtx, parentNode, name, fileInfo)
			
			File.Delete( fileInfo.file )
			
			if( !res.ok )
				return res
			end
			
			newNode = res.value
		else
			//add next version
			res = .bytesToTempFile(data)
			if !res.ok
				return res
			end
			
			Assoc versionInfo  = Assoc.CreateAssoc()
			versionInfo.filename = name
			versionInfo.mimeType = mimeType
			versionInfo.VersionFile =  res.data
			versionInfo.platform = DAPI.PLATFORM_WINDOWS
			
			object llnode = $LLIAPI.LLNodeSubsystem.GetItem( 144 )
			
			res = llnode.NodeAddVersion( newNode, versionInfo )
			File.Delete( versionInfo.VersionFile )
			if (!res.ok)
				return assoc{ "ok" : false, "errMsg" : res.errMsg }
			end
		end
		
		return assoc{ "ok" : true, "data" : newNode }
	end
	
	function Assoc bytesToTempFile(Bytes data)
		Assoc retVal = assoc{"ok": true, "errMsg":Undefined, "data":Undefined}
		
		string LLPath = $Kernel.SystemPreferences.GetPref( 'general', 'OTHOME' )
				
		if ( IsError ( LLPath ) )
			return assoc{ "ok" : false, "errMsg" : [RecMan_Errors.CouldNotFindInstallationDirectory] }
		end
		string tmpDir = LLPath + "temp" + File.Separator()
		if ( !File.IsDir( tmpDir ) )
		
			if ( !File.Create( tmpDir ) )
				return assoc{ "ok" : false, "errMsg" : [RecMan_Errors.CouldNotCreateTheDirectory1] }
			end	
		end
		
		string tmpFile = tmpDir + str.string( Math.Random(100000) ) + str.format("_%1", Date.Systime() )
		File.Create( tmpFile )
		object fileHandle = File.Open( tmpFile, File.WriteBinMode )
		if ( IsNotError( fileHandle ) )
			if ( File.WriteBytes( fileHandle, data ) )
				File.Close( fileHandle )
			end
		end
		
		retVal.data = tmpFile
		
		return retVal
	end
	
	function assoc getDocumentsListNode( Object prgCtx, integer parentID, dynamic cs )
		
		string sqlCheck = "select DataID from DTree where ParentID = %1 and SubType = 144 and Name=N'%2'"
		sqlCheck = str.format( sqlCheck, parentID, cs.DocListFileName )
		assoc createInfo, res	= $SSCOMMON.Utils.execSQL( prgCtx, this, sqlCheck )
		
		dynamic repNode, inheritNode
		Object llnode = $LLIAPI.LLNodeSubsystem.GetItem( 144 )
		
		if( res.ok && length( res.data ) > 0 )
			
			repNode = DAPI.GetNodeByID( prgCtx.DapiSess(), DAPI.BY_DATAID, res.data[1].DataID )
		else
			// Allocate the node
			dynamic parentNode = DAPI.GetNodeByID( prgCtx.DapiSess(), DAPI.BY_DATAID, parentID )
			Assoc allocInfo = Assoc.CreateAssoc()
			allocInfo.inheritNode = parentNode
			
			res = llnode.NodeAlloc( parentNode, cs.DocListFileName, allocInfo, undefined )
			
			if (res.ok)
				repNode = res.node
				inheritNode = res.inheritNode
			else
				return .err( str.format( "DIGITALCATALOG::Utils::DCUtils::getDocumentsListNode->Error: ( %1 ) ",
							res.errMsg ) )
			end
			createInfo.InheritNode = inheritNode
			
			// Create the node (finally!)
			res = llnode.NodeCreate( repNode, parentNode, createInfo, FALSE, undefined )
			if (!res.ok)
				return .err( str.format( "DIGITALCATALOG::Utils::DCUtils::getDocumentsListNode->Error: ( %1 ) ",
							"Error creating Document List node."  ) )
			end
		end
		
		return .ok( repNode )
	end
	
	function assoc generateWTMDocument( \
		object prgCtx,
		integer templateID/*Document*/,
		integer dstNodeParentID = undefined/*Parent in compaund*/, \
		integer compaundID = undefined, \
		string copyName = undefined )
		
		if( isUndefined( copyName ) )
			dynamic _node = DAPI.GetNodeByID( prgCtx.DapiSess(), templateID )
			if( isError( _node ) )
				return .err( str.format( "DIGITALCATALOG::Utils::DCUtils::generateWTMDocument->Error: ( %1 ) ",
							Error.ErrorToString( _node ) ) )
			end
			
			copyName = _node.pName
		end
		assoc cdata, data = .getDocumenData( prgCtx, templateID, "wtm", "" )
		if( !data.ok )
			return .err( data.errMsg )
		end
		if( length( data.data ) == 0 )
			.log("Warning! Data for WTM generation is not found in document.")
		end
		
		if( compaundID )
			cdata = .getDocumenData( prgCtx, compaundID, "wtm", "Project - ", 136 )
			if( !cdata.ok )
				return .err( str.format( "DIGITALCATALOG::Utils::DCUtils::generateWTMDocument->Error: ( %1 ) ",
							cdata.errMsg ) )
			end
			if( length( cdata.data ) == 0 )
				.log("Warning! Data for WTM generation is not found in project.")
			end
			integer i = 1
			if( length( data.data ) > 0 && length( cdata.data ) > 0 )
				list cFN = RecArray.FieldNames( cdata.data )
				for( i = 3; i <= length( cFN ); i+=1 )
					RecArray.AddField( data.data, cFN[ i ] )
					data.data[ 1 ].( cFN[ i ] ) = cdata.data[ 1 ].( cFN[ i ] )
				end
			end
		end
		
		string dataForBody = ""
		if( length( data.data ) > 0 )
			dataForBody = Web.ToJSON( data.data[ 1 ] )
		end
		
		dynamic	cs = $DIGITALCATALOG.DCUtils.getCommonSettings( prgCtx )
		string protocol, host, url	= cs.WTMURL
		integer port
		assoc urlPartsData = $KPOINTEGRATIONS.WebUtils.parseUrl( url )
		if urlPartsData.ok
			protocol = urlPartsData.protocol
			host = urlPartsData.host
			port = urlPartsData.port
			url = urlPartsData.url
		else
			return .err( str.format( "DIGITALCATALOG::Utils::DCUtils::generateWTMDocument->Error: ( %1 ) ",
							urlPartsData.errMsg ) )
		end
		/* function assoc Request(String protocol, String host, Integer port, String url, String method = 'GET',
							Assoc headers = assoc{}, String body = Undefined, Assoc textFields = assoc{},	Assoc files = assoc{}) */
		
		dynamic response
		string _attrs = Web.Escape( dataForBody )
		string _guid

		Assoc headers = assoc{"accept": "*/*"}
		assoc fields = assoc{ "templateID" : str.String( templateID ), "convertToPdf" : "false" , "attributes" : _attrs }
		response = $KPOINTEGRATIONS.WebUtils.Request( protocol, host, port, url, 'POST', headers, fields, assoc{} )
		assoc serviceResult
		/*function assoc Request(String protocol, String host, Integer port, String url, String method = 'GET',
							Assoc headers = assoc{}, String body = Undefined, Assoc textFields = assoc{},	Assoc files = assoc{})*/
		if ( !response.ok )
			return .err( str.format( "DIGITALCATALOG::Utils::DCUtils::generateWTMDocument->Error: ( %1 ) ",
						"Executing request error: " + response.errMsg ) )
		end
		if ( response.ok )
			if( response.data.contentType == "text/html" && response.data.code in { 301 } )
				return .err( str.format( "DIGITALCATALOG::Utils::DCUtils::generateWTMDocument->Error: ( %1 ) ",
						"Executing request error: " + response.data.codeDescr ) )
			end
			if( response.data.contentType == "application/json" && response.data.code in { 200 } )
				serviceResult = Web.FromJSON( response.data.body )
				if( !serviceResult.ok )
					return .err( str.format( "DIGITALCATALOG::Utils::DCUtils::generateWTMDocument->Error: ( %1 ) ",
						"Executing request error: " + serviceResult.errorMessage ) )
				else
					_guid = serviceResult.Result
				end
			end
		end
		
		if( isUndefined( _guid ) || _guid == '' || Str.Locate( _guid, "XXX" ) > 0 )
			return .err( str.format( "DIGITALCATALOG::Utils::DCUtils::generateWTMDocument->Error: ( %1 ) ",
							"Wrong GUID." ) )
		end
		
		string sqlCont = "select Data from SAPDM_DOC_TEMP_AUX where Guid = '%1'"
		sqlCont = str.format( sqlCont, _guid )
		assoc res	= $SSCOMMON.Utils.execSQL( prgCtx, this, sqlCont )
		if( !( res.ok && length( res.data ) > 0 ) )
			return .err( str.format( "DIGITALCATALOG::Utils::DCUtils::generateWTMDocument->Error: ( %1 ) ",
							"Error getting result content." ) )
		end
		
		dynamic fContent = res.data[1].Data
		object llnode = $LLIAPI.LLNodeSubsystem.GetItem( 144 )
		
		dynamic resNode
		dynamic templateNode = DAPI.GetNodeByID( prgCtx.DapiSess(), DAPI.BY_DATAID, templateID )
		if( isUndefined( dstNodeParentID ) || dstNodeParentID == templateID )
			// resNode == srcNode
			resNode = templateNode
		else
			
			if( isUndefined( copyName ) )
				list nameParts = Str.Elements( templateNode.pName, '.' )
				if( length( nameParts ) > 0 )
					copyName = "WTM_generated_" + str.string( Date.Systime() ) + "." + nameParts[ length( nameParts ) ]
				else
					copyName = "WTM_generated_" + str.string( Date.Systime() )
				end
			end
			
			dynamic inheritNode, parentNode = DAPI.GetNodeByID( prgCtx.DapiSess(), DAPI.BY_DATAID, dstNodeParentID )
			
			string sqlCheck = "select DataID from DTree where ParentID = %1 and SubType = 144 and Name=N'%2'"
			sqlCheck = str.format( sqlCheck, parentNode.pID, Str.ReplaceAll( copyName,"'", "''" ) )
			
			res	= $SSCOMMON.Utils.execSQL( prgCtx, this, sqlCheck )
			if( !res.ok )
				return .err( str.format( "DIGITALCATALOG::Utils::DCUtils->generateWTMDocument[ check Exist ]: ( %1 ) ", 
					res.errMsg ) )
			end
			
			if( length( res.data ) == 0 )
			
				// Allocate the node
				Assoc allocInfo = Assoc.CreateAssoc()
				allocInfo.inheritNode = parentNode
				
				res = llnode.NodeAlloc( parentNode, copyName, allocInfo, undefined )
				
				if (res.ok)
					resNode = res.node
					inheritNode = templateNode
				else
					return .err( str.format( "DIGITALCATALOG::Utils::DCUtils->generateWTMDocument[ Alloc Node ]: ( %1 ) ", 
						res.errMsg ) )
				end
				
				assoc createInfo = assoc{"InheritNode" : inheritNode }
				
				// Create the node (finally!)
				res = llnode.NodeCreate( resNode, parentNode, createInfo, FALSE, undefined )
				if (!res.ok)
					return .err( str.format( "DIGITALCATALOG::Utils::DCUtils->generateWTMDocument[ Create Node ]: ( %1 ) ",
						"Error creating Node for WTM result." ) )
				end
			else
				// Add new version
				resNode = DAPI.GetNodeByID(prgCtx.DapiSess(), DAPI.BY_DATAID, res.data[ 1 ].DataID )
			end
		end
		
		//create tmp file
		string	tempDir = $KERNEL.SystemPreferences.GetPathGeneral( 'UploadDirectory' )
		string	filename = copyName
		File.Create( tempDir + filename )
		object fileHandle = File.Open( tempDir + filename, File.WriteBinMode )
		if ( IsNotError( fileHandle ) )
			if ( File.WriteBytes( fileHandle, fContent ) )
				
				File.Close( fileHandle )
			end
		end
		
		Assoc versionInfo  = Assoc.CreateAssoc()
		versionInfo.filename = filename
		string extension = Str.Elements( filename, "." )[ length( Str.Elements( filename, "." ) ) ]
		versionInfo.mimeType = $WebDsp.MimeTypePkg.GetFileExtMimeType( extension )
		versionInfo.VersionFile =  tempDir + filename
		versionInfo.platform = DAPI.PLATFORM_WINDOWS
		
		res = llnode.NodeAddVersion( resNode, versionInfo )
		if (!res.ok)
			File.Delete( tempDir + filename )
			return .err( str.format( "DIGITALCATALOG::Utils::DCUtils->generateWTMDocument[ Add Version ]: ( %1 ) ",
						res.errMsg ) )
		end
		
		File.Delete( tempDir + filename )
		
		return .ok()
	end
	
	function assoc getDataForXLSXList( object prgCtx, integer compaundID )
		
		return .getDocumenData( prgCtx, compaundID, "xlsx", "" )
	end
	
	function assoc getDocumenData(
		object prgCtx,
		integer nodeID,
		string data_type,
		string fieldPrefix,
		integer subtype = 144 )
		
		assoc res
		string columnsStr = '', joinStr = '', columnPartsDivider = " - ",
		
		columnsStrTemplate = " ,isnull( l_%1_%2.%3, '') [%7%5%6%4]", //%3=ValStr, ValInt, ... %4=AttrName
		joinStrTemplate = "left join LLAttrData	l_%1_%2 on l_%1_%2.ID = r.DataID and " + \
				"l_%1_%2.DefID = %1 and l_%1_%2.AttrID = %2 and " + \
				"l_%1_%2.DefVerN = ( select top 1 DefVerN from MaxDefVerN m where m.ID = l_%1_%2.ID and m.DefID = l_%1_%2.DefID ) and " + \
				"l_%1_%2.VerNum = ( select top 1 VerNum from MaxVerNum m where m.ID = l_%1_%2.ID and m.DefID = l_%1_%2.DefID )",
			sqlStr = "with " + \
			"MaxDefVerN( DefVerN, ID, DefID ) as ( select max(DefVerN), ID, DefID from LLAttrData group by DefVerN, ID, DefID ), " + \
			"MaxVerNum( VerNum, ID, DefID ) as ( select max(VerNum), ID, DefID from LLAttrData group by VerNum, ID, DefID ), " + \
			"Recursive( DataID, BookID, SubType, ParentID, Name ) " + \
			"as ( "
		switch ( data_type )
			case "xlsx"
				sqlStr += "	select DataID, ( null ) BookID, SubType, ParentID, cast(Name as nvarchar(max) ) from DTree dt " + \
				"	where dt.DataID = %1 " + \
				"	union all " + \
				"	select dt.DataID, ( null ) BookID, dt.SubType, dt.ParentID, cast( ( rdt.[Name] + '/' + dt.Name ) as nvarchar(max) ) from DTree dt " + \
				"	join Recursive rdt on dt.ParentID = rdt.DataID " + \
				"	where dt.DataID != rdt.ParentID "
			end
			case "wtm" // Only one document
				sqlStr += "	select DataID, ( null ) BookID, SubType, ParentID, cast(Name as nvarchar(max) ) from DTree dt " + \
				"	where dt.DataID = %1 "
			end
		end
		sqlStr += ") " + \
		"select r.DataID, r.BookID/*, r.Name Path*/, dtN.Name [Document Title] %2 from Recursive r left join DTree dtN on dtN.DataID = r.DataID %3 where r.SubType = " + str.String( subtype ) + " "
			
		dynamic xs
		switch ( data_type )
			case "xlsx"
				xs = .getXLSXSettings( prgCtx )
				if( !isDefined( xs ) || !isDefined( xs.attributesMap ) )
					return .err( str.format( "DIGITALCATALOG::Utils::DCUtils::getDocumenData->Error: ( %1 )", "Error reading settings for attributes of XLSX report." ) )
				end
				
				if( length( xs.attributesMap ) == 0 )
					sqlStr = str.format( sqlStr, nodeID, columnsStr, joinStr )
					return .ok( sqlStr )
				end
				xs = xs.attributesMap
			end
			case "wtm"
				xs = .getAllAttrsDataForDocument( prgCtx, nodeID )
				xs = xs.attributesMap
			end
		end
		
		integer i = 1
		for( i = 1; i<=length( xs ); i+=1 )
			res = assoc{}
			integer attributeID = xs[ i ].attributeID,
					categoryID = xs[ i ].categoryID,
					attributeType = xs[ i ].attributeType,
					documentType = xs[ i ].documentType,
					attributeDBType = -1000
			string	attributeName = '', definitionName
			assoc	attributeDefinition
			
			assoc attributeDBTypeData = .attributeDBType( prgCtx, categoryID, attributeID, attributeType )
			
			attributeDBType = attributeDBTypeData.type
			
			attributeName = attributeDBTypeData.name
			attributeDefinition = attributeDBTypeData.definition
			definitionName = attributeDBTypeData.definitionName
			
			if!( attributeID && categoryID && attributeType && documentType && attributeDBType != -1000 )
				.err( str.format( "Error: DIGITALCATALOG::Utils::DCUtils::getDocumenData->Error: ( %1 ) attributeID=%2, " +
					"categoryID=%3, attributeType=%4, documentType=%5, attributeDBType=%6, nodeID=%7",
					"Required parameters in the [Export to XLSX Settings] skiped.", attributeID,  categoryID, attributeType,
					documentType, attributeDBType, nodeID ) )
				continue
			end
			
			if( attributeDBType == -1000 )
				.err( str.format( "Error: DIGITALCATALOG::Utils::DCUtils::getDocumenData->Error: ( %1 NodeID=%2)", 
					"Incorrect attribute definition." ), nodeID )
				continue
			end
			
			definitionName = ""
			columnPartsDivider = ""
			
			if( attributeType == 1 ) //Standart
				
				switch( attributeDBType )
					case	691/*$PAWDATTRIBUTES_String_System_Name_Attr*/,
							650/*$PAWDATTRIBUTES_String_Attr*/,
							653/*$PAWDATTRIBUTES_String_Radio_Attr*/ //String
						columnsStr += str.format( columnsStrTemplate, 
							categoryID,
							attributeID,
							'ValStr',
							attributeName,
							definitionName,
							columnPartsDivider,
							fieldPrefix )
						joinStr += str.format( joinStrTemplate, categoryID, attributeID )
					end
					case 600, 601/*Cascade dictionary*/ // Integer
						// get required fields
						string	dictColumnsStrTemplate = " , isnull(%1,'') [%5%3%4%2]",
								sqlR = "select InternalAttrName, AttrValuesDivider from PMEDocs_DictionariesAttrs where DictId = %1 and  IsShowInAttribute = 1"
						sqlR = str.format( sqlR, attributeDefinition.DictionaryID )
						res = $SSCOMMON.Utils.execSQL( prgCtx, this, sqlR, true )
						if( res.ok )
							if( length( res.data ) > 0 )
								integer	j = 1
								string	dictJoinName = str.format('Dict_%1_%2', categoryID, attributeID )
								string	dictJoinStr,
										dictJoinStrTmpl = " left join [%1] %2 on %2.%3 = l_%4_%5.ValInt "
								joinStr += str.format( joinStrTemplate, categoryID, attributeID )
								dictJoinStr = str.format( dictJoinStrTmpl,
									attributeDefinition.DictionaryTableName,
									dictJoinName,
									attributeDefinition.CurrentPrimaryKey,
									categoryID, attributeID
								)
								joinStr += dictJoinStr
								string	dictColumnStr,
										dictColumnStrTmpl = " cast( %1.%2 as nvarchar(max) ) + ' ' "
								for( j = 1; j <= length( res.data ); j+=1 )
									string ian =  res.data[ j ].InternalAttrName
									dictColumnStr += str.format( dictColumnStrTmpl, dictJoinName, ian )
								end
								
								columnsStr += str.format( dictColumnsStrTemplate,
									dictColumnStr,
									attributeName,
									definitionName,
									columnPartsDivider,
									fieldPrefix )
							else
								columnsStr += str.format( columnsStrTemplate,
									categoryID,
									attributeID,
									'ValInt',
									attributeName,
									definitionName,
									columnPartsDivider,
									fieldPrefix )
								joinStr += str.format( joinStrTemplate, categoryID, attributeID )
							end
						else
							columnsStr += str.format( columnsStrTemplate,
								categoryID,
								attributeID,
								'ValInt',
								attributeName,
								definitionName,
								columnPartsDivider,
								fieldPrefix )
							joinStr += str.format( joinStrTemplate, categoryID, attributeID )
						end
					end
				end
			else // Extension
				
			end
		end
		sqlStr = str.format( sqlStr, nodeID, columnsStr, joinStr )
		sqlStr += " order by r.Name Asc;"
		res = $SSCOMMON.Utils.execSQL( prgCtx, this, sqlStr, true )
		if( res.ok )
			for( i = 1; i<=length(res.data); i+=1 )
				string sqlBookStr = "with cAncestor as( " + \
					"select dt.* from DTreeAncestors aa " + \
					"left join DTree dt on dt.DataID = aa.AncestorID " + \
					"where aa.DataID = %1 and dt.SubType = 136 " + \
					") " + \
					"select dt.* from DTreeAncestors aa " + \
					"left join DTree dt on dt.DataID = aa.AncestorID " + \
					"where aa.DataID = %1 and dt.ParentID = ( select DataID from cAncestor ) "
				integer dID = res.data[ i ].DataID
				sqlBookStr = str.format( sqlBookStr, dID )
				assoc resBook = $SSCOMMON.Utils.execSQL( prgCtx, this, sqlBookStr, true )
				if( resBook.ok && length( resBook.data ) > 0 )
					res.data[ i ].BookID = resBook.data[ 1 ].DataID
				end
			end
			return .ok( res.data ) 
		else
			return .err( str.format( "DIGITALCATALOG::Utils::DCUtils->getDocumenData[ Get Result ]: ( %1 ) ",
						res.errMsg ) )
		end
	end
	
	function assoc attributeDBType( object prgCtx, integer categoryID, integer attributeID, integer attributeType )
		
		if!( categoryID && attributeID && attributeType)
			return assoc{ "type" : -1000 }
		end
		
		assoc _catDef
		string sqlStr = ""
		
		_catDef = .getCategoryDefinition( prgCtx, categoryID )
		if( !_catDef.ok )
			return assoc{ "type" : -1000}
		end
		
		string definitionName = _catDef.data.definitionName
		
		if( attributeType == 1 ) // Standart
			
			sqlStr = "with " + \
				"MaxDefVerN( DefVerN, ID, DefID ) as ( select max(DefVerN), ID, DefID from LLAttrData group by DefVerN, ID, DefID ), " + \
				"MaxVerNum( VerNum, ID, DefID ) as ( select max(VerNum), ID, DefID from LLAttrData group by VerNum, ID, DefID ) " + \
				"select top 1 ll.AttrType, '%3' AttrName from LLAttrData ll " + \
				"where	ll.DefID = %1 and ll.AttrID = %2 and " + \
				"		ll.DefVerN = ( select top 1 DefVerN from MaxDefVerN m where m.ID = ll.ID and m.DefID = ll.DefID ) and " + \
				"		ll.VerNum = ( select top 1 VerNum from MaxVerNum m where m.ID = ll.ID and m.DefID = ll.DefID )"
			if( !isFeature( _catDef.data.data, attributeID ) )
				return assoc{ "type" : -1000 }
			end
			string	attrName = _catDef.data.data.( attributeID ).DisplayName
			sqlStr = str.format( sqlStr, categoryID, attributeID , attrName )
		else // Extension
			
			sqlStr = " select top 1 AttrType, AttrName from KPO_DDCatalog_LLAttrDefExtension where CatID = %1 and AttrID = %2"
			sqlStr = str.format( sqlStr, categoryID, attributeID )
		end
		
		assoc res = $SSCOMMON.Utils.execSQL( prgCtx, this, sqlStr, true )
		if( res.ok )
			
			if( length( res.data ) > 0 )
				return assoc{ "type" : res.data[ 1 ].AttrType, "name": res.data[ 1 ].AttrName, "definitionName" : definitionName, "definition" : _catDef.data.data.( attributeID ) }
			else
				return assoc{ "type" : -1000 }
			end
		else
			.err( str.format( "DIGITALCATALOG::Utils::DCUtils::attributeDBType->Error: ( %1 )", res.errMsg ) )
			return assoc{ "type" : -1000 }
		end
	end
	
	function assoc getExtCategoryDefinition( object prgCtx, integer CatID )
		assoc attrsData = $DIGITALCATALOG.ExtUtils.getAttrsOfExtCategory( prgCtx, CatID )
		return attrsData
	end
	
	function assoc getCategoryDefinition( object prgCtx, integer CatID )
		
		dynamic node = DAPI.GetNodeByID( prgCtx.DapiSess(), CatID )
		if( isError( node ) )
			return .err( str.format( "DIGITALCATALOG::Utils::DCUtils->getCategoryDefinition[ Get Category Node ]: ( %1 ) ",
						Error.ErrorToString( node ) ) )
		end
		dynamic	version = DAPI.GetVersion( node, node.pVersionNum  )
		if IsError(version)
			return .err( str.format( "DIGITALCATALOG::Utils::DCUtils->getCategoryDefinition[ Get Version Node ]: ( %1 ) ",
						Error.ErrorToString( version ) ) )
		end
		object llnode = $LLIApi.LLNodeSubsystem.GetItem( node.pSubType )
		if ( !IsDefined( llnode ) )
			return .err( str.format( "DIGITALCATALOG::Utils::DCUtils->getCategoryDefinition: ( %1 ) ",
						"Get llnode error." ) )
		end
		assoc res = llnode.NodeFetchVersion( node, version )
		if( !res.ok)
			return .err( str.format( "DIGITALCATALOG::Utils::DCUtils->getCategoryDefinition[ Fetch Version ]: ( %1 ) ",
						res.errMsg ) )
		end
		if( !isFeature( res, "Content" ) )
			return .err( str.format( "DIGITALCATALOG::Utils::DCUtils->getCategoryDefinition[ Fetch Version ]: ( %1 ) ",
						"Content is undefined." ) )
		end
		if( !isFeature( res.Content, "Children" ) )
			return .err( str.format( "DIGITALCATALOG::Utils::DCUtils->getCategoryDefinition[ Fetch Version ]: ( %1 ) ",
						"Content.Children is undefined." ) )
		end
		if( length( res.Content.Children ) == 0 )
			return .err( str.format( "DIGITALCATALOG::Utils::DCUtils->getCategoryDefinition[ Fetch Version ]: ( %1 ) ",
						"Content.Children is empty." ) )
		end
		integer i = 1
		assoc data
		for( i = 1; i<=length( res.Content.Children ); i+=1 )
			data.( res.Content.Children[ i ].ID ) = Assoc.CreateAssoc()
			data.( res.Content.Children[ i ].ID ) = res.Content.Children[ i ]
		end
		
		return .ok( assoc{ "data": data, "definitionName" : node.pName, "verNum" : version.pNumber } )
	end
	
	function assoc addProjectToQueue( object prgCtx, integer compaundID, object orignPrgCtx = undefined )
		
		string		sqlStr = "merge [KPO_DDCatalog_PrCreationQueue] as target " + \
					"USING ( select %1 as PrCompaundID ) as source " + \
					" ON ( target.PrCompaundID = source.PrCompaundID ) " + \
					" WHEN MATCHED THEN UPDATE SET target.[PrCompaundID]=%1 " + \
					"						,target.[PrformerID]=%2"+ \
					"						,target.[Status]=N'New'"+ \
					"						,target.[cDate]=GETDATE()"+ \
					" WHEN NOT MATCHED THEN INSERT " + \
					" ( [PrCompaundID], [PrformerID], [Status], [cDate] ) " + \
					" VALUES ( %1, %2, N'New', GETDATE() );"
		sqlStr = str.format( sqlStr, compaundID, ( orignPrgCtx ) ? orignPrgCtx.fUserID : prgCtx.fUserID )
		assoc res = $SSCOMMON.Utils.execSQL( prgCtx, this, sqlStr, true )
		if( res.ok )
			return .ok()
		else
			return .err( str.format( "DIGITALCATALOG::Utils::DCUtils->addProjectToQueue: ( %1 ) ",
						res.errMsg ) )
		end
	end
	
	function assoc getAttrsFromTemplate( object prgCtx, integer templateID )
		
		dynamic node = DAPI.GetNodeByID( prgCtx.DapiSess(), templateID )
		assoc result
		if( isError( node ) )
			return .err( str.format( "DIGITALCATALOG::Utils::DCUtils::getAttrsFromTemplate->Error: ( %1 )", Error.ErrorToString( node ) ) )
		end
		object llnode = $LLIApi.LLNodeSubsystem.GetItem( node.pSubType )
		assoc nodeData = llnode.NodeCategoriesGet( node )
		dynamic cat, attr, attrData = nodeData.attrData
		List	categories = Assoc.keys( attrData.fDefinitions )
		
		for cat in categories
			assoc buf = attrData.fDefinitions.( cat )
			assoc.Delete( buf, "ValueTemplate" )
			buf.values = {}
			buf.displayValue = undefined
			for attr in buf.Children
				attr.values = {}
				attr.displayValue = undefined
				attr.categoryKey = cat
			end
			result.( str.string( cat[1] ) ) = buf
		end
		
		return .ok( result )
	end
	
	function assoc getAttrDefByID( object prgCtx, integer catID, integer attrID )
		assoc catData = .getCategoryDefinition( prgCtx, catID )
		if( !catData.ok )
			return .err( str.format( "DIGITALCATALOG::Utils::DCUtils::getAttrDefByID->Error: ( %1 )", catData.errMsg ) )
		end
		if( !isFeature( catData.data.data, attrID ) )
			return .err( str.format( "DIGITALCATALOG::Utils::DCUtils::getAttrDefByID->Error: ( %1 )", str.format( "Attribute ID:%1 isn't exist in Category ID:", attrID, catID ) ) )
		end
		dynamic data = catData.data.data
		data.( attrID ).values = {}
		//assoc dv = $KPODICTIONARIES.Utils.GetAttrDisplayValue(
			//			prgCtx, attr_d.DictionaryID,
			//			attr_v.Values[ 1 ], attr_d.dictionaryTableName,
			//			attr_d.CurrentPrimaryKey, undefined ) 
		data.( attrID ).displayValue = undefined
		data.( attrID ).categoryKey = { catID, catData.data.verNum }
		data.( attrID ).definitionName = catData.data.definitionName
		data.( attrID ).IsExtensionAttr = 0;
		return .ok( data.( attrID ) )
	end
	
	function assoc getExtAttrDefByID( object prgCtx, integer catID, integer attrID )
		assoc catExtData = .getExtCategoryDefinition( prgCtx, catID )
		if( !catExtData.ok )
			return .ok()
		end
		if( length( catExtData.data ) == 0 )
			return .err( str.format( "DIGITALCATALOG::Utils::DCUtils::getExtAttrDefByID->Error: ( %1 )", str.format( "Attribute ID:%1 isn't exist in Ext Category ID:", attrID, catID ) ) )
		end
		assoc catData = .getCategoryDefinition( prgCtx, catID )
		if( !catData.ok )
			return .err( str.format( "DIGITALCATALOG::Utils::DCUtils::getAttrDefByID->Error: ( %1 )", catData.errMsg ) )
		end
		
		assoc defData = $DIGITALCATALOG.ExtUtils.getExtDef( prgCtx, catID, attrID )
		if( !defData.ok )
			return .err( str.format( "DIGITALCATALOG::Utils::DCUtils::getExtAttrDefByID->Error: ( %1 )" ), defData.errMsg )
		end
		
		dynamic data = catExtData.data
		boolean found = false
		dynamic attrRec
		for attrRec in Data
			if( attrRec.ID == attrID )
				found = true
			end
		end
		if( !found )
			return .ok()
		end
		assoc attr = Assoc.FromRecord( attrRec )
		attr.values = {}
		
		attr.displayValue = undefined
		attr.categoryKey = { catID, catData.data.verNum }
		attr.definitionName = catData.data.definitionName
		attr.Definition = Web.FromJSON( defData.data[1][1] )
		attr.IsExtensionAttr = 1;
		return .ok( attr )
	end
	
	function Assoc getInitDataForCreateWFTab( Object prgCtx, Object admPrgCtx, dapinode node, integer mapID, integer taskID = undefined )
		
		assoc	data = Assoc.CreateAssoc()
		
		data.fWFStatusButtons = {}
		data.fWFSttepObjAttr = Assoc.CreateAssoc()
		
		assoc	WFStatusData = $kpowfextention.WFUtils.getWFStatusData( prgCtx, node.pID, mapID ),
				currentTaskWFStatusData = $kpowfextention.WFUtils.getWFStatusData( prgCtx, node.pID, mapID, taskID )
		
		if( currentTaskWFStatusData.ok && length( currentTaskWFStatusData.data ) > 0 )
			data.currentWFStatusData = currentTaskWFStatusData.data[1]
		else
			data.currentWFStatusData = Assoc.CreateAssoc()
		end
		if( WFStatusData.ok && length( WFStatusData.data ) > 0 )
			
			data.fWFStatusData = WFStatusData.data[1]
			data.fWFStatusData.comment = $kpowfextention.WFUtils.getTaskComment( prgCtx, data.fWFStatusData.WorkID, data.fWFStatusData.SubWorkID, data.fWFStatusData.TaskID )
			data.fWFStatusData.commentsHistory = $kpowfextention.WFUtils.getTaskCommentHistory( prgCtx, data.fWFStatusData.WorkID, data.fWFStatusData.SubWorkID, data.fWFStatusData.TaskID )
			assoc buttonsData = $kpowfextention.WFUtils.getActionWFButtons( prgCtx, data.fWFStatusData )
			if( buttonsData.ok )
				data.fWFStatusButtons = buttonsData.data
			end
			
			assoc attrs = .getWFSttepObjAttr( admPrgCtx, node, mapID, ( taskID ) ? taskID : data.fWFStatusData.TaskID )
			if( attrs.ok )
				data.attrsObj = attrs.data
			end
		else
			data.fWFStatusData = Assoc.CreateAssoc()
		end
		
		return .ok( data )
	end
	
	script getWFSttepObjAttr
		
		function assoc getWFSttepObjAttr( object prgCtx, dapinode node, integer mapID, integer StepID )
			
			boolean	found = false
			dynamic	mapCat, ms = $DIGITALCATALOG.DCUtils.getMappingSettings( prgCtx )
			dynamic	cs = $DIGITALCATALOG.DCUtils.getCommonSettings( prgCtx )
			
			for mapCat in ms.categoriesMap
				if( mapCat.stepID == StepID )
					found = true
					break
				end
			end
			
			object llnode = $LLIApi.LLNodeSubsystem.GetItem( node.pSubType )
			assoc extCatObj, nodeData = llnode.NodeCategoriesGet( node )
			Dynamic cat, stepCat, generalCat, attrData = nodeData.attrData
			List	categories = Assoc.keys( attrData.fDefinitions )
			
			for cat in categories
				assoc extCatData = $DIGITALCATALOG.ExtUtils.getNodeExtDef( prgCtx, cat[1], node.pID )
				if( extCatData.ok )
					extCatObj.( Str.String( cat[1] ) ) = extCatData.data
				end
				if( cat[1] == mapCat.categoryID )
					stepCat = cat
				end
				if( cat[1] == cs.MDRGeniralID )
					generalCat = cat
				end
				prepareAttrData( prgCtx, attrData, cat )
			end
			
			//assoc extCategoriesData = .getExtCategoriesData( prgCtx, node )
			
			return .ok( assoc{
						"extCatObj" : extCatObj,
						"categories" : attrData.fDefinitions,
						"stepCat" : stepCat,
						"generalCat" : generalCat,
						"found" : found
					} )
		end
		
		function assoc getExtCategoriesData( object prgCtx, dapinode node )
			//$DIGITALCATALOG.ExtUtils.getExtDef( prgCtx, r.catID, r.attrID )
			return .ok()
		end
		
		function void prepareAttrData( object prgCtx, dynamic attrData, list cat )
			Dynamic attr_d, attr_v
			for attr_d in attrData.fDefinitions.( cat ).Children
				for attr_v in attrData.fData.( cat ).Values[ 1 ]
					if( attr_v.ID == attr_d.ID )
						attr_d.values = attr_v.values
						attr_d.categoryKey = cat
						attr_d.categoryDisplayName = attrData.fDefinitions.( cat ).DisplayName
						attr_d.displayValue = undefined
						
						// For Dependencies Layer
						attr_d.isDisabled = false
						attr_d.isHidden = false
						
						switch attr_d.type
							case 600, 601, 620, 621
								if( attr_v.Values[ 1 ] )
									assoc dv = $KPODICTIONARIES.Utils.GetAttrDisplayValue(
										prgCtx, attr_d.DictionaryID,
										attr_v.Values[ 1 ], attr_d.dictionaryTableName,
										attr_d.CurrentPrimaryKey, undefined ) 
									if( dv.ok )
										attr_d.displayValue = dv.value
									end
								end
								if( attr_d.type in { 601, 621 } > 0 )
									attr_d.primaryDicts = {}
									assoc primaryDictsData = $KPODICTIONARIES.CascadeUtils.getPrimaryDicts( prgCtx, attr_d.DictionaryID )
									if( primaryDictsData.ok && length( primaryDictsData.data ) >0 )
										attr_d.primaryDicts = primaryDictsData.data
									end
									attr_d.secondaryDicts = {}
									assoc secondaryDictsData = $KPODICTIONARIES.CascadeUtils.getSecondaryDicts( prgCtx, attr_d.DictionaryID )
									if( secondaryDictsData.ok && length( secondaryDictsData.data ) > 0 )
										attr_d.secondaryDicts = secondaryDictsData.data
									end
								end
							end
						end
						break
					end
				end
			end
		end
	endscript
	
	function assoc getDocumentsByPrType( object prgCtx, integer prTypeID, dynamic cs = undefined, boolean onlyEnabled = false, dynamic filters = assoc{} )
		
		if( isUndefined( cs ) )
			cs = $DIGITALCATALOG.DCUtils.getCommonSettings( prgCtx )
			if( isError( cs ) )
				
				return .err( str.format( "DIGITALCATALOG::Utils::DCUtils->getDocumentsByPrType[ Get Common Settings ]: ( %1 ) ",
						Error.ErrorToString( cs ) ) )
			end
		end
		string sqlStr = "with DTreeData as " + \
			"( select dt.DataID, dt.ParentID, dt.OwnerID, dt.Name, dt.SubType from DTree dt ), " + \
			
			"attrsMaxVers as " + \
			"( select ad.ID, MAX(ad.VerNum) VerNum from LLAttrData ad group by ad.ID ), " + \
			
			"defAttrsMaxVers as " + \
			"( select ad.ID, MAX(ad.DefVerN) DefVerN from LLAttrData ad group by ad.ID ) " + \
			
			"select distinct dt.DataID, dt.Name, pt.Attr_ProjectType, disc.Attr_Discipline/*, docs.Attr_DocumentType*/, 0 [Attr_DocumentType], ad30.ValInt [Disabled], settings.Settings [Settings] from DTreeData dt " + \
			"left join DTreeAncestors an1 on an1.AncestorID = %1 and dt.DataID = an1.DataID " + \
			"left join attrsMaxVers ad15 on ad15.ID = dt.DataID  left outer join defAttrsMaxVers ad16 on ad15.ID = ad16.ID " + \
			"left join LLAttrData ad17 on ad15.ID = ad16.ID and ad15.VerNum = ad17.VerNum " + \
			
			"left join attrsMaxVers ad20 on ad20.ID = dt.DataID " + \
			"left outer join defAttrsMaxVers ad21 on ad20.ID = ad21.ID " + \
			"left join LLAttrData ad22 on ad20.ID = ad21.ID and ad20.VerNum = ad22.VerNum " + \
			
			//"left join attrsMaxVers ad25 on ad25.ID = dt.DataID " + \
			//"left outer join defAttrsMaxVers ad26 on ad25.ID = ad26.ID " + \
			//"left join LLAttrData ad27 on ad25.ID = ad26.ID and ad25.VerNum = ad27.VerNum " + \
			
			"left join attrsMaxVers ad28 on ad28.ID = dt.DataID " + \
			"left outer join defAttrsMaxVers ad29 on ad28.ID = ad29.ID " + \
			"left join LLAttrData ad30 on ad30.ID = ad29.ID and ad28.VerNum = ad30.VerNum " + \
			
			"left join KPO_WHU_ProjectTypes pt on pt.Attr_RecordID = ad17.ValInt " + \
			"left join KPO_WHU_Disciplines disc on disc.Attr_RecordID = ad22.ValInt " + \
			//"left join KPO_WHU_DocumentTypes docs on docs.Attr_RecordID = ad27.ValInt " + \
			
			"left join KPO_DDCatalog_Settings settings on settings.NodeID = dt.DataID " + \
			
			"where   an1.AncestorID is not null and dt.SubType = 144 " + \
			"and  (  ad17.ID = dt.DataID and ad17.DefID = %2 and ad17.AttrID = %3 and ad17.ValInt = %6 )/*Project Type*/ " + \
			"and  (  ad22.ID = dt.DataID and ad22.DefID = %2 and ad22.AttrID = %4 )/*Discipline*/ " + \
			//"and  (  ad27.ID = dt.DataID and ad27.DefID = %2 and ad27.AttrID = %5 )/*Documens Type*/ " + \
			"and  (  ad30.ID = dt.DataID and ad30.DefID = %2 and ad30.AttrID = %7 )/*Disabled*/ "
		
		if( length( Assoc.Keys( filters ) ) > 0 )
			
			dynamic f
			for f in  Assoc.Keys( filters )
				switch f
					case "projectType"
						sqlStr += " and lower( pt.Attr_ProjectType ) like ('%%"  + Str.Lower( filters.( f ) ) + "%%') "
					end
					case "discipline"
						sqlStr += " and lower( disc.Attr_Discipline ) like ('%%"  + Str.Lower( filters.( f ) ) + "%%') "
					end
					case "documentType"
						sqlStr += "" //" and lower( docs.Attr_DocumentType ) like ('%%"  + Str.Lower( filters.( f ) ) + "%%') "
					end
					case "document"
						sqlStr += " and lower( dt.Name ) like ('%%"  + Str.Lower( filters.( f ) ) + "%%') "
					end
				end
			end
		end
		if( onlyEnabled )
			sqlStr += " and  ad30.ValInt=0 "
		end
		sqlStr += " order by disc.Attr_Discipline, dt.Name asc"
			
		sqlStr = str.format( sqlStr, 
			cs.DCRootID,
			cs.DCCategoryID,
			cs.PTAttributeID,
			cs.DisciplineAttributeID,
			cs.DocTypeAttributeID,
			prTypeID,
			cs.DisabledAttributeID )
		assoc res = $SSCOMMON.Utils.execSQL( prgCtx, this, sqlStr, false )
		if( !res.ok )
			return .err( str.format( "DIGITALCATALOG::Utils::DCUtils->getDocumentsByPrType[ Wrong SQL statement ]: ( %1 ) ",
						sqlStr ) )
		end
		integer i = 1
		RecArray.AddField( res.data, "isWTM" )
		for( i = 1; i <= length( res.data ); i += 1 )
			res.data[ i ].isWTM = false
			dynamic settings = res.data[ i ].Settings
			if( settings )
				settings = Web.FromJSON( settings )
				if( settings )
					res.data[ i ].isWTM = settings.runWTM
				end
			end
		end
		return .ok( res.data )
	end
	
	function assoc getChildren( object prgCtx, integer parentID, list subtypes )
		
		string sqlStr = "select DataID, Name from DTree where ParentID = %1 and SubType in ( %2 ) and Deleted = 0"
		sqlStr = str.format( sqlStr, parentID, Str.Join( subtypes, ', ' ) )
		assoc res = $SSCOMMON.Utils.execSQL( prgCtx, this, sqlStr, false )
		if( !res.ok )
			return .err( str.format( "DIGITALCATALOG::Utils::DCUtils->getChildren[ Wrong SQL statement ]: ( %1 ) ",
						sqlStr ) )
		end
		return .ok( res.data )
	end
	
	function assoc getPrTypesData( object prgCtx )
		
		string sqlStr = "select pt.Attr_RecordID DataID,  pt.Attr_ProjectType Name from KPO_WHU_ProjectTypes pt"
		sqlStr = str.format( sqlStr )
		assoc res = $SSCOMMON.Utils.execSQL( prgCtx, this, sqlStr, false )
		if( !res.ok )
			return .err( str.format( "DIGITALCATALOG::Utils::DCUtils->getPrTypesData[ Wrong SQL statement ]: ( %1 ) ",
						sqlStr ) )
		end
		return .ok( res.data )
	end
	
	function assoc getCatListByObjID( object prgCtx, integer objID )
		dynamic  node = DAPI.GetNodeByID( prgCtx.DapiSess(), objID )
		list result
		if( isError( node ) )
			return .err( str.format( "DIGITALCATALOG::Utils::DCUtils::getCatListByObjID->Error: ( %1 )", Error.ErrorToString( node ) ) )
		end
		object llnode = $LLIApi.LLNodeSubsystem.GetItem( node.pSubType )
		assoc nodeData = llnode.NodeCategoriesGet( node )
		Dynamic cat, attrData = nodeData.attrData
		List	categories = Assoc.keys( attrData.fDefinitions )
		for cat in categories
			result = list.SetAdd( result, assoc{"id":cat[1], "name":attrData.fDefinitions.( cat ).DisplayName } ) 
		end
		return .ok( result )
	end
	
	function assoc getDCSettingsByNode( object prgCtx, integer nodeID )
		string sqlStr = "select [Settings] from [KPO_DDCatalog_Settings] where [NodeID]=%1"
		sqlStr = Str.Format( sqlStr, nodeID )
		assoc res = $SSCOMMON.Utils.execSQL( prgCtx, this, sqlStr, false )
		if( !res.ok )
			return .err( str.format( "DIGITALCATALOG::Utils::DCUtils::getDCSettingsByNode( %1 )->Error executing SQL ( %2 ). Error: %3", nodeID, sqlStr, res.errMsg ) )
		end
		return .ok( res.data )
	end
	
	function assoc getAllAttrsDataForDocument( object prgCtx, integer nodeID )
		/*
		attributeID = xs[ i ].attributeID
		categoryID = xs[ i ].categoryID
		attributeType = xs[ i ].attributeType // 1 - Standart
		documentType = xs[ i ].documentType // Production, Reinjection, ...
		*/
		string sqlStr = "select " + \
			"AttrID attributeID, DefID categoryID, " + \ 
			"1 attributeType, " + \
			"100000 documentType, " + \
			"DefVerN, " + \
			"VerNum " + \
		
		"from LLAttrData l " + \
		"where l.ID = %1 and l.ParentKeyID != -1 " + \
			"and DefVerN = ( select max( DefVerN) from LLAttrData where ID=%1 and DefID = l.DefID and AttrID = l.AttrID ) " + \
			"and VerNum = ( select max( VerNum) from LLAttrData where ID=%1 and DefID = l.DefID and AttrID = l.AttrID )"
		sqlStr = str.format( sqlStr, nodeID )
		assoc res = $SSCOMMON.Utils.execSQL( prgCtx, this, sqlStr, false )
		if( !res.ok )
			return .err( str.format( "DIGITALCATALOG::Utils::DCUtils->getAllAttrsDataForDocument[ Wrong SQL statement ]: ( %1 ) ",
						sqlStr ) )
		end
		return assoc{ "ok" : true, "attributesMap" : res.data }
	end
	
	function dynamic getXLSXSettings( object prgCtx )
		
		return CAPI.IniGet( prgCtx.fDbConnect.fLogin, 'DCCATALOG', 'XLSXSettings' )
	end
	
	function dynamic getCommonSettings( object prgCtx )
		
		return CAPI.IniGet( prgCtx.fDbConnect.fLogin, 'DCCATALOG', 'CommonSettings' )
	end
	
	function dynamic getMappingSettings( object prgCtx )
		
		return CAPI.IniGet( prgCtx.fDbConnect.fLogin, 'DCCATALOG', 'MappingSettings' )
	end
end