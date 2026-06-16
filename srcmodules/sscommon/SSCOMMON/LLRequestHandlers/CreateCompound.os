package SSCOMMON::LLRequestHandlers

public object CreateCompound inherits SSCOMMON::SSCommonLLRequestHandler

	override	Boolean	fEnabled = TRUE
	override	List	fPrototype = { \
		{ 'parentID', IntegerType, 'parentID', FALSE }, \
		{ 'name',     StringType,  'name',     FALSE } \
	}
	
	override function Dynamic Execute( Dynamic ctxIn, Dynamic ctxOut, Record r )
		
		Object		prgCtx	= .PrgSession()
		
		DAPINODE parnode, templatenode
		List     documentTypes, classTypes
		Dynamic  item, item2
		Assoc    template = UNDEFINED
		Boolean  ok = TRUE
		
		Assoc 		retVal, ret
		retVal.ok     = FALSE
		retVal.errMsg = UNDEFINED
		retVal.value  = UNDEFINED
		
		Integer parnodeID =  r.parentID
		
		if (ok && !isDefined(parnodeID))
			ok = FALSE
			retVal.errMsg = 'CreateCompound: parameter parentID is not defined'
		end
		
		String  newname = r.name
		
		if ok 
			parnode = DAPI.GetNodeByID( prgCtx.DSession().fSession, parnodeID )
			if ( IsNotError ( parnode ) )
				documentTypes = $DocTemplates.Util.CalcDocumentTypes( prgCtx, parnode.pID, $ApplTypeCompoundDoc )
				if Length( documentTypes ) > 0
					classTypes = $SSCOMMON.Utils.GetDocumentTypes( prgCtx, documentTypes, {$ApplTypeCompoundDoc}, parnode.pID )
					if Length( classTypes ) > 0
						// check for template
						for item in classTypes
							for item2 in item.templates
								if ok && IsFeature( item2, 'subType' ) && item2.subType == $ApplTypeCompoundDoc
									if isDefined(template) && template.id != item2.id
										ok = FALSE
									else
										template = item2
									end
								end
							end
						end
						if (ok)
							if isDefined(template)
								templatenode = DAPI.GetNodeByID( prgCtx.DSession().fSession, template.id )
								if ( IsNotError ( templatenode ) )
									//ret = DOCTEMPLATESSERVICE::DoctemplatesService::WorkspaceCreation::CreateFromTemplate.CreateInstanceFromTemplate(prgCtx,parnode.pID,templatenode,template.cid,newname,undefined)
									ret = $SSCOMMON.Utils.CreateCompoundDoc(prgCtx,templatenode.pID,parnode.pID,newname)
									if ret.ok
										retVal.value = Assoc.CreateAssoc()
										retVal.value.nodeId = ret.nodeId
										retVal.ok     = TRUE
									else
										retVal.errMsg = 'CreateCompound: ' + ret.errMsg
									end
								else
									retVal.errMsg = 'CreateCompound: can not get template node'
								end
							else
								retVal.errMsg = 'CreateCompound: compound template not found'
							end
						else
							retVal.errMsg = 'CreateCompound: more than one template'
						end
					else
						retVal.errMsg = 'CreateCompound: can not get document class types'
					end
				else
					retVal.errMsg = 'CreateCompound: can not get document types'
				end 
			else
				retVal.errMsg = 'CreateCompound: can not get parent node'
			end
		end
		
		String 		result = $SSCOMMON.Utils.toJSON( retVal )
		$SSCOMMON.Utils.sendJSON( ctxOut, this, result )
		return	undefined
	end
end
