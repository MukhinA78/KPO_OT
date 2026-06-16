package KPOINTEGRATIONS::LLRequestHandlers

public object getJOCMultiReportData inherits KPOINTEGRATIONS::LLRequestHandlers::#'KPOINTEGRATIONS LLRequestHandler'#
	override	Boolean	fEnabled = true
	
	override function Dynamic Execute( \
		Dynamic		ctxIn, \
		Dynamic		ctxOut, \
		Record		request )
		
		Assoc retVal =.getData( request )
		
		return $SSCOMMON.Utils.sendJSON( ctxOut, this, web.ToJSON(retVal) )
	end
	
	function assoc getData( record request, string urlstr = .Url(), object prgCtx = undefined )
		
		if( isUndefined( prgCtx ) )
			prgCtx	= .PrgSession()
		end 
		
		Assoc retVal = Assoc{"ok":true, "data":Undefined, "errMsg":Undefined}
		Dynamic res
		
		Dynamic inputParams = CAPI.IniGet( prgCtx.fDbConnect.fLogin, 'KPOINTEGRATIONS', 'JOCMultiReport', Undefined)
		/*
		Str.StringToValue("A<1,?," + \
		"'categories'={3620428,3620425,3620427}," + \
		"'filters'={'Year','Month','Document Type','Project','Reference Number','Correspondence Type','Date','Subject','Prepared By','Submitted To'}," + \
		"'columns'={'Year','Project Name','Document Type','Referenced Number','Subject','Title','Prepared by','Linked Document','Submitted To','Delivery Date','Comments'}>")
		*/
		if IsUndefined(inputParams) || (Type(inputParams) != Assoc.AssocType)
			retVal.ok = false
			retVal.errMsg = "Cannot read input params from KIni"
			return retVal	
		end
		if !Assoc.IsKey(inputParams, request.configID )
			retVal.ok = false
			retVal.errMsg = "Not found configuration for report"
			return retVal
		end
		inputParams = inputParams.(request.configID)
		Assoc categories = Assoc{}, allAttrs = Assoc{}, categoryNames = Assoc{}
		Integer categoryID
		Assoc attr
		
		for categoryID in inputParams.categories
			DAPINODE categoryNode = DAPI.GetNodeById( prgCtx.DSession().fSession, DAPI.BY_DATAID, categoryID )
		
			if ( IsNotError( categoryNode ) && IsDefined( categoryNode ) )
				categoryNames.(categoryID) = categoryNode.pNAME
			else
				retVal.ok = false
				retVal.errMsg = "Cannot find category with ID = " + Str.String(categoryID)
				return retVal
			end
		
			res = $SSCOMMON.Utils.GetAttrsOfCategory( prgCtx, categoryID )
			if res.ok
				categories.(categoryID) = res.value
			else
				retVal.ok = false
				retVal.errMsg = res.errMsg
				return retVal	
			end
			for attr in res.value
				allAttrs.(attr.DisplayName) = attr // we calculate all attr of all categories
			end
			
		end
		
		Dynamic rData = Web.FromJSON(request.rData)
		List displColumns = inputParams.columns
		
		//make header
		
		Assoc categoryAttrsAndValues, headerItem
		RecArray dataNew = RecArray.Create({"Link","Category"})
		List header = {	Assoc{"field":"Link", "title":"Link", "template": "<a href='#:Link#' target='_blank'>open</a>"},
						Assoc{"field":"Category","title":"Category"}}
		Integer i = 1
		String displColumn
		
		//calculate header and data structure
		String attrStr, attrDisplName
		for displColumn in displColumns
			attrStr = "A_" + Str.ReplaceAll(displColumn, " ", "_")
			for attrDisplName in Assoc.Keys(allAttrs)
				if allAttrs.(attrDisplName).DisplayName == displColumn
					RecArray.AddField(dataNew, attrStr)
					Assoc tmpA = Assoc{"field":attrStr, "title":allAttrs.(attrDisplName).DisplayName}
					if allAttrs.(attrDisplName).Type in {10058, 630, -7, 13} //Date, PAWD Date
						tmpA.type = "date"
						tmpA.format = "{0:dd/MM/yyyy}"
					elseif allAttrs.(attrDisplName).Type == 641 //Linked documents
						tmpA.encoded = false
					end
					header = {@header, tmpA}
				end
			end
		end
		
		
		List categoryAttrs
		for categoryID in Assoc.Keys(categories)
			categoryAttrs = categories.(categoryID)
			//get data from DB
			String stmt = 	"select distinct ll.ID, ll.VerNum, ll.DefID, ll.DefVerN, dt.Name, dt.SubType from LLAttrData ll" + \
							" inner join (" + \
							" select DefID, ID, max(VerNum) VerNum" + \
							" from LLAttrData" + \
							" where DefID = %1" + \
							" group by DefID, ID" + \
							" ) v on v.ID = ll.ID and v.DefID = ll.DefID and v.VerNum = ll.VerNum" + \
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
			Integer attrID
			for key in Assoc.Keys(rData)
				attrID = 0
				for attr in categoryAttrs
					if attr.DisplayName == key
						attrID = attr.ID
						break
					end
				end
				if attrID == 0
					//not found
					break
				end
				
				if ( attr.Type in  { 10058, 630, -7, 13 } ) // date
					joinStmt += Str.Format(" inner join LLAttrData l%1 on l%1.ID = ll.ID and l%1.DefID = ll.DefID", attrID)
					if Assoc.IsKey(inputParams, "datenorange") && attr.DisplayName in inputParams.datenorange
						String theDate = rData.(key).("date")[1:4] + "-" + rData.(key).("date")[5:6] + "-" + rData.(key).("date")[7:8] + " 00:00:00"
						whereStmt += Str.Format(" and l%1.AttrID = %1 and (l%1.ValDate >= convert(varchar, '%2', 120) or l%1.ValDate IS NULL)", attrID, theDate)
					else
						String startDate = rData.(key).("start")[1:4] + "-" + rData.(key).("start")[5:6] + "-" + rData.(key).("start")[7:8] + " 00:00:00"
						String endDate 	= rData.(key).("end")[1:4] + "-" + rData.(key).("end")[5:6] + "-" + rData.(key).("end")[7:8] + " 23:59:59"
						
						whereStmt += Str.Format(" and l%1.AttrID = %1 and l%1.ValDate >= convert(varchar, '%2', 120) and l%1.ValDate <= convert(varchar, '%3', 120)", attrID, startDate, endDate)
						whereStmt += Str.Format(" and l%1.VerNum = ( select max(VerNum) from LLAttrData where DefID = %2 and ID = ll.ID )", attrID, Str.String( categoryID  ) )
					end
				elseif ( attr.Type in  { 600 } ) //dictionary 
					joinStmt += Str.Format(" inner join LLAttrData l%1 on l%1.ID = ll.ID and l%1.DefID = ll.DefID", attrID)
					whereStmt += Str.Format(" and l%1.AttrID = %1 and l%1.ValInt = %2", attrID, rData.(key))
					whereStmt += Str.Format(" and l%1.VerNum = ( select max(VerNum) from LLAttrData where DefID = %2 and ID = ll.ID )", attrID, Str.String( categoryID ) )
				elseif ( attr.Type in  { 641, 640, 642, 615, 614, 2, 12, 14, 19 } ) //integer 
					joinStmt += Str.Format(" inner join LLAttrData l%1 on l%1.ID = ll.ID and l%1.DefID = ll.DefID", attrID)
					whereStmt += Str.Format(" and l%1.AttrID = %1 and l%1.ValInt = %2", attrID, rData.(key))
					whereStmt += Str.Format(" and l%1.VerNum = ( select max(VerNum) from LLAttrData where DefID = %2 and ID = ll.ID )", attrID, Str.String( categoryID ) )
				else //String
					joinStmt += Str.Format(" inner join LLAttrData l%1 on l%1.ID = ll.ID and l%1.DefID = ll.DefID", attrID)
					whereStmt += Str.Format(" and l%1.AttrID = %1 and lower(l%1.ValStr) like lower(N'%%%2%%')", attrID, Str.ReplaceAll(rData.(key),"*","%"))
					whereStmt += Str.Format(" and l%1.VerNum = ( select max(VerNum) from LLAttrData where DefID = %2 and ID = ll.ID )", attrID, Str.String(categoryID ) )
				end
				/*
				if Type(rData.(key)) == Assoc.AssocType // date
					joinStmt += Str.Format(" inner join LLAttrData l%1 on l%1.ID = ll.ID and l%1.DefID = ll.DefID", attrID)
				
					String startDate = rData.(key).("start")[1:4] + "-" + rData.(key).("start")[5:6] + "-" + rData.(key).("start")[7:8] + " 00:00:00"
					String endDate 	= rData.(key).("end")[1:4] + "-" + rData.(key).("end")[5:6] + "-" + rData.(key).("end")[7:8] + " 23:59:59"					
					
					whereStmt += Str.Format(" and l%1.AttrID = %1 and l%1.ValDate >= convert(varchar, '%2', 120) and l%1.ValDate <= convert(varchar, '%3', 120)", attrID, startDate, endDate)
				elseif Type(Str.StringToValue(rData.(key))) == IntegerType //dictionary 
					joinStmt += Str.Format(" inner join LLAttrData l%1 on l%1.ID = ll.ID and l%1.DefID = ll.DefID", attrID)
					whereStmt += Str.Format(" and l%1.AttrID = %1 and l%1.ValInt = %2", attrID, rData.(key))
				else //String
					joinStmt += Str.Format(" inner join LLAttrData l%1 on l%1.ID = ll.ID and l%1.DefID = ll.DefID", attrID)
					whereStmt += Str.Format(" and l%1.AttrID = %1 and l%1.ValStr like N'%2'", attrID, Str.ReplaceAll(rData.(key),"*","%"))
				end
				*/
			end
			 
			stmt = Str.Format(stmt, Str.String(categoryID), joinStmt, whereStmt) 
			Dynamic dbResults = $SSCOMMON.Utils.execSQL( prgCtx, this, stmt )
			
			if !dbResults.ok
				retVal.ok = false
				retVal.errMsg = dbResults.errMsg
				return retVal
			end
			
			Dynamic rec
			//make data for body
			for rec in dbResults.data
				res = $LLIApi.AttrUtil.GetAttrData(prgCtx, rec.ID, rec.verNum, true)
				if res.ok
					categoryAttrsAndValues = $KPOINTEGRATIONS.Utils.GetAttrValues(res.attrData, categoryID, True)
					List attrValues = {}
					if rec.subType == 749 //email
						attrValues = {urlstr + "?func=ll&objaction=viewheader&objid=" + Str.String(rec.ID)}
					else //144
						String nextUrl = Web.EncodeForURL(urlstr + "?func=ll&objaction=overview&objid=" + Str.String(rec.ID))
						attrValues = {Str.Format("%1?func=ll&objId=%2&objAction=attrvaluesedit&version=1&nexturl=%3", urlstr, Str.String(rec.ID), nextUrl)}
					end
					attrValues = {@attrValues, categoryNames.(categoryID)}
					
					for headerItem in header
						Dynamic val = "~ unknown ~"
						if headerItem.field in {'Link', 'Category'}
							continue
						end
						
						if Assoc.IsKey(categoryAttrsAndValues, headerItem.field)
							
							if categoryAttrsAndValues.(headerItem.field).def.Type in  {10058, 630, -7, 13}  //Date, PAWD Date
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
		end
		
		retVal.ok = true
		retVal.data = dataNew
		retVal.header = header
		retVal.errMsg = ""	
		
		return retVal
	end
end
