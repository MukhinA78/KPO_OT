package KPOHR::AdminRequestHandlers::Settings::Run

public object runCopyDoc inherits KPOHR::#'KPOHR AdminLLRequestHandler'#
	override	Boolean	fEnabled = true
	override 	List fPrototype = {
					{ "data",StringType, "Data for copy", false, Undefined }
				}
	override function Dynamic Execute( \
		Dynamic		ctxIn, \
		Dynamic		ctxOut, \
		Record		r )
		
		Object		prgCtx		=	.PrgSession()
		r.data[1] = "["
		r.data[length(r.data)] = "]"
		dynamic data = Web.FromJSON( r.data )
		integer i = 1
		assoc	ret = assoc{ "ok" : true }, settings = $KPOHR.SettingsUtils.getOldDataMigrateSettings( prgCtx )
		list resList = {}
		assoc resInfo = Assoc{"src":Undefined, "target": Undefined, "res":Undefined}
		
		for( i = 1; i<=Length( data ); i+=1 )
			prgCtx.fDbConnect.StartTrans()
			integer WSDataID = data[i].target
			integer srcDocID = data[i].src
			resInfo.src = srcDocID
			resInfo.target = WSDataID
			resInfo.res = ret
			assoc dbRes
			dynamic wsNode, srcDoc, newNode
			wsNode = DAPI.GetNodeByID( prgCtx.DSession().fSession, DAPI.BY_DATAID, -WSDataID )
			if( isError( wsNode ) ) 
				ret.ok = false
				ret.errMsg = "WS: " + Error.ErrorToString( wsNode )
				resInfo.res = ret
				resList = {@resList, resInfo}
				prgCtx.fDBConnect.EndTrans( false )
				continue
			end
			
			srcDoc = DAPI.GetNodeByID( prgCtx.DSession().fSession, DAPI.BY_DATAID, srcDocID )
			if( isError( wsNode ) ) 
				ret.ok = false
				ret.errMsg = "DOC: " + Error.ErrorToString( srcDoc )
				resInfo.res = ret
				resList = {@resList, resInfo}
				prgCtx.fDBConnect.EndTrans( false )
				continue
			end
			
			string sqlCheck = "select DataID from [DTree] where ABS(ParentID) = ABS(:A1) and Name = :A2 and Deleted = 0"
			sqlCheck = str.format( sqlCheck, wsNode.pID, srcDoc.pName)
			dbRes = $SSCOMMON.Utils.execSQL( prgCtx, this, sqlCheck, false, {wsNode.pID, srcDoc.pName} )
			if( dbRes.ok && length( dbRes.data ) == 0 )
				
				newNode = DAPI.CopyNode( srcDoc, wsNode,  DAPI.COPY_NODE, srcDoc.pName + "_" + Str.String(srcDoc.pID) )
				if IsError( newNode )
					ret.ok = false
					ret.errMsg = "CopyNode: " + str.format("Error copying %1 to %2", srcDoc.pID, wsNode.pID )
					resInfo.res = ret
					resList = {@resList, resInfo}
					prgCtx.fDBConnect.EndTrans( false )
					continue
				else
					
					dynamic wsAttrsNode = DAPI.GetNodeByID( prgCtx.DSession().fSession, DAPI.BY_DATAID, WSDataID ) 
					integer nodeID = newNode.pID
					newNode = DAPI.GetNodeByID( prgCtx.DSession().fSession, DAPI.BY_DATAID, nodeID )
					dynamic llnew = $LLIApi.LLNodeSubsystem.GetItem( newNode.pSubType )
					assoc newNodeData = llnew.NodeCategoriesGet( newNode )
					//
					dynamic llws = $LLIApi.LLNodeSubsystem.GetItem( wsAttrsNode.pSubType )
					assoc wsNodeData = llws.NodeCategoriesGet( wsAttrsNode )
					object wsAttrData = wsNodeData.AttrData
					if( isFeature( wsAttrData, 'fData' ) )
						newNodeData.AttrData.fData = wsAttrData.fData
						newNodeData.AttrData.fDefinitions = wsAttrData.fDefinitions
					end
					dynamic res = llnew.NodeCategoriesUpdate ( newNode, newNodeData.AttrData )
					
					if !res.ok
						ret.ok = false
						ret.errMsg = "copyContent-Update attrs: " + res.errMsg
						resInfo.res = ret
						resList = {@resList, resInfo}
						prgCtx.fDBConnect.EndTrans( false )
						continue
					else
						res = $KPOHR.MigrateUtils.mergeAttrs( prgCtx, newNode.pID, srcDoc.pID, settings )
						$KPOHR.MigrateUtils.putToDocsHistory( prgCtx, srcDoc.pID, nodeID, 1, "success" )
						resList = {@resList, resInfo}
						prgCtx.fDBConnect.EndTrans( true )
					end
				end
			else
				ret.ok = false
				ret.errMsg = "sqlCheck: " + str.string(dbRes)
				resInfo.res = ret
				resList = {@resList, resInfo}
				prgCtx.fDBConnect.EndTrans( false )
				continue
			end
			
		end
		return $SSCOMMON.Utils.sendJSON( ctxOut, this, $SSCOMMON.Utils.toJSON( resList ) )
	end
end
