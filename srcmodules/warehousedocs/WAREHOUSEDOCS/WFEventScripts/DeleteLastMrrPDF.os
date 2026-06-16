package WAREHOUSEDOCS::WFEventScripts

public object DeleteLastMrrPDF inherits WAREHOUSEDOCS::WFEventScripts::EventScripts
	public		String	fKPO_DeleteLastMrrPDF = 'KPO : WAREHOUSE : MRR : Delete PDF (Obsolete)'
	override	Boolean	fEnabled = true
	
	public Script KPO_DeleteLastMrrPDF
		function assoc KPO_DeleteLastMrrPDF( \
			Object		prgCtx, \
			WAPIWORK	work, \
			Integer		workID, \
			Integer		subWorkID, \
			Integer		taskID, \
			Integer		returnSubWorkID, \
			Integer		returnTaskID, \
			Dynamic		extraData = Undefined )
			
			DAPISESSION dSession = prgCtx.DapiSess()
			Object		wapiCtx = prgCtx.WSession()
			Record 		Attachments
			RecArray 	ListOfNode, LinkNode
			Dynamic 	Rec, doc, llNode, docID
			
			
			// get attachments
			Dynamic		currentTaskInfo = wapiCtx.LoadTaskStatus( \
								WorkID, \
								SubWorkID, \
								TaskID )
			if !currentTaskInfo
				return assoc{ "ok" : false, "errMsg" : "ERROR: Can't get task info current"}
			end
			
			if isFeature(currentTaskInfo[1].SubWork_CustomData.wfinitiation, "pdfID")
				docID = currentTaskInfo[1].SubWork_CustomData.wfinitiation.pdfID
				if !docID
					return assoc{ "ok" : false, "errMsg" : "ERROR: Can't find the document in the system"}
				end
				DAPINODE pdfForDel = DAPI.GetNodeByID(dSession, docID)
				if !( isDefined( pdfForDel ) && isNotError( pdfForDel ) )
					return assoc{ "ok" : false, "errMsg" : "ERROR: Can't find the document: " + Str.ValueToString(currentTaskInfo[1].SubWork_CustomData.wfinitiation.pdfName) +" in the system for deleted"}
				end
				
				llNode = $LLIApi.LLNodeSubsystem.GetItem(pdfForDel.pSubType)
				llNode.NodeDelete( pdfForDel )
				
				return assoc{"ok":true}
			else
				//For OLD WF, can be deleted in future
				RecArray wfData = $WFMain.WAPIPkg.LoadWorkData( prgCtx, work )
				for Rec in wfData
					if Rec.Subtype == 1
						Attachments = Rec
						break
					end
				end
				
				DAPINODE AttachNode = DAPI.GetNodeByID(dSession, Attachments.USERDATA)
				if( isError( AttachNode ) )
					return assoc{"ok":true}
				end
				LinkNode = DAPI.ListContents(dSession, AttachNode.pVolumeId, AttachNode.pId,"WebNodes" )
				if( isError( LinkNode ) || Length( LinkNode ) <= 0 )
					return assoc{"ok":true}
				end
				DAPINODE Compound = DAPI.GetNodeByID(dSession, LinkNode[1].OriginDataID)
				if( isError( Compound ) )
					return assoc{"ok":true}
				end
				ListOfNode = DAPI.ListContents(dSession, Compound.pVolumeId, Compound.pId,"WebNodes" )
				if( isError( ListOfNode ) || Length( ListOfNode ) <= 0 )
					return assoc{"ok":true}
				end
				ListOfNode = RecArray.Sort(ListOfNode, -16)
				
				for doc in ListOfNode
					if (doc.MimeType == "application/pdf")
						 llNode = $LLIApi.LLNodeSubsystem.GetItem(doc.SubType)
						 DAPINODE pdfForDel = DAPI.GetNodeByID(dSession, doc.DataID)
						 llNode.NodeDelete( pdfForDel )
						break
					end
				end
				
				return assoc{"ok":true}
			end
		end
	endscript
end