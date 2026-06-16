package KPODOCEXTENSION::LLRequestHandler::RegisterDCC

public Object getDocsActualRev inherits KPODOCEXTENSION::LLRequestHandler::LLRequestHandler
	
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
		if ret.ok
			sqlStr = " with docs (supplier_number, revision) as " + \
						" (select  " + \
						" dr2.supplier_number " + \
						" ,max(dr2.revision) as revision " + \
						" from KPO_EDPM_DCCRegister dr2 " + \
						" where dr2.idiOT is null " + \
						" group by dr2.supplier_number), " + \
						" sysDoc (supplier_number, revision) as " + \
							" (select  dr.supplier_number " + \  
							 " ,max(dr.revision) as revision " + \ 
							 " from KPO_EDPM_DCCRegister dr " + \  
							 " inner join DTree d ON d.DataID = dr.idiOT " + \
							 " group by dr.supplier_number) " + \
						" select * from ( " + \
							" select " + \ 
							" drLeft.complete_Number " + \
							" ,drLeft.category_code " + \
							" ,drLeft.comments " + \
							" ,drLeft.kpo_days " + \
							" ,drLeft.returned_code " + \
							" ,docs.revision " + \
							" ,drLeft.rtv_date " + \
							" ,drLeft.rtv_number " + \
							" ,drLeft.sequence " + \
							" ,docs.supplier_number " + \
							" ,drLeft.supplier_revision " + \
							" ,drLeft.title " + \
							" ,drLeft.transmittal_number " + \
							" ,drLeft.vdr_date " + \
							" ,drLeft.vdr_number " + \
							" ,drLeft.idiOT " + \
							" ,drLeft.id " + \
							" from docs " + \
							" left join KPO_EDPM_DCCRegister drLeft ON drLeft.revision = docs.revision " + \
												" and drLeft.supplier_number = docs.supplier_number " + \
						" union all " + \
							" select  drLeft.complete_Number " + \
							" ,drLeft.category_code " + \
							" ,drLeft.comments " + \
							" ,drLeft.kpo_days " + \
							" ,drLeft.returned_code " + \ 
							" ,sysDoc.revision " + \
							" ,drLeft.rtv_date " + \
							" ,drLeft.rtv_number " + \
							" ,drLeft.sequence " + \
							" ,sysDoc.supplier_number " + \  
							" ,drLeft.supplier_revision " + \
							" ,drLeft.title " + \
							" ,drLeft.transmittal_number " + \
							" ,drLeft.vdr_date " + \
							" ,drLeft.vdr_number " + \
							" ,drLeft.idiOT " + \
							" ,drLeft.id " + \
							" from sysDoc " + \
							" left join KPO_EDPM_DCCRegister drLeft ON drLeft.revision = sysDoc.revision " + \
							" and drLeft.supplier_number = sysDoc.supplier_number ) as uni " + \
							" where 1=1 "
		
			if IsFeature(request, 'supplier_number') && IsDefined(request.supplier_number) && (request.supplier_number != '')
				sqlStr += " and upper(uni.supplier_number) like upper('%" + request.supplier_number + "%') "
			end	
				
			if IsFeature(request, 'transmittal_number') && IsDefined(request.transmittal_number) && (request.transmittal_number != '')
				sqlStr += " and uni.transmittal_number = '" + request.transmittal_number + "'"
			end	
			if IsFeature(request, 'rtv_number') && IsDefined(request.rtv_number) && (request.rtv_number != '')
				sqlStr += " and uni.rtv_number = '" + request.rtv_number + "'"
			end	
			if IsFeature(request, 'vdr_number') && IsDefined(request.vdr_number) && (request.vdr_number != '')
				sqlStr += " and uni.vdr_number = '" + request.vdr_number + "'"
			end	
			if IsFeature(request, 'complete_Number') && IsDefined(request.complete_Number) && (request.complete_Number != '')
				sqlStr += " and uni.complete_Number = '" + request.complete_Number + "'"
			end	
			
			if IsFeature(request, 'revision') && IsDefined(request.revision) && (request.revision != '')
				sqlStr += " and uni.revision = '" + request.revision + "'"
			end
			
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
