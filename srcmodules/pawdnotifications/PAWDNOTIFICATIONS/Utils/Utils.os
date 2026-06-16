package PAWDNOTIFICATIONS::Utils
 
public object Utils inherits PAWDNOTIFICATIONS::PAWDNotificationsRoot
	
	public function Assoc getSettings(Object prgCtx)
		
		Assoc		settings	=	Assoc{
			"Constants" : Assoc{
				"AmdClassification": Assoc{
					"name":	[PAWD_NOTIFICATIONS.AmdClassification],
					"nik":"AmdClassification",
					"type":	"classification",
					"value": undefined
				},
				"attrFinancialImpact": Assoc{
					"name":	[PAWD_NOTIFICATIONS.attrFinancialImpact],
					"nik":"attrFinancialImpact",
					"type":	"attribute",
					"value": Assoc{"CategoryID":undefined, "AttributeID":undefined}
				}
			}
		}
			
		Dynamic		savedSettings = CAPI.IniGet(prgCtx.fDbConnect.fLogin, 'PAWDNOTIFICATIONS', 'constantsSettings')
		if (savedSettings)
			Dynamic rS = Str.StringToValue(savedSettings)
			if (rS)
				Assoc	sSettings	= Assoc{
					"Constants" : rS
				}
				settings = sSettings
			end
		end
		
		return settings
	end
	
	//Purpose: <Auxiliary function for to get information about all agents module>
	//Parameters:   <prgCtx> - program context
	//Return: <Information about all agents module>
	//Remark: <>
	public function List getAllAgentsData(Object prgCtx)
		List	ret = {Assoc{
				"id":9010, 
				"description":[PAWD_NOTIFICATIONS.noticeContractTypePOC],
				"name": "agentNoticeContractTypePOC"
			}, Assoc{
				"id":9011, 
				"description":[PAWD_NOTIFICATIONS.noticeContractTypeCOC],
				"name": "agentNoticeContractTypeCOC"
			}, Assoc{
				"id":9012, 
				"description":[PAWD_NOTIFICATIONS.noticeFinancialGuaranteeContractor],
				"name": "agentFinancialGuaranteeContractor"
			}, Assoc{
				"id":9013, 
				"description":[PAWD_NOTIFICATIONS.noticeInsuranceContractor],
				"name": "agentNoticeInsuranceContractor"
			}/*, Assoc{
				"id":9014, 
				"description":[PAWD_NOTIFICATIONS.noticeApprovalContract],
				"name": "agentNoticeApprovalContract"
			}*/ //Commented by BUG2696
			, Assoc{
				"id":9023, 
				"description":[PAWD_NOTIFICATIONS.noticeExpireContracts],
				"name": "agentExpireContracts"
			}
		}
		
		return	ret
	end
	
	//Purpose: <The function representing the logging information in a page form>
	//Parameters:   <prgCtx> - program context
	//				<startRow> - The first row in view
	//				<endRow> - The lat row in view
	//				<docFilter> - The data of document name filter
	//				<dateFrom> - Date from
	//				<dateTo> - Date to
	//Return: <Information about logged objects in the current page>
	//Remark: <>
	public function Dynamic getSendLogData(Object prgCtx, Integer startRow, Integer endRow, String docFilter, String dateFrom, String dateTo)
		String		docFilterSql = " and upper(dt.[Name]) like upper(N'%" + docFilter + "%') "
		String		dateFilterSql = " and l.[NotifDate] >= '" + dateFrom + "' and l.[NotifDate] <='" + dateTo + "' "
		String		sqlStr =	"with AllRecords as " 
					sqlStr +=	"("
					sqlStr +=	"select row_number() over(order by NotifDate desc) as RowNumber, [ID] "
					sqlStr +=	",dt.[Name] as [docName] "
					sqlStr +=	",[NotifID] "
					sqlStr +=	",case "
					sqlStr +=	"	when([NotifID] = 9010) then '" + Web.Escape([PAWD_NOTIFICATIONS.noticeContractTypePOC]) + "' "
					sqlStr +=	"	when([NotifID] = 9011) then '" + Web.Escape([PAWD_NOTIFICATIONS.noticeContractTypeCOC]) + "' "
					sqlStr +=	"	when([NotifID] = 9012) then '" + Web.Escape([PAWD_NOTIFICATIONS.noticeFinancialGuaranteeContractor]) + "' "
					sqlStr +=	"	when([NotifID] = 9013) then '" + Web.Escape([PAWD_NOTIFICATIONS.noticeInsuranceContractor]) + "' "
					sqlStr +=	"	when([NotifID] = 9014) then '" + Web.Escape([PAWD_NOTIFICATIONS.noticeApprovalContract]) + "' "
					sqlStr +=	"	when([NotifID] = 9023) then '" + Web.Escape([PAWD_NOTIFICATIONS.noticeExpireContracts]) + "' "
					sqlStr +=	"	else NULL "
					sqlStr +=	"end as NotifName "
					sqlStr +=	",[NotifDate] "
					sqlStr +=	",[SapTime] "
					sqlStr +=	"from [PAWDNotificationsLog] as l "
					sqlStr +=	"left join [DTree] as dt on l.ID = dt.DataID "
					sqlStr +=	"where (1 = 1) "
					if (docFilter)
						sqlStr += docFilterSql
					end
					if (dateFrom && dateTo)
						sqlStr += dateFilterSql
					end
					sqlStr +=	") "
					sqlStr +=	"select * from AllRecords "
					sqlStr +=	"where RowNumber BETWEEN " + Str.String(startRow) + " AND " + Str.String(endRow) + " "
					
					sqlStr +=	"order by NotifDate desc "
		String		sqlCount = "select count(*) as totalCount from [PAWDNotificationsLog] as l "
					sqlCount += "left join [DTree] as dt on l.ID = dt.DataID where (1 = 1) "
					if (docFilter)
						sqlCount += docFilterSql
					end
					if (dateFrom && dateTo)
						sqlCount += dateFilterSql
					end
		Assoc		recordsData	=	$SSCOMMON.Utils.execSQL(prgCtx, this, sqlStr, false), \
					totalCountData	=	$SSCOMMON.Utils.execSQL(prgCtx, this, sqlCount, false)
		return Assoc{
			"recordsData": recordsData,
			"totalCountData": totalCountData
		}
	end
	
	//Purpose: <The function representing the errorlogging information in a page form>
	//Parameters:   <prgCtx> - program context
	//				<startRow> - The first row in view
	//				<endRow> - The lat row in view
	//				<msgFilter> - The data of message filter
	//				<dateFrom> - Date from
	//				<dateTo> - Date to
	//Return: <Information about errorlogging objects in the current page>
	//Remark: <>
	public function Dynamic getErrorLogData(Object prgCtx, Integer startRow, Integer endRow, String msgFilter, String dateFrom, String dateTo)
		String		msgFilterSql = " and upper(l.[Message]) like upper(N'%" + msgFilter + "%') "
		String		dateFilterSql = " and l.[ErrorDate] >= '" + dateFrom + "' and l.[ErrorDate] <='" + dateTo + "' "
		String		sqlStr =	"with AllRecords as " 
					sqlStr +=	"("
					sqlStr +=	"select row_number() over(order by ErrorDate desc) as RowNumber, [ID] "
	  				sqlStr +=	",l.[Message] "
      				sqlStr +=	",[ErrorDate] "
  					sqlStr +=	"from [PAWDNotificationsErrorLog] as l "
					sqlStr +=	"where (1 = 1) "
					if (msgFilter)
						sqlStr += msgFilterSql
					end
					if (dateFrom && dateTo)
						sqlStr += dateFilterSql
					end
					sqlStr +=	") "
					sqlStr +=	"select * from AllRecords "
					sqlStr +=	"where RowNumber BETWEEN " + Str.String(startRow) + " AND " + Str.String(endRow) + " "
					
					sqlStr +=	"order by ErrorDate desc "
		String		sqlCount = "select count(*) as totalCount from [PAWDNotificationsErrorLog] as l "
					sqlCount += "where (1 = 1) "
					if (msgFilter)
						sqlCount += msgFilterSql
					end
					if (dateFrom && dateTo)
						sqlCount += dateFilterSql
					end
		Assoc		recordsData	=	$SSCOMMON.Utils.execSQL(prgCtx, this, sqlStr, false), \
					totalCountData	=	$SSCOMMON.Utils.execSQL(prgCtx, this, sqlCount, false)
		return Assoc{
			"recordsData": recordsData,
			"totalCountData": totalCountData
		}
	end
	
	//Purpose: <The function write row to error log table>
	//Parameters:   <prgCtx> - program context
	//				<message> - Error message
	//Return: <Result recording>
	//Remark: <>
	public function Dynamic putRecordToErrorLogData(Object prgCtx, String message)
		Assoc		ret
		message		= Str.ReplaceAll(message, "'", "''")
		String		sqlStr = "insert into PAWDNotificationsErrorLog(Message, ErrorDate) values (N'"
		sqlStr += (message)?message:"" 
		sqlStr += "', :A1)"
		ret	=	$SSCOMMON.Utils.execSQL(prgCtx, this, sqlStr, true, {Date.Now()})
		return ret
	end
	
	//Purpose: <The function write row to send log table>
	//Parameters:   <prgCtx> - program context
	//				<objID> - Object id
	//				<agentID> - Agent id
	//Return: <Result recording>
	//Remark: <>
	public function Dynamic putRecordToSendLogData(Object prgCtx, Integer objID, Integer agentID, Real sapTime = 0, Integer parameter = 0)
		
		Assoc		ret
		String		sqlStr = "insert into PAWDNotificationsLog(ID, NotifID, NotifDate, SapTime) values (:A1, :A2, :A3, :A4)"
		ret	=	$SSCOMMON.Utils.execSQL(prgCtx, this, sqlStr, true, {objID, agentID, Date.Now(), sapTime}) 
		
		sqlStr =	"merge [PAWDNotificationsCurrentLog] as target " + \
				"USING (select %1 as ID, %2 as NotifID) as source " + \
				"ON (target.ID = source.ID and target.NotifID = source.NotifID) " + \
				"WHEN MATCHED THEN UPDATE SET [Parameter]=%4 " + \
				"WHEN NOT MATCHED THEN INSERT ([ID], [NotifID], [NotifDate], [SapTime], [Parameter]) VALUES (%1, %2, :A1, %3, %4);"
		sqlStr = str.format(sqlStr, objID, agentID, sapTime, parameter)
		ret	=	$SSCOMMON.Utils.execSQL(prgCtx, this, sqlStr, true, {Date.Now()})
		
		return ret
	end
	
	//Purpose: <The function run agent by ID>
	//Parameters:   <prgCtx> - program context
	//				<agentID> - Agent id
	//				<manual> - true: manual, false: automatically
	//Return: <Result recording>
	//Remark: <>
	public function Dynamic runAgent(Object prgCtx, Integer agentID, Boolean manual)
		
		Assoc	ret, agentSettings	
		Dynamic	settings = CAPI.IniGet(prgCtx.fDbConnect.fLogin, 'PAWDNOTIFICATIONS', 'ExtendetAgentsData')
		//Dynamic	writeRes = $PAWDNOTIFICATIONS.Utils.putRecordToErrorLogData(prgCtx, "Start agent: " + Str.String(agentID) )
		if (IsNotError(settings) && IsDefined(settings) &&  IsFeature(settings, agentID))
			
			agentSettings = settings.(agentID)
			if (Type(agentSettings) == Assoc.AssocType)
				
				if ((IsDefined(agentSettings) && agentSettings.isActive) || manual)
					
					ret = $PAWDNOTIFICATIONS.Utils.runAgentOfSetting(prgCtx, agentID, agentSettings)
				else
					
					ret = Assoc{"ok":false, "errMsg": [PAWD_NOTIFICATIONS.AgentIsNotActive]}
				end
			else
				
				ret = Assoc{"ok":false, "errMsg": [PAWD_NOTIFICATIONS.settingsForAgentIsUndefined ]}
			end
		else
			
			ret = Assoc{"ok":false, "errMsg": [PAWD_NOTIFICATIONS.settingsForAgentIsUndefined ]}
		end
		
		//writeRes = $PAWDNOTIFICATIONS.Utils.putRecordToErrorLogData(prgCtx, "End agent: " + Str.String(agentID) )
		return ret
	end
	
	//Purpose: <The function run agent by ID>
	//Parameters:   <prgCtx> - program context
	//				<agentID> - Agent id
	//				<manual> - true: manual, false: automatically
	//Return: <Result recording>
	//Remark: <>
	public function Assoc runAgentOfSetting(Object prgCtx, Integer agentID, Assoc agentSettings)
		
		Assoc ret = Assoc{"ok":false, "errMsg": "Undefined error."}
		switch(agentID)
			
			case 9010
				
				ret = $PAWDNOTIFICATIONS.AgentTask.agentNoticeContractTypePOC(prgCtx, agentSettings)
			end
			case 9011
				
				ret = $PAWDNOTIFICATIONS.AgentTask.agentNoticeContractTypeCOC(prgCtx, agentSettings)
			end
			case 9012
				
				ret = $PAWDNOTIFICATIONS.AgentTask.agentFinancialGuaranteeContractor(prgCtx, agentSettings)
			end
			case 9013
				
				ret = $PAWDNOTIFICATIONS.AgentTask.agentNoticeInsuranceContractor(prgCtx, agentSettings)
			end
			case 9014
				
				ret = $PAWDNOTIFICATIONS.AgentTask.agentNoticeApprovalContract(prgCtx, agentSettings)
			end
			case 9023
				
				ret = $PAWDNOTIFICATIONS.AgentTask.agentExpireContracts(prgCtx, agentSettings)
			end
		end
		
		return ret
	end
	
	//Purpose: <The function retrive information about all system categories >
	//Parameters:   <prgCtx> - program context
	//Return: <Information about all system categories>
	//Remark: <>
	public function Assoc GetCategoriesList(Object prgCtx)
			
		Assoc	result, dbResults
		String	sqlStr 
		
		result.value = Undefined
		result.OK = TRUE
		
		sqlStr =	"select DataID, Name from DTree where SubType=" + Str.ValueToString($ApplTypeCategory) + 
					" order by Name asc"
		dbResults = $SSCOMMON.Utils.execSQL(prgCtx, this, sqlStr)
					
		if (dbResults.OK)
			
			result.value = dbResults.data
		else
			
			result.OK = FALSE
			result.ErrMsg = [PAWD_NOTIFICATIONS.ERRCANNOTCATEGORYLIST]
		end	
		
		return result
	end
	
	//Purpose: <The function retrive information about all system users for assigned agent and assigned get users method>
	//Parameters:   <prgCtx> - program context
	//Parameters:   <settings> - Agent settings
	//Return: <Information about all system users for assigned agent and assigned get users method>
	//Remark: <>	
	public function Assoc getUsersDataByAgentSettings(Object prgCtx, Assoc settings, Integer objID = undefined)
		Assoc ret = Assoc{"ok":true,"errMsg":"","data":{}}
		Dynamic	u, usersData
		list eList = {}
		switch (settings.sendType)
			
			case 'role' 
				
				usersData = UAPI.ChildrenListByID(prgCtx.USession().fSession, Str.StringToValue(settings.singleRole.id))				
				if (usersData && Length(usersData) > 0)
					
					for u in usersData
						
						if (u.MailAddress)
							
							eList = List.SetAdd(eList, Assoc{"email":u.MailAddress, "senderName": ((u.LastName)?u.LastName:"") + " " + ((u.FirstName)?u.FirstName:"") + "(" + u.Name + ")"})
						end
					end
					
					ret = Assoc{"ok":true,"errMsg":"","data":eList}
				else
					
					ret = usersData
				end
			end
			case 'email'
				
				Dynamic eN, fN, eD
				DAPINODE pNode= DAPI.GetNodeByID(prgCtx.DSession().fSession, objID)
				Integer tmp 
				
				if (pNode && IsNotError(pNode))
					
					if (IsFeature(settings, 'parentType') &&  settings.parentType && settings.parentType == 'WS')
						
						pNode= DAPI.GetNodeByID(prgCtx.DSession().fSession, Math.Abs(pNode.pVOLUMEID))
						if (pNode && IsNotError(pNode))
							
							pNode= DAPI.GetNodeByID(prgCtx.DSession().fSession, pNode.pPARENTID)
						end
					else
						
						pNode= DAPI.GetNodeByID(prgCtx.DSession().fSession, pNode.pPARENTID)
					end
					if (pNode && IsNotError(pNode))
						
						if (IsFeature(settings, 'emailsData') &&  settings.emailsData)
							
							for eD in settings.emailsData
								
								for fN in eD.folders
									
									if (IsFeature(fN, 'folderID') && fN.folderID)
										
										tmp = undefined
										if (Type(fN.folderID) == StringType)
											
											tmp = Str.StringToValue(fN.folderID)
										else
											
											tmp = fN.folderID
										end
									end
									if (tmp == pNode.pID)
										
										for eN in eD.emails
											
											if (IsFeature(eN, 'address') && eN.address)
												
												eList = List.SetAdd(eList,  Assoc{"email":eN.address, "senderName": [PAWD_NOTIFICATIONS.Employer]})
											end
										end
									end
								end
							end 
						else
							
							ret = Assoc{"ok":false,"errMsg":"Incorrect settings", "data":undefined}
						end
					else
						
						ret = Assoc{"ok":false,"errMsg":"Can not get parent node", "data":undefined}
					end
				else
					
					ret = Assoc{"ok":false,"errMsg":"Can not get parent Node for: " + Str.String (objID) + " ", "data":undefined}
				end
				if (ret.ok)
					
					ret = Assoc{"ok":true,"errMsg":"","data":eList}
				end
			end
			case 'permission'
				
				String	sqlStr =	"select acl.RightID,  ku.Type from [DTreeACL] as acl " + \
  								"left join KUAF as ku on acl.RightID = ku.ID " + \
  								"where DataID = " + Str.String(objID) + " " + \
  								"and See >= 2 " + \
  								"and [RightID] > 0"
  				Assoc	res	=	$SSCOMMON.Utils.execSQL(prgCtx, this, sqlStr, false)
  				Dynamic	e, user
  				if (res.ok)
  					for e in res.data
  						switch(e.Type) 
  							case 0
  								
  								user = UAPI.GetUserByID(prgCtx.USession().fSession, e.RightID)
  								if (IsNotError(user))
  									if (user[1].MailAddress)
  										eList = List.SetAdd(eList,  Assoc{"email":(user[1].MailAddress)?user[1].MailAddress:"", "senderName": ((user[1].LastName)?user[1].LastName:"") + " " + ((user[1].FirstName)?user[1].FirstName:"") + "(" + user[1].Name + ")"})
  									end
  								end
  							end
  							case 1
  								
  								usersData = UAPI.ChildrenListByID(prgCtx.USession().fSession, e.RightID)
								if (usersData && Length(usersData) > 0)
									for u in usersData
										if (u.MailAddress)
											eList = List.SetAdd(eList,  Assoc{"email":u.MailAddress, "senderName": ((u.LastName)?u.LastName:"") + " " + ((u.FirstName)?u.FirstName:"") + "(" + u.Name + ")"})
										end
									end
									
									ret = Assoc{"ok":true,"errMsg":"","data":eList}
								end
  							end
  						end
  					end
  					ret = Assoc{"ok":true,"errMsg":"","data":eList}
  				else
  					
					ret = res
				end
			end
		end
		
		return ret
	end
	
	//Purpose: <The function retrive information about all objects of the agent attribute settings>
	//Parameters:   <prgCtx> - program context
	//Parameters:   <subtype> - object subtype
	//Parameters:   <attrs> - attributes list
	//Parameters:   <agentId> - Agent id
	//Parameters:   <isSingleSend> - send auth method single/multiplay
	//Return: <Information about objects>
	//Remark: <>	
	public function Assoc getObjectsListByAttrs(
		Object prgCtx,
		Integer subtype,
		List attrs,
		Integer agentId,
		Boolean isSingleSend,
		Dynamic classId,
		Dynamic settingsAttrsDef = Undefined,
		string taskType = "",
		Dynamic alerts = Undefined)
		
		Assoc ret
		Dynamic	attr
		List classIdList = {}
		If Type(classId) == IntegerType
			
			classIdList = {classId}
		elseif Type(classId) == ListType
			
			Assoc tmpClassif
			for tmpClassif in classId
				classIdList = {@classIdList, tmpClassif.id}
			end
		else
			
			ret = Assoc{"ok": false, "errMsg": [PAWD_NOTIFICATIONS.CatListIsEmpty]} 
			return ret
		end
		
		String	whereStr = " where dt.SubType = " + Str.String(subtype) + " ", \
				joinStr = "", \
				sqlStr = "select DISTINCT dt.DataID, dt.Name, nfy.Parameter from [DTree] as dt "
		
		Integer	i = 1, docTemplateVolID = -1
		Assoc dtVolume
		if ($Doctemplates)
			
			dtVolume = $Doctemplates.Util.GetDocumentTemplateVolID(prgCtx)
			if (dtVolume.ok)
				
				docTemplateVolID = dtVolume.docTemplateVolID
			end
		end
		if Length(classIdList) > 0
			
			String classIdListStr = "("
			Integer classIdtmp
			for classIdtmp in classIdList
				
				classIdListStr += " llc.CID = " + Str.String(classIdtmp) + " or "
			end
			
			classIdListStr += " llc.CID = " + Str.String(classIdtmp)
			joinStr += " inner join LLClassify llc on llc.ID = dt.DataID and (" + classIdListStr + ") and llc.Status = 'accepted')" 
		end
		
		if (Length(attrs) > 0)
			
			if (settingsAttrsDef && isFeature(settingsAttrsDef, 'closedFlag') \
					&& settingsAttrsDef.closedFlag.category \
					&& settingsAttrsDef.closedFlag.attribute) 
					
				for attr in attrs
					
					if (settingsAttrsDef.closedFlag.category == attr.category \
						&& settingsAttrsDef.closedFlag.attribute == attr.attribute)
						
						if (IsFeature(attr, 'searchContainer') && attr.searchContainer == 'bws')
							
							joinStr +=" left join [LLAttrData] as a" + Str.String(i) + " on dt.OwnerID = a" + Str.String(i) + ".ID "
						else
							
							joinStr +=" left join [LLAttrData] as a" + Str.String(i) + " on dt.DataID = a" + Str.String(i) + ".ID "
						end
						
						whereStr += " and a" + Str.String(i) + ".DefID = " + Str.String(attr.category) + \ 
									" and a" + Str.String(i) + ".AttrID = " + Str.String(attr.attribute) + " "
						
						whereStr += " and a" + Str.String(i) + ".ValInt != 1 "
					end
					
					if (settingsAttrsDef.expireDate.category == attr.category \
						&& settingsAttrsDef.expireDate.attribute == attr.attribute)
						
						// Let's remove from consideration the obviously old ones (the term expired more than 2 years ago)
						if (IsFeature(attr, 'searchContainer') && attr.searchContainer == 'bws')
							
							joinStr +=" left join [LLAttrData] as a" + Str.String(i) + " on dt.OwnerID = a" + Str.String(i) + ".ID "
						else
							
							joinStr +=" left join [LLAttrData] as a" + Str.String(i) + " on dt.DataID = a" + Str.String(i) + ".ID "
						end
						
						whereStr += " and a" + Str.String(i) + ".DefID = " + Str.String(attr.category) + \ 
									" and a" + Str.String(i) + ".AttrID = " + Str.String(attr.attribute) + " "
						
						whereStr += " and a" + Str.String(i) + ".ValDate > DATEADD(year, -2, GETDATE()) "
					end
					
					i += 1
				end
			end
			
			joinStr +=" left join [PAWDNotificationsCurrentLog] as nfy on nfy.ID = dt.DataID and nfy.NotifID = " + Str.String(agentId) + " "
			
			if (isSingleSend)
				
				switch (taskType)
					
					case "expireContract"
						integer len = length(alerts)
						if (len > 0)
							
							integer k
							string s = ""
							for (k = 2; k <= len; k+=1)
								
								s += str.format(" nfy.Parameter = %1 ", alerts[k].alertTime )
								if (k < len)
									
									s += " or "
								end
							end
							
							whereStr += str.format(" and (nfy.ID is NULL or (%1)) ", s )
						end
					end
					default
						
						whereStr += " and nfy.ID is NULL "
					end
				end
			end
			
			sqlStr += joinStr + whereStr
			if (dtVolume.ok)
				
				sqlStr += str.format(" and ( dt.OwnerID != %1 and dt.OwnerID != %2) ",
					docTemplateVolID, -1 * docTemplateVolID)
			end
			
			ret = $SSCOMMON.Utils.execSQL(prgCtx, this, sqlStr, true)
		else
			
			ret = Assoc{"ok": false, "errMsg": [PAWD_NOTIFICATIONS.AttrsListIsEmpty]}
		end
		
		return ret
	end
	
	//Purpose: <The function retrive information about all attributes of agent settings>
	//Parameters:   <settings> - agent settings
	//Return: <Information about all attributes>
	//Remark: <>
	public function Assoc getAttrsListByAgentSettings(Assoc settings)
		
		Assoc	ret = Assoc{"ok":true, "errMsg":"", "data":{}}
		List 	attrKeys, attrsData
		Dynamic	key, attr
		if (IsDefined(settings) && IsFeature(settings, 'attrDefData'))
			
			attrKeys = Assoc.Keys(settings.attrDefData)
			if (Length(attrKeys) > 0)
				
				for key in attrKeys
					
					attr = settings.attrDefData.(key)
					attrsData = List.setAdd(attrsData, attr)
				end
				return Assoc{"ok":true, "errMsg":"", "data":attrsData}
			else
				ret = Assoc{"ok":false, "errMsg":[PAWD_NOTIFICATIONS.AttrsListOfSettingsIsEmpty]}
			end
		else
			ret = Assoc{"ok":false, "errMsg":[PAWD_NOTIFICATIONS.AttrsListOfSettingsIsEmpty]}
		end
		
		return ret
	end
	
	//Purpose: <The function retrive information of SAP required for agent work>
	//Parameters:   <prgCtx> - program context
	//Parameters:   <settings> - Agent settings
	//Return: <Information of SAP for agent>
	//Remark: <>
	public function Assoc getSapData(Object prgCtx, Integer objId, Assoc settings)
		Assoc		ret		= Assoc{"ok":true, "errMsg": "", "data": Assoc{"invoicedValue": 75, "targetValue": 100}}
		Dynamic		attrs	= $PAWDNOTIFICATIONS.Utils.getDefAttrsDataOfSettings(prgCtx, objId, 848, settings)
		Dynamic		k, cn
		if (attrs.ok)
			if (IsFeature(attrs.data, 'contractNumber') \
				&& IsFeature(attrs.data.contractNumber, 'Values') \
				&& attrs.data.contractNumber.Values \
				&& Length(attrs.data.contractNumber.Values) > 0 \
				&& attrs.data.contractNumber.Values[1])
				
				cn = attrs.data.contractNumber.Values[1]
			else
				
				ret	= Assoc{"ok":true, "errMsg": [PAWD_NOTIFICATIONS.AttrContactNumberIsnotFindorEmpty], "data": ""}
			end
		else
			
			ret = attrs
		end
		if (cn)
			
			List oP
			Dynamic iop
			for iop in Assoc.Keys(settings.outputData)
				
				op = List.SetAdd(op, Assoc{"value":  settings.outputData.(iop)})
			end
			Assoc SAPData = $SSCOMMON.Utils.CallSAPRFCMultiParams(
				prgCtx,
				settings.SAPSystemID,
				"",
				settings.rfcName,
				Assoc{
					settings.InputParamNameContainContractNumberAttrValue: Assoc{"name": settings.InputParamNameContainContractNumberAttrValue, "value": cn}, 
					"I_USER": Assoc{"name": "I_USER", "value": "OTEXT"} 
				},
				undefined,
				op
			)
			Assoc result
			if (SAPData.ok)
				for k in Assoc.Keys(settings.outputData)
					
					result.(k) = SAPData.SAPreturn.(settings.outputData.(k))
				end
				
				ret = Assoc{"ok":true, "errMsg": "", "data": result}
			else
				integer sI = Str.LocateI(SAPData.errMsg, 'DOCUMENT_NOT_EXIST')
				if (sI > 0)
					
					ret = Assoc{"ok":true, "errMsg": SAPData.errMsg, "data": Undefined}
				else
					
					ret = Assoc{"ok":false, "errMsg": "SAPSystemID = " + Str.String(settings.SAPSystemID) + ", rfcName" + Str.String(settings.rfcName) + ", Input parameter name=" + Str.String(settings.InputParamNameContainContractNumberAttrValue) + ", Input parameter value=" + Str.String(cn) + ", Error: " + SAPData.errMsg}
				end
			end
		end
		
		return ret
	end
	
	//Purpose: <The function retrive information attributes of system object discribed in agent settings>
	//Parameters:   <prgCtx> - program context
	//Parameters:   <objID> - System object id
	//Parameters:   <objectsSubType> - System object subtype
	//Parameters:   <settings> - agent settings
	//Return: <Information about all attributes>
	//Remark: <>
	public function Assoc getDefAttrsDataOfSettings(Object prgCtx, Integer objId, Integer objectsSubType, Assoc settings)
		
		Assoc ret = Assoc{"ok":true, "errMsg": "", "data": Assoc.CreateAssoc()}
		Dynamic		key, attr, cat, defineDocCategories, fAttrData, attrData, nodeData, llnode, webNode,node
		Boolean		llnodeIsFind = false, attrsIsFind = false
		
		node = DAPI.GetNodeById(prgCtx.DSession().fSession, DAPI.BY_DATAID, objId)
		if (IsNotError(node) && IsDefined(node))
			
			webNode = $WebNode.WebNodes.GetItem(objectsSubType)
			if (IsNotError(webNode))
				
				llnode = WebNode.LLNode()
				if (IsNotError(llnode))
					
					llnodeIsFind = true
				else
					
					ret = Assoc{"ok":false, "errMsg": "Can not get llnode by objID = " + Str.String(objId), "data": Assoc.CreateAssoc()}
				end
			else
				
				ret = Assoc{"ok":false, "errMsg": "Can not get webnode by objID = " + Str.String(objId), "data": Assoc.CreateAssoc()}
			end
		else
			
			ret = Assoc{"ok":false, "errMsg": "Can not get node by objID = " + Str.String(objId), "data": Assoc.CreateAssoc()}
		end
		
		attrsIsFind = false
		if (llnodeIsFind)
			
			nodeData = llnode.NodeCategoriesGet(node)
		 	if (nodeData.OK)
		 		
		 		attrData = nodeData.AttrData
				fAttrData = attrData.fData
				defineDocCategories  = nodeData.AttrData.AttrGroupList()
				attrsIsFind = true
		 	else
		 		
				ret = Assoc{"ok":false, "errMsg": "Can not get attrs data for object objID = " + Str.String(objId), "data": Assoc.CreateAssoc()}
		 	end
		end
		if (attrsIsFind)
			List attrsKeys = Assoc.Keys(settings.attrDefData) 
			for key in attrsKeys
				
				for cat in defineDocCategories
					
					if (IsDefined(fAttrData.(cat)) && settings.attrDefData.(key).category == cat[1])
						
						for attr in  fAttrData.(cat).Values[1]
							
							if (settings.attrDefData.(key) && \
								attr.ID == settings.attrDefData.(key).attribute)
								
								ret.data.(key) = Assoc{
									"Cat": cat[1],
									"Attr": attr.ID,
									"Values": attr.Values
								}
								break
							end
						end
					end
				end
			end
		end
		
		return ret
	end
end
