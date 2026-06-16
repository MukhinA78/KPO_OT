package KPODICTIONARIES::RestAPIs2::kpodictionaries

public object GetRecord inherits KPODICTIONARIES::RestAPIs2::kpodictionaries::kpodictionaries
	
	override	String	fAction = "GetRecord"
	
	override function List GetPrototypes()
		
		List		prototypes
		prototypes = {@prototypes,
			{'dictionaryID', IntegerType, 'Dictionary id', true, undefined},
			{'id', IntegerType, 'Record id', true, undefined},
			{'dictionaryTableName', StringType, 'Dictionary table name', true, undefined},
			{'currentPrimaryKey', StringType, 'Primary key', true, undefined}}
			
		return prototypes
	end
	
	override function void SubclassExecute(ObjRef self)
		
		objRef	prgCtx = self.fPrgCtx
		integer recordId = self.fEnvelope.id,
				dictionaryID = self.fEnvelope.dictionaryID
		string	currentPrimaryKey = self.fEnvelope.currentPrimaryKey, 
				dictionaryTableName = self.fEnvelope.dictionaryTableName 
		
		assoc 	res = .GetDictionaryField(prgCtx, dictionaryID, recordID, dictionaryTableName, currentPrimaryKey)
		string 	apiError, errMsg
		
		if (res.ok)
			self.fResult = res.data
			self.fStatusCode = 200
		else
			self.SetError(errMsg, Undefined, 400, apiError)
			self.fStatusCode = 400
		end
	end
	
	function Assoc GetDictionaryFieldsForLiveSearch(Object prgCtx, Integer DictID)
		
		Assoc	retVal, dbResults
		String	sqlStr, actualLocale = "_en_US"
		
		actualLocale = $KPODICTIONARIES.Utils.GetUserLocale(prgCtx)
		sqlStr		=	str.format("select an.AttrName as DisplayAttrName, da.* from PMEDocs_DictionariesAttrs as da " + \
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
	
	function Assoc	GetDictionaryField(
		Object	prgCtx, 
		Integer	currentDictionaryID, 
		integer	recordID,
		String	DictionaryTableName = undefined,
		String	CurrentPrimaryKey = undefined)
		
		String		sqlStr, tabIndex, sumcolums = "", colums = ""
		Assoc		ret,  dbRes, _properties
		Dynamic		attr
		list		odersfields
		boolean isEditable = $KPODICTIONARIES.Utils.checkUserInGroupForEditDictsContent(prgCtx, prgCtx.USession().fUserID,currentDictionaryID)
		boolean isAdmin = $LLIAPI.FactoryUtil.IsCreatable(prgCtx, $WebAdmin.WebAdminPrivilege.fID)
		
		String	sqlGetDictTmpl = "select * from PMEDocs_DictionariesList where ID = %1", \
				sqlGetDict = Str.Format(sqlGetDictTmpl, currentDictionaryID)
		Dynamic dbResults = $SSCOMMON.Utils.execSQL(prgCtx, this, sqlGetDict)
		
		if (dbResults.ok && Length(dbResults.data) > 0)
			
			dictionaryTableName = dbResults.data[1].TableName
		end
		
		if (currentDictionaryID && DictionaryTableName)
			
			dbRes = .GetDictionaryFieldsForLiveSearch(prgCtx, currentDictionaryID)
			if (dbRes.OK)
				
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
				
				sqlStr += "KPO_DictsRecordsRights_tmp as ( "
				sqlStr += "select * from KPO_DictsRecordsRights where DictionaryID = " + str.string(currentDictionaryID) + " "
				sqlStr += "), "
				
				_properties = Assoc.CreateAssoc()
				
				for attr in dbRes.value
					
					_properties.(attr.InternalAttrName) = attr
					
					tabIndex = attr.InternalAttrName
					colums += ", " + attr.InternalAttrName + " "
					if(attr.InternalDataType != 'String')
							
						if (sumcolums)
							sumcolums += " + ' ' + "
						end
						
						sumcolums += " CASE "
						sumcolums += " WHEN ([" + tabIndex + "] is null) THEN '' "
						sumcolums += " ELSE CONVERT(nvarchar, [" + tabIndex + "]) "
						sumcolums += " END "
					else
						
						if (sumcolums)
							sumcolums += " + ' ' + "
						end
						
		  				sumcolums += " CASE "
						sumcolums += " WHEN ([" + tabIndex + "] is null or [" + tabIndex + "] = 'NULL') THEN '' "
						sumcolums += " ELSE [" + tabIndex + "] "
			  			sumcolums += " END "
					end
				end
				
				sqlStr += " Data (id, display_name" + colums + ") AS (SELECT " + CurrentPrimaryKey + " as id, ("
				sqlStr += sumcolums
				sqlStr += ") as display_name "	
				sqlStr += colums
				sqlStr += " FROM [" + DictionaryTableName + "] t "
				
				if (!isEditable && !isAdmin)
					
					sqlStr += " left join [KPO_DictsRecordsRights_tmp] as r on "
					sqlStr += " 						   r.RecordID = t.[Attr_RecordID] " 
					sqlStr += " 						   and r.RoleID in (" + str.join(groupsList, ', ') + ") "
					sqlStr += " left join [KPO_DictsRecordsRights_tmp] as r1 on " 
					sqlStr += " 							r1.RecordID = t.[Attr_RecordID] "
				end
				sqlStr += " WHERE (1=1) "
				if (!isEditable  && !isAdmin)
					sqlStr += " and (	r.RecordID is not null "
					sqlStr += " or r1.RecordID is null and  r.RecordID is null "
					sqlStr += ") "
				end
				
				sqlStr += "AND showInAttr = 1 "
				sqlStr += "AND  [" + CurrentPrimaryKey + "]=" + str.string(recordID)
				sqlStr += ") "
				sqlStr += " SELECT *, 0 as [type], '' as [display_formatted_name] FROM Data order by display_name asc"
			end
			
			dbRes = $SSCOMMON.Utils.execSQL(prgCtx, this, sqlStr, false)
			if (dbRes.ok)
				
				ret.ok = true
				assoc dn = $KPODICTIONARIES.CSUIUItils.getDysplayValue(prgCtx, currentDictionaryID, recordID, DictionaryTableName, CurrentPrimaryKey, "url")
				if (dn.ok)
					dbRes.data[1].display_formatted_name = dn.data
				end
				ret.data =	assoc{	"data": assoc{	"data":assoc{"properties":dbRes.data[1]},
													"metadata":assoc{"properties":_properties},
													"metadata_order":assoc{"properties":odersfields}}}
			else
				return Assoc{'ok':false, 'data':{}, 'errMsg':dbRes.errMsg}
			end
		else
			ret = Assoc{'ok':false, 'data':{}, 'errMsg':''}
		end
		return ret
	end
end