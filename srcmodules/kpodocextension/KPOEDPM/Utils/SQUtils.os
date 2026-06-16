package KPOEDPM::Utils

public Object SQUtils inherits KPOEDPM::KPOEDPMRoot
	
	function Assoc getSQRegisterProperties( String dataType, Boolean isAdmin )
		
		Assoc		retVal = Assoc{ "ok": true, "errMsg": "", "properties": Assoc.CreateAssoc() }
		Assoc		properties = Assoc.CreateAssoc()

		switch dataType
			case "FullRegister"
				
				properties.Title = 'SQ Register (admin)'
				properties.MainFilters = {}
				properties.MainActions = {}
				properties.RowActions = {}
				properties.Columns = {}
				
			end
			
			default
				retVal.ok = false
				retVal.errMsg = Str.Format( "Unexpected data type: '%1'", dataType )
			end
		end
		
		return retVal
	end
	
	function Assoc addRevisionDocVersion( Object prgCtx, Integer revisionID, Assoc fileInfo )
		
		Assoc		retVal = Assoc{ "ok": true, "errMsg": "" }
		Assoc		versionInfo  = Assoc.CreateAssoc()
		DAPINODE	node = DAPI.GetNodeByID( prgCtx.DapiSess(), DAPI.BY_DATAID, revisionID )
		DAPIVERSION	ver
		Dynamic		status
		Object		llnode = $LLIApi.LLNodeSubsystem.GetItem( node.pSubType )
		
		ver = DAPI.AllocVersion( CAPI.Parent( node ) )
		if isError( ver )
			return Assoc{ "ok": false, "errMsg": "Error of new version allocating" }
		end
		
		ver.pMIMEType	= fileInfo.file_content_type
		ver.pFileName 	= fileInfo.file_filename
		
		status = DAPI.AddVersion( node, ver, '', fileInfo.file )
		if isError( status )
			return Assoc{ "ok": false, "errMsg": "Error of new version creating" }
		end
		
		//synchronize with main compound if it is the last revision
		
		
		/*status = llnode.NodeAddVersion( node, versionInfo )
		if !(status.ok)
			retVal.errMsg = [KPOFIN_ERRORS.CannotCreateVersion] + " " + Str.String( status.errMsg )
			retVal.ok = false
		end*/
		
		return retVal
	end
	
	function Assoc addRevisionDocument( Object prgCtx, Integer parentID, Assoc fileInfo, Boolean isMaster = false )
		
		Assoc		retVal = Assoc{ "ok": true, "errMsg": "" }
		String		mimeType
		Integer		intExt
		Assoc		opts
		DAPINODE	parentNode = DAPI.GetNodeByID( prgCtx.DapiSess(), DAPI.BY_DATAID, parentID )
		Dynamic		status
		Object		llNodeDoc = $LLIAPI.LLNodeSubSystem.GetItem( $TypeDocument )
		Assoc		createFileInfo = Assoc.CreateAssoc(), createVerInfo = Assoc.CreateAssoc()
		DAPINODE	allocNode
		
		createFileInfo.filename = fileInfo.file_filename
		intExt = Str.RChr( createFileInfo.filename, "." )
		
		if ( IsDefined( intExt ) )
			createFileInfo.fileType = createFileInfo.filename[ intExt + 1 : ]
		else
			createFileInfo.fileType = undefined
		end
		
		mimeType = $WebDsp.MimeTypePkg.GetFileExtMimeType( createFileInfo.fileType )
		createFileInfo.mimeType = Str.Trim( mimeType )
		createFileInfo.versionFile = fileInfo.file
		createFileInfo.inheritNode = parentNode
		createFileInfo.platform = DAPI.PLATFORM_WINDOWS
		
		if isMaster
			opts = Assoc{"inheritNode":parentNode, "orderingOverride":0}
		else
			opts = Assoc{"inheritNode":parentNode}
		end
		
		CAPICONNECT	con = prgCtx.fDbConnect.fConnection
		CAPI.StartTransaction( con )
		
		status = llNodeDoc.NodeAlloc(
					parentNode,
					Assoc{ "en":createFileInfo.filename },
					opts,
					Undefined
			)

		if !( status.ok )
			CAPI.EndTransaction( con, CAPI.rollback )
			return Assoc{ "ok": false, "errMsg": "Error of new document allocating" }
		end
		
		allocNode = status.node
		
		parentNode.pExAtt1 = undefined
		DAPI.UpdateNode( parentNode, false )
		
		status = llNodeDoc.NodeCreate(
					allocNode,
					parentNode,
					createFileInfo
			)
		
		//status = DAPI.CreateNode( allocNode, parentNode, TRUE )

		if !( status.ok ) //isError(status) //
			CAPI.EndTransaction( con, CAPI.rollback )
			return Assoc{ "ok": false, "errMsg": "Error of new document creating" }
		end

		//Add version
		/*createVerInfo.filename = createFileInfo.filename
		createVerInfo.mimeType = createFileInfo.mimeType
		createVerInfo.VersionFile = createFileInfo.versionFile
		createVerInfo.platform = DAPI.PLATFORM_WINDOWS

		status = llNodeDoc.NodeAddVersion( allocNode, createVerInfo )

		if !( status.ok )
			DAPI.DeleteNode( allocNode )
			CAPI.EndTransaction( con, CAPI.rollback )
			return Assoc{ "ok": false, "errMsg": "Error of new version creating" }
		end*/
		
		parentNode.pExAtt1 = 'R'
		DAPI.UpdateNode( parentNode, false )
		//synchronize with main compound if it is the last revision
		
		CAPI.EndTransaction( con, CAPI.COMMIT )
		return retVal
		
	end
	
	function Assoc delRevisionDocument( Object prgCtx, Integer parentID, Integer nodeID )
		
		Assoc		retVal = Assoc{ "ok": true, "errMsg": "" }
		DAPINODE	node = DAPI.GetNodeByID( prgCtx.DapiSess(), DAPI.BY_DATAID, nodeID )
		DAPINODE	parentNode = DAPI.GetNodeByID( prgCtx.DapiSess(), DAPI.BY_DATAID, parentID )
		Object		llNode = $LLIAPI.LLNodeSubSystem.GetItem( node.pSubType )
		Dynamic		status
		
		CAPICONNECT	con = prgCtx.fDbConnect.fConnection
		CAPI.StartTransaction( con )
		
		parentNode.pExAtt1 = undefined
		DAPI.UpdateNode( parentNode, false )
		
		node.pExAtt1 = undefined
		DAPI.UpdateNode( node, false )
		
		status = llNode.NodeDelete( node )
		if !( status.ok )
			CAPI.EndTransaction( con, CAPI.rollback )
			return Assoc{ "ok": false, "errMsg": Str.Format( "Error of the document deleting: %1", status.errMsg ) }
		end
		
		parentNode.pExAtt1 = 'R'
		DAPI.UpdateNode( parentNode, false )
		
		node.pExAtt1 = 'R'
		DAPI.UpdateNode( node, false )
		//synchronize with main compound if it is the last revision
		
		CAPI.EndTransaction( con, CAPI.COMMIT )
		return retVal
		
	end
	
	function Assoc makeReleaseChangeable( Object prgCtx, Integer nodeID )
		
		Assoc		retVal = Assoc{ "ok": true, "errMsg": "" }
		DAPINODE	node = DAPI.GetNodeByID( prgCtx.DapiSess(), DAPI.BY_DATAID, nodeID )
		
		
		node.pExAtt1 = undefined
		DAPI.UpdateNode( node, false )

		return retVal
		
	end
	
end
