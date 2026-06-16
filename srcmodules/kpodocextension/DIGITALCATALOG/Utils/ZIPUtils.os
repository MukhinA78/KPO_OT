package DIGITALCATALOG::Utils

public Object ZIPUtils inherits DIGITALCATALOG::DIGITALCATALOGRoot
	
	script createZip
		
		function assoc execute( object prgCtx = undefined, integer prCompaundID = 9113006, String rootName = '\\Documents List' )
			
			assoc res = createZip( prgCtx, prCompaundID, rootName )
			if( res.ok )
				$DIGITALCATALOG.CompletionUtils.setStatus( prgCtx, prCompaundID, 4 )
			else
				$DIGITALCATALOG.CompletionUtils.setStatus( prgCtx, prCompaundID, 7, res.errMsg )
			end
			
			return res
		end
		
		function assoc createZip( object prgCtx = undefined, integer compaundID = 9113006, String rootName = '\\Documents List' )
			
			Dynamic jRes
			
			if( !isDefined( prgCtx ) )
				prgCtx = $SSCommon.Utils.getAdminPrgCtx()
			end
			dynamic	cs = $DIGITALCATALOG.DCUtils.getCommonSettings( prgCtx )
			if( !isFeature( cs, "SupportingMaterialsFolderName" ) || isUndefined( cs.SupportingMaterialsFolderName ) )
				return .err( str.format( "DIGITALCATALOG::Utils::ZIPUtils->createZip: ( %1 ) ",
						"Incorrect settings. Field 'SupportingMaterialsFolderName' not filled." ) )
			end
			if( !isFeature( cs, "DocListZIPFileName" ) || isUndefined( cs.DocListFileName ) )
				return .err( str.format( "DIGITALCATALOG::Utils::ZIPUtils->createZip: ( %1 ) ",
						"Incorrect settings. Field 'Document List XLSX File Name' not filled." ) )
			end
			
			JavaObject wsClient
			wsClient = JavaObject.New( "ru.KPOZIP.KZip", {} )
			if IsError(wsClient)
				return .err( str.format( "DIGITALCATALOG::Utils::ZIPUtils->createZip: ( %1 ) ",
						 "JAVA ERROR. " + Str.String( wsClient ) ) )
			end
			
			string sqlStr = "with Recursive( DataID, SubType, ParentID, Name ) " + \
				"as ( " + \
				"	select DataID, SubType, ParentID, cast( '%2' as nvarchar(max) ) from DTree dt " + \
				"	where dt.DataID = %1 " + \
				"	union all " + \
				"	select dt.DataID, dt.SubType, dt.ParentID, cast( ( replace( rdt.[Name], '/', '_' ) + '\\' + replace( dt.Name, '/', '_' ) ) as nvarchar(max) ) from DTree dt " + \
				"	join Recursive rdt on dt.ParentID = rdt.DataID " + \
				"	where dt.DataID != rdt.ParentID " + \
				") " + \
				"select r.DataID, replace( r.[Name], '" + '"' + "', '''''' ) Path from Recursive r where r.SubType = 144; "
				
			sqlStr = str.format( sqlStr, compaundID, rootName )
			assoc res = $SSCOMMON.Utils.execSQL( prgCtx, this, sqlStr )
			if( !res.ok )
				return .err( str.format( "DIGITALCATALOG::Utils::ZIPUtils->createZip[ Get Doocuments ]: SQL ( %1 ). Error: ( %2 ) ",
						sqlStr, res.errMsg ) )
			end
			
			RecArray filePaths = res.data
			res = .createTmpFolderStructure( prgCtx, compaundID, rootName )
			if( !res.ok )
				return .err( str.format( "DIGITALCATALOG::Utils::ZIPUtils->createZip[ createTmpFolderStructure ]: ( %1 ) ",
						res.errMsg ) )
			end
			
			string uuid = res.data
			string rootPath = $KERNEL.SystemPreferences.GetPrefGeneral( "OTHOME",".\\" ) + "\\temp\\" + uuid
			integer i = 1
			for( i = 1; i<=length( filePaths ); i+=1 )
				res = .downloadDocToTmpFolder( prgCtx, filePaths[ i ].DataID, rootPath + filePaths[ i ].Path )
				if( !res.ok )
					jRes = wsClient.InvokeMethod( "DeletePath", { rootPath } )
					if IsError(jRes)
						return .err( str.format( "DIGITALCATALOG::Utils::ZIPUtils->createZip[ downloadDocToTmpFolder ]: ( %1 ) ",
							"JAVA ERROR. " + Str.String( jRes ) ) )
					end
					return .err( str.format( "DIGITALCATALOG::Utils::ZIPUtils->createZip[ JAVA DeletePath 1 ]: ( %1 ) ",
							res.errMsg ) )
				end
			end
			
			jRes = wsClient.InvokeMethod( "ZipFolder", { rootPath + rootName, rootPath + rootName + ".zip", false } )
			if IsError(jRes)
				jRes = wsClient.InvokeMethod( "DeletePath", { rootPath } )
				if IsError(jRes)
					return .err( str.format( "DIGITALCATALOG::Utils::ZIPUtils->createZip[ JAVA DeletePath 2 ]: ( %1 ) ",
							"JAVA ERROR. " + Str.String( jRes ) ) )
				end
			end
			
			res = .uploadDocToTmpFolder( prgCtx, compaundID, rootPath + rootName + ".zip", cs )
			
			jRes = wsClient.InvokeMethod( "DeletePath", { rootPath } )
			if IsError(jRes)
				return .err( str.format( "DIGITALCATALOG::Utils::ZIPUtils->createZip[ JAVA DeletePath 3 ]: ( %1 ) ",
							"JAVA ERROR. " + Str.String( jRes ) ) )
			end
			if ( !jRes.ok )
				//return .err( "JAVA ERROR. " + jRes.errMsg )
			end
			return .ok()
		end
	endscript
	
	function assoc uploadDocToTmpFolder( object prgCtx, integer compaundID, String path, dynamic cs )
		
		assoc res, smFolder = $DIGITALCATALOG.Utils.getFolder( prgCtx, compaundID, cs.SupportingMaterialsFolderName )
		if( !smFolder.ok )
			return .err( str.format( "DIGITALCATALOG::Utils::ZIPUtils->uploadDocToTmpFolder[ getFolder ]: ( %1 ) ",
						"Error getting supporting materials folder." ) )
		end
		
		integer parentID = smFolder.data.pID
		
		DAPINODE parentNode = DAPI.GetNodeById( 	prgCtx.DapiSess(),\
													DAPI.BY_DATAID,\
													parentID )
												
		if IsError(parentNode) || IsUndefined(parentNode)
			return .err( str.format( "DIGITALCATALOG::Utils::ZIPUtils->uploadDocToTmpFolder[ Get Parent ]: ( %1 ) ",
						"Can't find parent node by ID:" + Str.String( parentNode ) ) )
		end
		
		string extension = Str.Elements( path, "." )[ length( Str.Elements( path, "." ) ) ]
		dynamic mimeType = $WebDsp.MimeTypePkg.GetFileExtMimeType( extension )
		mimeType = Str.Trim( mimeType )
		
		assoc createInfo = Assoc.CreateAssoc()
		Str.ReplaceAll(path, '\\\\', '\')
		createInfo.versionFile = WEB.decodeForURL( path )
		createInfo.fileType = extension
		createInfo.mimeType = mimeType
		
		object llNode
		llNode = $LLIAPI.LLNodeSubSystem.GetItem(144)
		if IsError(llNode) or IsUndefined(llNode)
			return .err( str.format( "DIGITALCATALOG::Utils::ZIPUtils->uploadDocToTmpFolder: ( %1 ) ",
						"Error getting LLnode (144)" ) )
		else
			assoc dlNodeData = .getDocumentsZipNode( prgCtx, parentID, cs )
			if( !dlNodeData.ok )
				return .err( str.format( "DIGITALCATALOG::Utils::ZIPUtils->uploadDocToTmpFolder[ getDocumentsZipNode ]: ( %1 ) ",
						dlNodeData.errMsg ) )
			end
			dynamic dlNode = dlNodeData.data
			res = llNode.NodeAddVersion( dlNode, createInfo)
			if !res.ok
				return .err( str.format( "DIGITALCATALOG::Utils::ZIPUtils->uploadDocToTmpFolder[ NodeAddVersion ]: ( %1 ) ",
						res.errMsg ) )
			end
		end
		
		return .ok()
	end
	
	function assoc getDocumentsZipNode( Object prgCtx, integer parentID, dynamic cs )
		
		string sqlCheck = "select DataID from DTree where ParentID = %1 and SubType = 144 and Name=N'%2'"
		sqlCheck = str.format( sqlCheck, parentID, cs.DocListZIPFileName )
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
			
			res = llnode.NodeAlloc( parentNode, cs.DocListZIPFileName, allocInfo, undefined )
			
			if (res.ok)
				repNode = res.node
				inheritNode = res.inheritNode
			else
				return .err( str.format( "DIGITALCATALOG::Utils::ZIPUtils->getDocumentsZipNode[ Node Alloc ]: ( %1 ) ",
						res.errMsg ) )
			end
			createInfo.InheritNode = inheritNode
			
			// Create the node (finally!)
			res = llnode.NodeCreate( repNode, parentNode, createInfo, FALSE, undefined )
			if (!res.ok)
				return .err( str.format( "DIGITALCATALOG::Utils::ZIPUtils->getDocumentsZipNode[ Node Create ]: ( %1 ) ",
						"Error creating Document List node." ) )
			end
		end
		
		return .ok( repNode )
	end
	
	function assoc downloadDocToTmpFolder( object prgCtx, integer documentID, String path )
		
		dynamic node = DAPI.GetNodeByID( prgCtx.DapiSess(), documentID )
		if( isError( node ) )
			return .err( str.format( "DIGITALCATALOG::Utils::ZIPUtils->downloadDocToTmpFolder[ Get Node ]: ( %1 ) ",
						Error.ErrorToString( node ) ) )
		end
		
		dynamic	version = DAPI.GetVersion( node, DAPI.VERSION_GET_CURRENT  )
		if IsError( version )
			return .err( str.format( "DIGITALCATALOG::Utils::ZIPUtils->downloadDocToTmpFolder[ Get Version ]: ( %1 ) ",
						Error.ErrorToString( version ) ) )
		end
		
		// Run excel utils
		File.Create( path )
		dynamic status = DAPI.FetchVersion( version, path )
		if IsError( status )
			
			return .err( str.format( "DIGITALCATALOG::Utils::ZIPUtils->downloadDocToTmpFolder[ Fetch Version ]: ( %1 ), NodeID : %2 : Path : %3 ",
						Error.ErrorToString( status ), documentID, path ) )
		end
		
		return .ok()
	end
	
	function assoc createTmpFolderStructure( object prgCtx, integer compaundID, string rootName )
		
		if( !isDefined( prgCtx ) )
			prgCtx = $SSCommon.Utils.getAdminPrgCtx()
		end
		assoc dirsData = .getFileListPaths( prgCtx, compaundID, rootName )
		if( !dirsData.ok )
			return .err( str.format( "DIGITALCATALOG::Utils::ZIPUtils->createTmpFolderStructure[ getFileListPaths ]: ( %1 ) ",
						dirsData.errMsg ) )
		end
		JavaObject wsClient
		wsClient = JavaObject.New( "ru.KPOZIP.KZip", {} )
		if IsError(wsClient)
			return .err( str.format( "DIGITALCATALOG::Utils::ZIPUtils->createTmpFolderStructure[ ru.KPOZIP.KZip ]: ( %1 ) ",
						"JAVA ERROR. " + Str.String( wsClient ) ) )
		end 
		string uuid = KPOEXCELUTILS::Root::Utils.newUUID()
		string filePath = $KERNEL.SystemPreferences.GetPrefGeneral( "OTHOME",".\\" ) + "\\temp\\" + uuid
		
		integer i = 1
		for( i = 1; i <= length( dirsData.data ); i+=1 )
			Dynamic jRes = wsClient.InvokeMethod( "CreatePath", { filePath + dirsData.data[ i ].Path } )
			if IsError(jRes)
				return .err( str.format( "DIGITALCATALOG::Utils::ZIPUtils->createTmpFolderStructure[ JAVA CreatePath ]: ( %1 ) ",
						"JAVA ERROR. " + Str.String( jRes ) ) )
			end
		end
		
		return .ok( uuid )
	end
	
	function assoc getFileListPaths( object prgCtx, integer compaundID, String rootName )
		
		if( !isDefined( prgCtx ) )
			prgCtx = $SSCommon.Utils.getAdminPrgCtx()
		end
		
		string sqlStr = "with Recursive( DataID, SubType, ParentID, Name ) " + \
			"as ( " + \
			"	select DataID, SubType, ParentID, cast( '%2' as nvarchar(max) ) from DTree dt " + \
			"	where dt.DataID = %1 " + \
			"	union all " + \
			"	select dt.DataID, dt.SubType, dt.ParentID, cast( ( replace( rdt.[Name], '/', '_' ) + '\\' + replace( dt.Name, '/', '_' ) ) as nvarchar(max) ) from DTree dt " + \
			"	join Recursive rdt on dt.ParentID = rdt.DataID " + \
			"	where dt.DataID != rdt.ParentID " + \
			") " + \
			"select r.DataID, replace( r.[Name], '" + '"' + "', '''''' ) + '\\' Path from Recursive r where r.SubType = 0; "
			
		sqlStr = str.format( sqlStr, compaundID, rootName )
		assoc res = $SSCOMMON.Utils.execSQL( prgCtx, this, sqlStr )
		if( res.ok )
			return .ok( res.data )
		end
		return .err( str.format( "DIGITALCATALOG::Utils::ZIPUtils->getFileListPaths: ( %1 ) ",
						res.errMsg ) )
	end
	
	function void testZip()
		JavaObject wsClient
		wsClient = JavaObject.New( "ru.KPOZIP.KZip", {} )
		if IsError(wsClient)
			echo("JAVA ERROR. " + Str.String( wsClient ) )
		end 
		//Dynamic jRes = wsClient.InvokeMethod( "ZipFolder", { "C:\\tmp\\pawdpatches_РУС", "C:\\tmp\\pawdpatches.zip" } )
		Dynamic jRes = wsClient.InvokeMethod( "UnZip", { "C:\\tmp\\pawdpatches.zip", "C:\\tmp\\1" } )
		if IsError(jRes)
			echo("JAVA ERROR. " + Str.String( jRes ) )
		else
			echo( jRes.data )
		end
		
	end
end
