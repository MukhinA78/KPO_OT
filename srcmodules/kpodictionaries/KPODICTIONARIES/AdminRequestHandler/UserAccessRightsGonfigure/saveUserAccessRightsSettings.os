package KPODICTIONARIES::AdminRequestHandler::UserAccessRightsGonfigure

public object saveUserAccessRightsSettings inherits KPODICTIONARIES::AdminRequestHandler::AdminRequestHandler
	
	override	Boolean	fEnabled = true
	
	override function Dynamic Execute(Dynamic ctxIn, Dynamic ctxOut, Record r)
		
		Object	prgCtx	= .PrgSession()
		dynamic	p, row, data = Web.FromJSON(r.data)
		
		recarray	insData = recArray.create({'DictID', 'GroupID', 'GroupName', 'Mask'})
		
		for row in data.rows
			
			for p in row.perms
				
				recArray.addRecord(insData, {row.dictID, p.groupID, p.groupName, p.Mask})
			end
		end
		CAPICONNECT	con = prgCtx.fDbConnect.fConnection
		CAPI.StartTransaction(con)
		string sqldel = "delete from [KPO_DictsPerm]"
		assoc res = $SSCOMMON.Utils.execSQL(prgCtx, this, sqldel, false)
		if !res.ok
			CAPI.EndTransaction(con, CAPI.rollback)
			return .err(ctxOut, res.errMsg)
		end
		if(length(insData) > 0)
			
			for row in insData
				
				string sqlIns = "insert into [KPO_DictsPerm]([DictID], [GroupID], [GroupName], [Mask]) values (%1, %2, N'%3', %4) "
				sqlIns = str.format(sqlIns, row.DictID, row.GroupID, row.GroupName, row.Mask)
				res = $SSCOMMON.Utils.execSQL(prgCtx, this, sqlIns, false)
				if !res.ok
					
					CAPI.EndTransaction(con, CAPI.rollback)
					return .err(ctxOut, res.errMsg)
				end
			end
		end
		CAPI.EndTransaction(con, CAPI.COMMIT)
		
		return .ok(ctxOut)
	end
end