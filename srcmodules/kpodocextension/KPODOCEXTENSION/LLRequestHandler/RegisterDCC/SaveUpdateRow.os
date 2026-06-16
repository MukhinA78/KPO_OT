package KPODOCEXTENSION::LLRequestHandler::RegisterDCC

public object SaveUpdateRow inherits KPODOCEXTENSION::LLRequestHandler::LLRequestHandler
	override	Boolean	fEnabled = true
	
	override function Dynamic Execute( Dynamic	ctxIn, Dynamic		ctxOut,	Record	r )
			
		
		Assoc 		header, res
		Dynamic 	status
		String		query, colums, values, where
		Dynamic		idSeq, column
		res.ok = true
		if (r.id)
			//UPDATE
			query = "SELECT COLUMN_NAME " + \
					" FROM INFORMATION_SCHEMA.COLUMNS " + \
					" WHERE TABLE_NAME = N'KPO_EDPM_DCCRegister'"
			status = CAPI.Exec(r.prgCtx.fDBConnect.fConnection, query)
					
			if IsError(status)
				res.ok = false
				res.errMsg = 'SQL Error: '+ status.errMsg  
				return $SSCOMMON.Utils.sendJSON( ctxOut, this, web.ToJSON( res ) )
			end
			query = "update KPO_EDPM_DCCRegister SET "
			for column in status
				dynamic key = column[1]
				if (isFeature(r, key)&& isDefined(r.(key)) && r.(key) != '' )
					if (key == 'id')
						where = " where id = " + r.(key)
					else
						query += key + "= N'" + r.(key)+ "', "
					end	
				end
			end
			query = query[:length(query)-2]
			query += where
			status = CAPI.Exec(r.prgCtx.fDBConnect.fConnection, query)	
			if IsError(status)
				res.ok = false
				res.errMsg = 'SQL Error: '+ status.errMsg  
				return $SSCOMMON.Utils.sendJSON( ctxOut, this, web.ToJSON( res ) )
			end
			
		else
			//CREATE 
			//Generate id number in DCC register
			query = "select case when max(dc.id) is null then 1 " + \
					" else max(dc.id)+1 end as id from KPO_EDPM_DCCRegister dc"
			status = CAPI.Exec(r.prgCtx.fDBConnect.fConnection, query)
			if IsError(status)
				res.ok = false
				res.errMsg = 'SQL Error: '+ status.errMsg  
				return $SSCOMMON.Utils.sendJSON( ctxOut, this, web.ToJSON( res ) )
			end
			idSeq = Str.ValueToString(status[1].id)
			colums += "id, "
			values += idSeq + ", "
			query = "SELECT COLUMN_NAME " + \
					" FROM INFORMATION_SCHEMA.COLUMNS " + \
					" WHERE TABLE_NAME = N'KPO_EDPM_DCCRegister'"
			status = CAPI.Exec(r.prgCtx.fDBConnect.fConnection, query)
					
			if IsError(status)
				res.ok = false
				res.errMsg = 'SQL Error: '+ status.errMsg  
				return $SSCOMMON.Utils.sendJSON( ctxOut, this, web.ToJSON( res ) )
			end
			//preparing Insert request
			for column in status
				dynamic key = column[1]
				if (isFeature(r, key)&& isDefined(r.(key)) && r.(key) != '' )
					colums += key + ", "
					values += " N'" + r.(key)+ "', "
				end
			end
			colums = colums[:length(colums)-2]
			values = values[:length(values)-2]
			
			//insert
			query = "insert into KPO_EDPM_DCCRegister ( " +colums + ")" + \
					 " Values ( "+ values +")"
			status = CAPI.Exec(r.prgCtx.fDBConnect.fConnection, query)	
			if IsError(status)
				res.ok = false
				res.errMsg = 'SQL Error: '+ status.errMsg  
				return $SSCOMMON.Utils.sendJSON( ctxOut, this, web.ToJSON( res ) )
			end
		res.id = idSeq
		res.uid = r.uid
		end
		return $SSCOMMON.Utils.sendJSON( ctxOut, this, web.ToJSON( res ) )
	end
end
