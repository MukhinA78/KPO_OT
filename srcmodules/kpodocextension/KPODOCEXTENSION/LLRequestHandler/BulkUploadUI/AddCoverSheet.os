package KPODOCEXTENSION::LLRequestHandler::BulkUploadUI

public Object AddCoverSheet inherits KPODOCEXTENSION::LLRequestHandler::LLRequestHandler

	override	Boolean	fEnabled = TRUE
	override 	dynamic fPrototype = {
		{'MasterID', IntegerType, 'MasterID', true}, 
		{'CoverSheetID', IntegerType, 'CoverSheetID', true}
	}

	override function Dynamic Execute(
		Dynamic		ctxIn,
		Dynamic		ctxOut,
		Record		request )
		
		Object		prgCtx	 = .PrgSession()
		Assoc		res
		DAPINODE	node = DAPI.GetNodeByID( prgCtx.DapiSess(), DAPI.BY_DATAID, request.MasterID )
		
		String delSql = "delete from [SAPDM_DOC_TEMP_AUX] where [Guid] = N'%1'"
		delSql = Str.format( delSql, node.pGUID )
		Assoc sqlRes = $SSCOMMON.Utils.execSQL( prgCtx, this, delSql, true )
		
		res = $KPODOCEXTENSION.MergeUtils.merge( prgCtx, request.MasterID, request.CoverSheetID )
		
		if !(res.ok)
			return $SSCOMMON.Utils.sendJSON( ctxOut, this, web.ToJSON( res ) )
		end
		
		return $SSCOMMON.Utils.sendJSON( ctxOut, this, web.ToJSON( res ) )

	end

end
