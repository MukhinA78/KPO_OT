package KPOTRANSMITTALEXTENSION::LLRequestHandlers

public object ReturnTasksToApprover inherits KPOTRANSMITTALEXTENSION::LLRequestHandler
	
	override function Dynamic Execute( Dynamic ctxIn, Dynamic ctxOut, Record request )
		
		Object		prgCtx		 = .PrgSession()
		Assoc		ret, findRes, iExtData, docNew, assocDoc, result
		String		sqlStr
		RecArray	DocsForReturn
		Dynamic		task, doc, key, user
		DAPINODE	taskNode, DocNode, transmittalNode
		List		returnedDocs, recipiens
		Integer 	i
		Object		prgCtxAdm	 = $sscommon.Utils.GetAdminPrgCtx()
		Object 		llNode 
		ret.ok = false 
					
		sqlStr = Str.Format("select * from KPO_EDPM_DCCReturnedDocuments dr where dr.transId = %1 and dr.isreturned = 1",
																								request.id)
		
		findRes = $SSCOMMON.Utils.execSQL( prgCtx, this, sqlStr, false )
																								
		if (findRes.ok) && Length(findRes.data) >0
			transmittalNode = DAPI.GetNodeByID(prgCtxAdm.fDsession.fSession, findRes.data[1].transId)
			DocsForReturn = findRes.data
			/// GET NAMES FOR RETURNED DOCS//////	
			for doc in DocsForReturn
				DocNode = DAPI.GetNodeByID(prgCtxAdm.fDsession.fSession, doc.docid)
				if (DocNode)
					assocDoc.pID = DocNode.pID
					assocDoc.pName = DocNode.pName
					Assoc copyDocNew1 = Assoc.Copy(assocDoc)
					returnedDocs = List.SetAdd(returnedDocs, copyDocNew1)
				end
			end
			///GET TASKS IN TRANSMITTALS//////	
			sqlStr = Str.Format("Select * from DTree dt where dt.ParentID = -(" +
					"Select d.DataID from DTree d where d.ParentID = %1 and d.SubType = 204)",
																					request.id)
		
			findRes = $SSCOMMON.Utils.execSQL( prgCtx, this, sqlStr, false )
			if (findRes.ok) && Length(findRes.data) >0
			///START TASKS CYCLE  TO TRANSMITTAL ///	
				for task in findRes.data
					taskNode = DAPI.GetNodeByID(prgCtxAdm.fDsession.fSession, task.DataID)
					llNode = $LLIApi.LLNodeSubsystem.GetItem( taskNode.pSubtype )
					iExtData = taskNode.pExtendedData
					
					///NEED CHECK ONLY APPROVAL TASKS///
					if iExtData.RoleKey == "A"
						///CYCLE IN TASK DOCUMENTS //// 
						List finedReturnDocs 
						for i = 1 to  Length(iExtData.reviewDocs)
							Assoc taskdoc = iExtData.reviewDocs[i]
							///SEE IF THERE ARE RETURNED DOCUMENTS IN THE TASK///
							for doc in returnedDocs
								 if doc.pName == taskdoc.Name
								 	doc.taskID = taskNode.pID
								 	doc.taskName = taskNode.pName
								 	for key in Assoc.keys(taskdoc)
										if (key != "approvedBy") && (key != "isApproved")
											docNew.(key) = iExtData.reviewDocs[i].(key)
										end
									end
								
									Assoc copyDocNew = Assoc.Copy(docNew)
									iExtData.reviewDocs[i] = copyDocNew
								 
								 	///Get approver mails ///
									for user in iExtData.Discipline.llusers
										if user.ID == iExtData.UserLastUpdatedStatus
											recipiens = List.SetAdd(recipiens, user.MailAddress)
											break
										end	
									end
									finedReturnDocs = List.SetAdd(finedReturnDocs, doc)
									ret.ok = true 
								 end
							end
						end
						
						if Length(finedReturnDocs)>0
							taskNode.pStatus 	   = 2
							taskNode.pExtendedData = iExtData
							
							//TEM add for Brava licenses reassignment
							Assoc	updateInfo = Assoc.CreateAssoc()
							Dynamic	user
							
							updateInfo.AssignedTo = {}
							for user in iExtData.Discipline.llusers
								updateInfo.AssignedTo = List.SetAdd( updateInfo.AssignedTo, user.ID )
							end
							//
							//result = llnode.NodeUpdate(taskNode)
							result = llnode.NodeUpdate(taskNode, updateInfo)
							result = $KPOTransmittalExtension.Utils.SendEmailToApprover( prgCtxAdm
																						,request
																						,recipiens
																						,transmittalNode
																						,finedReturnDocs) 
						end
					end
				end	
			else
				ret.errMsg = "Error, the task List could not be found"
				$SSCOMMON.Utils.sendJSON( ctxOut, this, Web.ToJSON( ret ) )
			end
			ret.ok = true 
		else
			ret.errMsg = "You have not selected any documents to return" 
			$SSCOMMON.Utils.sendJSON( ctxOut, this, Web.ToJSON( ret ) )
		end
		
		return $SSCOMMON.Utils.sendJSON( ctxOut, this, Web.ToJSON( ret ) )
	end
end
