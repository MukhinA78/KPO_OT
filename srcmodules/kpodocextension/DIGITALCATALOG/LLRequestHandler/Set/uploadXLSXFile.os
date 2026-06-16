package DIGITALCATALOG::LLRequestHandler::Set

public Object uploadXLSXFile inherits DIGITALCATALOG::LLRequestHandler::LLRequestHandler
	override	Boolean	fEnabled = true
	override	List fPrototype =\
			{\
				{ "parentID", IntegerType, "parentID", true },
				{ "callBackFunc", StringType, "callBackFunc", true }
			}
	override function Dynamic Execute(\
			Dynamic		ctxIn, \
			Dynamic		ctxOut, \
			Record		r )
		
		object		prgCtx = .PrgSession()
		
		assoc	res0
		if( !isUndefined( r.parentID ) && r.parentID )
			res0 = .uploadFileToParentID( prgCtx, r )
			if( !res0.ok )
				return .err( ctxOut, res0.errMsg )
			end
		end
		
		if( !isUndefined( r.callBackFunc && r.callBackFunc ) )
			List allSubsystems = $DIGITALCATALOG.XLSXUploaderSubsystem.GetItems()
			Object	subsystem
			for subsystem in allSubsystems
				if( Str.Lower( subsystem.methodName ) == Str.Lower( r.callBackFunc ) )
					assoc subsystemData = subsystem.Execute( prgCtx, r )
					if( !subsystemData.ok )
						return .err( ctxOut, subsystemData.errMsg )
					end
				end
			end
		end
		
		return .ok( ctxOut )
	end
	
	function assoc uploadFileToParentID( Object prgCtx, Record r )
		
		integer		parentID = r.parentID
		
		Assoc fileInfo = Assoc{	'file' : r.file,\
								'file_content_type' : r.file_content_type, \
								'file_filelength' : r.file_filelength, \
								'file_filename' : r.file_filename }
		
		dynamic		cs = $DIGITALCATALOG.DCUtils.getCommonSettings( prgCtx )
		if( !isFeature( cs, "SupportingMaterialsFolderName") || isUndefined( cs.SupportingMaterialsFolderName ) )
			return ._err( "RH::uploadFile[ getCommonSettings ] Error: " + "Incorrect settings. Field 'SupportingMaterialsFolderName' not filled." )
		end
		assoc smFolder = $DIGITALCATALOG.Utils.getFolder( prgCtx, parentID, cs.SupportingMaterialsFolderName )
		if( !smFolder.ok )
			return ._err( "RH::uploadFile[ getFolder ] Error: " + "Error getting supporting materials folder." )
		end
		
		parentID = smFolder.data.pID
		
		DAPINODE parentNode = DAPI.GetNodeById( 	prgCtx.DapiSess(),\
													DAPI.BY_DATAID,\
													parentID )
												
		if IsError(parentNode) || IsUndefined(parentNode)
			return ._err( "RH::uploadFile[ GetNodeById ] Error: " + "Can't find parent node by ID:" + Str.String( parentNode ) )
		end
		
		string sqlStr = "select DataID from DTree where ParentID = %1 and Name = N'%2'"
		sqlStr = str.format( sqlStr, parentID, r.file_filename )
		assoc res = $SSCommon.Utils.execSQL( prgCtx, this, sqlStr )
		if( !res.ok )
			return ._err( str.format( "RH::uploadFile[ Perform SQL ] SQL: ( %1 ) Error: ( %2 )", sqlStr, res.errMsg ) )
		end
		if( res.ok && length( res.data ) > 0 )
			return ._err( "RH::uploadFile[ Check Exist ] Error: " + str.format( "Node with name ( %1 ) already exist.", r.file_filename ) )
		end
		String nodeName = r.file_filename
		
		prgCtx.fDbConnect.StartTrans()
		//******* <<< Only create node >>> *******
		res = .CreateNode( prgCtx, parentNode, nodeName, fileInfo )
		
		if !res.ok
			prgCtx.fDBConnect.EndTrans( false )
			return ._err( "RH::uploadFile[ CreateNode ] Error: " + res.errMsg )
		end
		
		DAPINODE newNode = res.data
		prgCtx.fDBConnect.EndTrans( true )
		
		return ._ok( assoc{ "nodeName": r.uploadedFileName, "nodeID" : newNode.pID, "parentID": parentNode.pID } )
	end
	
	function Assoc CreateNode( object prgCtx, Dynamic parentNode, String nodeName, Assoc fileInfo )
		
		Dynamic res
		if Type(parentNode) == IntegerType
			parentNode = DAPI.GetNodeByID(prgCtx.DapiSess(), DAPI.BY_DATAID, parentNode)
		end
		DAPINODE	newNode, inheritNode = parentNode
		Assoc	createInfo
		Object	WebNode = $WebNode.WebNodes.GetItem( 144 )
		Object	llnode = WebNode.LLNode()
		
		// Allocate the node
		Assoc allocInfo = Assoc.CreateAssoc()
		allocInfo.inheritNode = parentNode
		
		res = llnode.NodeAlloc( parentNode, nodeName, allocInfo, undefined )
		
		if (res.ok)
			newNode = res.node
			inheritNode = res.inheritNode
		else
			return ._err( "RH::SubMethod->CreateNode[ NodeAlloc ]. Error : " + "Allocate node error: " + " " + Str.String( res.errMsg ) )
		end
		createInfo.InheritNode = inheritNode
		
		// Create the node (finally!)
		res = llnode.NodeCreate( newNode, parentNode, createInfo, FALSE, undefined )
		if (!res.ok)
			return ._err( "RH::SubMethod->CreateNode[ NodeCreate ]. Error : " + "Node create error: " + " " + Str.String( res.errMsg ) )
		end
		
		//Add version
		Assoc versionInfo  = Assoc.CreateAssoc()
		versionInfo.filename = fileInfo.file_filename
		//versionInfo.fileType = fileInfo.pFileType //determined automatically
		versionInfo.mimeType = fileInfo.file_content_type
		versionInfo.VersionFile = fileInfo.file
		versionInfo.platform = DAPI.PLATFORM_WINDOWS
		
		res = llNode.NodeAddVersion( newNode, versionInfo )
		if (!res.ok)
			DAPI.DeleteNode(newNode) 
			return ._err( "RH::SubMethod->CreateNode[ NodeAddVersion ]. Error : " + Str.String( res.errMsg ) )
		end
		
		return ._ok( newNode )
	end
end
