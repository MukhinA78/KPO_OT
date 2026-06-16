package KPODICTIONARIES::RestAPIs2::kpodictionaries

public object GetLiveSearchData inherits KPODICTIONARIES::RestAPIs2::kpodictionaries::kpodictionaries
	
	override	String	fAction = "GetLiveSearchData"
	public		Assoc	fData = Assoc{"total_count":3}
	
	override function List GetPrototypes()
		
		List		prototypes
		prototypes = {@prototypes,
			{'query', StringType, 'Search Query', true, undefined},
			{'dictionaryID', IntegerType, 'Dictionary id', true, undefined},
			{'dictionaryTableName', StringType, 'Dictionary table name', true, undefined},
			{'currentPrimaryKey', StringType, 'Primary key', true, undefined},
			{'limit', IntegerType, 'Number of search results to return', true, 10},
			{'page', IntegerType, 'page number', true, 1}}
		return prototypes
	end
	
	override function void SubclassExecute(ObjRef self)
		
		objRef	prgCtx = self.fPrgCtx
		string	query = self.fEnvelope.query,
				dictionaryTableName = self.fEnvelope.dictionaryTableName,
				currentPrimaryKey = self.fEnvelope.currentPrimaryKey,
				errMsg = "", apiError = ""
		integer limit = self.fEnvelope.limit,
				dictionaryID = self.fEnvelope.dictionaryID
		if(dictionaryID && (!isDefined(dictionaryTableName) || !isDefined(currentPrimaryKey)))
			assoc dData = $KPODICTIONARIES.Utils.getCurrentDictionaryHeaderData(prgCtx, dictionaryID)
			if (dData.ok) 
				string actualLocale = $KPODICTIONARIES.Utils.GetUserLocale(prgCtx)
				dictionaryTableName = dData.DictHeader.(actualLocale).TableName
				currentPrimaryKey = dData.DictHeader.(actualLocale).pK
			end
		end
		assoc res = .getLiveSearchDataForAttribute(
				prgCtx,
				dictionaryID,
				query, 
				dictionaryTableName,
				currentPrimaryKey,
				limit)
		if (res.ok) 
			
			self.fResult = assoc{"data": res.data}
			self.fStatusCode = 200
			
		else
		
			self.SetError(errMsg, Undefined, 400, apiError)
			self.fStatusCode = 400
			
		end
	end
	
	function Assoc GetDictionaryFieldsForLiveSearch(Object prgCtx, Integer DictID)
		
		Assoc		retVal, dbResults
		String		sqlStr, actualLocale = "_en_US"
		
		actualLocale = $KPODICTIONARIES.Utils.GetUserLocale(prgCtx)
		sqlStr		=	str.format("select an.AttrName as DisplayAttrName, da.*  from PMEDocs_DictionariesAttrs as da " + \
						"left join PMEDocs_AttrNames as an on an.ID = da.ID " + \
						"where da.IsShowInAttribute = 1 and DictId = %1 and an.languageCode = N'" + actualLocale + "' order by da.DisplayOrder asc",  DictID)
		dbResults = $SSCOMMON.Utils.execSQL(prgCtx, this, sqlStr)
		if (dbResults.ok)
			
			retVal.OK = true
			retVal.value = dbResults.data
		else
			
			retVal.OK = false
			retVal.errMsg = 'Error. Get dictionary list, Can`t BD read.'
		end
		return retVal
	end
	
	function Assoc	getLiveSearchDataForAttribute(
		Object	prgCtx, 
		Integer	currentDictionaryID,
		String	query = "",
		String	DictionaryTableName = undefined,
		String	CurrentPrimaryKey = undefined,
		integer limit = 10 
	)
		
		String		sqlStr, tabIndex, sumcolums = "", colums = ""
		Assoc		ret,  dbRes, _properties
		Dynamic		attr
		list		odersfields
		boolean isEditable = $KPODICTIONARIES.Utils.checkUserInGroupForEditDictsContent(prgCtx, prgCtx.USession().fUserID,currentDictionaryID)
		boolean isAdmin = $LLIAPI.FactoryUtil.IsCreatable(prgCtx, $WebAdmin.WebAdminPrivilege.fID)
		
		if(currentDictionaryID && DictionaryTableName)
			dbRes = .GetDictionaryFieldsForLiveSearch(prgCtx, currentDictionaryID)
			if(dbRes.OK)
				dynamic f
				
				for f in dbRes.value
					odersfields = {@odersfields, f.InternalAttrName}
				end
				RecArray userG = UAPI.MembershipListByID(prgCtx.USession().fSession, prgCtx.USession().fUserID, UAPI.Any)
				list	groupsList
				dynamic ugr
				if(Length(userG) > 0)
					for ugr in userG
						groupsList = list.setAdd(groupsList, ugr.ID)
					end
				end
				sqlStr = "WITH "
				sqlStr += "KPO_DictsRecordsRights_tmp as ("
				sqlStr += "select * from KPO_DictsRecordsRights where DictionaryID = " + str.string(currentDictionaryID) + " "
				sqlStr += "), "
				
				_properties = Assoc.CreateAssoc()
				
				for attr in dbRes.value
					
					_properties.(attr.InternalAttrName) = attr
					
					tabIndex = attr.InternalAttrName	
					colums += ", " + attr.InternalAttrName + " "
					if(attr.InternalDataType != 'String')
						//if(attr.isSearch)
							if(sumcolums)
								sumcolums += " + ' ' + "
							end
							sumcolums += " CASE "
							sumcolums += " WHEN  ([" + tabIndex + "] is null) THEN '' "
							sumcolums += " ELSE  CONVERT(nvarchar, [" + tabIndex + "]) "
							sumcolums += " END "
						//end
					else
						//if(attr.isSearch)
							if(sumcolums)
								sumcolums += " + ' ' + "
							end
							sumcolums += " CASE "
							sumcolums += " WHEN  ([" + tabIndex + "] is null or [" + tabIndex + "] = 'NULL') THEN '' "
							sumcolums += " ELSE  [" + tabIndex + "] "
							sumcolums += " END "
						//end
					end
				end		
				sqlStr += " Data (id, name_formatted" + colums + ") AS (SELECT " + CurrentPrimaryKey + " as id, ("
				
				sqlStr += sumcolums
				
				sqlStr += ") as name_formatted "
				
				sqlStr += colums
							
				sqlStr += " FROM [" + DictionaryTableName + "] t "
				
				if(!isEditable && !isAdmin)
					sqlStr += " left join [KPO_DictsRecordsRights_tmp] as r on "
					sqlStr += " 						r.RecordID = t.[Attr_RecordID] " 
					sqlStr += " 						and r.RoleID in (" + str.join(groupsList, ', ') + ") "
					
					sqlStr += " left join [KPO_DictsRecordsRights_tmp] as r1 on " 
					sqlStr += " 							r1.RecordID = t.[Attr_RecordID] "
				end
				sqlStr += " WHERE (1=1) "
				if(!isEditable  && !isAdmin)
					sqlStr += " and (	r.RecordID is not null "
					sqlStr += " or r1.RecordID is null and  r.RecordID is null "
					sqlStr += ") "
				end
				
				sqlStr += "AND showInAttr = 1)"
				sqlStr += str.format("SELECT TOP " + Str.String(limit)+ " *, 0 as [type], '' as [display_formatted_name] FROM Data where upper(name_formatted) like upper('%%%1%%') order by name_formatted asc", query) 
				// type is define view item type in drop-down list 
			end
			dbRes = $SSCOMMON.Utils.execSQL(prgCtx, this, sqlStr, false)
			list result
			if(dbRes.ok)
				dynamic e
				for e in dbRes.data //display_formatted_name
					assoc tmp =	assoc{
						"data":assoc{"properties":Assoc{}},
						"metadata":assoc{"properties":_properties},
						"metadata_order":assoc{"properties":odersfields}}
					
					integer recordID = e.id
					assoc dn = $KPODICTIONARIES.CSUIUItils.getDysplayValue(prgCtx, currentDictionaryID, recordID, DictionaryTableName, CurrentPrimaryKey, "url")
					if(dn.ok)
						e.display_formatted_name = dn.data
					end
					tmp.data.properties = e
					result = List.SetAdd(result, tmp)
				end
			end
			dbRes.data = result
			ret = dbRes
		else
			ret = Assoc{'ok':false, 'data':{}, 'errMsg':''}
		end
		
		return ret
	end
end