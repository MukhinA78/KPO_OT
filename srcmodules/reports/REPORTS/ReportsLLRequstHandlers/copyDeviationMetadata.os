package REPORTS::ReportsLLRequstHandlers

public object copyDeviationMetadata inherits WEBLL::LLRequestHandler
	
	override	Boolean	fEnabled = true
	override	String	fFuncPrefix = 'service'
	override	Dynamic	fHTMLFile = 'result.html'
	
	List fLog
	
	override function Dynamic Execute( \
			Dynamic		ctxIn, \
			Dynamic		ctxOut, \
			Record		request )
			
		Object		prgCtx = .PrgSession()
		Assoc		response = Assoc.CreateAssoc();
		Dynamic		status
		RecArray	data
		Record 		r
		List		log
		String		sqlStr
		DAPINODE	node
		Object		llnode
		Dynamic		attrData, key
		Boolean		isFound
		
		response.ok = True
		
		sqlStr = "select distinct AN.ValStr as Number, AN.ID, F.Exception_Classification, F.Return_Exception, F.Human_Errot, F.Supplier, F.Trainings, F.Not_Procedure_Work, F.Equipment, F.Undetermine, F.Unclear_Procedure, F.Nature_Forces, F.Relevant_Process from LLAttrData A " + \
					"inner join LLAttrData AN on A.ID = AN.ID and AN.AttrID = 2 " + \
					"inner join FORM_2001001 F on F.Exception_Number = AN.ValStr " + \
					"where A.ValStr = 'Deviation Number' and AN.ValStr is not null and F.VersionNum = -1"
		
		status = CAPI.Exec(prgCtx.fDBConnect.fConnection, sqlStr)
		if IsError(status)
			log = List.SetAdd(log, Str.Format("Error executing SQL query: [%1]", sqlStr))
		else
			if Length(status) == 0
				log = List.SetAdd(log, "There is no entities to update")
			else
				data = status
				for r in data
					node = DAPI.GetNodeByID(prgCtx.fDSession.fSession, r.ID)
					llnode = $LLIAPI.LLNodeSubsystem.GetItem(node.pSubType)
					status = llnode.NodeCategoriesGet(node)
					isFound = false
					if status.ok
						attrData = status.AttrData
						for key in Assoc.Keys(attrData.fData)
							if attrData.fDefinitions.(key).DisplayName == "Deviation"
								isFound = True
								if IsDefined(r.Exception_Classification)
									attrData.fData.(key).Values[1].(12).Values[1] = r.Exception_Classification
								end
								attrData.fData.(key).Values[1].(14).Values[1] = (r.Return_Exception == 1)
								attrData.fData.(key).Values[1].(30).Values[1].(31).Values[1] = (r.Human_Errot == 1)
								attrData.fData.(key).Values[1].(30).Values[1].(32).Values[1] = (r.Supplier == 1)
								attrData.fData.(key).Values[1].(30).Values[1].(33).Values[1] = (r.Trainings == 1)
								attrData.fData.(key).Values[1].(30).Values[1].(34).Values[1] = (r.Not_Procedure_Work == 1)
								attrData.fData.(key).Values[1].(30).Values[1].(35).Values[1] = (r.Equipment == 1)
								attrData.fData.(key).Values[1].(30).Values[1].(36).Values[1] = (r.Undetermine == 1)
								attrData.fData.(key).Values[1].(30).Values[1].(37).Values[1] = (r.Unclear_Procedure == 1)
								attrData.fData.(key).Values[1].(30).Values[1].(38).Values[1] = (r.Nature_Forces == 1)
								if IsDefined(r.Relevant_Process)
									attrData.fData.(key).Values[1].(10).Values[1] = r.Relevant_Process
								end
							else
								continue
							end
						end
						if isFound
							status = llnode.NodeCategoriesUpdate(node, attrData)
							if status.ok
								log = List.SetAdd(log, Str.Format("%1: Metadata updated", node.pName))
							else
								log = List.SetAdd(log, Str.Format("%1: %2", node.pName, status.errMsg))
							end
						else
							log = List.SetAdd(log, Str.Format("%1: Category 'Deviation' not found", node.pName))
						end
					else
						log = List.SetAdd(log, status.errMsg)
					end
				end
			end
		end
		
		.fLog = log
		
		return response
	end
	
	override function SubclassExecuteComponents()
		Assoc		guiComponents = .fGUIComponents
		Object		pageManager = .GetPageManager()
		String		img = .Img()
		
		guiComponents.Search.SetIsEnabled( false )
		
		guiComponents.Title.SetPictogram( img + 'reports/img/reports32.png' )
		guiComponents.Title.SetPictogramAlt( "Results" )
		guiComponents.Title.SetTitle1( "Results" )
		guiComponents.Title.SetBGIMage( img + "defaultheader.gif" )
		
		guiComponents.Title.SetUserNameDisplay( TRUE )
		
		guiComponents.Title.fChicklet = 1
		
		Object  livelink  = guiComponents.livelink
		
		pageManager.SetTitleString( "Results" )
		livelink.SetContentHTMLFile( .TemplatePrefix(), .fHTMLFile )
		pageManager.SetContentComponents( { livelink } )
	end
end
