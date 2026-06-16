package KPOINTEGRATIONS::LLRequestHandlers::Reports

public object CreateServerReport inherits KPOINTEGRATIONS::LLRequestHandlers::#'KPOINTEGRATIONS LLRequestHandler'#
	override	Boolean	fEnabled = true
	override	Dynamic	fPrototype = {\
					{ "categoryID", IntegerType, "categoryID", false, Undefined },
					{ "nodeLocation", IntegerType, "nodeLocation", false, Undefined },
					{ "subtypes", ListType, "subtypes", false, Undefined }
				}
	override function Dynamic Execute( \
		Dynamic		ctxIn, \
		Dynamic		ctxOut, \
		Record		r )
		
		Object		prgCtx	= .PrgSession()
		
		Assoc retVal = Assoc{"ok":true, "data":Undefined, "errMsg":Undefined}
		Dynamic res
		
		RecArray data = RecArray.Create({"Year","Type"})
		RecArray.AddRecord(data, {2006, "Test"})
		
		Dynamic rData = Web.FromJSON(r.rData)
		List displAttrs = Web.FromJSON(r.attrs)	// displayed columns attrs
		
		//make header
		
		res = $SSCOMMON.Utils.GetAttrsOfCategory( prgCtx, r.categoryID )
		if !res.ok
			retVal.ok = false
			retVal.errMsg = res.errMsg	
			return $SSCOMMON.Utils.sendJSON( ctxOut, this, web.ToJSON( retVal ) )
		end
		
		list attrsResords = res.value
		attrsResords = { @attrsResords,
			assoc{ "Type" : -100, "ID" : "CreateDate", "DisplayName" : "CreateDate" }, \// Create date
			assoc{ "Type" : -200, "ID" : "ModifyDate", "DisplayName" : "ModifyDate" } // Modify date
		}
		
		assoc dictDataList, setAttrDBResult
		assoc headersData = $kpointegrations.ReportUtils.getReportHeader(
			prgCtx,
			displAttrs,
			attrsResords,
			r.categoryID )
		if( headersData.ok )
			dictDataList = headersData.data.dictDataList
			setAttrDBResult = headersData.data.setAttrDBResult
		else
			return $SSCOMMON.Utils.sendJSON( ctxOut, this, web.ToJSON( headersData ) )
		end
		
		integer nodeLocation = r.nodeLocation
		list subtypes = { 144, 749 }
		if( isDefined( r.subtypes ) && length( r.subtypes ) > 0 )
			subtypes = r.subtypes
		end
		
		String stmt
		assoc sqlData = $kpointegrations.ReportUtils.getReportSql(
			prgCtx, 
			displAttrs,
			dictDataList,
			nodeLocation,
			subtypes,
			rData,
			r.categoryID,
			setAttrDBResult )
			
		if( sqlData.ok  )
			stmt = sqlData.data
		else
			return $SSCOMMON.Utils.sendJSON( ctxOut, this, web.ToJSON( sqlData ) )
		end
		
		// Get current user personal space
		integer pSID = $NGD.Utils.GetMyWorkspaceID( prgCtx )
		assoc reportsFolderData = .getFolder( prgCtx, pSID, "My XLS reports")
		if( !reportsFolderData.ok )
			return $SSCOMMON.Utils.sendJSON( ctxOut, this, web.ToJSON( reportsFolderData ) )
		end
		
		// create new report node
		dapinode parentNode = reportsFolderData.node
		
		string reportName = "my_report_%1_%2_in_process.xlsx"
		string now = Date.DateToString( Date.Now(), '%Y-%m-%d_%H.%M.%S' )
		reportName = str.format( reportName, now, Math.Random( 100000000 ) )
		assoc newNodeData = .createEmtyNode( prgCtx, parentNode, reportName ) 
		
		if( !newNodeData.ok )
			return $SSCOMMON.Utils.sendJSON( ctxOut, this, web.ToJSON( newNodeData ) )
		end
		
		//dapinode reportNode = newNodeData.node
		
		/*
		dynamic settings = CAPI.IniGet( prgCtx.fDbConnect.fLogin, 'KPOINTEGRATIONS', 'ReportsSettings' )
		if( isError(settings) || isUndefined( settings ) )
			return $SSCOMMON.Utils.sendJSON( ctxOut, this, web.ToJSON( assoc{ "ok" : false, "errMsg" : "Reports isn't ajusted." } ) )
		end
		string serverName = settings.CreateXLSXServer
		String url = "/wordtemplatemanager/api/values/document?attrs=" + Web.EncodeForURL($WEBLL.JSONUtils.ToJSON(parsedCategories))
		String response = $SAPDMUTILS.HttpUtils.HttpRequest(serverName, url, 80)
		
		*/
		retVal.ok = true
		retVal.header = headersData.data.header
		retVal.sqlSmt = stmt
		retVal.parent = parentNode.pID
		retVal.errMsg = ""
		
		return $SSCOMMON.Utils.sendJSON( ctxOut, this, web.ToJSON(retVal) )
	end
	
	function assoc getFolder( object prgCtx, integer parentID, string Name )
		
		string sqlStr = str.format( "select [DataID] from [DTree] where ParentID = %1 and Deleted = 0 and Name = N'%2'",
									parentID, name )
		assoc res = $SSCOMMON.Utils.execSQL( prgCtx, this, sqlStr, false )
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
			return assoc{ "ok" : false, "errMsg" : str.format( "Error: %1 ",  Str.String( res.errMsg ) ) }
		end
		
		newNode = res.node
		inheritNode = res.inheritNode
		
		createInfo.InheritNode = inheritNode
		
		// Create the node (finally!)
		res = llnode.NodeCreate( newNode, parentNode, createInfo, FALSE, undefined )
		if (!res.ok)
			return assoc{ "ok" : false, "errMsg" : str.format( "Error: %1 ",  Str.String( res.errMsg ) ) }
		end
		return assoc{ "ok" : true, "errMsg" : "", "node":newNode }
	end
	
	function assoc createEmtyNode( object prgCtx, dapinode parentNode, string Name )
	
		
		dapinode	newNode, inheritNode = parentNode
		assoc createInfo
		object WebNode = $WebNode.WebNodes.GetItem( 144 )
		object llnode = WebNode.LLNode()
		
		// Allocate the node
		Assoc allocInfo = Assoc.CreateAssoc()
		allocInfo.inheritNode = parentNode
		
		assoc res = llnode.NodeAlloc( parentNode, name, allocInfo, undefined )
		
		if ( !res.ok )
			return assoc{ "ok" : false, "errMsg" : str.format( "Error: %1 ",  Str.String( res.errMsg ) ) }
		end
		
		newNode = res.node
		inheritNode = res.inheritNode
		
		createInfo.InheritNode = inheritNode
		
		// Create the node (finally!)
		res = llnode.NodeCreate( newNode, parentNode, createInfo, FALSE, undefined )
		if (!res.ok)
			return assoc{ "ok" : false, "errMsg" : str.format( "Error: %1 ",  Str.String( res.errMsg ) ) }
		end
		return assoc{ "ok" : true, "errMsg" : "", "node":newNode }
	end
end
