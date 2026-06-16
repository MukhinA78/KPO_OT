package KPOFIN::Utils

public object TrackerUtils inherits KPOFIN::KpofinRoot
	
	function assoc getTrackerData(
		Object prgCtx,
		string fiValue,
		string	nameValue,
		string	wfStatus,
		List	fyValue,
		integer	fdValue,
		integer iuValue,
		integer auValue,
		integer	pageIndex,
		integer pageSize,
		boolean allData
		)
		
		assoc queries = .getTrackerQueries(
			prgCtx,
			fiValue,
			nameValue,
			wfStatus,
			fyValue,
			fdValue,
			iuValue,
			auValue,
			pageIndex,
			pageSize,
			allData
		)
		
		assoc res = $SSCOMMON.Utils.execSQL(prgCtx, this, queries.countRowsQuery, false) 
		integer total = 0
		if(res.ok && length(res.data) > 0)
			total =  res.data[1][1]
		elseif(!res.ok)
			return assoc{"ok" : false, "errMsg": res.errMsg}
		end
		
		res = $SSCOMMON.Utils.execSQL(prgCtx, this, queries.dataQuery, false)
		
		if(!res.ok)
			return assoc{"ok" : false, "errMsg": res.errMsg}
		end
		
		return assoc{"ok" : true, "data": res.data, "itemsCount" : total}
	end
	
	function assoc getTrackerQueries(
		Object prgCtx,
		string fiValue,
		string	nameValue,
		string	wfStatus,
		List	fyValue,
		integer	fdValue,
		integer iuValue,
		integer auValue,
		integer	pageIndex,
		integer pageSize,
		boolean allData
		)
		
		assoc	cs = $KPOFIN.Utils.getSettings(prgCtx)
		dynamic	ts = $KPOFIN.Utils.getFCOrigDocTrackSettings(prgCtx)
		if(!isNotError(cs) || !isNotError(ts))
			
			return assoc{"ok" : false, "errMsg": "Incorrect settings"}
		end
		
		integer	accountantsRoot	= cs.invParentID,
				treasureRoot	= cs.invTreasureParentID,
				archiveRoot		= cs.invArchiveParentID,
				invClass		= cs.FinanceCompoundInvoicesClassificationID,
				invCat			= cs.FinanceInvoicesCategoryID,
				fiAttrID		= cs.FIAttributeID,
				fyAttributeID	= cs.PostingYearAttributeID,
				fdAttrID		= cs.DepartmentCodeAttributeID
		
		list fyValueIds
		dynamic v
		String fyValueIdsStr
		for v in fyValue
			fyValueIds = List.SetAdd(fyValueIds, v.value)
		end
		fyValueIdsStr = str.format("(%1)", str.join(fyValueIds, ', '))
		
		string	sqlStrForCnt = ";with maxVersCatODT as (" + \
		"select	ll.ID, " +
		"	ll.DefID, " +
		"	ll.VerNum, " +
		"	ll.DefVerN from KPO_FIN_DTreeCore da " +
		"	inner join DTree dt on da.ParentID = dt.DataID " +
		"	inner join LLAttrData ll on dt.DataID = ll.ID and ll.DefID = %(10) and ll.VerNum = dt.VersionNum and ll.KeyID = 1 " + \
		") " + \
		"select count(distinct dt.DataID) " + \
		"from DTree dt " + \
		" inner join DTreeAncestors a on dt.DataID = a.DataID " + \
		" inner join LLClassify cl on cl.ID = dt.DataID and cl.CID = %4 and cl.Status = N'accepted' " + \
		
		" inner join KPO_FIN_DTreeCore dtFi on dtFi.ParentID = dt.DataID "
		
		if((isDefined(fiValue) && fiValue != "") \
			|| (isDefined(fyValue) && length(fyValue)>0) \
			|| (isDefined(fdValue) and fdValue != 0))
			
			sqlStrForCnt += " left join KPO_FIN_LLAttrData llFi on llFi.DataID = dtFi.DataID "
		end
		
		if((isDefined(iuValue) and iuValue != 0) \
			|| (isDefined(wfStatus) and wfStatus != "") \
			|| (isDefined(auValue) and auValue != 0))
			
			sqlStrForCnt += " left join DTree dtP on dtP.DataID = a.AncestorID " + \
			" left join (select distinct  DataID from DTreeAncestors where AncestorID IN %(19)) aa on aa.DataID = dt.DataID" + \
			
			" left join maxVersCatODT on maxVersCatODT.ID = dt.DataID and maxVersCatODT.DefID = %(10) " + \
			" left join LLAttrData llTrA on llTrA.ID = maxVersCatODT.ID and llTrA.DefID = maxVersCatODT.DefID and llTrA.VerNum = maxVersCatODT.VerNum and llTrA.DefVerN = maxVersCatODT.DefVerN and llTrA.AttrID = %(11) " + \
			" left join LLAttrData llTrI on llTrI.ID = maxVersCatODT.ID and llTrI.DefID = maxVersCatODT.DefID and llTrI.VerNum = maxVersCatODT.VerNum and llTrI.DefVerN = maxVersCatODT.DefVerN and llTrI.AttrID = %(12) " + \
			" left join LLAttrData llAU on llAU.ID = maxVersCatODT.ID and llAU.DefID = maxVersCatODT.DefID and llAU.VerNum = maxVersCatODT.VerNum and llAU.DefVerN = maxVersCatODT.DefVerN and llAU.AttrID = %(21) "
			
			sqlStrForCnt += " left join KUAF k1 on k1.ID = llAU.ValInt " + \
			
			" left join KPO_InitiateWF_Data i on i.NodeID = dt.DataID " + \
			" left join KUAF k on k.ID = i.UserID " + \
			
			" left join WWork ww on ww.Work_WorkID = i.WorkID " + \
			" left join WSubWorkTask sw on sw.SubWorkTask_WorkID = i.WorkID and sw.SubWorkTask_DateReady is not null and sw.SubWorkTask_Status != -1 " + \
			" left join WFAttrData wfa on wfa.WF_ID=i.WorkID and wfa.WF_AttrID = %(15) "
		end
		sqlStrForCnt += " where dt.Deleted = 0 and dt.SubType = 136 and a.AncestorID in (%1, %2, %3) " 
		String top = ""//(allData) ? "" : "top 20000"
		string	sqlStr = ";with maxVersCatODT as (" + \
			"select	ll.ID, " +
			"	ll.DefID, " +
			"	ll.VerNum, " +
			"	ll.DefVerN from   KPO_FIN_DTreeCore da " +
			"	inner join DTree dt on da.ParentID = dt.DataID " +
			"	inner join LLAttrData ll on dt.DataID = ll.ID and ll.DefID = %(10) and ll.VerNum = dt.VersionNum and ll.KeyID = 1 " + \
			"), " + \
			"allRecs as (" + \
			"select distinct row_number() over(order by dt.DataID desc) as RowNumber, " + top + 
			" dt.DataID, " +
			" dt.Name, " +
			" dtP.Name [Location], " +
			
			str.format(" llFi.Attr_%1_3_PostingYear PostingYearID, ", invCat) +
			str.format(" llFi.Attr_%1_3_PostingYear_DisplayValue PostingYear, ", invCat) +
			str.format(" llFi.Attr_%1_8_DepartmentCode DepCodeID, ", invCat) +
			str.format(" llFi.Attr_%1_8_DepartmentCode_DisplayValue DepCode, ", invCat) +
			str.format(" llFi.Attr_%1_4_FI FI, ", invCat) +
			
			" k.ID as InitiatorID, " + \
			" isnull(k.FirstName,'') + ' ' + isnull(k.LastName,'') Initiator, " + \
			" convert(varchar(25), llTrA.ValDate, 120) as ArchiveAccepted,  convert(varchar(25), llTrI.ValDate, 120) as Initiated, " + \
			" ww.Work_WorkID as WFID, " + \
			" wfa.WF_ValLong as Documents, " + \
			" case " + \
			"	when ww.Work_Status = -1 then 'Completed' " + \
			"	when ww.Work_Status = -2 then 'Stoped' " + \
			"	when ww.Work_Status = -3 then 'Archived' " + \
			"	when ww.Work_Status is null then NULL " + \
			"	else 'In process' " + \
			" end WFStatus, " + \
			" CASE WHEN isnull(aa.DataID, 0) = 0  " + \
			"		THEN 1 " + \
			" 		ELSE 0 " + \
			" END allowedRun, " + \
			" sw.SubWorkTask_Title StepName, " + \
			" isnull(k1.FirstName,'') + ' ' + isnull(k1.LastName,'') Archivist " + \
			"from DTree dt " + \
			" inner join DTreeAncestors a on dt.DataID = a.DataID " + \
			" inner join LLClassify cl on cl.ID = dt.DataID and cl.CID = %4 and cl.Status = N'accepted' " + \
			
			" inner join KPO_FIN_DTreeCore dtFi on dtFi.ParentID = dt.DataID " + \
			" left join KPO_FIN_LLAttrData llFi on llFi.DataID = dtFi.DataID " + \
			
			" left join DTree dtP on dtP.DataID = a.AncestorID " + \
			" left join (select distinct  DataID from DTreeAncestors where AncestorID IN %(19)) aa on aa.DataID = dt.DataID" + \
			
			" left join maxVersCatODT on maxVersCatODT.ID = dt.DataID and maxVersCatODT.DefID = %(10) " + \
			" left join LLAttrData llTrA on llTrA.ID = maxVersCatODT.ID and llTrA.DefID = maxVersCatODT.DefID and llTrA.VerNum = maxVersCatODT.VerNum and llTrA.DefVerN = maxVersCatODT.DefVerN and llTrA.AttrID = %(11) " + \
			" left join LLAttrData llTrI on llTrI.ID = maxVersCatODT.ID and llTrI.DefID = maxVersCatODT.DefID and llTrI.VerNum = maxVersCatODT.VerNum and llTrI.DefVerN = maxVersCatODT.DefVerN and llTrI.AttrID = %(12) " + \
			" left join LLAttrData llAU on llAU.ID = maxVersCatODT.ID and llAU.DefID = maxVersCatODT.DefID and llAU.VerNum = maxVersCatODT.VerNum and llAU.DefVerN = maxVersCatODT.DefVerN and llAU.AttrID = %(21) " + \
			
			" left join KUAF k1 on k1.ID = llAU.ValInt " + \
			
			" left join KPO_InitiateWF_Data i on i.NodeID = dt.DataID " + \
			" left join KUAF k on k.ID = i.UserID " + \
			" left join WWork ww on ww.Work_WorkID = i.WorkID " + \
			" left join WSubWorkTask sw on sw.SubWorkTask_WorkID = i.WorkID and sw.SubWorkTask_DateReady is not null and sw.SubWorkTask_Status != -1 " + \
			" left join WFAttrData wfa on wfa.WF_ID=i.WorkID and wfa.WF_AttrID = %(15) " + \
			
			" where dt.Deleted = 0 and dt.SubType = 136 and a.AncestorID in (%1, %2, %3) "
			
		if(isDefined(fiValue) && fiValue != "")
			
			sqlStr += str.format(" and llFi.Attr_%1_4_FI ", invCat) + " = N'%8'"
			sqlStrForCnt += str.format(" and llFi.Attr_%1_4_FI ", invCat) + " = N'%8'"
		end
		
		if(isDefined(fyValue) && length(fyValue)>0)
			
			sqlStr += str.format(" and llFi.Attr_%1_3_PostingYear ", invCat) + " in %9 "
			sqlStrForCnt += str.format(" and llFi.Attr_%1_3_PostingYear ", invCat) + " in %9 "
		end
		
		if(isDefined(fdValue) and fdValue != 0)
			
			sqlStr += str.format(" and llFi.Attr_%1_8_DepartmentCode ", invCat) + " = %(17) "
			sqlStrForCnt += str.format(" and llFi.Attr_%1_8_DepartmentCode ", invCat) + " = %(17) "
		end
		
		if(isDefined(nameValue) and nameValue != "")
			
			sqlStr += " and UPPER(dt.Name) like UPPER(N'%(14)')"
			sqlStrForCnt += " and UPPER(dt.Name) like UPPER(N'%(14)')"
		end
		
		if(isDefined(auValue) and auValue != 0)
			sqlStr += " and llAU.ValInt = %(20)"
			sqlStrForCnt += " and llAU.ValInt = %(20)"
		end
		
		if(isDefined(iuValue) and iuValue != 0)
			
			sqlStr += " and i.UserID = %(18)"
			sqlStrForCnt += " and i.UserID = %(18)"
		end
		
		if(isDefined(wfStatus) and wfStatus != "")
			switch wfStatus
				case "EMPTY"
					sqlStr += " and ww.Work_Status is null "
					sqlStrForCnt += " and ww.Work_Status is null "
				end
				case "COMPLETED"
					sqlStr += " and ww.Work_Status = -1 "
					sqlStrForCnt += " and ww.Work_Status = -1 "
				end
				case "STOPPED"
					sqlStr += " and ww.Work_Status = -2 "
					sqlStrForCnt += " and ww.Work_Status = -2 "
				end
				case "ARCHIVED"
					sqlStr += " and ww.Work_Status = -3 "
					sqlStrForCnt += " and ww.Work_Status = -3 "
				end
				case "IN PROCESS"
					sqlStr += " and ww.Work_Status not in (-3, -2, -1) "
					sqlStrForCnt += " and ww.Work_Status not in (-3, -2, -1) "
				end
			end
		end

		sqlStr += " ) /*, allRecs2 as ( " + \
		"select row_number() over(order by DataID desc) as RowNumber, * from allRecs " + \
		")*/ " + \
		"select * from allRecs "
		
		sqlStr = str.format(sqlStr,
			accountantsRoot,			// 1
			treasureRoot,				// 2
			archiveRoot,				// 3
			invClass,					// 4
			invCat,						// 5
			fiAttrID,					// 6
			fyAttributeID,				// 7
			fiValue,					// 8
			fyValueIdsStr,				// 9
			ts.CategoryODT,				// 10
			ts.AttrODTArchiveAccepted,	// 11
			ts.AttrODTInitiated,		// 12
			ts.AttrODTDocType,			// 13
			"%" + nameValue + "%",		// 14
			ts.WFDocumentsAttributeID,	// 15
			fdAttrID,					// 16
			fdValue,					// 17
			iuValue,					// 18
			Str.SQLString({cs.invAccountantsParentID, cs.invDepartmentsParentID, cs.invRegistratorsParentID, cs.invGeneralAccountantsParentID}), // 19
			auValue,					// 20
			ts.AttrODTArchivist			// 21
		)
		
		sqlStrForCnt = str.format(sqlStrForCnt,
			accountantsRoot,			// 1
			treasureRoot,				// 2
			archiveRoot,				// 3
			invClass,					// 4
			invCat,						// 5
			fiAttrID,					// 6
			fyAttributeID,				// 7
			fiValue,					// 8
			fyValueIdsStr,				// 9
			ts.CategoryODT,				// 10
			ts.AttrODTArchiveAccepted,	// 11
			ts.AttrODTInitiated,		// 12
			ts.AttrODTDocType,			// 13
			"%" + nameValue + "%",		// 14
			ts.WFDocumentsAttributeID,	// 15
			fdAttrID,					// 16
			fdValue,					// 17
			iuValue,					// 18
			Str.SQLString({cs.invAccountantsParentID, cs.invDepartmentsParentID, cs.invRegistratorsParentID, cs.invGeneralAccountantsParentID}), // 19
			auValue,					// 20
			ts.AttrODTArchivist			// 21
		)
		if(!allData)
			integer start = (pageIndex == 1) ? 1 : pageIndex * pageSize - pageSize + 1
			integer stop = pageIndex * pageSize
			//stop = start + stop - 1
			sqlStr += str.format(" where RowNumber BETWEEN %1 and %2/* and FI is not null and PostingYear is not null*/", start, stop)
		end
		
		sqlStr += " order by PostingYear desc"
		
		return assoc{"countRowsQuery": sqlStrForCnt, "dataQuery": sqlStr}
	end
	
	function assoc getTrackerQueries_old(
		Object		prgCtx,
		string		fiValue,
		string		nameValue,
		string		wfStatus,
		List		fyValue,
		integer		fdValue,
		integer		iuValue,
		integer		auValue,
		integer		pageIndex,
		integer		pageSize,
		boolean		allData
			)
			
		assoc	cs = $KPOFIN.Utils.getSettings(prgCtx)
		dynamic	ts = $KPOFIN.Utils.getFCOrigDocTrackSettings(prgCtx)
		if(!isNotError(cs) || !isNotError(ts))
				
			return assoc{"ok" : false, "errMsg": "Incorrect settings"}
		end
			
		integer	accountantsRoot	= cs.invParentID,
			treasureRoot	= cs.invTreasureParentID,
			archiveRoot		= cs.invArchiveParentID,
			invClass		= cs.FinanceCompoundInvoicesClassificationID,
			invCat			= cs.FinanceInvoicesCategoryID,
			fiAttrID		= cs.FIAttributeID,
			fyAttributeID	= cs.PostingYearAttributeID,
			fdAttrID		= cs.DepartmentCodeAttributeID
			
		list fyValueIds
		dynamic v
		String fyValueIdsStr
		for v in fyValue
			fyValueIds = List.SetAdd(fyValueIds, v.value)
		end
		fyValueIdsStr = str.format("(%1)", str.join(fyValueIds, ', '))
			
		string	sqlStrForCnt = ";with maxVersCatFI as (" + \
			"select ID, DefID, VerNum, DefVerN from LLAttrData inner join DTree dt on dt.DataID = ID where DefID = %5 and VerNum = dt.VersionNum " + \
			"), " + \
			"maxVersCatODT as (" + \
			"select ID, DefID, VerNum, DefVerN from LLAttrData inner join DTree dt on dt.DataID = ID where DefID = %(10) and VerNum = dt.VersionNum " + \
			") " + \
			"select count(dt.DataID) " + \
			"from DTree dt " + \
			" inner join DTreeAncestors a on dt.DataID = a.DataID " + \
			" inner join LLClassify cl on cl.ID = dt.DataID and cl.CID = %4 and cl.Status = N'accepted' " + \
			" inner join maxVersCatFI on maxVersCatFI.ID = dt.DataID and maxVersCatFI.DefID = %5 " + \
			" inner join LLAttrData llFi on llFi.ID = maxVersCatFI.ID and llFi.DefID = maxVersCatFI.DefID and llFi.VerNum = maxVersCatFI.VerNum and llFi.DefVerN = maxVersCatFI.DefVerN and llFi.AttrID = %6 " + \
			" left join maxVersCatODT on maxVersCatODT.ID = dt.DataID and maxVersCatODT.DefID = %(10) " + \
			" left join LLAttrData llFy on llFy.ID = maxVersCatFI.ID and llFy.DefID = maxVersCatFI.DefID and llFy.VerNum = maxVersCatFI.VerNum and llFy.DefVerN = maxVersCatFI.DefVerN and llFy.AttrID = %7 " + \
			" left join LLAttrData llFd on llFd.ID = maxVersCatFI.ID and llFd.DefID = maxVersCatFI.DefID and llFd.VerNum = maxVersCatFI.VerNum and llFd.DefVerN = maxVersCatFI.DefVerN and llFd.AttrID = %(16) " + \
			" left join LLAttrData llAU on llAU.ID = maxVersCatODT.ID and llAU.DefID = maxVersCatODT.DefID and llAU.VerNum = maxVersCatODT.VerNum and llAU.DefVerN = maxVersCatODT.DefVerN and llAU.AttrID = %(21) " + \
			" left join KPO_InitiateWF_Data i on i.NodeID = dt.DataID " + \
			" left join WWork ww on ww.Work_WorkID = i.WorkID " + \
							
		" where dt.Deleted = 0 and dt.SubType = 136 and a.AncestorID in (%1, %2, %3)  and llFi.ValStr is not null and llFy.ValInt is not null " 
		String top = (allData) ? "" : "top 20000"
		string	sqlStr = ";with maxVersCatFI as (" + \
			"select ID, DefID, max(VerNum) VerNum, min(DefVerN) DefVerN from LLAttrData where DefID = %5 group by ID, DefID " + \
			"), " + \
			"maxVersCatODT as (" + \
			"select ID, DefID, max(VerNum) VerNum, min(DefVerN) DefVerN from LLAttrData where DefID = %(10) group by ID, DefID " + \
			"), " + \
			"allRecs as (" + \
			"select distinct " + top + " dt.DataID, dt.Name, dtP.Name [Location], llFy.ValInt PostingYearID, y.Attr_Year PostingYear, llFd.ValInt DepCodeID, d.Attr_Code DepCode, llFi.ValStr FI, " +
			"k.ID as InitiatorID, " + \
			"isnull(k.FirstName,'') + ' ' + isnull(k.LastName,'') Initiator, " + \
			" convert(varchar(25), llTrA.ValDate, 120) as ArchiveAccepted,  convert(varchar(25), llTrI.ValDate, 120) as Initiated, " + \
			"ww.Work_WorkID as WFID, " + \
			" wfa.WF_ValLong as Documents, " + \
			" case " + \
			"	when ww.Work_Status = -1 then 'Completed' " + \
			"	when ww.Work_Status = -2 then 'Stoped' " + \
			"	when ww.Work_Status = -3 then 'Archived' " + \
			"	when ww.Work_Status is null then NULL " + \
			"	else 'In process' " + \
			" end WFStatus, " + \
			" CASE WHEN isnull(aa.DataID, 0) = 0  " + \
			"		THEN 1 " + \
			" 		ELSE 0 " + \
			" END allowedRun, " + \
			" sw.SubWorkTask_Title StepName, " + \
			" isnull(k1.FirstName,'') + ' ' + isnull(k1.LastName,'') Archivist " + \
			"from DTree dt " + \
			" inner join DTreeAncestors a on dt.DataID = a.DataID " + \
			" inner join LLClassify cl on cl.ID = dt.DataID and cl.CID = %4 and cl.Status = N'accepted' " + \
			" inner join maxVersCatFI on maxVersCatFI.ID = dt.DataID and maxVersCatFI.DefID = %5 " + \
			" inner join LLAttrData llFi on llFi.ID = maxVersCatFI.ID and llFi.DefID = maxVersCatFI.DefID and llFi.VerNum = maxVersCatFI.VerNum and llFi.DefVerN = maxVersCatFI.DefVerN and llFi.AttrID = %6 " + \
			" left join maxVersCatODT on maxVersCatODT.ID = dt.DataID and maxVersCatODT.DefID = %(10) " + \
			" left join LLAttrData llFy on llFy.ID = maxVersCatFI.ID and llFy.DefID = maxVersCatFI.DefID and llFy.VerNum = maxVersCatFI.VerNum and llFy.DefVerN = maxVersCatFI.DefVerN and llFy.AttrID = %7 " + \
			" left join KPO_FIN_InvoiceYears y on y.Attr_RecordID = llFy.ValInt " + \
			" left join LLAttrData llFd on llFd.ID = maxVersCatFI.ID and llFd.DefID = maxVersCatFI.DefID and llFd.VerNum = maxVersCatFI.VerNum and llFd.DefVerN = maxVersCatFI.DefVerN and llFd.AttrID = %(16) " + \
			" left join KPO_FIN_InvoiceDepartments d on d.Attr_RecordID = llFd.ValInt " + \
			" left join LLAttrData llTrA on llTrA.ID = maxVersCatODT.ID and llTrA.DefID = maxVersCatODT.DefID and llTrA.VerNum = maxVersCatODT.VerNum and llTrA.DefVerN = maxVersCatODT.DefVerN and llTrA.AttrID = %(11) " + \
			" left join LLAttrData llTrI on llTrI.ID = maxVersCatODT.ID and llTrI.DefID = maxVersCatODT.DefID and llTrI.VerNum = maxVersCatODT.VerNum and llTrI.DefVerN = maxVersCatODT.DefVerN and llTrI.AttrID = %(12) " + \
			" left join LLAttrData llAU on llAU.ID = maxVersCatODT.ID and llAU.DefID = maxVersCatODT.DefID and llAU.VerNum = maxVersCatODT.VerNum and llAU.DefVerN = maxVersCatODT.DefVerN and llAU.AttrID = %(21) " + \
			" left join KUAF k1 on k1.ID = llAU.ValInt " + \
			" left join (select distinct  DataID from DTreeAncestors where AncestorID IN %(19)) aa on aa.DataID = dt.DataID" + \
			" left join DTree dtP on dtP.DataID = a.AncestorID " + \
			" left join KPO_InitiateWF_Data i on i.NodeID = dt.DataID " + \
			" left join KUAF k on k.ID = i.UserID " + \
			" left join WWork ww on ww.Work_WorkID = i.WorkID " + \
			" left join WSubWorkTask sw on sw.SubWorkTask_WorkID = i.WorkID and sw.SubWorkTask_DateReady is not null and sw.SubWorkTask_Status != -1 " + \
			" left join WFAttrData wfa on wfa.WF_ID=i.WorkID and wfa.WF_AttrID = %(15) " + \
				
		" where dt.Deleted = 0 and dt.SubType = 136 and a.AncestorID in (%1, %2, %3) "
				
		if(isDefined(fiValue) && fiValue != "")
			sqlStr += " and llFi.ValStr = N'%8'"
			sqlStrForCnt += " and llFi.ValStr = N'%8'"
		end
		if(isDefined(fyValue) && length(fyValue)>0)
			sqlStr += " and llFy.ValInt in %9"
			sqlStrForCnt += " and llFy.ValInt in %9"
		end
		if(isDefined(fdValue) and fdValue != 0)
			sqlStr += " and llFd.ValInt = %(17)"
			sqlStrForCnt += " and llFd.ValInt = %(17)"
		end
		if(isDefined(nameValue) and nameValue != "")
			sqlStr += " and UPPER(dt.Name) like UPPER(N'%(14)')"
			sqlStrForCnt += " and UPPER(dt.Name) like UPPER(N'%(14)')"
		end
		if(isDefined(iuValue) and iuValue != 0)
			sqlStr += " and i.UserID = %(18)"
			sqlStrForCnt += " and i.UserID = %(18)"
		end
		if(isDefined(auValue) and auValue != 0)
			sqlStr += " and llAU.ValInt = %(20)"
			sqlStrForCnt += " and llAU.ValInt = %(20)"
		end
			
				
		if(isDefined(wfStatus) and wfStatus != "")	
			switch wfStatus
				case "EMPTY"
					sqlStr += " and ww.Work_Status is null "
					sqlStrForCnt += " and ww.Work_Status is null "
				end
				case "COMPLETED"
					sqlStr += " and ww.Work_Status = -1 "
					sqlStrForCnt += " and ww.Work_Status = -1 "
				end
				case "STOPPED"
					sqlStr += " and ww.Work_Status = -2 "
					sqlStrForCnt += " and ww.Work_Status = -2 "
				end
				case "ARCHIVED"
					sqlStr += " and ww.Work_Status = -3 "
					sqlStrForCnt += " and ww.Work_Status = -3 "
				end
				case "IN PROCESS"
					sqlStr += " and ww.Work_Status not in (-3, -2, -1) "
					sqlStrForCnt += " and ww.Work_Status not in (-3, -2, -1) "
				end
			end
		end
	
		sqlStr += ") , allRecs2 as (" + \
			"select row_number() over(order by DataID desc) as RowNumber, * from allRecs " + \
			") " + \
			"select * from allRecs2 "
			
		sqlStr = str.format(sqlStr,
					accountantsRoot,			// 1
					treasureRoot,				// 2
					archiveRoot,				// 3
					invClass,					// 4
					invCat,						// 5
					fiAttrID,					// 6
					fyAttributeID,				// 7
					fiValue,					// 8
					fyValueIdsStr,				// 9
					ts.CategoryODT,				// 10
					ts.AttrODTArchiveAccepted,	// 11
					ts.AttrODTInitiated,		// 12
					ts.AttrODTDocType,			// 13
					"%" + nameValue + "%",		// 14
					ts.WFDocumentsAttributeID,	// 15
					fdAttrID,					// 16
					fdValue,					// 17
					iuValue,					// 18
					Str.SQLString({cs.invAccountantsParentID, cs.invDepartmentsParentID, cs.invRegistratorsParentID, cs.invGeneralAccountantsParentID}), // 19
					auValue,					// 20
					ts.AttrODTArchivist			// 21
			)
			
		sqlStrForCnt = str.format(sqlStrForCnt,
						accountantsRoot,			// 1
						treasureRoot,				// 2
						archiveRoot,				// 3
						invClass,					// 4
						invCat,						// 5
						fiAttrID,					// 6
						fyAttributeID,				// 7
						fiValue,					// 8
						fyValueIdsStr,					// 9
						ts.CategoryODT,				// 10
						ts.AttrODTArchiveAccepted,	// 11
						ts.AttrODTInitiated,		// 12
						ts.AttrODTDocType,			// 13
						"%" + nameValue + "%",		// 14
						ts.WFDocumentsAttributeID,	// 15
						fdAttrID,					// 16
						fdValue,					// 17
						iuValue,					// 18
						Str.SQLString({cs.invAccountantsParentID, cs.invDepartmentsParentID, cs.invRegistratorsParentID, cs.invGeneralAccountantsParentID}), // 19
						auValue,					// 20
						ts.AttrODTArchivist			// 21
			)
		if(!allData)
			integer start = (pageIndex == 1) ? 1 : pageIndex * pageSize - pageSize + 1
			integer stop = pageIndex * pageSize
			stop = start + stop - 1
			sqlStr += str.format(" where RowNumber BETWEEN %1 and %2 and FI is not NULL and PostingYear is not null", start, stop)
		end
			
		sqlStr += " order by PostingYear desc"
			
		return assoc{"countRowsQuery": sqlStrForCnt, "dataQuery": sqlStr}
	end
end
