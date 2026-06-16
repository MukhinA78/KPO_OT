package KPODOCEXTENSION::LLRequestHandler::BulkUploadUI

public object AddNewWP inherits KPODOCEXTENSION::LLRequestHandler::LLRequestHandler
	override	Boolean	fEnabled = true
	override	List fPrototype =\
			{\
				{ "objID", IntegerType } \
			
			}
	override function Dynamic Execute( Dynamic	ctxIn, Dynamic	ctxOut,	Record	r )
		
		Assoc		res, res2
		Record		request = .fArgs
		Object		prgCtx = request.prgCtx
		
		res = KPODOCEXTENSION::Utils::BulkUtils.processBulkuploadPackage(prgCtx, r.objID, false, true)
		
		//for old process - testing agent
		//res = KPODOCEXTENSION::Utils::BulkUtils.processBulkuploadPackage(prgCtx, r.objID, false, false)
		if res.ok
			res2 = KPODOCEXTENSION::Utils::BulkUtils.ChangeContractorFolderStatus(prgCtx, r.objID)
			if !(res2.ok)
				$KPOEDPM.log(res2.errMsg,"kpo_edpm_bulkupload.log")
			end
		end
		
		return $SSCOMMON.Utils.sendJSON( ctxOut, this, web.ToJSON( res ) )
	end
end
