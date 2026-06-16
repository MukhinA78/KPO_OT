package KPODOCEXTENSION::LLRequestHandler::BulkUploadUI

public object Upload inherits KPODOCEXTENSION::LLRequestHandler::LLRequestHandler
	override	Boolean	fEnabled = true
	/*override	List fPrototype =\
			{\
				 "rows", object  \
			
			} */
	override function Dynamic Execute( Dynamic	ctxIn, Dynamic	ctxOut,	Record	r )
		
		Assoc		res, attrs, data, resAssoc
		Record		request = .fArgs
		Object		prgCtx = request.prgCtx
		Dynamic		nodes	=	Web.FromJSON( r.rows )
		Dynamic 	node, cat, catId, dbr
		Dapinode	tmpNodeComp, dParentNode, finedNode, souseNode, finedNodeRev, releaseNode
		Object		attrDataObj, llnode, finedNodeData, souseNodeData
		Assoc		localRes, status, updateAss
		Assoc		extendedData = Assoc.CreateAssoc()
					extendedData.isWorkpackSingleDocument = true
		String		query, ReleaseName, partName,
					CompleteNumber = "Complete Number",
					BookPart = "BOOK Number (Book 1 of 7)",
					RevNum = "Revision Number"
		Dynamic		result
		List		docs
		
		CAPICONNECT	con = prgCtx.fDbConnect.fConnection
		CAPI.StartTransaction( con )
		//cycle for all nodes from form
		for node in nodes
			tmpNodeComp = DAPI.getNodeById(prgCtx.DSession().fSession, node.idInOT )
			//docs = List.SetAdd(docs, tmpNodeComp)
			llnode = $LLIAPI.LLNodeSubsystem.GetItem(tmpNodeComp.pSubType)
			attrDataObj = $LLIApi.AttrData.New( prgCtx, tmpNodeComp.pID, tmpNodeComp.pVersionNum )
			result = attrDataObj.DBGet()
			echo( "DBGet: ", result )
			for cat in Assoc.keys(attrDataObj.fData)
				 catId = cat[1]
			end
			
			if isDefined(catId)
				//get attrdata from category and check compound 
				attrs = $SSCOMMON.Utils.GetAttrDefAndValues(attrDataObj, catId)
				echo("attrs read: ", attrs )
				localRes = KPODOCEXTENSION::Utils::DocUtils.getAttrsFromCAtNode(prgCtx, tmpNodeComp)
				if (localRes.ok)
					data = localRes.data
				end
				if (node.DocClass == 'CON3')&& isDefined(data.(BookPart))
					string finedName = node.DocNumKPO + " (Rev " + data.Revision  + Str.ValueToString(data.(RevNum)) + ") " + data.(BookPart)
					localRes = KPODOCEXTENSION::Utils::DocUtils.checkNode(prgCtx, finedName, data.Revision, tmpNodeComp)
				else
					localRes = KPODOCEXTENSION::Utils::DocUtils.checkNode(prgCtx, data.(CompleteNumber), data.Revision, tmpNodeComp)
				end
				
				if (localRes.ok)
					if(localRes.isNew)
						//create release
						docs = List.SetAdd(docs, tmpNodeComp)
						if IsDefined(node.DocRevKPO)
							if (node.DocClass == 'CON3')
								ReleaseName = data.Revision + Str.ValueToString(node.DocRevKPO)
								if isDefined(data.(BookPart))
									partName = node.DocNumKPO + " (Rev " + ReleaseName + ") " + data.(BookPart)
									tmpNodeComp.pExtendedData = extendedData
									updateAss = llnode.NodeUpdate(tmpNodeComp)
									resAssoc = $LLIAPI.LLNodeSubsystem.GetItem(tmpNodeComp.pSubType).NodeRename(tmpNodeComp, partName)
									//DAPI.UpdateNode(tmpNodeComp, false)
									//tmpNodeComp.pName = partName
									//updateAss = llnode.NodeUpdate(tmpNodeComp)
									//Rename Master
									status = KPODOCEXTENSION::Utils::BulkUtils.RenameMasterDoc(prgCtx, data, node, partName)
								else
									status = KPODOCEXTENSION::Utils::BulkUtils.RenameMasterDoc(prgCtx, data, node)
								end
								status = $LLIAPI.ReleasePkg.ReleaseCreate(tmpNodeComp, $TypeRelease, ReleaseName)
							else
								//Rename Master
								status = KPODOCEXTENSION::Utils::BulkUtils.RenameMasterDoc(prgCtx, data, node)
								status = $LLIAPI.ReleasePkg.ReleaseCreate(tmpNodeComp, $TypeRelease, node.DocRevKPO)
							end
							
							if !status.ok
								res.ok = false
								res.errMsg = "Problem with creating release on node"
								CAPI.EndTransaction( con, CAPI.rollback )
								return $SSCOMMON.Utils.sendJSON( ctxOut, this, web.ToJSON( res ) )
							end
							releaseNode = status.ReleaseNode
						end
						//moving current new compound according filepath
						
						status = KPODOCEXTENSION::Utils::DocUtils.getDocInfoByDocCode(prgCtx, node.DocClass, false, false)
						//assoc docTypeInfo = status
						assoc docTypeAttrMap = status.docTypeAttrMap
						assoc templateInfo = status.templateInfo
						string docPathTemplate = templateInfo.Attr_Path
						//string docTypeName = templateInfo.Attr_Description
						
						string docPath = KPODOCEXTENSION::Utils::DocUtils.replaceTags(docPathTemplate, data, docTypeAttrMap, prgCtx)
						if isUndefined(docPath)
							res.ok = false
							res.errMsg = "Problem to get document path. Check required attributes."
							CAPI.EndTransaction( con, CAPI.rollback )
							return $SSCOMMON.Utils.sendJSON( ctxOut, this, web.ToJSON( res ) )
						end
						
						dParentNode = DAPI.getNodeByID(prgCtx.DSession().fSession, templateInfo.Attr_RootID)
						if isError(dParentNode)
							res.ok = false
							res.errMsg = 'Failed kpo automatic positioning: Could not get the parent node dParentNode'
							CAPI.EndTransaction( con, CAPI.rollback )
							return $SSCOMMON.Utils.sendJSON( ctxOut, this, web.ToJSON( res ) )
						end
						if (node.DocClass == 'CON3')
							docPath = docPath + ": "+ data.(CompleteNumber)
						end
						status = KPODOCEXTENSION::Utils::DocUtils.createFoldersByPath(prgCtx, dParentNode, docPath)
						
						if status.ok
							Assoc moveInfo
							moveInfo.ForcePermInherit = TRUE
							localRes = LLNode.NodeMove(tmpNodeComp, status.leafNode, '', moveInfo)
							if  !(localRes.ok)
								res.ok = false
								res.errMsg = 'Failed kpo automatic positioning: Could not move the node. ' + localRes.errMsg
								CAPI.EndTransaction( con, CAPI.rollback )
								return $SSCOMMON.Utils.sendJSON( ctxOut, this, web.ToJSON( res ) )
							end
							
							//Generate Cover sheet 
							if (node.DocClass == 'CON3')
								localRes = KPODOCEXTENSION::Utils::BulkUtils.GenerateCoverSheetForBulk(prgCtx, ReleaseName, tmpNodeComp, node.DocClass, partName)
							else
								localRes = KPODOCEXTENSION::Utils::BulkUtils.GenerateCoverSheetForBulk(prgCtx, data.Revision, tmpNodeComp, node.DocClass)
							end
							
							if !(localRes.ok)
								res.ok = false
								res.errMsg = localRes.errMsg
								CAPI.EndTransaction( con, CAPI.rollback )
								return $SSCOMMON.Utils.sendJSON( ctxOut, this, web.ToJSON( res ) )
							end
							
							//add link if documetn has parent Con1
							if (node.DocClass == 'CON1') && isDefined(node.BookNumContractor) && (Str.Trim(node.BookNumContractor) != "" )
								localRes = KPODOCEXTENSION::Utils::BulkUtils.AddLinkToCon1(prgCtx, data, node, tmpNodeComp )
							end
						
							//start Work Pack Process
							//switch off WorkPack process in new structure, this will replace the DCC Workspace	
							localRes = KPODOCEXTENSION::Utils::BulkUtils.WorkpackProcess(prgCtx, data, node, tmpNodeComp, releaseNode, partName)
							if !(localRes.ok)
								res.ok = false
								res.errMsg = localRes.errMsg
								CAPI.EndTransaction( con, CAPI.rollback )
								return $SSCOMMON.Utils.sendJSON( ctxOut, this, web.ToJSON( res ) )
							end
							
						else
							res.ok = false
							res.errMsg = 'Failed kpo automatic positioning: Could not create folder by Path. ' + status.errMsg
							CAPI.EndTransaction( con, CAPI.rollback )
							return $SSCOMMON.Utils.sendJSON( ctxOut, this, web.ToJSON( res ) )
						end
					else
						//Rename Master
						status = KPODOCEXTENSION::Utils::BulkUtils.RenameMasterDoc(prgCtx, data, node)
						
						finedNode = DAPI.getNodeById(prgCtx.DSession().fSession, localRes.FinedNodeID )
						souseNode = DAPI.getNodeById(prgCtx.DSession().fSession, node.idInOT )
						
						llnode = $LLIAPI.LLNodeSubsystem.GetItem(souseNode.pSubType)
						
						finedNodeData = $LLIApi.AttrData.New( prgCtx, finedNode.pID, finedNode.pVersionNum )
						result = finedNodeData.DBGet()
						souseNodeData = $LLIApi.AttrData.New( prgCtx, souseNode.pID, souseNode.pVersionNum )
						result = souseNodeData.DBGet()
						
						finedNodeData.fDefinitions = souseNodeData.fDefinitions
						finedNodeData.fData = souseNodeData.fData
						finedNodeData.DBPut()
						
						resAssoc = KPODOCEXTENSION::Utils::DocUtils.deletePreviousFiles(prgCtx, finedNode, {})
						echo( "files deleted: ", resAssoc )
						if IsDefined(node.DocRevKPO)
							if (node.DocClass == 'CON3')
								ReleaseName = data.Revision + Str.ValueToString(node.DocRevKPO)
								status = $LLIAPI.ReleasePkg.ReleaseCreate(finedNode, $TypeRelease, ReleaseName)
							else
								status = $LLIAPI.ReleasePkg.ReleaseCreate(finedNode, $TypeRelease, node.DocRevKPO)
							end
							
							if !status.ok
								res.ok = false
								res.errMsg = "Problem with creating release on node"
								CAPI.EndTransaction( con, CAPI.rollback )
								return $SSCOMMON.Utils.sendJSON( ctxOut, this, web.ToJSON( res ) )
							end
							
							releaseNode = status.ReleaseNode
							
							if (node.DocClass == 'CON3')
								query = Str.Format("select dtr.DataID, dtr.Name, dtd.DataID RevDocID /*,dtr.CreateDate Rev_CreateDate*/ "+\
									" from DTreeCore dtr "+\
									" inner join DTreeCore dtd on dtd.ParentID = dtr.DataID"+\
									" where dtr.ParentID = -%1 and (dtr.Name = '%2') and dtr.Deleted = 0 and dtd.Deleted = 0" +\
									" order by Name desc", finedNode.pID, ReleaseName)
							else
								query = Str.Format("select dtr.DataID, dtr.Name, dtd.DataID RevDocID /*,dtr.CreateDate Rev_CreateDate*/ "+\
									" from DTreeCore dtr "+\
									" inner join DTreeCore dtd on dtd.ParentID = dtr.DataID"+\
									" where dtr.ParentID = -%1 and (dtr.Name = '%2') and dtr.Deleted = 0 and dtd.Deleted = 0" +\
									" order by Name desc", finedNode.pID, node.DocRevKPO)
							end
							
							dbr = CAPI.exec(prgCtx.fDBConnect.fConnection, query)
							if (length(dbr) > 0)
								finedNodeRev = DAPI.getNodeById(prgCtx.DSession().fSession, dbr[1].RevDocID )
								status = KPODOCEXTENSION::Utils::BulkUtils.MoveFilesToFinedComp(prgCtx, souseNode, finedNodeRev, false)
								if !(status.ok)
									res.ok = false
									res.errMsg = "Problem with copying files to the revision node"
									CAPI.EndTransaction( con, CAPI.rollback )
									return $SSCOMMON.Utils.sendJSON( ctxOut, this, web.ToJSON( res ) )
								end
								status = KPODOCEXTENSION::Utils::BulkUtils.MoveFilesToFinedComp(prgCtx, souseNode, finedNode, true)
								if !(status.ok)
									res.ok = false
									res.errMsg = "Problem with mooving files to the master node"
									CAPI.EndTransaction( con, CAPI.rollback )
									return $SSCOMMON.Utils.sendJSON( ctxOut, this, web.ToJSON( res ) )
								end
								status = llnode.NodeDelete( souseNode )
								docs = List.SetAdd(docs, finedNode)
							else
								res.ok = false
								res.errMsg = "Problem with creating release on node"
								CAPI.EndTransaction( con, CAPI.rollback )
								return $SSCOMMON.Utils.sendJSON( ctxOut, this, web.ToJSON( res ) )
							end
						end
						
						//Generate Cover sheet 
						if (node.DocClass == 'CON3')
							localRes = KPODOCEXTENSION::Utils::BulkUtils.GenerateCoverSheetForBulk(prgCtx, ReleaseName, finedNode, node.DocClass)
						else
							localRes = KPODOCEXTENSION::Utils::BulkUtils.GenerateCoverSheetForBulk(prgCtx, data.Revision, finedNode, node.DocClass)
						end
						
						if !(localRes.ok)
							res.ok = false
							res.errMsg = localRes.errMsg
							CAPI.EndTransaction( con, CAPI.rollback )
							return $SSCOMMON.Utils.sendJSON( ctxOut, this, web.ToJSON( res ) )
						end
						
						if (node.DocClass == 'CON1') && isDefined(node.BookNumContractor) && (Str.Trim(node.BookNumContractor) != "" )
							//localRes = $KPOTRANSMITTALEXTENSION.Utils.AddLinkToCon1(prgCtx, data, node, tmpNodeComp )
							localRes = KPODOCEXTENSION::Utils::BulkUtils.AddLinkToCon1(prgCtx, data, node, tmpNodeComp )
						end
						//start Work Pack Process
						//switch off WorkPack process in new structure, this will replace the DCC Workspace	
						localRes = KPODOCEXTENSION::Utils::BulkUtils.WorkpackProcess(prgCtx, data, node, finedNode, releaseNode, partName)
						if !(localRes.ok)
							res.ok = false
							res.errMsg = localRes.errMsg
							CAPI.EndTransaction( con, CAPI.rollback )
							return $SSCOMMON.Utils.sendJSON( ctxOut, this, web.ToJSON( res ) )
						end
						 
						
					end
				else
					res.ok  = false
					res.errMsg = localRes.errMsg
					CAPI.EndTransaction( con, CAPI.rollback )
					return $SSCOMMON.Utils.sendJSON( ctxOut, this, web.ToJSON( res ) )
				end
			else
				res.ok  = false
				res.errMsg = "failed to get a categoryID in node: " + node.DocNumContractor
				CAPI.EndTransaction( con, CAPI.rollback )
				return $SSCOMMON.Utils.sendJSON( ctxOut, this, web.ToJSON( res ) )
			end
		end
		
		//fortest
		localRes = $KPOTRANSMITTALEXTENSION.Utils.CreateVDRTrans(prgCtx, nodes, docs)
		
		if localRes.ok
			Integer VDRID = localRes.VDRNODE.pID
			localRes = KPODOCEXTENSION::Utils::BulkUtils.setFlagFinishWP(prgCtx, nodes, VDRID)
		else
			res.ok = false
 			res.errMsg = localRes.errMsg
 			CAPI.EndTransaction( con, CAPI.rollback )
 			return $SSCOMMON.Utils.sendJSON( ctxOut, this, web.ToJSON( res ) )
 			//localRes = KPODOCEXTENSION::Utils::BulkUtils.setFlagFinishWP(prgCtx, nodes)
		end
		
		
		if (localRes.ok)
			res.ok = true
		else
			res.ok = false
			res.errMsg = "Failed to updated finish flag in dataBase, transaction is cancelled"
			CAPI.EndTransaction( con, CAPI.rollback )
			return $SSCOMMON.Utils.sendJSON( ctxOut, this, web.ToJSON( res ) )
		end
		CAPI.EndTransaction( con, CAPI.COMMIT )
		return $SSCOMMON.Utils.sendJSON( ctxOut, this, web.ToJSON( res ) )
	end
end
