package KPODOCEXTENSION::LLRequestHandler::RegisterDCC

public Object BookDetail inherits KPODOCEXTENSION::LLRequestHandler::LLRequestHandler
	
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
		Dynamic		settings	=	$KPOTRANSMITTALEXTENSION.Utils.getSettings( request.prgCtx )
		ret.ok = true 
		
		if !(isFeature(settings, "Revisionid") && isDefined(settings.Revisionid) \
			&& isFeature(settings, "TransmittalID") && isDefined(settings.TransmittalID) \
			&& isFeature(settings, "EDPMSupplierNumberingID") && isDefined(settings.EDPMSupplierNumberingID) \
			&& isFeature(settings, "BookNID") && isDefined(settings.BookNID) \
			&& isFeature(settings, "RevisionKPOStringID") && isDefined(settings.RevisionKPOStringID) \
			&& isFeature(settings, "RevisionKPOID") && isDefined(settings.RevisionKPOID) \
			&& isFeature(settings, "TransmittalKPOID") && isDefined(settings.TransmittalKPOID) \
			&& isFeature(settings, "EDPM_KPONumberingID") && isDefined(settings.EDPM_KPONumberingID) \
			&& isFeature(settings, "BookNKPOID") && isDefined(settings.BookNKPOID))
			
			ret.ok = false
			ret.errMsg = "settings is not configured"
			return $SSCOMMON.Utils.sendJSON( ctxOut, this, Web.ToJSON( ret ) )
		
		else
	
			sqlStr = Str.Format(  
				" Select d2.Name, d2.DataID, llRev.ValStr as rev, lltrans.ValStr as transmittal, t.trans_name, t.trans_id " + \
						 " from LLAttrData ll2 " + \  
						 " INNER JOIN DTree d2 ON d2.DataID = ll2.ID " + \ 
						 " Left JOIN LLAttrData llRev ON llRev.ID = ll2.ID and llRev.AttrID = %1 " + \
						 " Left JOIN LLAttrData lltrans ON lltrans.ID = ll2.ID and lltrans.AttrID = %2 " + \
						 " LEFT JOIN (select distinct (th.trans_name), th.data_id, th.release_id, th.trans_id " + \
						  " from trans_transmittal_history th where th.trans_name like 'VDRECM%') t  ON t.data_id = d2.DataID " + \
						 " where ll2.DefID = %3  and ll2.AttrID = %4 " + \ 
						 " and d2.ExAtt1 is null  and ll2.ValStr = '"+ request.SDocNum +"' " + \ 
						" Union all " + \ 
						 " Select d2.Name, d2.DataID, concat(KDR.Attr_Code, llRevKPONum.ValInt) as rev " + \
						 " , lltrans.ValStr as transmittal, t.trans_name, t.trans_id " + \
						 " from LLAttrData ll2 " + \ 
						 " INNER JOIN DTree d2 ON d2.DataID = ll2.ID " + \
						 " Left JOIN LLAttrData llRevKPO ON llRevKPO.ID = ll2.ID and llRevKPO.AttrID = %5 " + \
						 " inner JOIN KPO_Docs_Revisions KDR ON KDR.Attr_RecordID = llRevKPO.ValInt " + \
						 " Left JOIN LLAttrData llRevKPONum ON llRevKPONum.ID = ll2.ID and llRevKPONum.AttrID = %6 " + \
						 " Left JOIN LLAttrData lltrans ON lltrans.ID = ll2.ID and lltrans.AttrID = %7 " + \
						 " LEFT JOIN (select distinct (th.trans_name), th.data_id, th.release_id, th.trans_id " + \
								" from trans_transmittal_history th where th.trans_name like 'VDRECM%') t  ON t.data_id = d2.DataID " + \
						 " where ll2.DefID = %8  and ll2.AttrID = %9  and d2.ExAtt1 is null  and ll2.ValStr = '"+ request.SDocNum +"' "
 												,settings.Revisionid
						 						,settings.TransmittalID
 												, settings.EDPMSupplierNumberingID
												, settings.BookNID
												, settings.RevisionKPOStringID
												, settings.RevisionKPOID
												, settings.TransmittalKPOID
												, settings.EDPM_KPONumberingID
												, settings.BookNKPOID)

			sqlStr = Str.ReplaceAll(sqlStr, 'VDRECM', 'VDRECM%')			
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
