package KPOPOSTPREAWARD::LLRequestHandler::save

public Object uploadMoMFile inherits KPOPOSTPREAWARD::LLRequestHandler::LLRequestHandler
	override	Boolean	fEnabled = true
	override	List fPrototype =\
			{\
				{ "parentID", IntegerType, "parentID", false }, \
				{ "scoreId", IntegerType, "scoreId", false }
			}
	override function Dynamic Execute(\
			Dynamic		ctxIn,\
			Dynamic		ctxOut,\
			Record		r )
		
		object		prgCtx = .PrgSession()
					//,admPrgCtx = $SSCommon.Utils.getAdminPrgCtx()
		integer		parentID = r.parentID
		
		assoc cs = $KPOPostPreAward.Utils.getCommonSettings( prgCtx )
		if( !isDefined( cs ) )
			return .err( ctxOut, "Module KPOPostPreAward is't configured." )
		end
		
		assoc retVal = Assoc{"ok":true, "data": assoc{}, "errMsg" : "Undefined error" }
		
		Assoc fileInfo = Assoc{	'file' : r.file,\
								'file_content_type' : r.file_content_type, \
								'file_filelength' : r.file_filelength, \
								'file_filename' : r.file_filename }
		
		
		DAPINODE parentNode = DAPI.GetNodeById(		prgCtx.DapiSess(),\
													DAPI.BY_DATAID,\
													parentID )
												
		if IsError(parentNode) || IsUndefined(parentNode)
			retVal.errMsg = "Can't find parent node by ID:" + Str.String(parentNode)
			return $SSCOMMON.Utils.sendJSON( ctxOut, this, web.ToJSON(retVal) )
		end
		
		string sqlStr = "select DataID from DTree where ParentID = %1 and SubType=144 and Name = N'%2'"
		sqlStr = str.format( sqlStr, parentID, cs.MoMFileName )
		assoc res = $SSCommon.Utils.execSQL( prgCtx, this, sqlStr )
		if( !res.ok )
			return .err( ctxOut, "Upload error:" + res.errMsg )
		end
		DAPINODE newNode
		String nodeName = cs.MoMFileName
		prgCtx.fDbConnect.StartTrans()
		if( res.ok && length( res.data ) > 0 )
			//add new version
			newNode = DAPI.GetNodeByID( prgCtx.DapiSess(), DAPI.BY_DATAID, res.data[ 1 ].DataID )
			Assoc versionInfo  = Assoc.CreateAssoc()
			versionInfo.filename = cs.MoMFileName
			versionInfo.mimeType = "application/pdf"
			versionInfo.VersionFile =  fileInfo.file
			versionInfo.platform = DAPI.PLATFORM_WINDOWS
			Object llnode = $LLIAPI.LLNodeSubsystem.GetItem( 144 )
			res = llnode.NodeAddVersion( newNode, versionInfo )
			if !res.ok
				prgCtx.fDBConnect.EndTrans( false )
				return .err( ctxOut, res.errMsg )
			end
		else
			
			//******* <<< Only create node >>> *******
			res = .CreateNode( prgCtx, parentNode, nodeName, fileInfo )
			
			if !res.ok
				prgCtx.fDBConnect.EndTrans( false )
				return .err( ctxOut, res.errMsg )
			end
			
			newNode = res.value
		end
		prgCtx.fDBConnect.EndTrans( true )		
		return .ok( ctxOut, assoc{ "nodeName": cs.MoMFileName, "nodeID" : newNode.pID, "parentID": parentNode.pID } )
	end
	
	function Assoc CreateNode( object prgCtx, Dynamic parentNode, String nodeName, Assoc fileInfo )
		Assoc retVal = Assoc{ "ok": false, "errMsg": Undefined }
		Dynamic res
		
		if Type(parentNode) == IntegerType
			parentNode = DAPI.GetNodeByID(prgCtx.DapiSess(), DAPI.BY_DATAID, parentNode)
		end
		DAPINODE	inheritNode = parentNode
		Assoc createInfo
		
		DAPINODE newNode
		Object WebNode = $WebNode.WebNodes.GetItem( 144 )
		Object llnode = WebNode.LLNode()
		
		// Allocate the node
		Assoc allocInfo = Assoc.CreateAssoc()
		allocInfo.inheritNode = parentNode
		
		res = llnode.NodeAlloc( parentNode, nodeName, allocInfo, undefined )
		
		if (res.ok)
			newNode = res.node
			inheritNode = res.inheritNode
		else
			retVal.errMsg = "Allocate node error: " + " " + Str.String(res.errMsg)
			return retVal
		end
		createInfo.InheritNode = inheritNode
		
		// Create the node (finally!)
		res = llnode.NodeCreate( newNode, parentNode, createInfo, FALSE, undefined )
		if (!res.ok)
			retVal.errMsg = "Node create error: " + " " + Str.String(res.errMsg)
			return retVal
		end
		retVal.value = newNode
		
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
			retVal.errMsg = "Version create error: " + " " + Str.String( res.errMsg )
			return retVal
		end
		
		retVal.ok = true
		return retVal
	end
end
