package KPOFIN::AdminRequestHandlers::Tools

public object uploadFixLocationFile inherits KPOFIN::AdminRequestHandlers::AdminRequestHandler
	override	Boolean	fEnabled = true
	
	override function Dynamic Execute( Dynamic ctxIn, Dynamic ctxOut, Record r )
		Object		prgCtx	 = .PrgSession()
		Dynamic		xr
		string filePath = r.file
		
		Assoc status, trSettings = $KPOFIN.Utils.getTRSettings( prgCtx )
		
		object fileReader = OS.NewTemp(KPOEXCELUTILS::CoreExcel::ExcelTableFileReader)
		status = fileReader.openFile(filePath)
		
		if !status.ok
			return assoc{"ok":false, "errMsg":"Can't read file."}
		end
		integer i = 1
		recarray data 
		for xr in fileReader.data
			
			if i == 1
				data = RecArray.Create( xr )
				i+=1
				continue
			end
			RecArray.AddRecord( data, xr )
		end
		
		fileReader.closeFile()
		OS.Delete(fileReader)
		integer nodeID
		dynamic node, compaundNode
		for xr in data
			if( isDefined( xr.( "Clearing document 68*" ) ) \
				&& xr.( "Clearing document 68*" ) != 'NULL' \
				&& xr.( "Clearing document 68*" ) != 'null' \
				&& xr.( "Clearing document 68*" ) != '')
				// This document potentially exist, move to special subfolder "Previously_Cleared"
				nodeID = Str.StringToInteger( xr.( "ID" ) )
				if( nodeID )
					// get compaund
					node = DAPI.GetNodeByID(prgCtx.DapiSess(), DAPI.BY_DATAID, node.pID )
					if( isError( node) )
						continue
					end
				else
					continue
				end
				compaundNode = DAPI.GetNodeByID(prgCtx.DapiSess(), DAPI.BY_DATAID, node.pParentID )
				if( isError( compaundNode ) )
					continue
				end
				// get parent for move
				assoc pcNodeRes = $KPOFIN.Utils.getChildFolderByName( prgCtx, trSettings.rootfolder_ID, "Previously_Cleared" )
				if( !pcNodeRes.ok )
					continue
				end
				
				dynamic pcNode = pcNodeRes.node
				
				//check exist compaund node
				string	sqlStr = str.format( "select [DataID] from [DTree] where ParentID = %1 and Deleted = 0 and Name = N'%2'",
									pcNode.pID, compaundNode.pName )
				assoc	res = $SSCOMMON.Utils.execSQL( prgCtx, this, sqlStr, false )
				if ( !res.ok )
					continue
				end
				if( res.ok && length( res.data ) > 0 )
					continue
				end
				
				// move compaund
				object llNode = $LLIAPI.LLNodeSubsystem.GetItem( 136 )
				res = llNode.NodeMove( compaundNode, pcNode, compaundNode.pName )
				if( !res.ok )
					continue
				end
			end
		end
		
		assoc ret = assoc{ "ok": true }
		return $SSCOMMON.Utils.sendJSON( ctxOut, this, Web.ToJSON( ret ) )
	end
end
