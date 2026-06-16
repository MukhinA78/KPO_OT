package KPOINTEGRATIONS::Utils

public object ReportUtils inherits KPOINTEGRATIONS::KPOINTEGRATIONSRoot
	
	function dynamic getAdditionalParams( object prgCtx, string additionalParamID )
		dynamic p, pData = CAPI.IniGet( prgCtx.fDbConnect.fLogin, 'KPOINTEGRATIONS', 'AdditionalReportsParameters' )
		if!( isDefined( pData ) && type( pData ) == ListType )
			return undefined
		end
		
		for p in pData
			if( p.ID == additionalParamID )
				return p
			end
		end
		return undefined
	end
	
	function assoc getReportHeader(
		object prgCtx,
		list displAttrs,
		list attrsResords,
		list categories,
		dynamic additionalParameters = undefined
		)
		
		dynamic rec, attr, cRec, setAttrDBResult
		RecArray dataNew = RecArray.Create( {"Link"} )
		List attrs, test, header = { Assoc{"field":"Link", "title":"Link",
					"template": "<a href='#:Link#' target='_blank'>open</a>" } }
		String attrStr, queryString
		Assoc dictDataList = Assoc.CreateAssoc()
		
		//calculate header and data structure
		integer attrsI = 0
		for attrs in displAttrs
			attrsI += 1
			for attr in attrs
				
				attrStr = str.format( "A_%2_%1", attr, categories[ attrsI ] )
				test =  List.SetAdd( test, attr )
				
				for cRec in attrsResords
					for rec in cRec
						if rec.ID == attr && ( rec.CategoryID == categories[ attrsI ] || ( rec.Type in { -100, -200 } ) > 0 )
							if( ( rec.Type in { -100, -200 } ) > 0 )
								attrStr = str.format( "A_%1", rec.DisplayName )
							else
								RecArray.AddField( dataNew, attrStr)
							end
							Assoc tmpA = Assoc{"field":attrStr, "title":rec.DisplayName}
							Assoc tmpdicInfo = Assoc.CreateAssoc()
							tmpdicInfo.ID = rec.ID
							tmpdicInfo.type = rec.Type
							tmpdicInfo.catID = categories[ attrsI ]
							dictDataList.( str.format("%1_%2", categories[ attrsI ], rec.ID ) )  = tmpdicInfo
							switch rec.Type
								case 10058, -100, -200, 630 //Date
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
								case 600, 620, 601, 621
									tmpA.attributes = assoc{"class":"dict-column"}
									Dynamic dictInfo = $KPOINTEGRATIONS.Utils.getDictInfoForSqlQuery(rec)
									dictDataList.( str.format("%1_%2", categories[ attrsI ], rec.ID ) ) = dictInfo.value
								end
								case -18
									queryString = 'select distinct(ll.KeyID), ll.AttrID from LLAttrData ll where ll.AttrID = %1 and ll.KeyID !=1 and ll.DefID = %2'
									queryString = Str.Format(queryString, Str.String(rec.ID), rec.categoryID )
									setAttrDBResult = $SSCOMMON.Utils.execSQL( prgCtx, this, queryString )
									if !setAttrDBResult.ok
										return assoc{ "ok":false, "errMsg":setAttrDBResult.errMsg }
									end
								end
							end
							header = {@header, tmpA}
						end
					end
				end
			end
		end
		if( isDefined( additionalParameters ) )
			dynamic key, keys = Web.FromJSON( additionalParameters.keys )
			for key in keys
				if( key.DataType == "date" )
					header = {@header, Assoc{"field":key.ID, "title":key.DisplayName, "type" : "date", "format" : "{0:dd/MM/yyyy hh:mm}" } }
				elseif( key.DataType == "downloadlink" )
					
					header = {@header, Assoc{"field":key.ID, "title":key.DisplayName,
					"template": "#if(" + key.ID + " != null ){#<a href='cs.exe?func=ll&objId=#:" + key.ID + "#&objAction=download&viewType=1' target='_blank'>MoM</a>#}#" } }
				else
					header = {@header, Assoc{"field":key.ID, "title":key.DisplayName}}
				end
			end
		end
		return assoc{ "ok" : true, "data" : assoc{ "header" : header, "dictDataList" : dictDataList, "setAttrDBResult" : setAttrDBResult }, "errMsg" : "" }
	end
	
	function assoc getReportSql(
		object prgCtx,
		list displAttrs,
		assoc dictDataList,
		integer nodeLocation,
		list subtypes,
		Dynamic rData,
		list categories,
		assoc setAttrDBResult,
		dynamic additionalParameters = undefined)
		
		assoc	res = assoc{"ok" : true, "data" : undefined, "errMsg" : ""}
		dynamic	c, dispattr, tmpstmt
		string	queryString
		
		string additionalFilters = ( additionalParameters )?(additionalParameters.filters + ", ") : ""
		boolean onlyAvailable = additionalParameters && additionalParameters.onlyAvailable
		
		string catStmt, llValsStmt = "",
			llValsTmpl = ", ll_%1.VerNum as VerNum_%1, ll_%1.DefVerN as DefVerN_%1, ll_%1.DefID as DefID_%1",
			// VerNum, DefVerN - search of needed version
			catStmtTmpl = \
			"	inner join LLAttrData ll_%1 on ll_%1.ID = dt1.DataID and ll_%1.KeyID = 1 " + \
			"	inner join  (  select DefID , ID , VerNum, DefVerN from LLAttrData inner join DTree dt on dt.DataID = ID" + \
			"	where DefID = %1  and VerNum = dt.VersionNum) v_%1 on v_%1.ID = ll_%1.ID and v_%1.DefID = ll_%1.DefID  and ll_%1.VerNum = v_%1.VerNum  and ll_%1.DefVerN = v_%1.DefVerN  "
			
		string stmt 
		
		stmt = \
			"with AllDTrreData as ( " + \
			"	select distinct  dt1.ParentID, dt1.DataID, dt1.CreatedBy, dt1.Name, dt1.SubType%1, dt1.CreateDate, dt1.ModifyDate from DTree dt1 " + \
			( ( !!nodeLocation ) ? " inner join DTreeAncestors anc1 on anc1.DataID = dt1.DataID " : "" )
			
		
		if( additionalParameters && additionalParameters.DateFormat)
			
			string cmDateStr = str.format( "FORMAT( dt1.CreateDate,'%1' ) CreateDate, FORMAT( dt1.ModifyDate,'%1' ) ModifyDate", additionalParameters.DateFormat )
			stmt = \
				"with AllDTrreData as ( " + \
				"	select distinct dt1.DataID, dt1.CreatedBy, dt1.Name, dt1.SubType%1, " + cmDateStr + " from DTree dt1 " + \
				( ( !!nodeLocation ) ? " inner join DTreeAncestors anc1 on anc1.DataID = dt1.DataID " : "" )
		end
		
		if( onlyAvailable )
			
			stmt += str.format( "inner join DTreeACL acl on acl.DataID = anc1.DataID and acl.See >= 2 " + \
				"inner join KUAFChildren ch on ch.ID = acl.RightID and ch.ChildID = %1", prgCtx.fUserID )
		end
		
		for c in categories
			
			llValsStmt += str.format( llValsTmpl, c )
			catStmt = str.format( catStmtTmpl, c )
			stmt += catStmt
		end
		stmt = str.format( stmt, llValsStmt )
		
		stmt += \
			"	where ( 1 = 1 ) " + \
			( ( !!nodeLocation ) ? "and anc1.AncestorID = %1 " : "" ) +
			"and dt1.SubType in ( %2 ) and dt1.Deleted = 0 " + \
			"), " + \
			"allRecords as " + \
			"( "
		stmt = str.format( stmt, nodeLocation, Str.Join( subtypes, ',' ) )
		stmt += "select distinct " + additionalFilters + "dt.DataID as [Link], dt.Name, dt.SubType, dt.CreateDate A_CreateDate, dt.ModifyDate A_ModifyDate "
		//adding header for select
		dynamic _set
		integer catI = 0
		for _set in displAttrs
			
			catI += 1
			for dispattr in _set
				
				if( isdefined( dictDataList.( str.format( "%1_%2", categories[ catI ], dispattr ) ) ) && ( dispattr == dictDataList.( str.format( "%1_%2", categories[ catI ], dispattr ) ).ID ) )
					
					//it needs to be redone as quickly as possible
					if isDefined( setAttrDBResult ) && ( dispattr == setAttrDBResult.data[1].AttrID )
						
						queryString = " ,(select CONCAT(	(select  dataa.AttrName " + \
								" from (Select  crp.AttrName, ROW_NUMBER() OVER(order by crp.AttrName) as ids, llSet.*  " + \
											" from LLAttrData llSet ,CatRegionMap crp " + \
											" where llSet.ID = dt.DataID and llSet.ParentKeyID = 2 and llSet.ValInt = 1 " + \
											" and crp.CatID = llSet.DefID " + \
											" and crp.RegionName = CONCAT('Attr_',llSet.DefID, '_',llSet.AttrID )) dataa " + \
								" where dataa.ids = 1), CASE when (select  dataa.AttrName " + \
															" from (Select  crp.AttrName, ROW_NUMBER() OVER(order by crp.AttrName) as ids, llSet.*  " + \
																		" from LLAttrData llSet ,CatRegionMap crp " + \
																		" where llSet.ID = dt.DataID and llSet.ParentKeyID = 2 and llSet.ValInt = 1 " + \
																		" and crp.CatID = llSet.DefID " + \
																		" and crp.RegionName = CONCAT('Attr_',llSet.DefID, '_',llSet.AttrID )) dataa " + \
															" where dataa.ids = 2) is null then  ' ' else  '; ' end, " + \
								" (select  dataa.AttrName " + \
								" from (Select  crp.AttrName, ROW_NUMBER() OVER(order by crp.AttrName) as ids, llSet.*  " + \
											" from LLAttrData llSet ,CatRegionMap crp " + \
											" where llSet.ID = dt.DataID and llSet.ParentKeyID = 2 and llSet.ValInt = 1 " + \
											" and crp.CatID = llSet.DefID " + \
											" and crp.RegionName = CONCAT('Attr_',llSet.DefID, '_',llSet.AttrID )) dataa " + \
								" where dataa.ids = 2),  CASE when (select  dataa.AttrName " + \
															" from (Select  crp.AttrName, ROW_NUMBER() OVER(order by crp.AttrName) as ids, llSet.*  " + \
																		" from LLAttrData llSet ,CatRegionMap crp " + \
																		" where llSet.ID = dt.DataID and llSet.ParentKeyID = 2 and llSet.ValInt = 1 " + \
																		" and crp.CatID = llSet.DefID " + \
																		" and crp.RegionName = CONCAT('Attr_',llSet.DefID, '_',llSet.AttrID )) dataa " + \
															" where dataa.ids = 3) is null then  ' ' else  '; ' end, " + \
								" (select  dataa.AttrName " + \
								" from (Select  crp.AttrName, ROW_NUMBER() OVER(order by crp.AttrName) as ids, llSet.*  " + \
											" from LLAttrData llSet ,CatRegionMap crp " + \
											" where llSet.ID = dt.DataID and llSet.ParentKeyID = 2 and llSet.ValInt = 1 " + \
											" and crp.CatID = llSet.DefID " + \
											" and crp.RegionName = CONCAT('Attr_',llSet.DefID, '_',llSet.AttrID )) dataa " + \
								" where dataa.ids = 3), CASE when (select  dataa.AttrName " + \
															" from (Select  crp.AttrName, ROW_NUMBER() OVER(order by crp.AttrName) as ids, llSet.*  " + \
																		" from LLAttrData llSet ,CatRegionMap crp " + \
																		" where llSet.ID = dt.DataID and llSet.ParentKeyID = 2 and llSet.ValInt = 1 " + \
																		" and crp.CatID = llSet.DefID " + \
																		" and crp.RegionName = CONCAT('Attr_',llSet.DefID, '_',llSet.AttrID )) dataa " + \
															" where dataa.ids = 4) is null then  ' ' else  '; ' end, " + \
								" (select  dataa.AttrName " + \
								" from (Select  crp.AttrName, ROW_NUMBER() OVER(order by crp.AttrName) as ids, llSet.*  " + \
											" from LLAttrData llSet ,CatRegionMap crp " + \
											" where llSet.ID = dt.DataID and llSet.ParentKeyID = 2 and llSet.ValInt = 1 " + \
											" and crp.CatID = llSet.DefID " + \
											" and crp.RegionName = CONCAT('Attr_',llSet.DefID, '_',llSet.AttrID )) dataa " + \
								" where dataa.ids = 4),  CASE when (select  dataa.AttrName " + \
															" from (Select  crp.AttrName, ROW_NUMBER() OVER(order by crp.AttrName) as ids, llSet.*  " + \
																		" from LLAttrData llSet ,CatRegionMap crp " + \
																		" where llSet.ID = dt.DataID and llSet.ParentKeyID = 2 and llSet.ValInt = 1 " + \
																		" and crp.CatID = llSet.DefID " + \
																		" and crp.RegionName = CONCAT('Attr_',llSet.DefID, '_',llSet.AttrID )) dataa " + \
															" where dataa.ids = 5) is null then  ' ' else  '; ' end, " + \
								" (select  dataa.AttrName " + \
								" from (Select  crp.AttrName, ROW_NUMBER() OVER(order by crp.AttrName) as ids, llSet.*  " + \
											" from LLAttrData llSet ,CatRegionMap crp " + \
											" where llSet.ID = dt.DataID and llSet.ParentKeyID = 2 and llSet.ValInt = 1 " + \
											" and crp.CatID = llSet.DefID " + \
											" and crp.RegionName = CONCAT('Attr_',llSet.DefID, '_',llSet.AttrID )) dataa " + \
								" where dataa.ids = 5))) as A_%2"
						stmt += Str.Format(queryString, setAttrDBResult.data[1].KeyID, setAttrDBResult.data[1].AttrID)
					else
						
						tmpstmt = .createSelectAttrForSql( dictDataList.( str.format( "%1_%2", categories[ catI ], dispattr ) ), categories[ catI ] )
						stmt += tmpstmt.value
					end
				end
			end
		end
		
		stmt += "from AllDTrreData dt %1 "
		
		//adding LeftJoin blocks 
		catI = 1
		for _set in displAttrs
			
			for dispattr in _set
				
				if ( isdefined( dictDataList.( str.format( "%1_%2", categories[ catI ], dispattr ) ) ) && ( dispattr == dictDataList.( str.format( "%1_%2", categories[ catI ], dispattr ) ).ID ) )
					
					tmpstmt = .createLeftInnerBlock( dictDataList.( str.format( "%1_%2", categories[ catI ], dispattr ) ), categories[ catI ] )
					stmt += tmpstmt.value
				end
			end
			catI+=1
		end
		
		if( isDefined( additionalParameters ) )
			stmt += additionalParameters.join
		end
		
		stmt += " where ( 1 = 1 ) %2"
		
		String startDate, endDate, joinStmt = "", whereStmt = "", whereStmtAdditional = "", valuesStr
		Dynamic key
		list dictRecordsIds, ugRecordsIds
		for key in Assoc.Keys( rData )
			string attrType = rData.(key).Type
			string sCatID = Str.Elements( key, '_' )[1]
			string sAttrID = Str.Elements( key, '_' )[2]
			switch attrType
				
				case 'date' // date +
					
					switch rData.( key ).additionalType
						case "additional"
							
							startDate = rData.(key).( "start" )
							endDate 	= rData.(key).( "end" )
							whereStmtAdditional += Str.Format(" and %1 >= '%2' and %1 <= '%3'", sAttrID, startDate, endDate )
						end
						default
							switch sAttrID
								case "ModifyDate"
									
									joinStmt += Str.Format( " inner join DTree l_%1 on l_%1.DataID = dt.DataID", key )
									
									startDate = rData.(key).("start")
									endDate 	= rData.(key).("end")
									whereStmt += Str.Format(" and l_%1.ModifyDate >= '%2' and l_%1.ModifyDate <= '%3'", key, startDate, endDate )
								end
								case "CreateDate"
									
									joinStmt += Str.Format( " inner join DTree l_%1 on l_%1.DataID = dt.DataID", key )
									
									startDate = rData.(key).("start")
									endDate 	= rData.(key).("end")
									whereStmt += Str.Format(" and l_%1.CreateDate >= '%2' and l_%1.CreateDate <= '%3'", key, startDate, endDate )
								end
								default
									
									joinStmt += Str.Format(" inner join LLAttrData l_%1 on l_%1.ID = dt.DataID and l_%1.DefID = dt.DefID_%2 and l_%1.VerNum = dt.VerNum_%2 and l_%1.DefVerN = dt.DefVerN_%2", key, sCatID )
									
									startDate = rData.(key).("start")
									endDate 	= rData.(key).("end")
									whereStmt += Str.Format(" and l_%1.AttrID = %4 and l_%1.ValDate >= '%2' and l_%1.ValDate <= '%3'", key, startDate, endDate, sAttrID )
								end
							end
						end
					end
				end
				case 'intpopup' //Integer popup +
					
					joinStmt += Str.Format(" inner join LLAttrData l_%1 on l_%1.ID = dt.DataID and l_%1.DefID = dt.DefID_%2 and l_%1.VerNum = dt.VerNum_%2 and l_%1.DefVerN = dt.DefVerN_%2", key, sCatID )
					whereStmt += Str.Format(" and l_%1.AttrID = %3 and l_%1.ValInt = %2", key, rData.(key).values[1], sAttrID )
				end
				case 'ug' //dictionary +
					
					ugRecordsIds = rData.(key).values
					valuesStr = str.join( ugRecordsIds, ', ' )
					joinStmt += Str.Format(" inner join LLAttrData l_%1 on l_%1.ID = dt.DataID and l_%1.DefID = dt.DefID_%2 and l_%1.VerNum = dt.VerNum_%2 and l_%1.DefVerN = dt.DefVerN_%2", key, sCatID )
					whereStmt += Str.Format(" and l_%1.AttrID = %3 and l_%1.ValInt in ( %2 ) ", key, valuesStr, sAttrID )
				end
				case 'dict' //dictionary +
					
					dictRecordsIds = rData.(key).values 
					valuesStr = str.join( dictRecordsIds, ', ' )
					
					joinStmt += Str.Format(" inner join LLAttrData l_%1 on l_%1.ID = dt.DataID and l_%1.DefID = dt.DefID_%2 and l_%1.VerNum = dt.VerNum_%2 and l_%1.DefVerN = dt.DefVerN_%2", key, sCatID )
					whereStmt += Str.Format(" and l_%1.AttrID = %3 and l_%1.ValInt in ( %2 )", key, valuesStr, sAttrID )
				end
				case 'mdict' //multy dictionary +
					
					dictRecordsIds = rData.(key).values
					valuesStr = str.join( dictRecordsIds, ', ' )
					joinStmt += Str.Format(" inner join LLAttrData l_%1 on l_%1.ID = dt.DataID and l_%1.DefID = dt.DefID_%2 and l_%1.VerNum = dt.VerNum_%2 and l_%1.DefVerN = dt.DefVerN_%2 and l_%1.AttrID=%3", key, sCatID, sAttrID )
					joinStmt += Str.Format(" left join KPO_MDicts_Values ddl_%1 on ddl_%1.Value = l_%1.ValInt", key )
					
					if( valuesStr )
						
						whereStmt += Str.Format(" and ddl_%1.RecordID in ( %2 ) ", key, valuesStr )
					end
				end
				case 'text' //text fields
					switch rData.(key).additionalType
						
						case "additional"
							whereStmtAdditional += Str.Format( " and (upper(%1) like( upper( N'%%%2%%%' ) ) )", sAttrID, rData.( key ).values[ 1 ] )
						end
						
						default // +
							joinStmt += Str.Format(" inner join LLAttrData l_%1 on l_%1.ID = dt.DataID and l_%1.DefID = dt.DefID_%2 and l_%1.VerNum = dt.VerNum_%2 and l_%1.DefVerN = dt.DefVerN_%2", key, sCatID )
							
							String template  = " and l_%1.AttrID = %2 and (%3)"
							String mainConditionTemplate = "upper(l_%1.ValStr) like( upper( N'%%%2%%%' ) ) or upper(l_%1.ValLong) like( upper(N'%%%2%%%') ) "
							
							String consolidatedStr = "( "
							String v
							integer iV = 1
							for (iV = 1; iV<=Length(rData.(key).values); iV+=1)
								
								v = rData.(key).values[iV]
								consolidatedStr += Str.Format(mainConditionTemplate, key, v)
								if (iV < Length(rData.(key).values))
									
									consolidatedStr += " or "
								end
							end
							
							consolidatedStr += " ) "
							
							whereStmt += Str.Format(template, key, sAttrID, consolidatedStr)
						end
					end
				end
			end
		end
		
		stmt = Str.Format(stmt, joinStmt, whereStmt)
		stmt += " ) "
		res = assoc{ "ok" : true, "data" : stmt, "where": Str.Format(" where ( 1 = 1 ) %1", whereStmtAdditional ), "errMsg" : "" }
		return res
	end
	
	function Assoc createLeftInnerBlock( assoc r, integer catID )
		
		Assoc res = Assoc{"ok":true, "errMsg":Undefined, "value":""}
		String join 
		if ( r.Type == 600 || r.Type == 601) 
			join = str.format( " left join ( " + \
				"select ID, "+ r.visname +" as A_%2_%1, VerNum, DefVerN, DefID from LLAttrData " + \
					"inner join " +r.DictionaryTableName+ " ON ValInt = Attr_RecordID and AttrID =%1 " + \
				")ll_%2_%1  on ll_%2_%1.ID = dt.DataID and ll_%2_%1.VerNum = dt.VerNum_%2 and ll_%2_%1.DefVerN = dt.DefVerN_%2 and ll_%2_%1.DefID = dt.DefID_%2 ", r.ID, catID )
		elseif( r.Type == 620 || r.Type == 621)
			join = str.format(	" left join LLAttrData ll_%2_%1 on ll_%2_%1.ID = dt.DataID and ll_%2_%1.AttrID = %1 and ll_%2_%1.VerNum = dt.VerNum_%2 and ll_%2_%1.DefVerN = dt.DefVerN_%2 " + \
								"left join KPO_MDicts_DisplayValues V_%2_%1 on ll_%2_%1.ValInt = V_%2_%1.Value", r.ID, catID )
		elseif( r.Type == 614 )
			join = str.format( " left join ( " + \
					"select ll_%2_%1.ID, CONCAT( isNull(k.LastName, ''), ' ', isNull(k.FirstName, ''), ' ( ', isNull( k.Name, ''), ' )') as A_%2_%1, ll_%2_%1.VerNum, ll_%2_%1.DefVerN from LLAttrData ll_%2_%1 " + \
					"inner join KUAF k ON ll_%2_%1.ValInt = k.ID and ll_%2_%1.AttrID = %1 " + \
				")ll_%2_%1 on ll_%2_%1.ID = dt.DataID and ll_%2_%1.VerNum = dt.VerNum_%2 and ll_%2_%1.DefVerN = dt.DefVerN_%2 ", r.ID, catID )
		elseif( r.Type == 615 )
			join = str.format( " left join ( " + \
					"select ll_%2_%1.ID, CONCAT( isNull(k.LastName, ''), ' ', isNull(k.FirstName, ''), ' ( ', isNull( k.Name, ''), ' )') as ValInt, ll_%2_%1.VerNum, ll_%2_%1.DefVerN from LLAttrData ll_%2_%1 " + \
					"inner join KUAF k ON ll_%2_%1.ValInt = k.ID and ll_%2_%1.AttrID = %1 " + \
				")ll_%2_%1 on ll_%2_%1.ID = dt.DataID and ll_%2_%1.VerNum = dt.VerNum_%2 and ll_%2_%1.DefVerN = dt.DefVerN_%2 ", r.ID, catID )
		elseif ( r.Type == -200 ||r.Type == -100 )
			join = ""
		else
			//join = " left join LLAttrData ll_" +Str.ValueToString(r.ID)+ " on ll_" +Str.ValueToString(r.ID)+ ".ID = dt.DataID and ll_" +Str.ValueToString(r.ID)+ ".AttrID = " +Str.ValueToString(r.ID)+ "  and ll_" +Str.ValueToString(r.ID)+ ".VerNum = dt.VerNum "
			join = str.format( " left join LLAttrData ll_%2_%1 on ll_%2_%1.ID = dt.DataID and ll_%2_%1.AttrID = %1 and ll_%2_%1.VerNum = dt.VerNum_%2 and ll_%2_%1.DefVerN = dt.DefVerN_%2 ", r.ID, catID )
		end
		
		res.value = join
		return res
	end
	
	function Assoc createSelectAttrForSql( assoc r, integer catID )
		
		Assoc res = Assoc{"ok":true, "errMsg":Undefined, "value":""}
		String select
		
		switch r.Type
			
			case 600, 601, 614
				select = str.format( ",ll_%2_%1.A_%2_%1 ", r.ID, catID )
			end
			case 12, 642, 5, 640, 2, 641, 615, 14, 10890 //ValInt
				select = str.format( ",ll_%2_%1.ValInt as A_%2_%1 ", r.ID, catID )
			end
			case 620, 621 //mDict 
				select = str.format( ",JSON_VALUE(V_%2_%1.DisplayValue, '$[0]') + case when JSON_VALUE(V_%2_%1.DisplayValue, '$[1]') is null then ' ' else ', ' end + ISNULL(JSON_VALUE(V_%2_%1.DisplayValue, '$[1]'), '') + case when JSON_VALUE(V_%2_%1.DisplayValue, '$[2]') is null then ' ' else ', ' end + ISNULL(JSON_VALUE(V_%2_%1.DisplayValue, '$[2]'), '') as A_%2_%1 ", r.ID, catID )
			end
			case 610, 616, 650, 690, 10887, 691, 10131, 10, 631, 660, -18, 632, -1, 10888 //ValStr
				select = str.format( ",ll_%2_%1.ValStr as A_%2_%1 ", r.ID, catID )
			end
			case 630, 10058, -7 //ValDate
				select = str.format( ",ll_%2_%1.ValDate as A_%2_%1 ", r.ID, catID )
			end
			case 651, 680, 11 //ValLong
				select = str.format( ",ll_%2_%1.ValLong as A_%2_%1 ", r.ID, catID )
			end
			case 670 //boolean
				select = str.format( ",case when ll_%2_%1.ValInt = 0 then 'false' else 'true' end as A_%2_%1 ", r.ID, catID )
			end
			case -200, -100 //modifed and created dates
				
			end
		end
		
		res.value = select
		return res
	end
end