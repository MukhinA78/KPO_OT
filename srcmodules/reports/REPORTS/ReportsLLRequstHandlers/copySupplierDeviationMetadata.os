package REPORTS::ReportsLLRequstHandlers

public object copySupplierDeviationMetadata inherits WEBLL::LLRequestHandler

	override	Boolean	fEnabled = TRUE
	override	String	fFuncPrefix = 'service'
	override	Dynamic	fHTMLFile = 'result.html'

	List fLog
	
	override function Dynamic Execute( \
			Dynamic		ctxIn, \
			Dynamic		ctxOut, \
			Record		request )
			
		Object		llnode, prgCtx = .PrgSession()
		Assoc		response = Assoc.CreateAssoc();
		Dynamic		status, attrData, key
		RecArray	data
		Record 		r
		List		log
		String		sqlStr
		DAPINODE	node
		Boolean		isFound
		
		response.ok = True
		
		sqlStr = "select distinct AN.ValStr as Number, AN.ID, dbo.GROUP_CONCAT_D(FX.Preparation_supplier_manufacturer_Name, '|') as Preparation_supplier, " + \ 
					"dbo.GROUP_CONCAT_D(FX.Other_vendor, '|') as Other_vendor, dbo.GROUP_CONCAT_D(FX.Batch_ID_Number, '|') as Batch_ID_Number, dbo.GROUP_CONCAT_D(FX.×©×�_×”×ž×•×¦×¨, '|') as Product_Name, " + \
					"dbo.GROUP_CONCAT_D(FX.×ž×•×¦×¨_×�×—×¨, '|') as Other_Product, dbo.GROUP_CONCAT_D(FX.Supplier_Name, '|') as Supplier_Name, dbo.GROUP_CONCAT_D(FX.Other_Supplier, '|') as Other_Supplier, " + \
					"F.Return_Exception, F.Human_Errot, F.Supplier, F.Trainings, F.Not_Procedure_Work, F.Equipment, " + \ 
					"F.Undetermine, F.Unclear_Procedure, F.Nature_Forces from LLAttrData A " + \ 
					"inner join LLAttrData AN on A.ID = AN.ID and AN.AttrID = 2 " + \
					"inner join FORM_2001001 F on F.Exception_Number = AN.ValStr " + \
					"right join FORM_2001001 FX on FX.VolumeID = F.VolumeID " + \
				"where A.ValStr = 'Supplier Deviation Number' and AN.ValStr is not null and F.VersionNum = -1 " + \
				"group by AN.ValStr, AN.ID, F.Return_Exception, F.Human_Errot, F.Supplier, F.Trainings, " + \ 
					"F.Not_Procedure_Work, F.Equipment, F.Undetermine, F.Unclear_Procedure, F.Nature_Forces"
		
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
							if attrData.fDefinitions.(key).DisplayName == "Supplier Deviation"
								isFound = True
								/*if IsDefined(r.Supplier_Name)
									attrData.fData.(key).Values[1].(3).Values = Str.Elements(r.Supplier_Name, '|')
								end
								if IsDefined(r.Other_vendor)
									attrData.fData.(key).Values[1].(20).Values = Str.Elements(r.Other_vendor, '|')
								end
								if IsDefined(r.Batch_ID_Number)
									attrData.fData.(key).Values[1].(6).Values = Str.Elements(r.Batch_ID_Number, '|')
								end
								if IsDefined(r.Product_Name)
									attrData.fData.(key).Values[1].(22).Values = Str.Elements(r.Product_Name, '|')
								end
								if IsDefined(r.Other_Product)
									attrData.fData.(key).Values[1].(23).Values = Str.Elements(r.Other_Product, '|')
								end
								if IsDefined(r.Preparation_supplier)
									attrData.fData.(key).Values[1].(11).Values = Str.Elements(r.Preparation_supplier, '|')
								end
								if IsDefined(r.Other_Supplier)
									attrData.fData.(key).Values[1].(34).Values = Str.Elements(r.Other_Supplier, '|')
								end*/
								attrData.fData.(key).Values[1].(19).Values[1] = (r.Return_Exception == 1)
								attrData.fData.(key).Values[1].(24).Values[1].(25).Values[1] = (r.Human_Errot == 1)
								attrData.fData.(key).Values[1].(24).Values[1].(26).Values[1] = (r.Supplier == 1)
								attrData.fData.(key).Values[1].(24).Values[1].(27).Values[1] = (r.Trainings == 1)
								attrData.fData.(key).Values[1].(24).Values[1].(28).Values[1] = (r.Not_Procedure_Work == 1)
								attrData.fData.(key).Values[1].(24).Values[1].(29).Values[1] = (r.Equipment == 1)
								attrData.fData.(key).Values[1].(24).Values[1].(30).Values[1] = (r.Undetermine == 1)
								attrData.fData.(key).Values[1].(24).Values[1].(31).Values[1] = (r.Unclear_Procedure == 1)
								attrData.fData.(key).Values[1].(24).Values[1].(33).Values[1] = (r.Nature_Forces == 1)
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