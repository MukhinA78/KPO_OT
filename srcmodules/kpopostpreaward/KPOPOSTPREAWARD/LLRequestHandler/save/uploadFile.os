package KPOPOSTPREAWARD::LLRequestHandler::save

public Object uploadFile inherits KPOPOSTPREAWARD::LLRequestHandler::LLRequestHandler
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
		integer		scioreID = r.scoreID,
					parentID = r.parentID
		
		assoc retVal = Assoc{"ok":true, "data": assoc{}, "errMsg" : "Undefined error" }
		assoc parentNodeData = .getParentFolder( prgCtx, parentID, scioreID )
		if( !parentNodeData.ok )
			return $SSCOMMON.Utils.sendJSON( ctxOut, this, web.ToJSON( parentNodeData ) )
		end
		
		Assoc fileInfo = Assoc{	'file' : r.file,\
								'file_content_type' : r.file_content_type, \
								'file_filelength' : r.file_filelength, \
								'file_filename' : r.file_filename }
		
		
		DAPINODE parentNode = DAPI.GetNodeById(		prgCtx.DapiSess(),\
													DAPI.BY_DATAID,\
													parentNodeData.node.pID )
												
		if IsError(parentNode) || IsUndefined(parentNode)
			retVal.errMsg = "Can't find parent node by ID:" + Str.String(parentNode)
			return $SSCOMMON.Utils.sendJSON( ctxOut, this, web.ToJSON(retVal) )
		end
		
		string sqlStr = "select DataID from DTree where ParentID = %1 and Name = N'%2'"
		sqlStr = str.format( sqlStr, parentNodeData.node.pID, r.file_filename )
		assoc res = $SSCommon.Utils.execSQL( prgCtx, this, sqlStr )
		if( !res.ok )
			return .err( ctxOut, "Upload error:" + res.errMsg )
		end
		if( res.ok && length( res.data ) > 0 )
			return .err( ctxOut, "Upload error:" + str.format( "Node with name (%1) already exist.", r.file_filename ) )
		end
		String nodeName = r.file_filename
		
		prgCtx.fDbConnect.StartTrans()
		//******* <<< Only create node >>> *******
		res = .CreateNode( prgCtx, parentNode, nodeName, fileInfo )
		
		if !res.ok
			prgCtx.fDBConnect.EndTrans( false )
			return .err( ctxOut, res.errMsg )
		end
		
		DAPINODE newNode = res.value
		
		string	sqlStrt = "merge [KPO_PPA_ScoresData] as target " + \
					"USING ( select %1 as NodeID, %2 as ItemID ) as source " + \
					" ON ( target.NodeID = source.NodeID and target.ItemID = source.ItemID ) " + \
					" WHEN MATCHED THEN UPDATE SET target.[AttachID]=%4"+ \
					" WHEN NOT MATCHED THEN INSERT " + \
					" ( [NodeID], [ItemID], [Value], [AttachID], [Comments], [Actions] ) " + \
					" VALUES ( %1, %2, %3, %4, N'%5', N'%6' );"
		sqlStr = str.format(	sqlStrt,
								r.parentID, r.scoreId,
								'NULL',
								( parentNode.pID ) ? parentNode.pID: 'NULL',
								'NULL',
								'NULL' )
		res = $SSCOMMON.Utils.execSQL( prgCtx, this, sqlStr, true )
		if !res.ok
			prgCtx.fDBConnect.EndTrans( false )
			return .err( ctxOut, res.errMsg )
		end
		
		prgCtx.fDBConnect.EndTrans( true )
		
		return .ok( ctxOut, assoc{ "nodeName": r.uploadedFileName, "nodeID" : newNode.pID, "parentID": parentNode.pID } )
	end
	
	function assoc getParentFolder( object prgCtx, integer parentID, integer scoreID )
		
		string sqlStr = "select SectionName from KPO_PPA_ScoresMap where ItemID = %1"
		sqlStr = str.format( sqlStr, scoreID )
		assoc res = $SSCOMMON.Utils.execSQL( prgCtx, this, sqlStr, false )
		if( !res.ok )
			return res
		end
		if( length( res.data ) <= 0)
			return assoc{ "ok" : false, "errMsg": "Type of score is't found in Map."}
		end
		
		string name = res.data[1].SectionName
		
		sqlStr = str.format( "select [DataID] from [DTree] where ParentID = %1 and Deleted = 0 and Name = N'%2'",
									parentID, name )
		res = $SSCOMMON.Utils.execSQL( prgCtx, this, sqlStr, false )
		if ( !res.ok )
			return res
		end
		dynamic folder
		if( length( res.data ) > 0 )
			folder = DAPI.GetNodeByID(prgCtx.DapiSess(), DAPI.BY_DATAID, res.data[1].DataID )
			if( isError( folder ) )
				string err = Error.ErrorToString( folder )
				return assoc{ "ok" : false, "errMsg" : err }
			end
			return assoc{ "ok" : true, "errMsg" : "", "node":folder }
		end
		
		dapinode parentNode = DAPI.GetNodeByID(prgCtx.DapiSess(), parentID )
		dapinode	newNode, inheritNode = parentNode
		assoc createInfo
		object WebNode = $WebNode.WebNodes.GetItem( 0 )
		object llnode = WebNode.LLNode()
		
		// Allocate the node
		Assoc allocInfo = Assoc.CreateAssoc()
		allocInfo.inheritNode = parentNode
		
		res = llnode.NodeAlloc( parentNode, name, allocInfo, undefined )
		
		if ( !res.ok )
			return assoc{ "ok" : false, "errMsg" : str.format( "Can not allocate node %1 ",  Str.String( res.errMsg ) ) }
		end
		
		newNode = res.node
		inheritNode = res.inheritNode
		
		createInfo.InheritNode = inheritNode
		
		// Create the node (finally!)
		res = llnode.NodeCreate( newNode, parentNode, createInfo, FALSE, undefined )
		if (!res.ok)
			return assoc{ "ok" : false, "errMsg" : str.format( "Create node error %1 ",  Str.String( res.errMsg ) ) }
		end
		return assoc{ "ok" : true, "errMsg" : "", "node":newNode }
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
