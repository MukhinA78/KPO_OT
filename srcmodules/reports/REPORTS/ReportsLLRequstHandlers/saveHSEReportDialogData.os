package REPORTS::ReportsLLRequstHandlers

public Object saveHSEReportDialogData inherits WEBLL::LLRequestHandler
	override	Boolean	fEnabled = true
	override	String	fFuncPrefix = 'reportDialog'
	/*override	List fPrototype =\
			{\
				{ "userID", IntegerType, "userID", false }, \
				{ "reportName",StringType, "reportID", false } \
			}*/
				
	override function Dynamic Execute(\
			Dynamic		ctxIn, \
			Dynamic		ctxOut, \
			Record		request)
			
		Assoc		ret = Assoc.CreateAssoc();
		Object		prgCtx = .PrgSession()
		
		ret.ok = false
			
		if !IsFeature(request, 'params') || IsUndefined(request.params) || Length( request.params ) == 0
			ret.errMsg = "Incorrect parameters"
			return $SSCOMMON.Utils.sendJSON(ctxOut, this, web.ToJSON(ret))
		end
		
		string paramsStr = request.params
		Dynamic params = Web.FromJSON( paramsStr )
		
		if	!IsFeature(params, 'HSEReportAttrValueCompleteNum') || IsUndefined(params.HSEReportAttrValueCompleteNum) || Length( params.HSEReportAttrValueCompleteNum ) == 0 ||
			!IsFeature(params, 'HSEReportAttrValueIsHSEStr') || IsUndefined(params.HSEReportAttrValueIsHSEStr) || Length( params.HSEReportAttrValueIsHSEStr ) == 0 ||
			!IsFeature(params, 'HSEReportAttrValueLevel') || IsUndefined(params.HSEReportAttrValueLevel) || Length( params.HSEReportAttrValueLevel ) == 0 ||
			!IsFeature(params, 'HSEReportAttrValueLevelOld') || IsUndefined(params.HSEReportAttrValueLevelOld) || Length( params.HSEReportAttrValueLevelOld ) == 0
			ret.errMsg = "Incorrect parameters"
			return $SSCOMMON.Utils.sendJSON(ctxOut, this, web.ToJSON(ret))
		end
		
		String completeNum = params.HSEReportAttrValueCompleteNum
		Integer level = Str.StringToInteger( params.HSEReportAttrValueLevel )
		Integer levelOld = Str.StringToInteger( params.HSEReportAttrValueLevelOld )
		String isHSEStr = params.HSEReportAttrValueIsHSEStr
		
		if level != levelOld
			Assoc res = .SetHSEDocLevel(prgCtx, completeNum, level)
			if(!res.ok)
				ret.errMsg = res.errMsg
				return $SSCOMMON.Utils.sendJSON(ctxOut, this, web.ToJSON(ret))
			end
		end
		
		if "true" != isHSEStr
			Assoc res = .resetHSEProp(prgCtx, completeNum)
			if(!res.ok)
				ret.errMsg = res.errMsg
				return $SSCOMMON.Utils.sendJSON(ctxOut, this, web.ToJSON(ret))
			end
			
		end
		

		ret.ok = true
		return $SSCOMMON.Utils.sendJSON(ctxOut, this, web.ToJSON(ret))
	end
	
	function Assoc SetHSEDocLevel(Object prgCtx, String completeNum, Integer level)
		
		Assoc		ret = Assoc.CreateAssoc();
		ret.ok = false
		
		string sqlStr = " MERGE INTO dbo.KPO_Docs_HSE_Register t " + \
						" USING (select :A1 CompleteNum, :A2 [Level]) s " + \
						" ON s.CompleteNum = t.CompleteNum " + \
						" WHEN MATCHED THEN " + \
						"	UPDATE SET t.[Level] = s.[Level] " + \
						" WHEN NOT MATCHED THEN " + \
						"	INSERT " + \
						"		(CompleteNum, [Level]) " + \
						"	VALUES " + \
						"		(s.CompleteNum, s.[Level]); "
		List params = { completeNum, level }
						
		assoc res = $SSCOMMON.Utils.execSQL(prgCtx, this, sqlStr, true, params)
		if(!res.ok)
			ret.errMsg = "Error updating DB."
			return ret
		end
		
		ret.ok = true
		return ret
	end
	
	function Assoc resetHSEProp(Object prgCtx, String completeNum)
		
		Assoc		ret = Assoc.CreateAssoc()
		ret.ok = false
		
		Assoc res 
		Dynamic docId, catDef, node
		Object attrDataObj, llNode
		Assoc attrDef, cats
					
		res = .getHSECatID(prgCtx)
		if ( !res.ok || res.catId == 0 )
			ret.errMsg = "HSE Category not found"
			return ret
		end
			
		Integer HSECatId = res.catId
		
		res = .getDocsByCompleteNum(prgCtx, completeNum)

		if(!res.ok)
			ret.errMsg = "Error executing SQL query."
			return ret
		end
		
		if length(res.data) == 0
			ret.errMsg = "Documents by complete number were not found."
			return ret
		end
		
			
		
			
		for docId in res.data[1]
			node = DAPI.GetNodeByID( prgCtx.DapiSess(), DAPI.BY_DATAID, docId )
			attrDataObj = $LLIApi.AttrData.New( prgCtx, docId, node.pVersionNum )
			res = attrDataObj.DBGet()
			
			res = .getHSEAttrID(attrDataObj, HSECatId)
			if ( !res.ok || res.attrId == 0 )
				ret.errMsg = "HSE Attribute not found"
				return ret
			end
			
			Integer HSEAttrId = res.attrId
			
			res = $SSCOMMON.Utils.SetAttrValue(attrDataObj, HSECatId, HSEAttrId, "No")
			llNode = $LLIAPI.LLNodeSubsystem.GetItem( node.pSUBTYPE )
			res = llNode.NodeCategoriesUpdate( node, attrDataObj )
			
		end
		
		ret.ok = true
		return ret
	end
	
	function Assoc getDocsByCompleteNum(Object prgCtx, String completeNum)
		
		Assoc		ret = Assoc.CreateAssoc()
		ret.ok = false
		ret.data = {}
		
		string sqlStr = " declare @catId_HSE int, @catId_KPODocs int " + \
						" declare @attrId_HSE int, @attrId_Ownergroup int, @attrId_AreaCode int, @attrId_Discipline int, @attrId_DocumentType int, @attrId_SequenceNumber int " + \
						" select top 1 @catId_HSE = CatID from dbo.CatRegionMap where CatName = 'KPO Intranet Portal' " + \
						" select top 1 @catId_KPODocs = CatID from dbo.CatRegionMap where CatName = 'KPO Documents' " + \
						" select top 1 @attrId_HSE = cast(replace(RegionName, 'Attr_'+ cast(CatID as nvarchar(256))+'_', '') as int) from dbo.CatRegionMap where CatName = 'KPO Intranet Portal' and AttrName = 'HSE Document' " + \
						" select top 1 @attrId_Ownergroup = cast(replace(RegionName, 'Attr_'+ cast(CatID as nvarchar(256))+'_', '') as int) from dbo.CatRegionMap where CatName = 'KPO Documents' and AttrName = 'Ownergroup' " + \
						" select top 1 @attrId_AreaCode = cast(replace(RegionName, 'Attr_'+ cast(CatID as nvarchar(256))+'_', '') as int) from dbo.CatRegionMap where CatName = 'KPO Documents' and AttrName = 'Area Code' " + \
						" select top 1 @attrId_Discipline = cast(replace(RegionName, 'Attr_'+ cast(CatID as nvarchar(256))+'_', '') as int) from dbo.CatRegionMap where CatName = 'KPO Documents' and AttrName = 'Discipline' " + \
						" select top 1 @attrId_DocumentType = cast(replace(RegionName, 'Attr_'+ cast(CatID as nvarchar(256))+'_', '') as int) from dbo.CatRegionMap where CatName = 'KPO Documents' and AttrName = 'Document Type' " + \
						" select top 1 @attrId_SequenceNumber = cast(replace(RegionName, 'Attr_'+ cast(CatID as nvarchar(256))+'_', '') as int) from dbo.CatRegionMap where CatName = 'KPO Documents' and AttrName = 'Sequence Number' " + \
						" ;with maxVer_HSE as ( " + \
						"	select ID, max(VerNum) VerNum from dbo.LLAttrData where DefID = @catId_HSE group by ID " + \
						" ), maxVer_KPODocs as ( " + \
						"	select ID, max(VerNum) VerNum from dbo.LLAttrData where DefID = @catId_KPODocs group by ID " + \
						" ) " + \
						" select t.DataID " + \
						" from dbo.DTreeCore t " + \
						" left join maxVer_HSE on maxVer_HSE.ID = t.DataID " + \
						" left join maxVer_KPODocs on maxVer_KPODocs.ID = t.DataID " + \
						" left join dbo.LLAttrData attr_HSE on attr_HSE.ID = maxVer_HSE.ID and attr_HSE.VerNum = maxVer_HSE.VerNum and attr_HSE.DefID = @catId_HSE and attr_HSE.AttrID = @attrId_HSE " + \
						" left join dbo.LLAttrData attr_Ownergroup on attr_Ownergroup.ID = maxVer_KPODocs.ID and attr_Ownergroup.VerNum = maxVer_KPODocs.VerNum and attr_Ownergroup.DefID = @catId_KPODocs and attr_Ownergroup.AttrID = @attrId_Ownergroup " + \
						" left join dbo.KPO_Docs_OwnerGroups d_Ownergroup on d_Ownergroup.Attr_RecordID = attr_Ownergroup.ValInt " + \
						" left join dbo.LLAttrData attr_AreaCode on attr_AreaCode.ID = maxVer_KPODocs.ID and attr_AreaCode.VerNum = maxVer_KPODocs.VerNum and attr_AreaCode.DefID = @catId_KPODocs and attr_AreaCode.AttrID = @attrId_AreaCode " + \
						" left join dbo.KPO_Docs_AreaCodes d_AreaCode on d_AreaCode.Attr_RecordID = attr_AreaCode.ValInt " + \
						" left join dbo.LLAttrData attr_Discipline on attr_Discipline.ID = maxVer_KPODocs.ID and attr_Discipline.VerNum = maxVer_KPODocs.VerNum and attr_Discipline.DefID = @catId_KPODocs and attr_Discipline.AttrID = @attrId_Discipline " + \
						" left join dbo.KPO_Docs_Disciplines d_Discipline on d_Discipline.Attr_RecordID = attr_Discipline.ValInt " + \
						" left join dbo.LLAttrData attr_DocumentType on attr_DocumentType.ID = maxVer_KPODocs.ID and attr_DocumentType.VerNum = maxVer_KPODocs.VerNum and attr_DocumentType.DefID = @catId_KPODocs and attr_DocumentType.AttrID = @attrId_DocumentType " + \
						" left join dbo.KPO_Docs_DocumentTypes d_DocumentType on d_DocumentType.Attr_RecordID = attr_DocumentType.ValInt " + \
						" left join dbo.LLAttrData attr_SequenceNumber on attr_SequenceNumber.ID = maxVer_KPODocs.ID and attr_SequenceNumber.VerNum = maxVer_KPODocs.VerNum and attr_SequenceNumber.DefID = @catId_KPODocs and attr_SequenceNumber.AttrID = @attrId_SequenceNumber " + \
						" where t.SubType = 144 and isnull(t.Deleted, 1) = 0 and attr_HSE.ValStr = 'Yes' " + \
						"	and  lower(d_Ownergroup.Attr_Code + '-' + d_AreaCode.Attr_Code + '-' + d_Discipline.Attr_Code + '-' + " + \
						"	d_DocumentType.Attr_Code + '-' + right('00000' + cast(isnull(attr_SequenceNumber.ValInt, 0) as nvarchar(16)), 5)) = lower(:A1) "
						
		List params = { completeNum }
						
		assoc res = $SSCOMMON.Utils.execSQL(prgCtx, this, sqlStr, true, params)
		if(!res.ok)
			ret.errMsg = "Error executing SQL query."
			return ret
		end
		
		if length(res.data) > 0
			ret.data = res.data
		end
		
		ret.ok = true
		return ret
	end
	
	function Assoc getHSECatID(Object prgCtx)
		Assoc		ret = Assoc.CreateAssoc()
		ret.ok = false
		ret.catId = 0
		
		Assoc res = $SSCOMMON.Utils.GetCategoriesList(prgCtx)
		
		if(!res.ok || length(res.value) == 0 )
			ret.errMsg = "Cannot get categories list"
			return ret
		end
		
		Dynamic rec
		for rec in res.value
			if rec.Name == "KPO Intranet Portal"
				ret.ok = true
				ret.catId = rec.DataID
				return ret
			end
		end
		
		ret.ok = true
		return ret
		
	end
	
	function Assoc getHSEAttrID(Object attrDataObj, Integer catId)
		Assoc		ret = Assoc.CreateAssoc()
		ret.ok = false
		ret.attrId = 0
		
		Assoc res = $SSCOMMON.Utils.GetAttrDefAndValues(attrDataObj, catId)
		
		Dynamic rec
		
		for rec in res
			if rec.DisplayName == "HSE Document"
				ret.ok = true
				ret.attrId = rec.ID
				return ret
			end
		end
				
		ret.ok = true
		return ret
		
	end

end
