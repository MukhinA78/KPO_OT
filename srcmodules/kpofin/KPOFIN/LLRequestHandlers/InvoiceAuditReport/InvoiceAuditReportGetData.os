package KPOFIN::LLRequestHandlers::InvoiceAuditReport

public object InvoiceAuditReportGetData inherits KPOFIN::LLRequestHandlers::#'KPOFIN LLRequestHandler'#
	override	Boolean	fEnabled = true
	override function Dynamic Execute( \
		Dynamic		ctxIn, \
		Dynamic		ctxOut, \
		Record		r )
		
		Object		prgCtx	= .PrgSession()
		assoc		settings = $KPOFIN.Utils.getSettings( prgCtx )
		
		Assoc retVal = Assoc{"ok":true, "data":{}, "errMsg":Undefined}
		Dynamic res
		Dynamic rData = Web.FromJSON(r.rData)
		
		String query = "select au.DataID, dt.ParentID, au.NodeName, '' as LocationPath, au.UserID, au.UserFullName, au.NewValue as Status, " +
						" l0.ValDate as DueDate, 1.0 * DATEDIFF(second, au.EventDate, l0.ValDate) / (60*60*24) as DateDiff1, au.EventDate, " +
						" l1.ValStr as CompanyName, years.Attr_Year as PostingYear, l3.ValStr as FI, .0 as DateDiff2 from KPO_FIN_Audit au" + \
						" inner join DTreeCore dt on dt.DataID = au.DataID and dt.Deleted = 0" + \
						" INNER JOIN (SELECT ID, DefID, MAX(VerNum) VerNum" + \
						"   FROM LLAttrData where DefID = %1" + \
						"   GROUP BY ID, DefID) mrev" + \
						" ON au.DataID = mrev.ID" + \
						" %2" + \ // joinStmt
						Str.Format(" JOIN LLAttrData l0 ON l0.ID = mrev.ID  AND l0.DefID = mrev.DefID AND l0.VerNum = mrev.VerNum AND l0.AttrID = %1 /* Due Date */", settings.DueDateAttributeID) + \
						Str.Format(" JOIN LLAttrData l1 ON l1.ID = mrev.ID  AND l1.DefID = mrev.DefID AND l1.VerNum = mrev.VerNum AND l1.AttrID = %1 /* CompanyName */", settings.CompanyNameAttributeID) + \
						Str.Format(" JOIN LLAttrData l2 ON l2.ID = mrev.ID  AND l2.DefID = mrev.DefID AND l2.VerNum = mrev.VerNum AND l2.AttrID = %1 /* Posting Year */", settings.PostingYearAttributeID) + \
						" LEFT JOIN KPO_FIN_InvoiceYears years on years.Attr_RecordID = l2.ValInt" + \
						Str.Format(" JOIN LLAttrData l3 ON l3.ID = mrev.ID  AND l3.DefID = mrev.DefID AND l3.VerNum = mrev.VerNum AND l3.AttrID = %1 /* FI */", settings.FIAttributeID) + \
						Str.Format(" JOIN LLAttrData l4 ON l4.ID = mrev.ID  AND l4.DefID = mrev.DefID AND l4.VerNum = mrev.VerNum AND l4.AttrID = %1 /* Is offset = false  */", settings.IsOffsetAttributeID) + \
						" where 2=2 and l4.ValInt <> 1 %3" + \ // whereStmt
						" order by au.DataID asc, au.EventDate desc"		
		
		String startDate, endDate, joinStmt = "", whereStmt = "", valuesStr
		Dynamic key
		list dictRecordsIds, ugRecordsIds
		integer iKey = 0
		for key in Assoc.Keys(rData)
			string attrType = rData.(key).Type
			switch attrType
				case 'location'
					joinStmt +=  Str.Format(" inner join DTreeAncestors an on au.DataID = an.DataID and an.AncestorID = %1", rData.(key).value)
				end
				case 'date' // date
					switch key
						case "ModifyDate"
							//joinStmt += Str.Format( " inner join DTree l%1 on l%1.DataID = dt.DataID", key )
							startDate = rData.(key).("start")
							endDate 	= rData.(key).("end")
							whereStmt += Str.Format(" and dt.ModifyDate >= '%1' and dt.ModifyDate <= '%2'", startDate, endDate)
						end
						case "CreateDate"
							//joinStmt += Str.Format( " inner join DTree l%1 on l%1.DataID = dt.DataID", key )
							startDate = rData.(key).("start")
							endDate 	= rData.(key).("end")
							whereStmt += Str.Format(" and dt.CreateDate >= '%1' and dt.CreateDate <= '%2'", startDate, endDate)
						end
						default
							startDate = rData.(key).("start")
							endDate 	= rData.(key).("end")
							
							if key == Str.String(settings.DueDateAttributeID)
								whereStmt += Str.Format(" and l0.ValDate >= '%1' and l0.ValDate <= '%2'", startDate, endDate)
							else
								joinStmt += Str.Format(" inner join LLAttrData l%1 on l%1.ID = mrev.ID and l%1.DefID = mrev.DefID and l%1.VerNum = mrev.VerNum", key)
								whereStmt += Str.Format(" and l%1.AttrID = %1 and l%1.ValDate >= '%2' and l%1.ValDate <= '%3'", key, startDate, endDate)
							end
						end
					end
				end
				case 'intpopup' //Integer popup 
					joinStmt += Str.Format(" inner join LLAttrData l%1 on l%1.ID = mrev.ID and l%1.DefID = mrev.DefID and l%1.VerNum = mrev.VerNum", key)
					whereStmt += Str.Format(" and l%1.AttrID = %1 and l%1.ValInt = %2", key, rData.(key).values[1])
				end
				case 'ug' //dictionary 
					ugRecordsIds = rData.(key).values
					valuesStr = str.join( ugRecordsIds, ', ' )
					
					joinStmt += Str.Format(" inner join LLAttrData l%1 on l%1.ID = mrev.ID and l%1.DefID = mrev.DefID and l%1.VerNum = mrev.VerNum", key)
					whereStmt += Str.Format(" and l%1.AttrID = %1 and l%1.ValInt in ( %2 ) ", key, valuesStr )
				end
				case 'dict' //dictionary 
					dictRecordsIds = rData.(key).values
					valuesStr = str.join( dictRecordsIds, ', ' )
					
					joinStmt += Str.Format(" inner join LLAttrData l%1 on l%1.ID = mrev.ID and l%1.DefID = mrev.DefID and l%1.VerNum = mrev.VerNum", key)
					whereStmt += Str.Format(" and l%1.AttrID = %1 and l%1.ValInt in ( %2 )", key, valuesStr )
				end
				case 'mdict'  //multy dictionary 
				
					dictRecordsIds = rData.(key).values
					valuesStr = str.join( dictRecordsIds, ', ' )
					joinStmt += Str.Format(" left join KPO_MDicts_Values ddl%1 on ddl%1.Value = mrev.ValInt", key )
					
					//whereStmt += Str.Format(" and ( ( l%1.AttrID = %2 and dl%1.DictID = %3 and dl%1.RecID in ( %4 ) ) or ddl%1.RecordID in ( %4 ) ) ", key, attrid, dictid, valuesStr )
					if( valuesStr )
						whereStmt += Str.Format(" and ddl%1.RecordID in ( %2 ) ", key, valuesStr ) 
					end
				end
				case 'text'  //text fields 
					joinStmt += Str.Format(" inner join LLAttrData l%1 on l%1.ID = mrev.ID and l%1.DefID = mrev.DefID and l%1.VerNum = mrev.VerNum", key + "_" + str.string( iKey ) )
					dynamic _v
					if( length( rData.( key ).values ) > 0 )
						whereStmt +=" and ("
						integer k = 1
						for _v in rData.( key ).values
							if( k > 1 )
								whereStmt +=" or "
							end
							whereStmt += Str.Format(" ( l%1.AttrID = %3 and (upper(l%1.ValStr) like( upper(N'%%%2%%%') ) or upper(l%1.ValLong) like( upper(N'%%%2%%%') ) ) )",  key + "_" + str.string( iKey ), _v, key )
							k+=1
						end
						whereStmt +=" ) "
					end
				end
			end
			iKey += 1 
		end 
		
		query = Str.Format(query, settings.FinanceInvoicesCategoryID, joinStmt, whereStmt)
		
		res = $SSCOMMON.Utils.execSQL( prgCtx, this, query, false )
		if( !res.ok )
			return $SSCOMMON.Utils.sendJSON( ctxOut, this, web.ToJSON(res) )
		end
		if Length (res.data) == 0
			return $SSCOMMON.Utils.sendJSON( ctxOut, this, web.ToJSON(retVal) )
		end
		retVal.data = res.data
		
		
		
		
		// add path
		Integer fullLength = length(retVal.data)
		Integer i
		Real diff
		Assoc locations = assoc{}
		for ( i = 1; i <= fullLength; i += 1 )
			// calculate date diffs
			if i < fullLength && retVal.data[i].DataID == retVal.data[i+1].DataID
				diff = (retVal.data[i].EventDate - retVal.data[i+1].EventDate)
				diff = diff / 3600 / 24
				retVal.data[i].DateDiff2 = diff
			end
			// prepare locations
			locations.(retVal.data[i].DataID) = ''
		end
		
		String queryLocationPath = " WITH LocationPath(ParentID, DataID, Name, Level) AS   " + \
									" (  " + \
									"     SELECT ParentID, DataID, Name, 0 AS Level " + \ 
									"     FROM DTreeCore   " + \
									"     WHERE DataID = %1" + \ 
									"     UNION ALL  " + \
									"     SELECT e.ParentID, e.DataID, e.Name, Level + 1 " + \ 
									"     FROM DTreeCore AS e  " + \
									"         INNER JOIN LocationPath AS d " + \ 
									"         ON e.DataID = d.ParentID   " + \
									" )  " + \
									" Select SUBSTRING( " + \
									" ( " + \
									"      SELECT ': ' + convert(nvarchar(max), Name) AS 'data()'" + \
									"          FROM LocationPath where Level > 0" + \
									" ORDER BY Level desc FOR XML PATH('')" + \
									" ), 3 , 999) As LocationPath"
		
		Integer dataID
		for dataID in Assoc.Keys(locations)
			res = $SSCOMMON.Utils.execSQL( prgCtx, this, Str.Format(queryLocationPath, Str.String(dataID)), false )
			if( !res.ok )
				return $SSCOMMON.Utils.sendJSON( ctxOut, this, web.ToJSON(res) )
			end
			if Length (res.data) == 0
				return $SSCOMMON.Utils.sendJSON( ctxOut, this, web.ToJSON(retVal) )
			end
			locations.(dataID) = res.data[1].LocationPath
		end
		
		for ( i = 1; i <= fullLength; i += 1 )
			retVal.data[i].LocationPath = locations.(retVal.data[i].DataID)
		end	
		
		
		return $SSCOMMON.Utils.sendJSON( ctxOut, this, web.ToJSON(retVal) )
	end
end
