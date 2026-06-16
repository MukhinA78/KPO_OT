package KPOEDPM::LLRequestHandlers::SQ

public Object delDocument inherits KPOEDPM::LLRequestHandlers::LLRequestHandler

	override	List	fPrototype = {\
								{ "compID", IntegerType, "compID", TRUE, undefined },
								{ "docID", IntegerType, "docID", TRUE, undefined }
	}

	override function Dynamic Execute(
		Dynamic		ctxIn,
		Dynamic		ctxOut,
		Record		request )

		Object		prgCtx = .PrgSession()
		Assoc 		ret
		Integer		parentID, nodeID
		
		if isFeature( request, "compID" ) && isDefined( request.compID )
			parentID = request.compID
			if isFeature( request, "docID" ) && isDefined( request.docID )
				nodeID = request.docID
				ret = $KPOEDPM.SQUtils.delRevisionDocument( prgCtx, parentID, nodeID )
			else
				ret = Assoc{ "ok": false, "errMsg": "Document ID is undefined." }
			end
			
		else
			ret = Assoc{ "ok": false, "errMsg": "Parent Node ID is undefined." }
		end

		return $SSCOMMON.Utils.sendJSON( ctxOut, this, Web.ToJSON( ret ) )

	end

end
