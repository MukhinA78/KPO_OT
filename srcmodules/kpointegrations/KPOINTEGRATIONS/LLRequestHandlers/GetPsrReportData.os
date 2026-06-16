package KPOINTEGRATIONS::LLRequestHandlers

public object GetPsrReportData inherits KPOINTEGRATIONS::LLRequestHandlers::#'KPOINTEGRATIONS LLRequestHandler'#
	override	Boolean	fEnabled = true
	override	Dynamic	fPrototype = {\
		{ "category", IntegerType, "Category", TRUE, Undefined }, \
		{ "pr", StringType, "PR Number", TRUE, Undefined}
	}
	
	override function Dynamic Execute( \
		Dynamic		ctxIn, \
		Dynamic		ctxOut, \
		Record		r )
		
		Object		prgCtx	= .PrgSession()
		
		Dynamic res, rec, child
		Assoc retVal = Assoc{"ok":true, "data":Undefined, "errMsg":Undefined}
		
		// Get category settings
		Dynamic	categorySettings = $KPOINTEGRATIONS.PsrUtils.GetPsrCategorySettings( prgCtx, r.category )
		if !categorySettings
			retVal.ok = false
			retVal.errMsg = "Could not read category settings"
			return $SSCOMMON.Utils.sendJSON( ctxOut, this, web.ToJSON(retVal) )	
		end
		
		if Length(categorySettings) == 0
			retVal.ok = false
			retVal.errMsg = "Could not find category settings by ID"
			return $SSCOMMON.Utils.sendJSON( ctxOut, this, web.ToJSON(retVal) )
		end
		
		// List IDs of displayed attributes
		res = Str.StringToValue("{" + categorySettings[1].attrList + "}")
		if (Type(res) != ListType)
			retVal.ok = false
			retVal.errMsg = "Could not convert AttrList to ListType."
			return $SSCOMMON.Utils.sendJSON( ctxOut, this, web.ToJSON(retVal) )
		end

		List displAttrs = res
		
		// Get category attributes
		res = $SSCOMMON.Utils.GetAttrsOfCategory( prgCtx, r.category )
		if !res.ok
			retVal.ok = false
			retVal.errMsg = res.errMsg
			return $SSCOMMON.Utils.sendJSON( ctxOut, this, web.ToJSON(retVal) )	
		end
		
		// 
		Assoc categoryAttrsAndValues, headerItem
		
		RecArray dataNew = RecArray.Create({"Link"})
		List header = {Assoc{"field":"Link", "title":"Link", "template": "<a href='#:Link#' target='_blank'>open</a>"}}
		
		RecArray.AddField(dataNew, "Name")
		header = {@header, Assoc{"field":"Name", "title":"Name"}}
		
		Integer i = 1, attr
		
		//calculate header and data structure
		String attrStr
		for attr in displAttrs
			attrStr = "A_" + Str.String(attr)
			for rec in res.value
				if rec.ID == attr
					RecArray.AddField( dataNew, attrStr)
					Assoc tmpA = Assoc{"field":attrStr, "title":rec.DisplayName}
					switch rec.Type
						case 10058 //Date
							tmpA.type = "date"
							tmpA.format = "{0:dd/MM/yyyy}"
						end
						case 641 //Linked documents
							tmpA.encoded = false
						end
						case 600, 620 
							tmpA.attributes = assoc{"class":"dict-column"}
						end
					end
					header = {@header, tmpA}
				end
			end
		end
		
		String stmt = 	"select c.DataID as ID, c.Name, c.SubType, q.MaxVer as VerNum from DTreeCore c " + \
						"join (" + \
						"	select max(VerNum) as MaxVer, ID, DefID " + \
						"	from LLAttrData " + \
						"	where DefID = %1 " + \
						"	group by ID, DefID " + \
						") q on q.ID = c.DataID " + \
						"join LLAttrData l on l.AttrID = %2 and l.ID = q.ID and l.DefID = q.DefID and l.VerNum = q.MaxVer " + \
						"join KPO_PSR_PR pr on pr.Attr_RecordID = l.ValInt " + \
						"where c.Deleted = 0 and c.SubType in (144, 749) and pr.Attr_PRNo = '%3'"
		
		stmt = Str.Format(stmt, Str.String(r.category), categorySettings[1].prAttrId, r.pr)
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
				categoryAttrsAndValues = $KPOINTEGRATIONS.Utils.GetAttrValues(res.attrData, r.category)
				
				List attrValues = {}
				
				if rec.SubType == 749 //email
					attrValues = {.Url() + "?func=ll&objaction=viewheader&objid=" + Str.String(rec.ID)}
				elseif rec.SubType == 136 //compaund
					attrValues = {.Url() + "?func=ll&objaction=browse&objid=" + Str.String(rec.ID)}
				else //Document
					attrValues = {.Url() + "?func=ll&objaction=overview&objid=" + Str.String(rec.ID)}
				end
				
				attrValues = {@attrValues, rec.Name}
				
				for headerItem in header
					
					if (headerItem.field == 'Link' || headerItem.field == 'Name') 
						continue
					end
					
					Dynamic val = "~ unknown ~"
					if Assoc.IsKey(categoryAttrsAndValues, headerItem.field)
						
						if categoryAttrsAndValues.(headerItem.field).def.Type == 10058	//Date
							val = categoryAttrsAndValues.(headerItem.field).val[1]
						elseif categoryAttrsAndValues.(headerItem.field).def.Type == -18	// Set
							val = ""
							for child in categoryAttrsAndValues.(headerItem.field).def.Children
								// Flag : checkbox
								if child.Type == 5 && categoryAttrsAndValues.(headerItem.field).val[1].(child.ID).Values[1] == true
									if val != ""
										val += ","
									end
									val += child.DisplayName
								end
							end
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
