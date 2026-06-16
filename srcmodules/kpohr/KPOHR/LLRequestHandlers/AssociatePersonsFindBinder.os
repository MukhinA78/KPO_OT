package KPOHR::LLRequestHandlers

public object AssociatePersonsFindBinder inherits KPOHR::#'KPOHR LLRequestHandler'#
	override	Boolean	fEnabled = TRUE
	
	override function Dynamic Execute( \
			Dynamic		ctxIn, \
			Dynamic		ctxOut, \
			Record		request )
			
			Object		prgCtx	= .PrgSession()
			
			Assoc retVal = Assoc{"ok":true, "value":Assoc{}, "errMsg":Undefined}
			
			Dynamic res
			Integer personID = Str.StringToInteger(request.personID)
			
			res = $KPOHR.Utils.GetBinderByPersonID(prgCtx, personID)
			
			if (!res.ok) 
				retVal.ok = FALSE
				retVal.errMsg = res.errMsg
				return $SSCOMMON.Utils.sendJSON( ctxOut, this, web.ToJSON(retVal))
			end
			
			if Length(res.value) == 0
				retVal.ok = FALSE
				retVal.errMsg = "Binder not found"
				return $SSCOMMON.Utils.sendJSON( ctxOut, this, web.ToJSON(retVal))
			end
			
			retVal.value.id = res.value[1].DataID
			retVal.value.name = res.value[1].Name
			
			//Get documents
			List documents = $SSCOMMON.Utils.GetListAllSubNodes(prgCtx, retVal.value.id)
			Dynamic document
			Object	webNodes = $WebNode.WebNodes
			Object  webNode
			retVal.value.documents = RecArray.Create({"ID", "Name", "Type", "Modified"})
			for document in  documents
				webNode = webNodes.GetItem( document.pSUBTYPE )
				String pic = webNode.IMG($WEBNODE.WebnodeUtils.NodeToWebNode( document ))
				RecArray.AddRecord(retVal.value.documents, {document.pID, \
															document.pNAME, \
															pic, \
															Date.DateToString(document.pMODIFYDATE, "%d/%m/%Y %H:%M")})
			end
			
			retVal.ok = true
			return $SSCOMMON.Utils.sendJSON( ctxOut, this, web.ToJSON(retVal))
	end
end
