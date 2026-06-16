package KPODOCEXTENSION::LLRequestHandler::RegisterDCC

public Object getBooksList inherits KPODOCEXTENSION::LLRequestHandler::LLRequestHandler
	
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
		
		if !(isFeature(settings, "KPODID") && isDefined(settings.KPODID) \
			&& isFeature(settings, "EDPM_KPONumberingID") && isDefined(settings.EDPM_KPONumberingID) \
			&& isFeature(settings, "DocTypeKPOID") && isDefined(settings.DocTypeKPOID) \
			&& isFeature(settings, "KPOSupplierDocumentNumberID") && isDefined(settings.KPOSupplierDocumentNumberID) \
			&& isFeature(settings, "BookNKPOID") && isDefined(settings.BookNKPOID))
			
			ret.ok = false
			ret.errMsg = "settings is not configured"
			return $SSCOMMON.Utils.sendJSON( ctxOut, this, Web.ToJSON( ret ) )
		
		else
	
			sqlStr = Str.Format( " with " + \
						" docs (name, id, level, subType) " + \
						" As ( " + \
						" Select " + \
						" d.Name, " + \
						" d.DataID, " + \
						" 0 as level, " + \
						" d.SubType " + \
						" from DTree d  " + \
						" where d.DataID = %1 " + \ 
					" union all " + \
						" Select " + \
						" dr.Name, " + \
						" dr.DataID, " + \
						" level+ 1, " + \
						" dr.SubType " + \
						" from DTree dr " + \
						" inner join docs do ON dr.ParentID = do.id " + \
					" ) " + \
						" select distinct(doc.id)" + \
						", doc.name" + \
						", DocsT.Attr_Code as docType " + \
						", llSDN.ValStr as SuplDocNum " + \
						", llSBN.ValStr as SuplBookNum " + \
						", concat(KDR.Attr_Code, llRevKPONum.ValInt) as rev " + \
						"from docs doc " + \
					" inner JOIN LLAttrData ll ON ll.ID = doc.id and ll.DefID = %2 " + \
					" Left JOin LLAttrData llDC ON llDC.ID = ll.ID and llDC.AttrID = %3 " + \
					" inner JOIN KPO_Docs_DocumentTypes DocsT ON DocsT.Attr_RecordID = llDC.ValInt " + \
					" Left JOin LLAttrData llSDN ON llSDN.ID = ll.ID and llSDN.AttrID = %4 " + \ 
					" Left JOin LLAttrData llSBN ON llSBN.ID = ll.ID and llSBN.AttrID = %5 " + \
					" Left JOIN LLAttrData llRevKPO ON llRevKPO.ID = ll.ID and llRevKPO.AttrID = %6 " + \
					" Left JOIN LLAttrData llRevKPONum ON llRevKPONum.ID = ll.ID and llRevKPONum.AttrID = %7 " + \
					" inner JOIN KPO_Docs_Revisions KDR ON KDR.Attr_RecordID = llRevKPO.ValInt " + \
					" where  doc.subType = 136 " + \
					" and DocsT.Attr_Code = 'WKP'", settings.KPODID
												, settings.EDPM_KPONumberingID
												, settings.DocTypeKPOID
												, settings.KPOSupplierDocumentNumberID
												, settings.BookNKPOID
												, settings.RevisionKPOStringID
												, settings.RevisionKPOID)
												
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
