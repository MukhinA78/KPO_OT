package PAWDNOTIFICATIONS::AgentTask

public object AgentTask inherits PAWDNOTIFICATIONS::PAWDNotificationsRoot
	
	public	Assoc	performanceArr
	public function Assoc PerformanceTestJSON(String Event, Integer Time)
		
		Real	Elapsed_Time, t1, t2 
		
		if IsDefined(.performanceArr.(Event))
			
			t1 = .performanceArr.(Event).Time
			t2 = Time
			Elapsed_Time = (t2 - t1) / 1000.0
			.performanceArr.(Event).Time =  Elapsed_Time
			.performanceArr.(Event).StopTick = Time
		else
			
			.performanceArr.(Event) = Assoc.CreateAssoc()
			.performanceArr.(Event).Name = Event
			.performanceArr.(Event).StartTick = Time
			.performanceArr.(Event).Time = Time
		end
		
		return Undefined
	end
	
	public function Assoc agentNoticeContractTypePOC(Object prgCtx, Assoc settings)
		//
		Integer		objectsSubType = 848
		Integer		agentId = 9010
		//
		Assoc		ret = Assoc{ "ok":true, "errMsg":"", "data":{} }
		Assoc		availebleObjectsData, availebleUsers, defAttrsData, sapData
		RecArray	availebleObjects
		Assoc		AttrsData
		Dynamic		obj, existError
		Real		invoicedValue, targetValue 
		Assoc 		ws
		if (IsDefined(settings) && settings.isActive)
			
			AttrsData = $PAWDNOTIFICATIONS.Utils.getAttrsListByAgentSettings(settings)
			if (AttrsData.ok)
				
				availebleObjectsData = $PAWDNOTIFICATIONS.Utils.getObjectsListByAttrs(
					prgCtx,
					objectsSubType,
					AttrsData.data,
					agentId,
					settings.isSingleSend,
					settings.classification,
					settings.attrDefData)
				if (availebleObjectsData.ok)
					
					availebleObjects = availebleObjectsData.data
				else
					
					ret = availebleObjectsData
				end
			else
				
				ret = AttrsData
			end
			
			if (ret.ok)
				
				if (Length(availebleObjects) > 0)
					
					Integer i = 1
					for obj in availebleObjects
						
						ws = $PAWDATTRIBUTES.Utils.findParentWS(prgCtx,
							DAPI.GetNodeByID(prgCtx.DSession().fSession, DAPI.BY_DATAID, obj.DataID))
						Integer wsId = obj.DataID
						if (ws.ok)
							
							wsId = ws.data.pID
						end
						.PerformanceTestJSON("agentNoticeContractTypePOC_SAP", Date.Tick())
						sapData = $PAWDNOTIFICATIONS.Utils.getSapData(prgCtx, wsId, settings)
						.PerformanceTestJSON("agentNoticeContractTypePOC_SAP", Date.Tick())
						if (sapData.ok && isUndefined(sapData.data))
							
							continue
						elseif (sapData.ok && isDefined(sapData.data))
							
							Dynamic iv = sapData.data.OutputInvoicedValueParamName
							Dynamic tv = sapData.data.OutputTargetValueParamName
							if (Type(iv) != IntegerType && Type(iv) != RealType)
								iv = Str.Trim(iv)
								iv = Str.StringToValue(iv)
							end
							
							if (Type(tv) != IntegerType && Type(tv) != RealType)
								
								tv = Str.Trim(tv)
								tv = Str.StringToValue(tv)
							end
							
							invoicedValue = iv
							targetValue =  tv 
							if (targetValue == 0)
								
								targetValue = 0.0000001
							end
							
							Real ch = invoicedValue * 100 / targetValue 
							if (ch >= 75)
								// send notify
								availebleUsers = $PAWDNOTIFICATIONS.Utils.getUsersDataByAgentSettings(prgCtx, settings, obj.DataID)						
								if (availebleUsers.ok)
									
									defAttrsData = $PAWDNOTIFICATIONS.Utils.getDefAttrsDataOfSettings(prgCtx, obj.DataID, objectsSubType, settings)
									if (defAttrsData.ok)
										
										if ($Ssemailsupport)
											
											Dynamic sendData, sendRes
											for sendData in availebleUsers.data
												
												Assoc	repTags =	Assoc{
													"FIO": (sendData && sendData.senderName)? sendData.senderName:"",
													"ContractNumber": (IsFeature(defAttrsData.data, "contractNumber") && defAttrsData.data.("contractNumber") && Length(defAttrsData.data.("contractNumber").values) > 0 && defAttrsData.data.("contractNumber").values[1]) ? defAttrsData.data.("contractNumber").values[1]:"",
													"AgreementType": (IsFeature(defAttrsData.data, "agreementType") && defAttrsData.data.("agreementType") && Length(defAttrsData.data.("agreementType").values) > 0 && defAttrsData.data.("agreementType").values[1]) ? defAttrsData.data.("agreementType").values[1]:"",
													"Department":(IsFeature(defAttrsData.data, "department") && defAttrsData.data.("department") && Length(defAttrsData.data.("department").values) > 0 && defAttrsData.data.("department").values[1])?defAttrsData.data.("department").values[1]:"",
													"Object_test_Name":obj.Name,
													"ObjectLink":"<a href='" + settings.cs_urlPrefix + "?func=ll&objId=" + Str.String(Math.Abs(wsId)) + "&objAction=browse" + "'>"+obj.Name+"</a>"
												}
												sendRes = $Ssemailsupport.SendSMTPMailFromTemplate(prgCtx, \
													{sendData.email}, //List	recipients, \
													{sendData.email}, // header fields
													(settings.senderEmail)?settings.senderEmail:"notifyAgent@kpo.kz", //String	fromAddress, \
													(settings.senderEmail)?settings.senderEmail:"notifyAgent@kpo.kz", //String	replyTo, \					
													settings.emailTemplateID, //String	templateId, \
													repTags,//Assoc	replacementTags, \
													UNDEFINED,//String	bodyFileName = UNDEFINED, \
													'text/html',//String	bodyFileMime = UNDEFINED,
													{}//List	nodeIds = {}
												)
												
												if (sendRes.ok)
													
													$PAWDNOTIFICATIONS.Utils.putRecordToSendLogData(prgCtx, obj.DataID, agentId, .performanceArr.agentNoticeContractTypePOC_SAP.Time)
												else
													
													sendRes.errMsg = Str.String(obj.DataID) 
													sendRes.errMsg +=  [PAWD_NOTIFICATIONS.senderUser] + ": " 
													sendRes.errMsg += ((sendData && sendData.senderName)? sendData.senderName:"''") 
													sendRes.errMsg += ", " + [PAWD_NOTIFICATIONS.sendAdress] + ": "
													sendRes.errMsg += (sendData.email)?sendData.email:[PAWD_NOTIFICATIONS.notFilling] + ". (" 
													sendRes.errMsg += [PAWD_NOTIFICATIONS.noticeInsuranceContractor] + "):  " 
													sendRes.errMsg += sendRes.errMsg
													ret = sendRes  
												end
											end
										else
											
											ret = Assoc{ "ok":false, "errMsg":"Module 'Ssemailsupport' was not found.", "data":{} }
										end
									else
										
										ret = defAttrsData
									end
								else
									
									ret = availebleUsers
								end	
							end
						else
							
							existError = sapData
						end
						
						Assoc.Delete(.performanceArr, "agentNoticeContractTypePOC_SAP")
						if (!ret.ok && i < Length(availebleObjects))
							
							if (ws.ok)
								$PAWDNOTIFICATIONS.Utils.putRecordToErrorLogData(prgCtx, "(ID:" +Str.String(ws.data.DataID)+ ", Name: " + ws.data.Name+ ") " + [PAWD_NOTIFICATIONS.Error] + ". (" + [PAWD_NOTIFICATIONS.noticeContractTypePOC] + "):  " + ret.errMsg)
							else
								$PAWDNOTIFICATIONS.Utils.putRecordToErrorLogData(prgCtx, "(" + ws.errMsg + ") " + [PAWD_NOTIFICATIONS.Error] + ". (" + [PAWD_NOTIFICATIONS.noticeContractTypePOC] + "):  " + ret.errMsg)
							end
						end
						i+=1
					end	
					if (existError)
						
						ret = existError
					end
				else
					
					ret = Assoc{ "ok":false, "errMsg":"Available objects were not found.", "data":{} }
				end
			end
		else
			
			ret = Assoc{ "ok":false, "errMsg":"Agent is not active.", "data":{} }
		end
		
		if (!ret.ok)
			
			if (ws.ok)
				
				$PAWDNOTIFICATIONS.Utils.putRecordToErrorLogData(prgCtx, "(ID:" +Str.String(ws.data.DataID)+ ", Name: " + ws.data.Name+ ") " + [PAWD_NOTIFICATIONS.Error] + ". (" + [PAWD_NOTIFICATIONS.noticeContractTypePOC] + "):  " + ret.errMsg)
			else
				if (obj)
					
					$PAWDNOTIFICATIONS.Utils.putRecordToErrorLogData(prgCtx, "(ID:" + Str.String(obj.DataID)+ ") " + [PAWD_NOTIFICATIONS.Error] + ". (" + [PAWD_NOTIFICATIONS.noticeContractTypePOC] + "):  " + ret.errMsg)
				else
					
					$PAWDNOTIFICATIONS.Utils.putRecordToErrorLogData(prgCtx, [PAWD_NOTIFICATIONS.Error] + ". (" + [PAWD_NOTIFICATIONS.noticeContractTypePOC] + "):  " + ret.errMsg)
				end	
			end
		end
		
		return ret
	end
	
	public function Assoc agentNoticeContractTypeCOC(Object prgCtx, Assoc settings)
		//
		Integer		objectsSubType = 848
		Integer		agentId = 9011
		//
		Assoc		ret = Assoc{ "ok":true, "errMsg":"", "data":{} }
		Assoc		availebleObjectsData, availebleUsers, defAttrsData, sapData
		RecArray	availebleObjects
		Assoc		AttrsData
		Dynamic		obj, existError
		Real		commitedValue, targetValue 
		Assoc 		ws
		if (IsDefined(settings) && settings.isActive)
			
			AttrsData = $PAWDNOTIFICATIONS.Utils.getAttrsListByAgentSettings(settings)
			if (AttrsData.ok)
				
				availebleObjectsData = $PAWDNOTIFICATIONS.Utils.getObjectsListByAttrs(
					prgCtx,
					objectsSubType,
					AttrsData.data,
					agentId,
					settings.isSingleSend,
					settings.classification,
					settings.attrDefData)
				if (availebleObjectsData.ok)
					
					availebleObjects = availebleObjectsData.data
				else
					
					ret = availebleObjectsData
				end
			else
				
				ret = AttrsData
			end
			
			if (ret.ok)
				
				if (Length(availebleObjects) > 0)
					
					Integer i = 1
					for obj in availebleObjects
						
						ws = $PAWDATTRIBUTES.Utils.findParentWS(
							prgCtx,
							DAPI.GetNodeByID(prgCtx.DSession().fSession, DAPI.BY_DATAID, obj.DataID))
						Integer wsId = obj.DataID
						if (ws.ok)
							wsId = ws.data.pID
						end
						
						.PerformanceTestJSON("agentNoticeContractTypeCOC_SAP", Date.Tick())
						sapData = $PAWDNOTIFICATIONS.Utils.getSapData(prgCtx, wsId, settings)
						.PerformanceTestJSON("agentNoticeContractTypeCOC_SAP", Date.Tick())
						if (sapData.ok && isUndefined(sapData.data))
							
							continue
						elseif (sapData.ok && isDefined(sapData.data))
							
							Dynamic cv = sapData.data.OutputCommitedValueParamName
							Dynamic tv = sapData.data.OutputTargetValueParamName
							if (Type(cv) != IntegerType && Type(cv) != RealType)
								cv = Str.Trim(cv)
								cv = Str.StringToValue(cv)
							end
							
							if (Type(tv) != IntegerType &&  Type(tv) != RealType)
								tv = Str.Trim(tv)
								tv = Str.StringToValue(tv)
							end
							
							commitedValue = cv
							targetValue =  tv 
							if (targetValue == 0)
								
								targetValue = 0.0000001
							end
							
							Real ch = commitedValue * 100 / targetValue
							if (ch >= 75)
								// send notify
								availebleUsers = $PAWDNOTIFICATIONS.Utils.getUsersDataByAgentSettings(
									prgCtx, settings, obj.DataID)
								if (availebleUsers.ok)
									
									defAttrsData = $PAWDNOTIFICATIONS.Utils.getDefAttrsDataOfSettings(
										prgCtx, obj.DataID, objectsSubType, settings)
									if (defAttrsData.ok)
										
										if ($Ssemailsupport)
											
											Dynamic sendData, sendRes
											for sendData in availebleUsers.data
												
												Assoc	repTags =	Assoc{
													"FIO": (sendData && sendData.senderName)? sendData.senderName:"",
													"ContractNumber": (IsFeature(defAttrsData.data, "contractNumber") && defAttrsData.data.("contractNumber") && Length(defAttrsData.data.("contractNumber").values) > 0 && defAttrsData.data.("contractNumber").values[1]) ? defAttrsData.data.("contractNumber").values[1]:"",
													"AgreementType": (IsFeature(defAttrsData.data, "agreementType") && defAttrsData.data.("agreementType") && Length(defAttrsData.data.("agreementType").values) > 0 && defAttrsData.data.("agreementType").values[1]) ? defAttrsData.data.("agreementType").values[1]:"",
													"Department":(IsFeature(defAttrsData.data, "department") && defAttrsData.data.("department") && Length(defAttrsData.data.("department").values) > 0 && defAttrsData.data.("department").values[1])?defAttrsData.data.("department").values[1]:"",
													"Object_test_Name":obj.Name,
													"ObjectLink":"<a href='" + settings.cs_urlPrefix + "?func=ll&objId=" + Str.String(Math.Abs(wsId)) + "&objAction=browse" + "'>"+obj.Name+"</a>"
												}
												sendRes = $Ssemailsupport.SendSMTPMailFromTemplate(prgCtx, \
													{sendData.email}, //List	recipients, \
													{sendData.email}, // header fields
													(settings.senderEmail)?settings.senderEmail:"notifyAgent@kpo.kz", //String	fromAddress, \
													(settings.senderEmail)?settings.senderEmail:"notifyAgent@kpo.kz", //String	replyTo, \					
													settings.emailTemplateID, //String	templateId, \
													repTags,//Assoc	replacementTags, \
													UNDEFINED,//String	bodyFileName = UNDEFINED, \
													'text/html',//String	bodyFileMime = UNDEFINED,
													{}//List	nodeIds = {}
												)
												
												if (sendRes.ok)
													
													$PAWDNOTIFICATIONS.Utils.putRecordToSendLogData(prgCtx, obj.DataID, agentId, .performanceArr.agentNoticeContractTypeCOC_SAP.Time)
												else
													
													sendRes.errMsg = Str.String(obj.DataID) 
													sendRes.errMsg +=  [PAWD_NOTIFICATIONS.senderUser] + ": " 
													sendRes.errMsg += ((sendData && sendData.senderName)? sendData.senderName:"''") 
													sendRes.errMsg += ", " + [PAWD_NOTIFICATIONS.sendAdress] + ": " 
													sendRes.errMsg += (sendData.email)?sendData.email:[PAWD_NOTIFICATIONS.notFilling] + ". (" 
													sendRes.errMsg += [PAWD_NOTIFICATIONS.noticeInsuranceContractor] + "):  " 
													sendRes.errMsg += sendRes.errMsg
													ret = sendRes
												end
											end
										else
											
											ret = Assoc{ "ok":false, "errMsg":"Module 'Ssemailsupport' was not found.", "data":{} }
										end
									else
										
										ret = defAttrsData
									end
								else
									
									ret = availebleUsers
								end	
							end
						else
							
							existError = sapData
						end
						
						Assoc.Delete(.performanceArr, "agentNoticeContractTypeCOC_SAP")
						if (!ret.ok && i < Length(availebleObjects))
							
							if (ws.ok)
								
								$PAWDNOTIFICATIONS.Utils.putRecordToErrorLogData(prgCtx, "(ID:" +Str.String(ws.data.DataID)+ ", Name: " + ws.data.Name+ ") " + [PAWD_NOTIFICATIONS.Error] + ". (" + [PAWD_NOTIFICATIONS.noticeContractTypeCOC] + "):  " + ret.errMsg)
							else
								
								$PAWDNOTIFICATIONS.Utils.putRecordToErrorLogData(prgCtx, "(" + ws.errMsg + ") " + [PAWD_NOTIFICATIONS.Error] + ". (" + [PAWD_NOTIFICATIONS.noticeContractTypeCOC] + "):  " + ret.errMsg)
							end
						end 
						i+=1
					end	
					if (existError)
						
						ret = existError
					end
				else
					
					ret = Assoc{ "ok":false, "errMsg":"Available objects were not found.", "data":{} }
				end
			end
		else
			
			ret = Assoc{ "ok":false, "errMsg":"Agent is not active.", "data":{} }
		end
		
		if (!ret.ok)
			
			if (ws.ok)
				
				$PAWDNOTIFICATIONS.Utils.putRecordToErrorLogData(prgCtx, "(ID:" +Str.String(ws.data.DataID)+ ", Name: " + ws.data.Name+ ") " + [PAWD_NOTIFICATIONS.Error] + ". (" + [PAWD_NOTIFICATIONS.noticeContractTypeCOC] + "):  " + ret.errMsg)
			else
				if (obj)
					
					$PAWDNOTIFICATIONS.Utils.putRecordToErrorLogData(prgCtx, "(ID:" + Str.String(obj.DataID)+ ") " + [PAWD_NOTIFICATIONS.Error] + ". (" + [PAWD_NOTIFICATIONS.noticeContractTypeCOC] + "):  " + ret.errMsg)
				else
					
					$PAWDNOTIFICATIONS.Utils.putRecordToErrorLogData(prgCtx, [PAWD_NOTIFICATIONS.Error] + ". (" + [PAWD_NOTIFICATIONS.noticeContractTypeCOC] + "):  " + ret.errMsg)
				end
			end
		end
		
		return ret
	end
	
	public	function Assoc agentFinancialGuaranteeContractor(Object prgCtx, Assoc settings)
		//
		Integer		objectsSubType = (settings && IsFeature(settings, 'objType') && settings.objType) ? Str.StringToInteger(settings.objType) : 0
		Integer		agentId = 9012
		//
		Assoc		ret = Assoc{ "ok":true, "errMsg":"", "data":{} }
		Assoc		availebleObjectsData, availebleUsers, defAttrsData
		RecArray	availebleObjects
		Dynamic		attr, cat, llnode, webNode, obj, node, nodeData, attrData, fAttrData, expireDateForBankGuaranteeAttributeValue, attrCategoryValue
		Boolean		llnodeIsFind = false, attrsIsFind = false
		List		defineDocCategories
		Assoc		AttrsData
		//
		if (IsDefined(settings) && settings.isActive)
			
			AttrsData = $PAWDNOTIFICATIONS.Utils.getAttrsListByAgentSettings(settings)
			if (AttrsData.ok)
				
				availebleObjectsData = $PAWDNOTIFICATIONS.Utils.getObjectsListByAttrs(prgCtx, objectsSubType, AttrsData.data, agentId, settings.isSingleSend, settings.classification)
				if (availebleObjectsData.ok)
					availebleObjects = availebleObjectsData.data
				else
					
					ret = availebleObjectsData
				end
			else
				
				ret = AttrsData
			end
			
			if (ret.ok)
				
				if (Length(availebleObjects) > 0)
					for obj in availebleObjects
						
						expireDateForBankGuaranteeAttributeValue = undefined
						llnodeIsFind = false
						node = DAPI.GetNodeById(prgCtx.DSession().fSession, DAPI.BY_DATAID, obj.DataID)
						if (IsNotError(node) && IsDefined(node))
							
							webNode = $WebNode.WebNodes.GetItem(objectsSubType)
							if (IsNotError(webNode))
								
								llnode = WebNode.LLNode()
								if (IsNotError(llnode))
									
									llnodeIsFind = true
								end
							end
						end
						
						attrsIsFind = false
						if (llnodeIsFind)
							
							nodeData = llnode.NodeCategoriesGet(node)
							if (nodeData.OK)
								
								attrData = nodeData.AttrData
								fAttrData = attrData.fData
								defineDocCategories  = nodeData.AttrData.AttrGroupList()
								attrsIsFind = true
							end
						end
						if (attrsIsFind)
							
							for cat in defineDocCategories
								
								if (IsDefined(fAttrData.(cat)) && settings.attrDefData.expireDateForBankGuaranteeAttribute.category == cat[1])
									
									for attr in  fAttrData.(cat).Values[1]
										
										if (settings.attrDefData.expireDateForBankGuaranteeAttribute && \
											attr.ID == settings.attrDefData.expireDateForBankGuaranteeAttribute.attribute)
											
											expireDateForBankGuaranteeAttributeValue = attr.Values[1]
											break
										end
									end
								end
								if (IsDefined(fAttrData.(cat)) && settings.attrDefData.category.category == cat[1])
									
									for attr in  fAttrData.(cat).Values[1]
										if (settings.attrDefData.category && \
											attr.ID == settings.attrDefData.category.attribute)
											
											attrCategoryValue = attr.Values[1]
											break
										end
									end
								end
								if (expireDateForBankGuaranteeAttributeValue && attrCategoryValue)
									
									break
								end
							end
						end
						if (expireDateForBankGuaranteeAttributeValue && attrCategoryValue == settings.attrDefData.category.defaultValue)
							
							Integer ctrlDate = Date.DateInteger(Date.Now()) + 45
							Integer chDate = Date.DateInteger(expireDateForBankGuaranteeAttributeValue)
							if (ctrlDate >= chDate)
								//send notify
								availebleUsers = $PAWDNOTIFICATIONS.Utils.getUsersDataByAgentSettings(prgCtx, settings, obj.DataID)
								if (availebleUsers.ok)
									
									defAttrsData = $PAWDNOTIFICATIONS.Utils.getDefAttrsDataOfSettings(prgCtx, obj.DataID, objectsSubType, settings)
									if (defAttrsData.ok)
										
										if ($Ssemailsupport)
											
											Dynamic sendData, sendRes
											for sendData in availebleUsers.data
												
												Assoc ws = $PAWDATTRIBUTES.Utils.findParentWS (prgCtx, DAPI.GetNodeByID(prgCtx.DSession().fSession, DAPI.BY_DATAID, obj.DataID))
												Assoc wsDefAttrsData
												Integer wsId = obj.DataID
												if (ws.ok)
													
													wsId = ws.data.pID
													wsDefAttrsData = $PAWDNOTIFICATIONS.Utils.getDefAttrsDataOfSettings(prgCtx, wsId, 848, settings)
												end
												
												Assoc	sqlRecycledRet
												Boolean go = true
												
												String sqlRecycled = "select * from DTreeCore where DataID = " + Str.String(wsId) + " and Deleted = 1"
												sqlRecycledRet = $SSCOMMON.Utils.execSQL(prgCtx, this, sqlRecycled)
												if (wsDefAttrsData.ok && sqlRecycledRet.ok && 
													Length(sqlRecycledRet.data) > 0 
													//&& Math.Abs(sqlRecycledRet.data[1].OwnerID) == Math.Abs(recycleBinVolume) 
													)
													
													go = false
												end
												
												if (wsDefAttrsData.ok && go)
													
													Assoc	repTags =	Assoc{ 
														"FIO": (sendData && sendData.senderName)? sendData.senderName:"",
														"ContractNumber": (IsFeature(wsDefAttrsData.data, "contractNumber") && wsDefAttrsData.data.("contractNumber") && Length(wsDefAttrsData.data.("contractNumber").values) > 0 && wsDefAttrsData.data.("contractNumber").values[1]) ? wsDefAttrsData.data.("contractNumber").values[1]:"",
														"AgreementType": (IsFeature(wsDefAttrsData.data, "agreementType") && wsDefAttrsData.data.("agreementType") && Length(wsDefAttrsData.data.("agreementType").values) > 0 && wsDefAttrsData.data.("agreementType").values[1]) ? wsDefAttrsData.data.("agreementType").values[1]:"",
														"Department":(IsFeature(wsDefAttrsData.data, "department") && wsDefAttrsData.data.("department") && Length(wsDefAttrsData.data.("department").values) > 0 && wsDefAttrsData.data.("department").values[1])?wsDefAttrsData.data.("department").values[1]:"",
														//"ObjectLink":"<a href='" + settings.cs_urlPrefix + "?func=ll&objId=" + Str.String(wsId) + "&objAction=browse" + "'>"+obj.Name+"</a>"
														"Object_test_Name":obj.Name,
														//"ObjectLink":(settings.objType == '144') ?	"<a href='" + settings.cs_urlPrefix + "?func=ll&objId=" + Str.String(Math.Abs(node.pPARENTID)) + "&objAction=browse" + "'>"+"Risc cover"+"</a>" :
														//												"<a href='" + settings.cs_urlPrefix + "?func=ll&objId=" + Str.String(Math.Abs(node.pID)) + "&objAction=browse" + "'>"+"Risc cover"+"</a>"
														//"ObjectLink":(settings.objType == '144' || settings.objType == 144) ?	"<a href='" + settings.cs_urlPrefix + "?func=ll&objId=" + Str.String(Math.Abs(node.pID)) + "&objAction=attrvaluesedit" /*+ "&AttrSet=" /*+ Str.String(cat)*/ + "&version="+ Str.String(node.pVersionNum) +"&nexturl=" + Web.Escape(settings.cs_urlPrefix + "?func=ll&objid=" + Str.String(Math.Abs(node.pPARENTID)) + "&objAction=browse")+ "'>"+"Risc cover"+"</a>" :
														//												"<a href='" + settings.cs_urlPrefix + "?func=ll&objId=" + Str.String(Math.Abs(node.pPARENTID)) + "&objAction=attrvaluesedit" /*+ "&AttrSet=" + Str.String(cat)*/ + "&version="+ Str.String(node.pVersionNum) +"&nexturl=" + Web.Escape(settings.cs_urlPrefix + "?func=ll&objid=" + Str.String(Math.Abs(node.pPARENTID)) + "&objAction=browse")+ "'>"+"Risc cover"+"</a>"
														"ObjectLink":"<a href='" + settings.cs_urlPrefix + "?func=ll&objId=" + Str.String(Math.Abs(node.pID)) + "&objAction=attrvaluesedit" /*+ "&AttrSet=" /*+ Str.String(cat)*/ + "&version="+ Str.String(node.pVersionNum) +"&nexturl=" + Web.Escape(settings.cs_urlPrefix + "?func=ll&objid=" + Str.String(Math.Abs(node.pPARENTID)) + "&objAction=browse")+ "'>"+"Risc cover"+"</a>"
														
													}
													sendRes = $Ssemailsupport.SendSMTPMailFromTemplate(prgCtx, \
														{sendData.email}, //List	recipients, \
														{sendData.email}, // header fields
														(settings.senderEmail)?settings.senderEmail:"notifyAgent@kpo.kz", //String	fromAddress, \
														(settings.senderEmail)?settings.senderEmail:"notifyAgent@kpo.kz", //String	replyTo, \							
														settings.emailTemplateID, //String	templateId, \
														repTags,//Assoc	replacementTags, \
														UNDEFINED,//String	bodyFileName = UNDEFINED, \
														'text/html',//String	bodyFileMime = UNDEFINED,
														{}//List	nodeIds = {}
													)
													if (sendRes.ok)
														
														$PAWDNOTIFICATIONS.Utils.putRecordToSendLogData(prgCtx, obj.DataID, agentId)
													else
														
														sendRes.errMsg = Str.String(obj.DataID) 
														sendRes.errMsg +=  [PAWD_NOTIFICATIONS.senderUser] + ": " 
														sendRes.errMsg += ((sendData && sendData.senderName)? sendData.senderName:"''") 
														sendRes.errMsg += ", " + [PAWD_NOTIFICATIONS.sendAdress] + ": " 
														sendRes.errMsg += (sendData.email)?sendData.email:[PAWD_NOTIFICATIONS.notFilling] + ". (" 
														sendRes.errMsg += [PAWD_NOTIFICATIONS.noticeInsuranceContractor] + "):  " 
														sendRes.errMsg += sendRes.errMsg
														ret = sendRes  
													end
												else
													
													ret = wsDefAttrsData
												end
											end
										else
											
											ret = Assoc{ "ok":false, "errMsg":"Module 'Ssemailsupport' was not found.", "data":{} }
										end
									else
										
										ret = defAttrsData
									end
								else
									
									ret = availebleUsers
								end
						 	end
						 end
					end
				else
					
					ret = Assoc{ "ok":false, "errMsg":"Available objects were not found.", "data":{} }
				end
			end
		else
			
			ret = Assoc{ "ok":false, "errMsg":"Agent is not active.", "data":{} }
		end
		if (!ret.ok)
			
			$PAWDNOTIFICATIONS.Utils.putRecordToErrorLogData(prgCtx, [PAWD_NOTIFICATIONS.Error] + ". (" + [PAWD_NOTIFICATIONS.noticeFinancialGuaranteeContractor] + "):  " + ret.errMsg)
		end
		
		return ret
	end
	
	public function Assoc agentNoticeInsuranceContractor(Object prgCtx, Assoc settings)
		//
		Integer		objectsSubType = (settings && IsFeature(settings, 'objType') && settings.objType) ? Str.StringToInteger(settings.objType) : 0
		Integer		agentId = 9013
		//
		Assoc		ret = Assoc{ "ok":true, "errMsg":"", "data":{} }
		Assoc		availebleObjectsData, availebleUsers, defAttrsData
		RecArray	availebleObjects
		Dynamic		attr, cat, llnode, webNode, obj, node, nodeData, attrData, fAttrData, expireDateForInsuranceAttributeValue, attrCategoryValue
		Boolean		llnodeIsFind = false, attrsIsFind = false
		List		defineDocCategories
		Assoc		AttrsData
		//
		if (IsDefined(settings) && settings.isActive)
			
			AttrsData = $PAWDNOTIFICATIONS.Utils.getAttrsListByAgentSettings(settings)
			if (AttrsData.ok)
				
				availebleObjectsData = $PAWDNOTIFICATIONS.Utils.getObjectsListByAttrs(prgCtx, objectsSubType, AttrsData.data, agentId, settings.isSingleSend, settings.classification)
				if (availebleObjectsData.ok)
					
					availebleObjects = availebleObjectsData.data
				else
					
					ret = availebleObjectsData
				end
			else
				
				ret = AttrsData
			end
			if (ret.ok)
				
				if (Length(availebleObjects) > 0)
					
					for obj in availebleObjects
						
						expireDateForInsuranceAttributeValue = undefined
						llnodeIsFind = false
						node = DAPI.GetNodeById(prgCtx.DSession().fSession, DAPI.BY_DATAID, obj.DataID)
						if (IsNotError(node) && IsDefined(node))
							
							webNode = $WebNode.WebNodes.GetItem(objectsSubType)
							if (IsNotError(webNode))
								
								llnode = WebNode.LLNode()
								if (IsNotError(llnode))
									
									llnodeIsFind = true
								end
							end
						end
						
						attrsIsFind = false
						if (llnodeIsFind)
							
							nodeData = llnode.NodeCategoriesGet(node)
							if (nodeData.OK)
								
								attrData = nodeData.AttrData
								fAttrData = attrData.fData
								defineDocCategories  = nodeData.AttrData.AttrGroupList()
								attrsIsFind = true
							end
						end
						
						if (attrsIsFind)
							
							for cat in defineDocCategories
								
								if (IsDefined(fAttrData.(cat)) && settings.attrDefData.expireDateForInsuranceAttribute.category == cat[1])
									
									for attr in  fAttrData.(cat).Values[1]
										
										if (settings.attrDefData.expireDateForInsuranceAttribute && \
											attr.ID == settings.attrDefData.expireDateForInsuranceAttribute.attribute)
											
											expireDateForInsuranceAttributeValue = attr.Values[1]
											break
										end
									end
								end
								
								if (IsDefined(fAttrData.(cat)) && settings.attrDefData.category.category == cat[1])
									for attr in  fAttrData.(cat).Values[1]
										if (settings.attrDefData.category && \
											attr.ID == settings.attrDefData.category.attribute)
											attrCategoryValue = attr.Values[1]
											break
										end
									end
								end
								
								if (expireDateForInsuranceAttributeValue && attrCategoryValue)
									
						 			break
						 		end
							end
						end
						if (expireDateForInsuranceAttributeValue && attrCategoryValue == settings.attrDefData.category.defaultValue)
							
							Integer ctrlDate = Date.DateInteger(Date.Now()) + 45
							Integer chDate = Date.DateInteger(expireDateForInsuranceAttributeValue)
							if (ctrlDate >= chDate)
								//send notify
								availebleUsers = $PAWDNOTIFICATIONS.Utils.getUsersDataByAgentSettings(prgCtx, settings, obj.DataID)
								if (availebleUsers.ok)
									
									defAttrsData = $PAWDNOTIFICATIONS.Utils.getDefAttrsDataOfSettings(prgCtx, obj.DataID, objectsSubType, settings)
									if (defAttrsData.ok)
										
										if ($Ssemailsupport)
											
											Dynamic sendData, sendRes
											for sendData in availebleUsers.data
												
												Assoc ws = $PAWDATTRIBUTES.Utils.findParentWS (prgCtx, DAPI.GetNodeByID(prgCtx.DSession().fSession, DAPI.BY_DATAID, obj.DataID))
												Assoc wsDefAttrsData
												Integer wsId = obj.DataID
												if (ws.ok)
													
													wsId = ws.data.pID
													wsDefAttrsData = $PAWDNOTIFICATIONS.Utils.getDefAttrsDataOfSettings(prgCtx, wsId, 848, settings)
												end
												
												Assoc sqlRecycledRet
												Boolean go = true
												
												String sqlRecycled = "select * from DTreeCore where DataID = " + Str.String(wsId) + " and Deleted = 1"
												sqlRecycledRet = $SSCOMMON.Utils.execSQL(prgCtx, this, sqlRecycled)
												if (wsDefAttrsData.ok && 
													sqlRecycledRet.ok && 
													Length(sqlRecycledRet.data) > 0
													//&& Math.Abs(sqlRecycledRet.data[1].OwnerID) == Math.Abs(recycleBinVolume) 
													)
													
													go = false
												end
												
												if (wsDefAttrsData.ok && go)
													
													Assoc	repTags =	Assoc{ 
														"FIO": (sendData && sendData.senderName)? sendData.senderName:"",
														"ContractNumber": (IsFeature(wsDefAttrsData.data, "contractNumber") && wsDefAttrsData.data.("contractNumber") && Length(wsDefAttrsData.data.("contractNumber").values) > 0 && wsDefAttrsData.data.("contractNumber").values[1]) ? wsDefAttrsData.data.("contractNumber").values[1]:"",
														"AgreementType": (IsFeature(wsDefAttrsData.data, "agreementType") && wsDefAttrsData.data.("agreementType") && Length(wsDefAttrsData.data.("agreementType").values) > 0 && wsDefAttrsData.data.("agreementType").values[1]) ? wsDefAttrsData.data.("agreementType").values[1]:"",
														"Department":(IsFeature(wsDefAttrsData.data, "department") && wsDefAttrsData.data.("department") && Length(wsDefAttrsData.data.("department").values) > 0 && wsDefAttrsData.data.("department").values[1])?wsDefAttrsData.data.("department").values[1]:"",
														//"ObjectLink":"<a href='" + settings.cs_urlPrefix + "?func=ll&objId=" + Str.String(wsId) + "&objAction=browse" + "'>"+obj.Name+"</a>"
														"Object_test_Name":obj.Name,
														//"ObjectLink":"<a href='" + settings.cs_urlPrefix + "?func=ll&objId=" + Str.String(node.pPARENTID) + "&objAction=browse" + "'>"+"Risc cover"+"</a>"
														//"ObjectLink":(settings.objType == '144') ?	"<a href='" + settings.cs_urlPrefix + "?func=ll&objId=" + Str.String(Math.Abs(node.pPARENTID)) + "&objAction=browse" + "'>"+"Risc cover"+"</a>" :
														//												"<a href='" + settings.cs_urlPrefix + "?func=ll&objId=" + Str.String(Math.Abs(node.pID)) + "&objAction=browse" + "'>"+"Risc cover"+"</a>"
														//"ObjectLink":(settings.objType == '144' || settings.objType == 144) ?	"<a href='" + settings.cs_urlPrefix + "?func=ll&objId=" + Str.String(Math.Abs(node.pID)) + "&objAction=attrvaluesedit" /*+ "&AttrSet=" /*+ Str.String(cat)*/ + "&version="+ Str.String(node.pVersionNum) +"&nexturl=" + Web.Escape(settings.cs_urlPrefix + "?func=ll&objid=" + Str.String(Math.Abs(node.pPARENTID)) + "&objAction=browse")+ "'>"+"Risc cover"+"</a>" :
														//												"<a href='" + settings.cs_urlPrefix + "?func=ll&objId=" + Str.String(Math.Abs(node.pPARENTID)) + "&objAction=attrvaluesedit" /*+ "&AttrSet=" + Str.String(cat)*/ + "&version="+ Str.String(node.pVersionNum) +"&nexturl=" + Web.Escape(settings.cs_urlPrefix + "?func=ll&objid=" + Str.String(Math.Abs(node.pPARENTID)) + "&objAction=browse")+ "'>"+"Risc cover"+"</a>"
														"ObjectLink":"<a href='" + settings.cs_urlPrefix + "?func=ll&objId=" + Str.String(Math.Abs(node.pID)) + "&objAction=attrvaluesedit" /*+ "&AttrSet=" /*+ Str.String(cat)*/ + "&version="+ Str.String(node.pVersionNum) +"&nexturl=" + Web.Escape(settings.cs_urlPrefix + "?func=ll&objid=" + Str.String(Math.Abs(node.pPARENTID)) + "&objAction=browse")+ "'>"+"Risc cover"+"</a>"
													}
													sendRes = $Ssemailsupport.SendSMTPMailFromTemplate(prgCtx, \
														{sendData.email}, //List	recipients, \
														{sendData.email}, // header fields
														(settings.senderEmail)?settings.senderEmail:"notifyAgent@kpo.kz", //String	fromAddress, \
														(settings.senderEmail)?settings.senderEmail:"notifyAgent@kpo.kz", //String	replyTo, \				
														settings.emailTemplateID, //String	templateId, \
														repTags,//Assoc	replacementTags, \
														UNDEFINED,//String	bodyFileName = UNDEFINED, \
														'text/html',//String	bodyFileMime = UNDEFINED,
														{}//List	nodeIds = {}
													)
													
													if (sendRes.ok)
														
														$PAWDNOTIFICATIONS.Utils.putRecordToSendLogData(prgCtx, obj.DataID, agentId)
													else
														
														sendRes.errMsg = Str.String(obj.DataID) 
														sendRes.errMsg +=  [PAWD_NOTIFICATIONS.senderUser] + ": " 
														sendRes.errMsg += ((sendData && sendData.senderName)? sendData.senderName:"''") 
														sendRes.errMsg += ", " + [PAWD_NOTIFICATIONS.sendAdress] + ": " 
														sendRes.errMsg += (sendData.email)?sendData.email:[PAWD_NOTIFICATIONS.notFilling] + ". (" 
														sendRes.errMsg += [PAWD_NOTIFICATIONS.noticeInsuranceContractor] + "):  " 
														sendRes.errMsg += sendRes.errMsg
														ret = sendRes  
													end
												else
													
													ret = wsDefAttrsData
												end
											end
										else
											
											ret = Assoc{ "ok":false, "errMsg":"Module 'Ssemailsupport' was not found.", "data":{} }
										end
									else
										
										ret = defAttrsData
									end
								else
									
									ret = availebleUsers
								end
							end
						end
					end
				else
					
					ret = Assoc{ "ok":false, "errMsg":"Available objects were not found.", "data":{} }
				end
			end
		else
			
			ret = Assoc{ "ok":false, "errMsg":"Agent is not active.", "data":{} }
		end
		
		if (!ret.ok)
			
			$PAWDNOTIFICATIONS.Utils.putRecordToErrorLogData(prgCtx, [PAWD_NOTIFICATIONS.Error] + ". (" + [PAWD_NOTIFICATIONS.noticeInsuranceContractor] + "):  " + ret.errMsg)
		end
		
		return ret
	end
	
	public function Assoc agentNoticeApprovalContract(Object prgCtx, Assoc settings)
		//
		Integer		objectsSubType = 144
		Integer		agentId = 9014
		//
		Assoc		ret = Assoc{ "ok":true, "errMsg":"", "data":{} }
		Assoc		availebleObjectsData, availebleUsers, defAttrsData
		RecArray	availebleObjects
		Dynamic		attr, cat, llnode, webNode, obj, node, nodeData, attrData, fAttrData, releseIndicatorValue
		Boolean		llnodeIsFind = false, attrsIsFind = false
		List		defineDocCategories
		Assoc		AttrsData
		//
		if (IsDefined(settings) && settings.isActive)
			
			AttrsData = $PAWDNOTIFICATIONS.Utils.getAttrsListByAgentSettings(settings)
			if (AttrsData.ok)
				
				availebleObjectsData = $PAWDNOTIFICATIONS.Utils.getObjectsListByAttrs(prgCtx, objectsSubType, AttrsData.data, agentId, settings.isSingleSend, settings.classification)
				if (availebleObjectsData.ok)
					
					availebleObjects = availebleObjectsData.data
				else
					
					ret = availebleObjectsData
				end
			else
				
				ret = AttrsData
			end
			
			if (ret.ok)
				
				if (Length(availebleObjects) > 0)
					
					for obj in availebleObjects
						
						releseIndicatorValue = undefined
						llnodeIsFind = false
						node = DAPI.GetNodeById(prgCtx.DSession().fSession, DAPI.BY_DATAID, obj.DataID)
						if (IsNotError(node) && IsDefined(node))
							
							webNode = $WebNode.WebNodes.GetItem(objectsSubType)
							if (IsNotError(webNode))
								llnode = WebNode.LLNode()
								if (IsNotError(llnode))
									llnodeIsFind = true
								end
							end
						end
						
						attrsIsFind = false
						if (llnodeIsFind)
							
							nodeData = llnode.NodeCategoriesGet(node)
							if (nodeData.OK)
								
								attrData = nodeData.AttrData
								fAttrData = attrData.fData
								defineDocCategories  = nodeData.AttrData.AttrGroupList()
								attrsIsFind = true
							end
						end
						
						if (attrsIsFind)
							
							for cat in defineDocCategories
								
								if (IsDefined(fAttrData.(cat)) && settings.attrDefData.releseIndicator.category == cat[1])
									
									for attr in  fAttrData.(cat).Values[1]
										
										if (settings.attrDefData.releseIndicator && \
											attr.ID == settings.attrDefData.releseIndicator.attribute)
											
											releseIndicatorValue = attr.Values[1]
											break
										end
									end
								end
								
								if (releseIndicatorValue)
									
									break
								end
							end
						end
						if (releseIndicatorValue == true)
							//send notify
							availebleUsers = $PAWDNOTIFICATIONS.Utils.getUsersDataByAgentSettings(prgCtx, settings, obj.DataID)
							if (availebleUsers.ok)
								
								defAttrsData = $PAWDNOTIFICATIONS.Utils.getDefAttrsDataOfSettings(prgCtx, obj.DataID, objectsSubType, settings)
								if (defAttrsData.ok)
									
									if ($Ssemailsupport)
										Dynamic sendData, sendRes
										for sendData in availebleUsers.data
											
											Assoc ws = $PAWDATTRIBUTES.Utils.findParentWS (prgCtx, DAPI.GetNodeByID(prgCtx.DSession().fSession, DAPI.BY_DATAID, obj.DataID))
											Integer wsId = obj.DataID
											if (ws.ok)
												
												wsId = ws.data.pID
											end		
											Assoc	repTags =	Assoc{ 
												"FIO": (sendData && sendData.senderName)? sendData.senderName:"",
												"ContractNumber": (IsFeature(defAttrsData.data, "contractNumber") && defAttrsData.data.("contractNumber") && Length(defAttrsData.data.("contractNumber").values) > 0 && defAttrsData.data.("contractNumber").values[1]) ? defAttrsData.data.("contractNumber").values[1]:"",
												"AgreementType": (IsFeature(defAttrsData.data, "agreementType") && defAttrsData.data.("agreementType") && Length(defAttrsData.data.("agreementType").values) > 0 && defAttrsData.data.("agreementType").values[1]) ? defAttrsData.data.("agreementType").values[1]:"",
												"Department":(IsFeature(defAttrsData.data, "department") && defAttrsData.data.("department") && Length(defAttrsData.data.("department").values) > 0 && defAttrsData.data.("department").values[1])?defAttrsData.data.("department").values[1]:"",
												"Object_test_Name":obj.Name,
												"ObjectLink":"<a href='" + settings.cs_urlPrefix + "?func=ll&objId=" + Str.String(Math.Abs(wsId)) + "&objAction=browse" + "'>"+obj.Name+"</a>"
											}
											sendRes = $Ssemailsupport.SendSMTPMailFromTemplate(prgCtx, \
												{sendData.email}, //List	recipients, \
												{sendData.email}, // header fields
												(settings.senderEmail)?settings.senderEmail:"notifyAgent@kpo.kz", //String	fromAddress, \
												(settings.senderEmail)?settings.senderEmail:"notifyAgent@kpo.kz", //String	replyTo, \
												settings.emailTemplateID, //String	templateId, \
												repTags,//Assoc	replacementTags, \
												UNDEFINED,//String	bodyFileName = UNDEFINED, \
												'text/html',//String	bodyFileMime = UNDEFINED,
												{}//List	nodeIds = {}
											)
											
											if (sendRes.ok)
												
												$PAWDNOTIFICATIONS.Utils.putRecordToSendLogData(prgCtx, obj.DataID, agentId)
											else
												
												sendRes.errMsg = Str.String(obj.DataID) 
												sendRes.errMsg +=  [PAWD_NOTIFICATIONS.senderUser] + ": " 
												sendRes.errMsg += ((sendData && sendData.senderName)? sendData.senderName:"''") 
												sendRes.errMsg += ", " + [PAWD_NOTIFICATIONS.sendAdress] + ": " 
												sendRes.errMsg += (sendData.email)?sendData.email:[PAWD_NOTIFICATIONS.notFilling] + ". (" 
												sendRes.errMsg += [PAWD_NOTIFICATIONS.noticeInsuranceContractor] + "):  " 
												sendRes.errMsg += sendRes.errMsg
												ret = sendRes
											end
										end
									else
										
										ret = Assoc{ "ok":false, "errMsg":"Module 'Ssemailsupport' was not found.", "data":{} }
									end
								else
									
									ret = defAttrsData
								end
							else
								
								ret = availebleUsers
							end
						end
					end
				else
					
					ret = Assoc{ "ok":false, "errMsg":"Available objects were not found.", "data":{} }
				end
			end
		else
			
			ret = Assoc{ "ok":false, "errMsg":"Agent is not active.", "data":{} }
		end
		if (!ret.ok)
			
			$PAWDNOTIFICATIONS.Utils.putRecordToErrorLogData(prgCtx, [PAWD_NOTIFICATIONS.Error] + ". (" + [PAWD_NOTIFICATIONS.noticeInsuranceContractor] + "):  " + ret.errMsg)
		end
		
		return ret
	end
	
	public script agentExpireContracts
		
		function Assoc agentExpireContracts(Object prgCtx, Assoc settings)
			
			Assoc		ret = Assoc{"ok":true, "errMsg":"", "data":{}}
			Integer		agentId = $PAWDNOTIFICATIONS.agentExpireContracts.fAgentID
			Integer		objectsSubType = 848
			
			Assoc		availebleObjectsData, availebleUsers, defAttrsData
			RecArray	availebleObjects
			Dynamic		attr, cat, llnode, webNode, obj,
						node, nodeData, attrData, fAttrData,
						expireDateValue, closedFlagValue
			Boolean		llnodeIsFind = false, attrsIsFind = false
			List		defineDocCategories
			Assoc		AttrsData
			
			if (IsDefined(settings) && settings.isActive)
				
				AttrsData = $PAWDNOTIFICATIONS.Utils.getAttrsListByAgentSettings(settings)
				if (AttrsData.ok)
					
					availebleObjectsData = $PAWDNOTIFICATIONS.Utils.getObjectsListByAttrs(
							prgCtx,
							objectsSubType,
							AttrsData.data,
							agentId,
							settings.isSingleSend,
							settings.classifications,
							settings.attrDefData,//undefined,
							"expireContract",
							settings.alertsData)
							
					if (availebleObjectsData.ok)
						
						availebleObjects = availebleObjectsData.data
					else
						
						ret = availebleObjectsData
					end
				else
					ret = AttrsData
				end
				
				if (ret.ok)
					
					if (Length(availebleObjects) > 0)
						
						for obj in availebleObjects
							
							expireDateValue = undefined
							closedFlagValue = 0
							llnodeIsFind = false
							node = DAPI.GetNodeById(prgCtx.DSession().fSession, DAPI.BY_DATAID, obj.DataID)
							if (IsNotError(node) && IsDefined(node))
								
								webNode = $WebNode.WebNodes.GetItem(objectsSubType)
								if (IsNotError(webNode))
									
									llnode = WebNode.LLNode()
									if (IsNotError(llnode))
										
										llnodeIsFind = true
									end
								end
							end
							attrsIsFind = false
							if (llnodeIsFind)
								
								nodeData = llnode.NodeCategoriesGet(node)
								if (nodeData.OK)
									
									attrData = nodeData.AttrData
									fAttrData = attrData.fData
									defineDocCategories  = nodeData.AttrData.AttrGroupList()
									attrsIsFind = true
								end
							end
							if (attrsIsFind)
								
								for cat in defineDocCategories
									
									if (IsDefined(fAttrData.(cat)) && settings.attrDefData.expireDate.category == cat[1])
										
										for attr in  fAttrData.(cat).Values[1]
											
											if (settings.attrDefData.expireDate && \
												attr.ID == settings.attrDefData.expireDate.attribute)
												
												expireDateValue = attr.Values[1]
											end
										end
									end
									if (IsDefined(fAttrData.(cat)) && settings.attrDefData.closedFlag.category == cat[1])
										
										for attr in  fAttrData.(cat).Values[1]
											
											if (settings.attrDefData.closedFlag && \
												attr.ID == settings.attrDefData.closedFlag.attribute)
												
												closedFlagValue = attr.Values[1]
											end
										end
									end
									if (expireDateValue && closedFlagValue)
										
										break
									end
								end
							end
							
							/*
							if (expireDateValue > now &&
								 expireDateValue < (now + 60*60*24*30*6) && //6 month
								 closedFlagValue != 1 && closedFlagValue != true // contract is open 
								)
								
							end
							*/
							
							/*
							There is the next idea.
							1) [Parameter] field added to the [PAWDNotificationsCurrentLog] table
							2) Changed the mechanism for placing records in this table. 
								Now the records are entered by the "MERGE" request - this eliminates duplicate records.
							3) The [Parameter] field is additional parameters in the notification logic.
							4) In the case of notifications about the expiration of the contract, 
								we need to send notifications twice for 3 and for 6 months and also we ensure the flag (one-time sending)  is working.
							5) Accordingly, in the [Parameter] field, in our case, 
								is written information about the iteration of the operation (3 or 6), 
								which is subsequently processed to determine whether it is necessary to send notifications.
							*/
							
							Assoc doSendData = checkDoSend(
								Date.Now(),
								expireDateValue,
								closedFlagValue,
								obj.Parameter,
								settings.isSingleSend,
								settings.alertsData)
							
							Boolean doSend = doSendData.ok
							Integer parameter = doSendData.parameter
							
							if doSend
								//send notify
								availebleUsers = $PAWDNOTIFICATIONS.Utils.getUsersDataByAgentSettings(prgCtx, settings, obj.DataID)						
								if (availebleUsers.ok)
									
									defAttrsData = $PAWDNOTIFICATIONS.Utils.getDefAttrsDataOfSettings(prgCtx, obj.DataID, objectsSubType, settings)
									if (defAttrsData.ok)
										
										if ($Ssemailsupport)
											
											Dynamic sendData, sendRes
											for sendData in availebleUsers.data
												
												Assoc ws = $PAWDATTRIBUTES.Utils.findParentWS (prgCtx, DAPI.GetNodeByID(prgCtx.DSession().fSession, DAPI.BY_DATAID, obj.DataID))
												Integer wsId = obj.DataID
												if (ws.ok)
													wsId = ws.data.pID
												end
												Assoc	repTags =	Assoc{
													"FIO": (sendData && sendData.senderName)? sendData.senderName:"",
													"ContractNumber": (IsFeature(defAttrsData.data, "contractNumber") && defAttrsData.data.("contractNumber") && Length(defAttrsData.data.("contractNumber").values) > 0 && defAttrsData.data.("contractNumber").values[1]) ? defAttrsData.data.("contractNumber").values[1]:"",
													"AgreementType": (IsFeature(defAttrsData.data, "agreementType") && defAttrsData.data.("agreementType") && Length(defAttrsData.data.("agreementType").values) > 0 && defAttrsData.data.("agreementType").values[1]) ? defAttrsData.data.("agreementType").values[1]:"",
													"Department":(IsFeature(defAttrsData.data, "department") && defAttrsData.data.("department") && Length(defAttrsData.data.("department").values) > 0 && defAttrsData.data.("department").values[1])?defAttrsData.data.("department").values[1]:"",
													"Object_test_Name":obj.Name,
													"ExpireDate":Date.DateToString(expireDateValue, "%d.%m.%Y"),
													"ObjectLink":"<a href='" + settings.cs_urlPrefix + "?func=ll&objId=" + Str.String(Math.Abs(wsId)) + "&objAction=browse" + "'>"+obj.Name+"</a>"
												}
												sendRes = $Ssemailsupport.SendSMTPMailFromTemplate(prgCtx, \
													{sendData.email}, //List	recipients, \
													{sendData.email}, // header fields
													(settings.senderEmail)?settings.senderEmail:"notifyAgent@kpo.kz", //String	fromAddress, \
													(settings.senderEmail)?settings.senderEmail:"notifyAgent@kpo.kz", //String	replyTo, \					
													settings.emailTemplateID, //String	templateId, \
													repTags,//Assoc	replacementTags, \
													UNDEFINED,//String	bodyFileName = UNDEFINED, \
													'text/html',//String	bodyFileMime = UNDEFINED,
													{}//List	nodeIds = {}
												)
												
												if (sendRes.ok)
													
													$PAWDNOTIFICATIONS.Utils.putRecordToSendLogData(prgCtx, obj.DataID, agentId, 0, parameter)
												else
													
													String tempErrMsg = Str.String(obj.DataID)
													tempErrMsg += " " + [PAWD_NOTIFICATIONS.senderUser] + ": " 
													tempErrMsg += ((sendData && sendData.senderName)? sendData.senderName:"''") 
													tempErrMsg += ", " + [PAWD_NOTIFICATIONS.sendAdress] + ": " 
													tempErrMsg += " " + (sendData.email)?sendData.email:[PAWD_NOTIFICATIONS.notFilling] 
													tempErrMsg += " (" + [PAWD_NOTIFICATIONS.noticeExpireContracts] + "): " 
													tempErrMsg += sendRes.errMsg
													sendRes.errMsg = tempErrMsg
													ret = sendRes
												end
											end
										else
											
											ret = Assoc{ "ok":false, "errMsg":"Module 'Ssemailsupport' was not found.", "data":{} }
										end
									else
										
										ret = defAttrsData
									end
								else
									
									ret = availebleUsers
								end
							 end
						end
					else
						
						ret = Assoc{ "ok":false, "errMsg":"Available objects were not found.", "data":{} }
					end
				end
			else
				
				ret = Assoc{ "ok":false, "errMsg":"Agent is not active.", "data":{} }
			end
			if (!ret.ok)
				
				$PAWDNOTIFICATIONS.Utils.putRecordToErrorLogData(prgCtx, [PAWD_NOTIFICATIONS.Error] + ". (" + [PAWD_NOTIFICATIONS.noticeExpireContracts] + "): " + ret.errMsg)
			end
			
			return ret
		end
		
		function Assoc checkDoSend(	Date now, 
									Dynamic expireDateValue,
									Dynamic closedFlagValue,
									Dynamic recordParameter,
									Dynamic isSingleSend,
									Dynamic	alertsData)
									
			Integer	i, 
					len = length(alertsData)
			Dynamic curExpDate, nextExpDate
			Boolean doSend = false
			Dynamic parameter
			
			//alertsData = list.setUnion({ Assoc{"alertTime":0, "flagImg":undefined}}, alertsData)
			
			for(i = len; i >=1; i-=1)
				
				curExpDate = expireDateValue - alertsData[i].alertTime * 60*60*24*30
				if (i > 1)
					nextExpDate = expireDateValue - alertsData[i - 1].alertTime * 60*60*24*30
					
					if (now >= curExpDate && now < nextExpDate \
						&& closedFlagValue != 1 && closedFlagValue != true // contract is open 
					)
						parameter = alertsData[i].alertTime // 3,6,8,12 months
						if (!isDefined(recordParameter) && isSingleSend)
							
							doSend = true
						elseif (isDefined(recordParameter) && recordParameter == parameter && isSingleSend)
							
							doSend = false
						elseif (isDefined(recordParameter) && recordParameter != parameter && isSingleSend)
							
							doSend = true
						elseif (!isSingleSend)
							
							doSend = true
						end
						
						break
					end
				else
					if (now >= curExpDate &&
						closedFlagValue != 1 && closedFlagValue != true // contract is open 
					)
						parameter = alertsData[i].alertTime // 3,6,8,12 months
						if (!isDefined(recordParameter) && isSingleSend)
							doSend = true
						elseif (isDefined(recordParameter) && recordParameter == parameter && isSingleSend)
							doSend = false
						elseif (isDefined(recordParameter) && recordParameter != parameter && isSingleSend)
							doSend = true
						elseif (!isSingleSend)
							doSend = true
						end
						break
					end
				end
			end
			
			/*
			Dynamic expSix = expireDateValue - 60*60*24*30*6 //6 month	
			Dynamic expThree = expireDateValue - 60*60*24*30*3 //3 month
			if (now <	expireDateValue &&
				now <	expThree && //3 month
				now >= expSix && //6 month
				closedFlagValue != 1 && closedFlagValue != true // contract is open 
			)
				// Before six month
				parameter = 6
				if (!isDefined(recordParameter) && isSingleSend)
					doSend = true
				elseif (isDefined(recordParameter) && isSingleSend)
					doSend = false
				elseif (!isSingleSend)
					doSend = true
				end
			end
			
			if (now < expireDateValue &&
				now >= expThree && //3 month
				closedFlagValue != 1 && closedFlagValue != true // contract is open 
			)
				// Before tree month
				if ((!isDefined(recordParameter) && isSingleSend) ||
					(isDefined(recordParameter) && recordParameter == 6 && isSingleSend))
					doSend = true
				elseif (isDefined(recordParameter) && isSingleSend)
					doSend = false
				elseif (!isSingleSend)
					doSend = true
				end
				parameter = 3
			end
			*/
			return Assoc{ "ok":doSend, "parameter" : parameter }
		end
	endscript
end
