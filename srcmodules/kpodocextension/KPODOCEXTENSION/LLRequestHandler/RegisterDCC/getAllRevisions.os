package KPODOCEXTENSION::LLRequestHandler::RegisterDCC

public Object getAllRevisions inherits KPODOCEXTENSION::LLRequestHandler::LLRequestHandler
	
	override	Boolean	fEnabled = true
	override function Dynamic Execute(
		Dynamic		ctxIn,
		Dynamic		ctxOut,
		Record		request )
		
		Object		prgCtx		 = .PrgSession()
		Assoc 		ret, extData = Assoc.CreateAssoc()
		String 		sqlStr
		Dynamic 	status
		RecArray	docs
		Integer		i
		
			
		ret.ok = true 
		if (request.idiOT)
			
			sqlStr = Str.Format("Select d.DataID as idiOT " + \
							" ,dc.complete_Number " + \
							" ,dc.category_code " + \
							" ,dc.comments " + \
							" ,dc.kpo_days " + \
							" ,dc.returned_code " + \
							" ,dc.revision " + \
							" ,dc.rtv_date " + \
							" ,dc.rtv_number " + \
							" ,dc.sequence " + \
							" ,dc.supplier_number " + \
							" ,dc.supplier_revision " + \
							" ,dc.title " + \
							" ,dc.transmittal_number " + \
							" ,dc.vdr_date " + \
							" ,dc.vdr_number " + \
							" ,dc.id " + \
							" from DTree d  " + \
							" inner JOIN KPO_EDPM_DCCRegister dc ON dc.idiOT = d.DataID " + \
							" where d.SubType = 136 " + \
							" and dc.idiOT != %1 "  + \
							" and d.OwnerID = (Select d.OwnerID  " + \
											" from DTree d  " + \
											" where d.DataID = %2)" , request.idiOT, request.idiOT)
							
					
			status = CAPI.Exec(prgCtx.fDBConnect.fConnection, sqlStr)
			if IsError(status)
				ret.ok = false
				ret.errMsg = 'SQL Error: ' + sqlStr 
			end
		else
			sqlStr = Str.Format("select " + \
							" dccr.idiOT " + \
							" ,dccr.complete_Number " + \
							" ,dccr.category_code " + \
							" ,dccr.comments " + \
							" ,dccr.kpo_days " + \
							" ,dccr.returned_code " + \
							" ,dccr.revision " + \
							" ,dccr.rtv_date " + \
							" ,dccr.rtv_number " + \
							" ,dccr.sequence " + \
							" ,dccr.supplier_number " + \
							" ,dccr.supplier_revision " + \
							" ,dccr.title " + \
							" ,dccr.transmittal_number " + \
							" ,dccr.vdr_date " + \
							" ,dccr.vdr_number " + \
							" ,dccr.id " + \
							" from KPO_EDPM_DCCRegister dccr " + \
							" where dccr.supplier_number = '%1'  " + \
							" and dccr.revision != %2 " + \
							" order by dccr.revision DESC",  request.name, request.rev )
					
			status = CAPI.Exec(prgCtx.fDBConnect.fConnection, sqlStr)
			if IsError(status)
				ret.ok = false
				ret.errMsg = 'SQL Error: ' + sqlStr 
			end
		end
	
		ret.data = status
		return $SSCOMMON.Utils.sendJSON( ctxOut, this, Web.ToJSON( ret ) )

	end

end
