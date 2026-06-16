package KPOINTEGRATIONS::LLRequestHandlers

public object getCorStackholderReportData inherits KPOINTEGRATIONS::LLRequestHandlers::#'KPOINTEGRATIONS LLRequestHandler'#
	override	Boolean	fEnabled = true
	
	override function Dynamic Execute( \
		Dynamic		ctxIn, \
		Dynamic		ctxOut, \
		Record		r )
		
		Dynamic rec
		Assoc retVal = Assoc{"ok":true, "data":Undefined, "errMsg":Undefined}		
		Integer docTypeAttrId, yearAttrId, profTypeAttrId, stackholderAttrId

		Object prgCtx = .PrgSession()				
		RecArray dataNew = RecArray.Create({"SkackholderName", "cnt"})
						
		Assoc ret = $SSCOMMON.Utils.GetAttrsOfCategory( prgCtx, Str.StringToInteger(r.categoryID) )		
		if ret.ok
			Assoc attr
			for attr in ret.value
				if( attr.DisplayName == "Document Type" )
					docTypeAttrId = attr.ID
				elseif ( attr.DisplayName == "Year" )
					yearAttrId = attr.ID
				elseif ( attr.DisplayName == "Profile Type" )
					profTypeAttrId = attr.ID
				elseif ( attr.DisplayName == "Stakeholder" )
					stackholderAttrId = attr.ID
				end
			end
		end
			
/*						
		String stmt = 	"select sh.Attr_Stakeholder as SkackholderName, q1.cnt " + \
						"from (" + \
  						"	select attrStakeholder.ValInt as StakeholderId, count(1) as cnt" + \
  						"	from DTreeCore c" + \
  						"	join (" + \
  						"		select ID, max(VerNum) as MaxVer" + \
  						"		from LLAttrData" + \
  						"		where DefID = %1 and AttrID = 1" + \
  						"		group by ID" + \
  						"	) q on q.ID = c.DataID" + \
  						"	join LLAttrData attrYear on attrYear.DefID = %1 and attrYear.ID = q.ID and attrYear.VerNum = q.MaxVer and attrYear.AttrID = %2" + \
  						"	join LLAttrData attrType on attrType.DefID = %1 and attrType.ID = q.ID and attrType.VerNum = q.MaxVer and attrType.AttrID = %3" + \
  						"	join LLAttrData attrProfile on attrProfile.DefID = %1 and attrProfile.ID = q.ID and attrProfile.VerNum = q.MaxVer and attrProfile.AttrID = %4" + \
  						"	join LLAttrData attrStakeholder on attrStakeholder.DefID = %1 and attrStakeholder.ID = q.ID and attrStakeholder.VerNum = q.MaxVer and attrStakeholder.AttrID = %5" + \
  						"	where attrProfile.ValStr = 'Original'" + \
  						"	and attrYear.ValInt = %6" + \
  						"	and attrType.ValStr = '%7'" + \
  						"	and c.SubType in (144, 749)" + \
  						"	group by attrStakeholder.ValInt " + \
  						") q1 " + \
  						"left join dbo.KPO_KPO_CorStakeholders sh on sh.Attr_RecordID = q1.StakeholderId"
*/  						
		
		String stmt = 	"declare @Stats table (RowNumber int, StakeholderId int, Cnt int) " + \
						"insert into @Stats " + \
						"select ROW_NUMBER() OVER(ORDER BY q1.cnt DESC), q1.StakeholderId, q1.cnt " + \
						"from ( " + \
  						"	select attrStakeholder.ValInt as StakeholderId, count(1) as cnt" + \
  						"	from DTreeCore c" + \
  						"	join (" + \
  						"		select ID, max(VerNum) as MaxVer" + \
  						"		from LLAttrData" + \
  						"		where DefID = %1 and AttrID = 1" + \
  						"		group by ID" + \
  						"	) q on q.ID = c.DataID" + \
  						"	join LLAttrData attrYear on attrYear.DefID = %1 and attrYear.ID = q.ID and attrYear.VerNum = q.MaxVer and attrYear.AttrID = %2" + \
  						"	join LLAttrData attrType on attrType.DefID = %1 and attrType.ID = q.ID and attrType.VerNum = q.MaxVer and attrType.AttrID = %3" + \
  						"	join LLAttrData attrProfile on attrProfile.DefID = %1 and attrProfile.ID = q.ID and attrProfile.VerNum = q.MaxVer and attrProfile.AttrID = %4" + \
  						"	join LLAttrData attrStakeholder on attrStakeholder.DefID = %1 and attrStakeholder.ID = q.ID and attrStakeholder.VerNum = q.MaxVer and attrStakeholder.AttrID = %5" + \
  						"	where attrProfile.ValStr = 'Original'" + \
  						"	and attrYear.ValInt = %6" + \
  						"	and attrType.ValStr = '%7'" + \
  						"	and c.SubType in (144, 749)" + \
  						"	group by attrStakeholder.ValInt " + \
  						") q1 " + \  						
						"select sh.Attr_Stakeholder as SkackholderName, Cnt as cnt " + \
  						"from @Stats s1 " + \
						"left join dbo.KPO_KPO_CorStakeholders sh on sh.Attr_RecordID = s1.StakeholderId " + \
						"where RowNumber <= %8 " + \
  						"union all " + \
						"select cast(count(1) as nvarchar(20)) + ' other stakeholders' as SkackholderName, sum(Cnt) as cnt " + \
						"from @Stats " + \
  						"where RowNumber > %8 " + \
  						"having count(1) > 0"
		
  		stmt = Str.Format(stmt, Str.String(r.categoryID), Str.String(yearAttrId), Str.String(docTypeAttrId), Str.String(profTypeAttrId), Str.String(stackholderAttrId), r.year, r.docType, r.topRecs)
		Dynamic dbResults = $SSCOMMON.Utils.execSQL( prgCtx, this, stmt )
		
		if !dbResults.ok
			retVal.ok = false 
			retVal.errMsg = dbResults.errMsg	
			return $SSCOMMON.Utils.sendJSON( ctxOut, this, web.ToJSON(retVal) )			
		end
		
		for rec in dbResults.data[2]
			List attrValues = {IsUndefined(rec.SkackholderName) ? "Undefined" : rec.SkackholderName, rec.cnt}					
			RecArray.AddRecord(dataNew, attrValues)
		end
		
		retVal.ok = true
		retVal.data = dataNew
		retVal.errMsg = ""	
		
		return $SSCOMMON.Utils.sendJSON( ctxOut, this, web.ToJSON(retVal) )
		
	end
end
