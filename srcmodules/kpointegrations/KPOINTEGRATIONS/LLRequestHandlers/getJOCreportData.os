package KPOINTEGRATIONS::LLRequestHandlers

public object getJOCreportData inherits KPOINTEGRATIONS::LLRequestHandlers::#'KPOINTEGRATIONS LLRequestHandler'#
	override	Boolean	fEnabled = true
	
	override function Dynamic Execute( \
		Dynamic		ctxIn, \
		Dynamic		ctxOut, \
		Record		request )
		
		Object		prgCtx	= .PrgSession()
		
		Assoc retVal = Assoc{"ok":true, "data":Undefined, "errMsg":Undefined}
		Dynamic res
		
		RecArray data = RecArray.Create({"Year","Type"})
		RecArray.AddRecord(data, {2006, "Test"})
		
		Dynamic rData = Web.FromJSON(request.rData)						
		List displAttrs = Web.FromJSON(request.attrs)	
		Dynamic rec
		
		//make header
		
		res = $SSCOMMON.Utils.GetAttrsOfCategory( prgCtx, Str.StringToInteger(request.categoryID))
		if !res.ok
			retVal.ok = false
			retVal.errMsg = res.errMsg	
			return $SSCOMMON.Utils.sendJSON( ctxOut, this, web.ToJSON(retVal) )	
		end
		
		Assoc categoryAttrsAndValues, headerItem
		RecArray dataNew = RecArray.Create({"Link"})
		List header = {Assoc{"field":"Link", "title":"Link", 
					"template": "<a href='#:Link#' target='_blank'>open</a>"}}
		Integer i = 1, attr
		
		//calculate header and data structure								
		String attrStr
		for attr in displAttrs
			attrStr = "A_" + Str.String(attr)
			for rec in res.value
				if rec.ID == attr
					RecArray.AddField(dataNew, attrStr)
					Assoc tmpA = Assoc{"field":attrStr, "title":rec.DisplayName}
					if rec.Type == 10058 //Date
						tmpA.type = "date"
						tmpA.format = "{0:dd/MM/yyyy}"
					elseif rec.Type == 641 //Linked documents
						tmpA.encoded = false
					end
					header = {@header, tmpA}
				end
			end
		end
		
		//get data from DB
		String stmt = 	"select distinct ll.ID, ll.VerNum, ll.DefID, ll.DefVerN, dt.Name, dt.SubType from LLAttrData ll" + \
						" inner join (" + \
  						" select DefID, ID, max(VerNum) VerNum" + \
      					" from LLAttrData" + \
      					" where DefID = %1" + \
      					" group by DefID, ID" + \
 						" ) v on v.ID = ll.ID and v.DefID = ll.DefID" + \
						" inner join DTreeCore dt on dt.DataID = ll.ID" + \
						" %2" + \
 						//inner join LLAttrData l1 on l1.ID = ll.ID and l1.DefID = ll.DefID
 						//inner join LLAttrData l2 on l2.ID = ll.ID and l2.DefID = ll.DefID
 						" where ll.DefID = %1 and dt.SubType in (144, 749) and dt.Deleted = 0" + \
 						" %3"
  						//and l1.AttrID = 4 and l1.ValInt = 3
  						//and l2.AttrID = 3 and l2.ValInt = 10
								
		String joinStmt = "", whereStmt = "" 				
		Dynamic key
		for key in Assoc.Keys(rData)
			if Type(rData.(key)) == Assoc.AssocType // date
				joinStmt += Str.Format(" inner join LLAttrData l%1 on l%1.ID = ll.ID and l%1.DefID = ll.DefID", key)
			
				String startDate = rData.(key).("start")[1:4] + "-" + rData.(key).("start")[5:6] + "-" + rData.(key).("start")[7:8] + " 00:00:00"
				String endDate 	= rData.(key).("end")[1:4] + "-" + rData.(key).("end")[5:6] + "-" + rData.(key).("end")[7:8] + " 23:59:59"					
				
				whereStmt += Str.Format(" and l%1.AttrID = %1 and l%1.ValDate >= convert(varchar, '%2', 120) and l%1.ValDate <= convert(varchar, '%3', 120)", key, startDate, endDate)
			elseif Type(Str.StringToValue(rData.(key))) == IntegerType //dictionary 
				joinStmt += Str.Format(" inner join LLAttrData l%1 on l%1.ID = ll.ID and l%1.DefID = ll.DefID", key)
				whereStmt += Str.Format(" and l%1.AttrID = %1 and l%1.ValInt = %2", key, rData.(key))
			end
		end
		
		stmt = Str.Format(stmt, Str.String(request.categoryID), joinStmt, whereStmt)
		Dynamic dbResults = $SSCOMMON.Utils.execSQL( prgCtx, this, stmt )
		
		if !dbResults.ok	
			retVal.ok = false
			retVal.errMsg = dbResults.errMsg	
			return $SSCOMMON.Utils.sendJSON( ctxOut, this, web.ToJSON(retVal) )			
		end
		
		//make data for body
		for rec in dbResults.data
			res = $LLIApi.AttrUtil.GetAttrData(prgCtx, rec.ID, rec.verNum, true)
			if res.ok
				categoryAttrsAndValues = $KPOINTEGRATIONS.Utils.GetAttrValues(res.attrData, Str.StringToInteger(request.categoryID))
				List attrValues = {}
				if rec.subType == 749 //email
					attrValues = {.Url() + "?func=ll&objaction=viewheader&objid=" + Str.String(rec.ID)}
				else //144
					attrValues = {.Url() + "?func=ll&objaction=overview&objid=" + Str.String(rec.ID)}
				end
				
				for headerItem in header
					if headerItem.field == 'Link'
						continue
					end
					Dynamic val = "~ unknown ~"
					if Assoc.IsKey(categoryAttrsAndValues, headerItem.field)
						
						if categoryAttrsAndValues.(headerItem.field).def.Type == 10058 //Date
							val = categoryAttrsAndValues.(headerItem.field).val[1]
						else
							val = categoryAttrsAndValues.(headerItem.field).fVal
						end
						
					end
					attrValues = {@attrValues, val}
				end
				RecArray.AddRecord(dataNew, attrValues)
			end
			i += 1
		end
		
		
		retVal.ok = true
		retVal.data = dataNew
		retVal.header = header
		retVal.errMsg = ""	
		
		return $SSCOMMON.Utils.sendJSON( ctxOut, this, web.ToJSON(retVal) )
	end
end
