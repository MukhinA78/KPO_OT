package REPORTS::ReportsLLRequstHandlers

public object SOPExpireDatePostUpdate inherits WEBLL::LLRequestHandler
	override	Boolean	fEnabled = TRUE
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
		Record		r
		List		log
		String		sqlStr
		DAPINODE	node
		Object		llnode
		Dynamic		attrData, key
		Boolean		isFound
		
		response.ok = True
		
		sqlStr = "select * from tmpExpireDate"
		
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
					if IsError(node)
						log = List.SetAdd(log, Str.Format("%1: Error getting node. Plese recheck manualy (Expire Date Value should be: %2) ", r.ID, r.ValDate))
						continue
					end
					llnode = $LLIAPI.LLNodeSubsystem.GetItem(node.pSubType)
					status = llnode.NodeCategoriesGet(node)
					isFound = false
					if status.ok
						attrData = status.AttrData
						for key in Assoc.Keys(attrData.fData) 
							if attrData.fDefinitions.(key).DisplayName == "SOP/Form General"
								isFound = True
								attrData.fData.(key).Values[1].(21).Values[1] = r.ValDate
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
		Object	pageManager = .GetPageManager()
		String	img = .Img()
			
		guiComponents.Search.SetIsEnabled( false )
		
		guiComponents.Title.SetPictogram( img + 'reports/img/reports32.png' )
		guiComponents.Title.SetPictogramAlt( "Results" )
		guiComponents.Title.SetTitle1( "Results" )
		guiComponents.Title.SetBGIMage( img + "defaultheader.gif" )
		
		guiComponents.Title.SetUserNameDisplay( true )
		
		guiComponents.Title.fChicklet = 1
		
		Object  livelink  = guiComponents.livelink
		
		pageManager.SetTitleString( "Results" )
		livelink.SetContentHTMLFile( .TemplatePrefix(), .fHTMLFile )
		pageManager.SetContentComponents( { livelink } )
	end
end