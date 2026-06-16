package KPODOCEXTENSION::LLRequestHandler::BulkUploadUI

public object delSelectedTemplate inherits KPODOCEXTENSION::LLRequestHandler::LLRequestHandler
	override	Boolean	fEnabled = true
	override	List fPrototype =\
			{\
				{ "id", IntegerType } \
			
			}
	override function Dynamic Execute( Dynamic	ctxIn, Dynamic	ctxOut,	Record	r )
		
		Assoc		res, status
		dynamic		result, comp
		Record		request = .fArgs
		Object		prgCtx = request.prgCtx
		DAPINODE	compNode
		Object		llnode
		
		String query = Str.Format("update WPTransmittals set isUpload = 2 where id = %1", r.id)
		result = Capi.exec(prgCtx.fDBConnect.fConnection, query)
		if result == 1
			res.ok 	= true
			res.Msg = "Transmittal was deleted"
		else
			res.ok 	= false
			res.errMsg = "error updating table: "+ query
		end
		
		query = Str.Format("select wpp.idInOT from WPPackages wpp where wpp.idTransmittal = %1", r.id)
		result = Capi.exec(prgCtx.fDBConnect.fConnection, query)
		for comp in result
			if (comp.idInOT)
				integer id = comp.idInOT
				compNode = DAPI.getNodeById(prgCtx.DSession().fSession, comp.idInOT )
				if (compNode)
					llnode = $LLIAPI.LLNodeSubsystem.GetItem(compNode.pSubType)
					status = llnode.NodeDelete( compNode )
				end
			end
		end
		
		return $SSCOMMON.Utils.sendJSON( ctxOut, this, web.ToJSON( res ) )
	end
end
