package KPODOCEXTENSION::LLRequestHandler::BulkUploadUI

public object addCategory inherits KPODOCEXTENSION::LLRequestHandler::LLRequestHandler
	override	Boolean	fEnabled = true
	override	List fPrototype =\
			{\
				 { "Action", Stringtype, "DocNumber", Stringtype }, \
				 { "Rev", Stringtype, "DocTitle", Stringtype }
			}
	override function Dynamic Execute( Dynamic	ctxIn, Dynamic	ctxOut,	Record	r )
		
		Assoc		res, dictRow, catOnNodeTempl, status, reslocal, dataAttr
		Record		request = .fArgs
		Object		prgCtx = request.prgCtx
		DAPINODE	newNode, TemplNode
		object 		llnode, attrDataObj
		integer		catID, tmpInt
		Dynamic		settings	=	$KPOTRANSMITTALEXTENSION.Utils.getSettings( r.prgCtx )
		
		
		res.ok = true
		
		if IsDefined(request.idInOT)
			
			res.idInOT = request.idInOT
			newNode = DAPI.getNodeById(prgCtx.DSession().fSession, Str.StringToInteger(request.idInOT) )
			llnode = $LLIAPI.LLNodeSubsystem.GetItem(newNode.pSubType)
			attrDataObj = $LLIApi.AttrData.New( prgCtx, newNode.pID, newNode.pVersionNum )
			Dynamic result = attrDataObj.DBGet()
			echo( result )
			//check category on newNode
			if Length(attrDataObj.fDefinitions)==0 && Length(attrDataObj.fData)==0
				//check document class attribute
				if isDefined(request.DocClass) && request.DocClass != ''
					
					status = KPODOCEXTENSION::Utils::DocUtils.getDocInfoByDocCode(prgCtx, request.DocClass, false, false)
							if !status.ok
								return status
							end
					catID = status.catList[1].DefID
					//get data from dict and id of compound template with according category
					dictRow = KPODOCEXTENSION::Utils::DictionaryUtils.getRecordDataByGid(
									prgCtx, "KPO_EDPM_DocumentClasses", "Attr_Code", request.DocClass )
					if( dictRow.ok )
						TemplNode = DAPI.getNodeById(prgCtx.DSession().fSession, dictRow.value.Attr_TemplateID )
						catOnNodeTempl = llnode.NodeCategoriesGet(TemplNode)
						if catOnNodeTempl.ok
							
							//spaghetti code unfortunately
							//add category to NewNode with some attr from excel
							Assoc	catAttr	=	$SSCOMMON.Utils.GetAttrDefAndValues(catOnNodeTempl.AttrData, catID )
							
							//check if previous release exists
							String	relSQL = "WITH " + \
										"CatMap(CatID, AttrName, AttrID) AS " + \
										"(select M.CatID, M.AttrName, CAST(SUBSTRING(M.RegionName, LEN('Attr_' + CAST(M.CatID as varchar) + '_') + 1, LEN(M.RegionName) - LEN('Attr_' + CAST(M.CatID as varchar) + '_')) as numeric) as AttrID " + \
										"from CatRegionMap M) " + \
										"select C.DataID from DTreeCore C " + \
										"inner join (select ll.ID, max(ll.VerNum) as v from LLAttrData ll group by ll.ID) mrev on C.DataID = mrev.ID " + \
										"inner join LLAttrData A on C.DataID = A.ID and A.AttrID = 1 and A.VerNum = mrev.v " + \
										"left join CatMap M1 on A.DefID = M1.CatID and M1.AttrName = 'Supplier Document Number' " + \
										"left join LLAttrData A1 on A.ID = A1.ID and A1.DefID = A.DefID and A1.AttrID = M1.AttrID and A1.VerNum = mrev.v " + \
										"left join CatMap M2 on A.DefID = M2.CatID and M2.AttrName = 'Supplier Name' " + \
										"left join LLAttrData A2 on A.ID = A2.ID and A2.DefID = A.DefID and A2.AttrID = M2.AttrID and A2.VerNum = mrev.v " + \
										"left join KPO_EDPM_SupplierNames Dict2 on Dict2.Attr_RecordID = A2.ValInt " + \
										"left join CatMap M3 on A.DefID = M3.CatID and M3.AttrName = 'Project Name' " + \
										"left join LLAttrData A3 on A.ID = A3.ID and A3.DefID = A.DefID and A3.AttrID = M3.AttrID and A3.VerNum = mrev.v " + \
										"left join KPO_EDPM_ProjectNames Dict3 on Dict3.Attr_RecordID = A3.ValInt " + \
										"left join DTreeCore P on P.DataID = C.ParentID " + \
										"Where C.SubType=136 and C.Deleted=0 " + \
										"and A.DefID=%1 " + \ //catid
										"and UPPER(LTRIM(RTRIM(A1.ValStr))) = UPPER(LTRIM(RTRIM(%2))) " + \ //--docnum 
										"and UPPER(LTRIM(RTRIM(Dict2.Attr_Description))) = UPPER(LTRIM(RTRIM(%3))) " + \ // --supplname
										"and UPPER(LTRIM(RTRIM(Dict3.Attr_Description))) = UPPER(LTRIM(RTRIM(%4))) " + \ // --projectname
										"and P.SubType=138 order by C.DataID desc"
							relSQL = Str.Format( relSQL, Str.SQLString(catID), Str.SQLString(r.DocNumContractor), Str.SQLString(r.Contractor), Str.SQLString(r.ProjectName) )
							Dynamic	relRes = Capi.exec(prgCtx.fDBConnect.fConnection, relSQL)
							Boolean	prvOK = false
							
							if (relRes[1].DataID)
								
								Object		LLNode = $LLIAPI.LLNodeSubsystem.GetItem( 136 )
								DAPINODE	prvNode = DAPI.GetNodeByID( prgCtx.DSession().fSession, relRes[1].DataID )
								Assoc		prvCat = LLNode.NodeCategoriesGet(prvNode)
								Dynamic		rAttr, rCat, keyCat
								List		pasAttr = {'Revision','BOOK Number with Revision','Return Code','Revision Number','Purpose'}
								
								for	keyCat in Assoc.Keys( prvCat.AttrData.fDefinitions )
									if ( keyCat[1] == catID ) && ( Assoc.IsKey(catOnNodeTempl.AttrData.fData, keyCat) )
										for rAttr in prvCat.AttrData.fDefinitions.(keyCat).Children
											if ( rAttr.DisplayName == 'Supplier Transmittal Number' )
												catOnNodeTempl.AttrData.fData.(keyCat).Values[1].(rAttr.ID).Values[1] = r.Transmittal
											elseif ( rAttr.DisplayName == 'Supplier Revision Number' )
												catOnNodeTempl.AttrData.fData.(keyCat).Values[1].(rAttr.ID).Values[1] = r.DocRevContractor
											else
												if !( rAttr.DisplayName in pasAttr )
													catOnNodeTempl.AttrData.fData.(keyCat).Values[1].(rAttr.ID).Values[1] = prvCat.AttrData.fData.(keyCat).Values[1].(rAttr.ID).Values[1]
												end
											end
										end
										
										//put
										attrDataObj.fDefinitions = catOnNodeTempl.AttrData.fDefinitions
										attrDataObj.fData = catOnNodeTempl.AttrData.fData
										attrDataObj.DBPut()	
										//true
										//prvOK = true //safe it here if it will be needed in the future
										break
									end
								end
								
								echo("test")
							end
							
							if !(prvOK)	
				//EDPM Contractor Documents (Supplier numbering)
							
								if( request.DocClass == 'CON1')
									//TechNum
									if IsFeature(settings, 'TechNum_Sup') and IsDefined(settings.TechNum_Sup) and IsDefined(r.TechNum)
										dataAttr = catAttr.(settings.TechNum_Sup)
										if isDefined(dataAttr)
											reslocal = KPODOCEXTENSION::Utils::BulkUtils.SetAttrValue(
												catOnNodeTempl.AttrData, catID, settings.TechNum_Sup, r.TechNum )
										end
									end
									
									//	PO Number
									if IsFeature(settings, 'PONumberSupplID') and IsDefined(settings.PONumberSupplID) and IsDefined(r.ContractNumber)
										dataAttr = catAttr.(settings.PONumberSupplID)
										if isDefined(dataAttr)
											dictRow = KPODOCEXTENSION::Utils::DictionaryUtils.getRecordDataByGid(
														prgCtx, dataAttr.DictionaryTableName, 'Attr_Code', r.ContractNumber)
											if(dictRow.ok)
												tmpInt = dictRow.value.Attr_RecordID
												reslocal = KPODOCEXTENSION::Utils::BulkUtils.SetAttrValue(
													catOnNodeTempl.AttrData, catID, settings.PONumberSupplID, tmpInt)
											end
										end
									end
									
									//Supplier Book Number
									if IsFeature(settings, 'BookNID') and IsDefined(settings.BookNID) and IsDefined(r.BookNumContractor)
											reslocal = KPODOCEXTENSION::Utils::BulkUtils.SetAttrValue(
												catOnNodeTempl.AttrData, catID, settings.BookNID, r.BookNumContractor )
									end
									//Project Name
									if IsFeature(settings, 'ProjectNameID') and IsDefined(settings.ProjectNameID) and IsDefined(r.ProjectName)
										dataAttr = catAttr.(settings.ProjectNameID)
										if isDefined(dataAttr)
											dictRow = KPODOCEXTENSION::Utils::DictionaryUtils.getRecordDataByGid(
													prgCtx, dataAttr.DictionaryTableName, 'Attr_Description', r.ProjectName)
											if(dictRow.ok)
												tmpInt = dictRow.value.Attr_RecordID
												reslocal = KPODOCEXTENSION::Utils::BulkUtils.SetAttrValue(
													catOnNodeTempl.AttrData, catID, settings.ProjectNameID, tmpInt )
											end
										end
									end
									//Supplier Document Number
									if IsFeature(settings, 'SupplierDocumentNumberID') and IsDefined(settings.SupplierDocumentNumberID) and IsDefined(r.DocNumContractor)
											reslocal = KPODOCEXTENSION::Utils::BulkUtils.SetAttrValue(
												catOnNodeTempl.AttrData, catID, settings.SupplierDocumentNumberID, r.DocNumContractor )
									
									end
									//Supplier Name
									if IsFeature(settings, 'SupplierNameID') and IsDefined(settings.SupplierNameID) and IsDefined(r.Contractor)
										dataAttr = catAttr.(settings.SupplierNameID)
										if isDefined(dataAttr)
											dictRow = KPODOCEXTENSION::Utils::DictionaryUtils.getRecordDataByGid(
													prgCtx, dataAttr.DictionaryTableName, 'Attr_Description', r.Contractor)
											if(dictRow.ok)
												tmpInt = dictRow.value.Attr_RecordID
												reslocal = KPODOCEXTENSION::Utils::BulkUtils.SetAttrValue(
													catOnNodeTempl.AttrData, catID, settings.SupplierNameID, tmpInt )
											end
										end
									end
									//Supplier Revision Number
									if IsFeature(settings, 'SupplierRevisionNumberID') and IsDefined(settings.SupplierRevisionNumberID) and IsDefined(r.DocRevContractor)
										reslocal = KPODOCEXTENSION::Utils::BulkUtils.SetAttrValue(
												catOnNodeTempl.AttrData, catID, settings.SupplierRevisionNumberID, r.DocRevContractor )
									end
									
									//CON
									if IsFeature(settings, 'CONID') and IsDefined(settings.CONID) and IsDefined(r.CON)
										reslocal = KPODOCEXTENSION::Utils::BulkUtils.SetAttrValue(
												catOnNodeTempl.AttrData, catID, settings.CONID, r.CON )
									end
									
									//Document  Title ENG
									if IsFeature(settings, 'DocTitleEnID') and IsDefined(settings.DocTitleEnID) and IsDefined(r.DocTitleEn)
										reslocal = KPODOCEXTENSION::Utils::BulkUtils.SetAttrValue(
												catOnNodeTempl.AttrData, catID, settings.DocTitleEnID, r.DocTitleEn )
									end
									
									//Document  Title RUS
									if IsFeature(settings, 'DocTitleRuID') and IsDefined(settings.DocTitleRuID) and IsDefined(r.DocTitleRu)
										reslocal = KPODOCEXTENSION::Utils::BulkUtils.SetAttrValue(
												catOnNodeTempl.AttrData, catID, settings.DocTitleRuID, r.DocTitleRu )
									end
									
									//Project Name Ru
									if IsFeature(settings, 'ProjectNameIDRUS') and IsDefined(settings.ProjectNameIDRUS) and IsDefined(r.ProjectNameRu)
										reslocal = KPODOCEXTENSION::Utils::BulkUtils.SetAttrValue(
												catOnNodeTempl.AttrData, catID, settings.ProjectNameIDRUS, r.ProjectNameRu )
									end
									
									// Supplier transmittal number
									if IsFeature(settings, 'TransmittalID') and IsDefined(settings.TransmittalID) and IsDefined(r.Transmittal)
										reslocal = KPODOCEXTENSION::Utils::BulkUtils.SetAttrValue(
												catOnNodeTempl.AttrData, catID, settings.TransmittalID, r.Transmittal )
									end
								
									attrDataObj.fDefinitions = catOnNodeTempl.AttrData.fDefinitions
									attrDataObj.fData = catOnNodeTempl.AttrData.fData
									attrDataObj.DBPut()
								
					//EDPM Contractor Documents (KPO numbering) 
									
								elseif (request.DocClass == 'CON3')
									//TechNum
									if IsFeature(settings, 'TechNum_Kpo') and IsDefined(settings.TechNum_Kpo) and IsDefined(r.TechNum)
										dataAttr = catAttr.(settings.TechNum_Kpo)
										if isDefined(dataAttr)
											reslocal = KPODOCEXTENSION::Utils::BulkUtils.SetAttrValue(
												catOnNodeTempl.AttrData, catID, settings.TechNum_Kpo, r.TechNum )
										end
									end
									
									//	PO Number
									if IsFeature(settings, 'PONumberKPOID') and IsDefined(settings.PONumberKPOID) and IsDefined(r.ContractNumber)
										dataAttr = catAttr.(settings.PONumberKPOID)
										if isDefined(dataAttr)
											dictRow = KPODOCEXTENSION::Utils::DictionaryUtils.getRecordDataByGid(
														prgCtx, dataAttr.DictionaryTableName, 'Attr_Code', r.ContractNumber)
											if(dictRow.ok)
												tmpInt = dictRow.value.Attr_RecordID
												reslocal = KPODOCEXTENSION::Utils::BulkUtils.SetAttrValue(
													catOnNodeTempl.AttrData, catID, settings.PONumberKPOID, tmpInt )
											end
										end
									end
									
									//Project Name
									if IsFeature(settings, 'KPOProjectNameID') and IsDefined(settings.KPOProjectNameID) and IsDefined(r.ProjectName)
										dataAttr = catAttr.(settings.KPOProjectNameID)
										if isDefined(dataAttr)
											dictRow = KPODOCEXTENSION::Utils::DictionaryUtils.getRecordDataByGid(
													prgCtx, dataAttr.DictionaryTableName, 'Attr_Description', r.ProjectName)
											if(dictRow.ok)
												tmpInt = dictRow.value.Attr_RecordID
												reslocal = KPODOCEXTENSION::Utils::BulkUtils.SetAttrValue(
													catOnNodeTempl.AttrData, catID, settings.KPOProjectNameID, tmpInt )
											end
										end
									end
									//Supplier Document Number
									if IsFeature(settings, 'KPOSupplierDocumentNumberID') and IsDefined(settings.KPOSupplierDocumentNumberID) and IsDefined(r.DocNumContractor)
											reslocal = KPODOCEXTENSION::Utils::BulkUtils.SetAttrValue(
												catOnNodeTempl.AttrData, catID, settings.KPOSupplierDocumentNumberID, r.DocNumContractor )
									
									end
									//Supplier Name
									if IsFeature(settings, 'KPOSupplierNameID') and IsDefined(settings.KPOSupplierNameID) and IsDefined(r.Contractor)
										dataAttr = catAttr.(settings.KPOSupplierNameID)
										if isDefined(dataAttr)
											dictRow = KPODOCEXTENSION::Utils::DictionaryUtils.getRecordDataByGid(
													prgCtx, dataAttr.DictionaryTableName, 'Attr_Description', r.Contractor)
											if(dictRow.ok)
												tmpInt = dictRow.value.Attr_RecordID
												reslocal = KPODOCEXTENSION::Utils::BulkUtils.SetAttrValue(
													catOnNodeTempl.AttrData, catID, settings.KPOSupplierNameID, tmpInt )
											end
										end
									end
										//Supplier Revision Number
									if IsFeature(settings, 'KPOSupplierRevisionNumberID') and IsDefined(settings.KPOSupplierRevisionNumberID) and IsDefined(r.DocRevContractor)
										if (r.DocRevContractor == '')
											r.DocRevContractor = undefined
										end
										reslocal = KPODOCEXTENSION::Utils::BulkUtils.SetAttrValue(
											catOnNodeTempl.AttrData, catID, settings.KPOSupplierRevisionNumberID, r.DocRevContractor )
										
									end
									
									//Document Title ENG
									if IsFeature(settings, 'DocTitleEnKPOID') and IsDefined(settings.DocTitleEnKPOID) and IsDefined(r.DocTitleEn)
										reslocal = KPODOCEXTENSION::Utils::BulkUtils.SetAttrValue(
											catOnNodeTempl.AttrData, catID, settings.DocTitleEnKPOID, r.DocTitleEn )
										
									end
									
									//Document Title Rus
									if IsFeature(settings, 'DocTitleRuKPOID') and IsDefined(settings.DocTitleRuKPOID) and IsDefined(r.DocTitleRu)
										reslocal = KPODOCEXTENSION::Utils::BulkUtils.SetAttrValue(
											catOnNodeTempl.AttrData, catID, settings.DocTitleRuKPOID, r.DocTitleRu )
										
									end
									
									//Project Name Ru
									if IsFeature(settings, 'ProjectNameKPORUID') and IsDefined(settings.ProjectNameKPORUID) and IsDefined(r.ProjectNameRu)
										reslocal = KPODOCEXTENSION::Utils::BulkUtils.SetAttrValue(
												catOnNodeTempl.AttrData, catID, settings.ProjectNameKPORUID, r.ProjectNameRu )
									end
									
									// Supplier transmittal number
									if IsFeature(settings, 'TransmittalKPOID') and IsDefined(settings.TransmittalKPOID) and IsDefined(r.Transmittal)
										reslocal = KPODOCEXTENSION::Utils::BulkUtils.SetAttrValue(
												catOnNodeTempl.AttrData, catID, settings.TransmittalKPOID, r.Transmittal )
									end
									
									//Supplier Book Number
									if IsFeature(settings, 'BookNKPOID') and IsDefined(settings.BookNKPOID) and IsDefined(r.BookNumContractor)
											reslocal = KPODOCEXTENSION::Utils::BulkUtils.SetAttrValue(
												catOnNodeTempl.AttrData, catID, settings.BookNKPOID, r.BookNumContractor )
									end
									
									attrDataObj.fDefinitions = catOnNodeTempl.AttrData.fDefinitions
									attrDataObj.fData = catOnNodeTempl.AttrData.fData
									attrDataObj.DBPut()
								else
									attrDataObj.fDefinitions = catOnNodeTempl.AttrData.fDefinitions
									attrDataObj.fData = catOnNodeTempl.AttrData.fData
									attrDataObj.DBPut()
								end
							
							end
							
							//Set classification from templNode
							
							reslocal = KPODOCEXTENSION::Utils::DocUtils.SetClassification(prgCtx, TemplNode.pID, newNode.pID  )
							reslocal = KPODOCEXTENSION::Utils::BulkUtils.SetDocClassInDBTable(
										prgCtx, r.DocClass, r.DocRevContractor, r.BookNumContractor, r.idInOT )
						end
						echo( reslocal )
					else
						res.ok = false
						res.errMsg = dictRow.errMsg
					end
				else
					res.ok = false
					res.errMsg = "Please, fill in Document Class"
				end
			end
		else
			res.ok = false
			res.errMsg = "Document (id:" +request.idInOT + " ) not found in the system"	
		end

		
		return $SSCOMMON.Utils.sendJSON( ctxOut, this, web.ToJSON( res ) )
	end
end
