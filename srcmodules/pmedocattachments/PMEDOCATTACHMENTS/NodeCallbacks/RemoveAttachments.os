package PMEDOCATTACHMENTS::NodeCallbacks

public object RemoveAttachments inherits PMEDOCATTACHMENTS::NodeCallbacks::NodeCallbacks
	override 	Boolean fEnabled = true
	override	List fApplTypes = {144}
	override function Assoc CBDeleteInfo( \
		DAPINODE	node, \
		Dynamic		deleteInfo, \
		Dynamic		context = UNDEFINED )
		
		Assoc		rtnVal
		String		errMsg
		Dynamic		apiError
		
		Integer		status = DAPI.OK
		Boolean		ok = TRUE
		Object		prgCtx = $sscommon.Utils.GetAdminPrgCtx()
		Assoc		xRefInfo
		Dynamic		webNode, llnode
		
		String		sqlSelect = "SELECT RM_DocXRef.DocXRefTyp, DocXRefTyp.DocXRefTyp_Desc_E, RM_DocXRef.DocXRefComment,RM_DocXRef.OrigID, RM_DocXRef.VerNum,"
		sqlSelect +="DTree.DataID,DTree.ParentID,RM_DocXRef.DataID As XDataID "
		sqlSelect +="FROM DTree,RM_DocXRef LEFT JOIN DocXRefTyp ON DocXRefTyp.DocXRefTyp = RM_DocXRef.DocXRefTyp "
		sqlSelect +="WHERE DTree.DataID = RM_DocXRef.XDataID AND RM_DocXRef.DataID =:A1"
		Dynamic		xNode, xr, dbResult = $SSCOMMON.Utils.ExecSQL( prgCtx, this, sqlSelect, TRUE, {node.pID} )
		string bufName1 = "", bufName = node.pNAME
		integer i
		if( Length( bufName ) > 20 )
			for i = 1 to 20
				bufName1 += bufName[i]
			end
			bufName = bufName1
		end
		String		folderName = bufName + "_" + Str.String( node.pID )
		Assoc		settings = $PMEDOCATTACHMENTS.Utils.getSettings( prgCtx )
		RecArray	historyData = RecArray.Create( {"DeletedNodeID", "DeletedNodeName", "LinkedNodeID", "LinkedNodeName", "AttachFolderID", "AttachFolderName" } )
		if( isNotError( settings ) )
			
			String		sqlGetFolderNode = "select * from DTree where ParentID = " + Str.String( settings.attachmentsFolderID ) + " and Name = N'" + folderName + "'";
			Dynamic		fNode, getFRes = $SSCOMMON.Utils.ExecSQL( prgCtx, this, sqlGetFolderNode );
			if( getFRes.ok && Length( getFRes.data ) > 0 )
				fNode = DAPI.GetNodeByID( prgCtx.fDSession.fSession, getFRes.data[1].DataID );
			end
			if( dbResult.ok && fNode && IsNotError( fNode ) )
				// Delete subattachmets
				for xr in dbResult.data
					xNode = DAPI.GetNodeByID( prgCtx.fDSession.fSession, xr.dataID )
					xRefInfo.Node = node;
					xRefInfo.xNode = xNode;
					xRefInfo.DocXRefTyp = xr.DocXRefTyp;
					$RecMan.BulkUtils.RemoveXReference(prgCtx, xRefInfo)
					if( xr.ParentID == fNode.pID )
						webNode = $WebNode.WebNodes.GetItem( xNode.pSubType )
						if( IsNotError( webNode ) )
							llnode = WebNode.LLNode()
							if( IsNotError( llnode ) )
								RecArray.AddRecord( historyData, { node.pID, node.pName, xNode.pID, xNode.pName, fNode.pID, fNode.pName } )
								$PMEDOCATTACHMENTS.Utils.delXRef( deleteInfo.DapiCtx.fPrgCtx, node.pID, xNode.pID )
								llnode.NodeDelete( xNode )
							else
								DAPI.DeleteNode( xNode )
							end
						else
							DAPI.DeleteNode( xNode )
						end
					end
				end
				// Delete subfolder
				webNode = $WebNode.WebNodes.GetItem( fNode.pSubType )
				if( IsNotError( webNode ) )
					llnode = WebNode.LLNode()
					if( IsNotError( llnode ) )
						llnode.NodeDelete( fNode )
					else
						DAPI.DeleteNode( fNode )
					end
				else
					DAPI.DeleteNode( fNode )
				end
			end
		end
		if( Length( historyData ) > 0 )
			String sqlIns = "insert into [PMERestoreAttachmentsHistory] ( [DeletedNodeID], [DeletedNodeName], [LinkedNodeID], [LinkedNodeName], [AttachFolderID], [AttachFolderName] ) values ( :A1, :A2, :A3, :A4, :A5, :A6 )";
			$SSCOMMON.Utils.execSQLN( prgCtx, this, sqlIns, historyData, true );
		end
		if IsUndefined( rtnVal.OK )
			rtnVal.OK = ok  
			rtnVal.ErrMsg = errMsg
			rtnVal.ApiError = apiError
			rtnVal.Status = status
		end	
		return rtnVal	
	end
end