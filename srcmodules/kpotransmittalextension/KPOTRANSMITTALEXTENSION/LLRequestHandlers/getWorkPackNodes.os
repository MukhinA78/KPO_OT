package KPOTRANSMITTALEXTENSION::LLRequestHandlers

public object getWorkPackNodes inherits KPOTRANSMITTALEXTENSION::LLRequestHandler
	
	override function Dynamic Execute( Dynamic ctxIn, Dynamic ctxOut, Record request ) 

		Object		prgCtx		 = .PrgSession()
		Assoc 		ret
		String 		sqlStr
		Dynamic 	status
		//RecArray 	data, docs, tasks
		//Record		t, d
		//Assoc		extData
		//List		rDocs, aDocs
		//Integer		i
			
		ret.ok = true 
		
		if !IsFeature(request, 'nodeID')
			ret.ok = false
			ret.errMsg = 'There is no parameter in request'
		end		
		
		if ret.ok
			sqlStr = \
				'select cl.CID, nk.Nickname from LLClassify cl ' + \
				'inner join Nickname nk on nk.ID = cl.CID ' + \
				'and nk.Nickname in (select Attr_Code from KPO_EDPM_DocumentClasses) ' + \ 
				'where cl.ID = :A1' 
			status = CAPI.Exec(prgCtx.fDBConnect.fConnection, sqlStr, request.nodeID)
			if IsError(status)
				ret.ok = false
				ret.errMsg = 'SQL Error: ' + sqlStr
			end
		end
		
		if ret.ok
			ret.wp = (Length(status) > 0 && status[1].Nickname == 'WP')
		end
		
		if ret.ok && ret.wp
			sqlStr = \
				'select distinct DT.OriginDataID from DTreeCore DT ' + \
				'inner join DTreeAncestors DA on DT.DataID = DA.DataID ' + \
				'where DA.AncestorID = :A1 and DT.Deleted = 0 and DT.OriginDataID <> 0'
			status = CAPI.Exec(prgCtx.fDBConnect.fConnection, sqlStr, request.nodeID)
			if IsError(status)
				ret.ok = false
				ret.errMsg = 'SQL Error: ' + sqlStr
			end
		end
			
		if ret.ok
			ret.wpNodes = RecArray.ColumnToList(status, 1)
		end
		
		return $SSCOMMON.Utils.sendJSON( ctxOut, this, Web.ToJSON( ret ) )
	end
end
