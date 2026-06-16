package KPOFIN::NodeCallbacks::ContentAudit

public Object ContentAudit inherits KPOFIN::NodeCallbacks::MoveInvoice::MoveInvoiceCheck
	
	override	Boolean	fEnabled = true
	override	List	fSubTypes = { 144 }
	
	override function Assoc CBCreate(Object dapiCtx, DAPINODE node, Assoc createInfo, Dynamic context)
		
		object prgCtx = dapiCtx.fPrgCtx
		
		dynamic	settings = $KPOFIN.Utils.getSettings(prgCtx)
		boolean	go = .availabilityForNodeByCompaundCheck(prgCtx, node, settings)
		
		if (!go)
			return Assoc{"ok":true, "ReallyDelete":true, "ErrMsg":"", "ApiError":"", "status":DAPI.OK}
		end
		
		String sqlStrTmpl = "insert into KPO_FIN_ContentAudit " + \
			"(DataID, ParentID, NodeName, EventTypeStr, EventTypeCode, UserID, UserFullName) values (%1, %2, N'%3', N'%4', %5, %6, '%7')"
		String sqlStr = str.format(sqlStrTmpl, node.pID, node.pParentID, node.pName, "create", 1, prgCtx.fUSession.fUserID, prgCtx.fUSession.fUserName)
		$SSCOMMON.Utils.execSQL(prgCtx, this, sqlStr, false)
		
		return Assoc{"ok":true, "ErrMsg":"", "ApiError":""}
	end
	
	override function Assoc CBDeletePre(
		DAPINODE		node,
		Dynamic			deleteInfo		= UNDEFINED,
		Dynamic			context			= UNDEFINED)
		
		object prgCtx = deleteInfo.dapiCtx.fPrgCtx
		
		dynamic	settings = $KPOFIN.Utils.getSettings(prgCtx)
		boolean	go = .availabilityForNodeByCompaundCheck(prgCtx, node, settings)
		
		if (!go)
			return Assoc{"ok":true, "ReallyDelete":true, "ErrMsg":"", "ApiError":"", "status":DAPI.OK}
		end
		
		String sqlStrTmpl = "insert into KPO_FIN_ContentAudit " + \
			"(DataID, ParentID, NodeName, EventTypeStr, EventTypeCode, UserID, UserFullName) values (%1, %2, N'%3', N'%4', %5, %6, '%7')"
		String sqlStr = str.format(sqlStrTmpl, node.pID, node.pParentID, node.pName, "delete", 2, prgCtx.fUSession.fUserID, prgCtx.fUSession.fUserName)
		$SSCOMMON.Utils.execSQL(prgCtx, this, sqlStr, false)
		
		return Assoc{"ok":true, "ReallyDelete":true, "ErrMsg":"", "ApiError":"", "status":DAPI.OK}
	end
	
	override function Assoc CBCopy(Object dapiCtx, RecArray nodeVals, Integer options, Dynamic context)
		
		object prgCtx = dapiCtx.fPrgCtx
		
		Record nodeRec, rec
		for rec in nodeVals
			
			if (rec.SubType == 144)
				
				nodeRec = rec
			end
		end
		
		if !(isDefined(nodeRec) && isDefined(nodeRec.ParentID))
			
			return Assoc{"ok":true, "ErrMsg":"", "ApiError":"", "status":DAPI.OK}
		end
		
		DAPINODE dstParent = DAPI.GetNodeByID(prgCtx.DapiSess(), DAPI.BY_DATAID, nodeRec.ParentID)
		if (isError(dstParent))
			
			return Assoc{"ok":true, "ErrMsg":"", "ApiError":"", "status":DAPI.OK}
		end
		dynamic	settings = $KPOFIN.Utils.getSettings(prgCtx)
		boolean	go = .availabilityForNodeByCompaundCheckByParent(prgCtx, dstParent, settings)
		
		if (!go)
			return Assoc{"ok":true, "ErrMsg":"", "ApiError":"", "status":DAPI.OK}
		end
		
		String sqlStrTmpl = "insert into KPO_FIN_ContentAudit " + \
			"(DataID, ParentID, NodeName, EventTypeStr, EventTypeCode, UserID, UserFullName) values (%1, %2, N'%3', N'%4', %5, %6, '%7')"
		String sqlStr = str.format(sqlStrTmpl, nodeRec.DataID, nodeRec.ParentID, nodeRec.Name, "copied here", 3, prgCtx.fUSession.fUserID, prgCtx.fUSession.fUserName)
		$SSCOMMON.Utils.execSQL(prgCtx, this, sqlStr, false)
		
		return Assoc{"ok":true, "ErrMsg":"", "ApiError":"", "status":DAPI.OK}
	end
	
	override function Assoc CBMove(Object dapiCtx, RecArray nodeVals, Integer options, Dynamic context)
		
		/*
		object prgCtx = dapiCtx.fPrgCtx
		
		Record nodeParentRec, nodeRec, rec
		for rec in nodeVals
			
			if (rec.SubTYpe == 136)
				
				nodeParentRec = rec
			else
				
				nodeRec = rec
			end
		end
		if (isDefined(nodeParentRec) && isDefined(nodeRec))
			
			DAPINODE parentNode = DAPI.GetNodeByID(prgCtx.DapiSess(), DAPI.BY_DATAID, nodeParentRec.DataID)
			if (isError(parentNode))
				
				return Assoc{"ok":true, "ErrMsg":"", "ApiError":"", "status":DAPI.OK}
			end
			dynamic	settings = $KPOFIN.Utils.getSettings(prgCtx)
			boolean	go = .availabilityForNodeByCompaundCheckByParent(prgCtx, parentNode, settings)
			
			if (!go)
				return Assoc{"ok":true, "ErrMsg":"", "ApiError":"", "status":DAPI.OK}
			end
		else
			
			return Assoc{"ok":true, "ErrMsg":"", "ApiError":"", "status":DAPI.OK}
		end
		
		String sqlStrTmpl = "insert into KPO_FIN_ContentAudit " + \
			"(DataID, ParentID, NodeName, EventTypeStr, EventTypeCode, UserID, UserFullName) values (%1, %2, N'%3', N'%4', %5, %6, '%7')"
		String sqlStr = str.format(sqlStrTmpl, nodeRec.DataID, nodeParentRec.DataID, nodeRec.Name, "moved here", 4, prgCtx.fUSession.fUserID, prgCtx.fUSession.fUserName)
		$SSCOMMON.Utils.execSQL(prgCtx, this, sqlStr, false)
		*/
		return Assoc{"ok":true, "ErrMsg":"", "ApiError":"", "status":DAPI.OK}
	end
	
	override function Assoc CBMovePre(
		DAPINODE		node,
		Dynamic			moveInfo		= UNDEFINED,
		Dynamic			context			= UNDEFINED)
		
		object prgCtx = moveInfo.dapiCtx.fPrgCtx
		
		DAPINODE parentNode = DAPI.GetNodeByID(prgCtx.DapiSess(), DAPI.BY_DATAID, node.pParentID)
		if (isError(parentNode))
			
			return Assoc{"ok":true, "ErrMsg":"", "ApiError":"", "status":DAPI.OK}
		end
		dynamic	settings = $KPOFIN.Utils.getSettings(prgCtx)
		boolean	go = .availabilityForNodeByCompaundCheckByParent(prgCtx, parentNode, settings)
		
		if (!go)
			return Assoc{"ok":true, "ErrMsg":"", "ApiError":"", "status":DAPI.OK}
		end
		
		String sqlStrTmpl = "insert into KPO_FIN_ContentAudit " + \
			"(DataID, ParentID, NodeName, EventTypeStr, EventTypeCode, UserID, UserFullName) values (%1, %2, N'%3', N'%4', %5, %6, '%7')"
		String sqlStr = str.format(sqlStrTmpl, node.pID, parentNode.pID, node.pName, "moved from here", 5, prgCtx.fUSession.fUserID, prgCtx.fUSession.fUserName)
		$SSCOMMON.Utils.execSQL(prgCtx, this, sqlStr, false)
		
		return Assoc{"ok":true, "ErrMsg":"", "ApiError":"", "status":DAPI.OK}

	end

end
