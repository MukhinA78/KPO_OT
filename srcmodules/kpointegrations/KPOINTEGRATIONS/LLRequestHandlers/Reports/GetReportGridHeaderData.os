package KPOINTEGRATIONS::LLRequestHandlers::Reports

public object GetReportGridHeaderData inherits KPOINTEGRATIONS::LLRequestHandlers::#'KPOINTEGRATIONS LLRequestHandler'#
	override	Boolean	fEnabled = true
	override	Dynamic	fPrototype = {\
					{ "categoryID", IntegerType, "categoryID", false, Undefined}
				}
	override function Dynamic Execute( \
		Dynamic		ctxIn, \
		Dynamic		ctxOut, \
		Record		r )
		
		Object		prgCtx	= .PrgSession()
		
		Assoc retVal = Assoc{"ok":true, "data":Undefined, "errMsg":Undefined}
		Dynamic res
		
		List displAttrs = Web.FromJSON(r.attrs)	// displayed columns attrs
		Dynamic rec
		
		dynamic additionalParameters = $KPOINTEGRATIONS.ReportUtils.getAdditionalParams( prgCtx, r.additionalParams )
		
		//make header
		
		res = $SSCOMMON.Utils.GetAttrsOfCategory( prgCtx, r.categoryID )
		if !res.ok
			retVal.ok = false
			retVal.errMsg = res.errMsg	
			return $SSCOMMON.Utils.sendJSON( ctxOut, this, web.ToJSON( retVal ) )
		end
		
		list attrsResords = res.value
		attrsResords = { @attrsResords,
			assoc{ "Type" : -100, "ID" : "CreateDate", "DisplayName" : "CreateDate" }, \// Create date
			assoc{ "Type" : -200, "ID" : "ModifyDate", "DisplayName" : "ModifyDate" } // Modify date
		}
		
		//Assoc categoryAttrsAndValues, headerItem
		
		RecArray dataNew = RecArray.Create({"Link"})
		List header = {Assoc{"field":"Link", "title":"Link", 
					"template": "<a href='#:Link#' target='_blank'>open</a>"}}
		dynamic attr//, attrID//, catDefList
		List test//, dictList
		Assoc dictDataList = Assoc.CreateAssoc()
		
		//calculate header and data structure
		String attrStr
		String queryString 
		Dynamic dbResult
		
		for attr in displAttrs
			attrStr = "A_" + Str.String(attr)
			test =  List.SetAdd(test, attr)
			
			for rec in attrsResords
				if rec.ID == attr
					RecArray.AddField( dataNew, attrStr)
					Assoc tmpA = Assoc{"field":attrStr, "title":rec.DisplayName}
					Assoc tmpdicInfo = Assoc.CreateAssoc()
					tmpdicInfo.ID = rec.ID
					tmpdicInfo.type = rec.Type
					dictDataList.(rec.ID) = tmpdicInfo
					switch rec.Type
						case 10058, -100, -200 //Date
							tmpA.type = "date"
							
							tmpA.format = "{0:dd/MM/yyyy hh:mm}"
							if( additionalParameters && additionalParameters.DateFormat)
								tmpA.format = "{0:" + additionalParameters.DateFormat + "}"
							end
							dictDataList.visname = "ValDate"
						end
						case 641 //Linked documents
							tmpA.encoded = false
							dictDataList.link = true
						end
						case 600, 620 
							tmpA.attributes = assoc{"class":"dict-column"}
							Dynamic dictInfo = $KPOINTEGRATIONS.Utils.getDictInfoForSqlQuery(rec)
							dictDataList.(rec.ID) = dictInfo.value
						end
						case -18
							queryString = 'select distinct(ll.KeyID), ll.AttrID from LLAttrData ll where ll.AttrID = %1 and ll.KeyID !=1 and ll.DefID = %2'
							queryString = Str.Format(queryString, Str.String(rec.ID), Str.String(r.categoryID))
							dbResult = $SSCOMMON.Utils.execSQL( prgCtx, this, queryString )
							if !dbResult.ok
								retVal.ok = false 
								retVal.errMsg = dbResult.errMsg
								return $SSCOMMON.Utils.sendJSON( ctxOut, this, web.ToJSON(retVal) )
							end
						end
					end
					header = { @header, tmpA }
				end
			end
		end
		
		retVal.ok = true
		retVal.data = header
		retVal.errMsg = ""
		
		return $SSCOMMON.Utils.sendJSON( ctxOut, this, web.ToJSON(retVal) )
	end
end
