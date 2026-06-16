package KPODOCEXTENSION::LLRequestHandler::BulkUploadUI

public Object FindDDM inherits KPODOCEXTENSION::LLRequestHandler::LLRequestHandler

	override	Boolean	fEnabled = TRUE
	override 	dynamic fPrototype = {
		{'transid', IntegerType, 'transid', true}
	}

	override function Dynamic Execute(
		Dynamic		ctxIn,
		Dynamic		ctxOut,
		Record		request )

		Object		prgCtx	 = .PrgSession()
		Assoc		res, VDRScheme
		DAPINODE	nodeVDR = DAPI.GetNodeByID( prgCtx.DapiSess(), DAPI.BY_DATAID, request.transid )
		DAPINODE	transData = DAPI.GetNodeByID( prgCtx.DapiSess(), DAPI.BY_DATAID, nodeVDR.pPARENTID )
		DAPINODE	VDRheaderForm
		Object		WebNode = $WebNode.WebNodes.GetItem( nodeVDR.pSubType )
		Dynamic		status, formData, rec
		Integer		DDMID
		
		status = WebNode.LLNode().GetHeaderForm( nodeVDR )
		
		if !(status.ok )
			res.ok = false
			res.errMsg = "Failed to get VDR form"
			return $SSCOMMON.Utils.sendJSON( ctxOut, this, web.ToJSON( res ) )
		end
		VDRheaderForm = status.form
		
		status = $Transmittal.Utils.GetFormData( VDRheaderForm )
			
		if !(status.ok )
			res.ok 		= false
			res.errMsg 	= "Error receiving VDR form data"
			return $SSCOMMON.Utils.sendJSON( ctxOut, this, web.ToJSON( res ) )
		end
			
		VDRScheme = status.FormData
		
		for rec in VDRScheme.Content.RootSet.Children
			if (rec.DisplayName == 'DDM')
				DDMID = VDRScheme.dataAssoc.Values[1].(rec.ID).Values[1]
				break
			end
		end
		
		if !( isDefined(DDMID)&&DDMID!=0 )
			res.ok = false
			res.errMsg = "DDM is not choosen in the VDR"
			return $SSCOMMON.Utils.sendJSON( ctxOut, this, web.ToJSON( res ) )
		end
		
		res.ok = true
		res.id = DDMID
		return $SSCOMMON.Utils.sendJSON( ctxOut, this, web.ToJSON( res ) )

	end

end
