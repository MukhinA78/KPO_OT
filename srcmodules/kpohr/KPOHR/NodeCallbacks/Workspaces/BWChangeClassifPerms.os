package KPOHR::NodeCallbacks::Workspaces

public object BWChangeClassifPerms inherits OTSAPXECM::BusinessWorkspaceCallbacks
	override	Boolean	fEnabled = TRUE

	/*
	override function Assoc CBBusinessWorkspaceCreatePost( Object prgCtx, DAPINODE node, Assoc createInfo )

		Assoc		retVal = assoc{"ok":true, "errMsg":Undefined}
		String		errMsg

		Boolean		ok = TRUE
		Assoc res
		
		res = .getBusinessObjectType(prgCtx, createInfo)
		if res.ok && res.value == "ZECM_EMPL"
			return KPOHR::NodeCallbacks::Workspaces::ChangeClassificationsPemisions.CBCategoriesUpdatePost(prgCtx.Dsession(), node, createInfo, Undefined)
		else
			return retVal
		end		

	end
	*/
	override function Assoc CBBusinessWorkspaceCreatePost(
		Object			prgCtx,
		DAPINODE		node,
		Assoc			createInfo,
		List			locationSubPath		= Undefined )
		
		Assoc		res, retVal = assoc{"ok":true, "errMsg":Undefined}
		
		res = .getBusinessObjectType(prgCtx, createInfo)
		if isDefined( res ) && res.ok && res.value == "ZECM_EMPL"
			return KPOHR::NodeCallbacks::Workspaces::ChangeClassificationsPemisions.CBCategoriesUpdatePost(prgCtx.Dsession(), node, createInfo, Undefined)
		else
			return retVal
		end
	end
	
	function Assoc getBusinessObjectType(Object prgCtx, Assoc createInfo)
		CAPICONNECT	connect = prgCtx.fDBConnect.fConnection
		//String		repositoryId = Undefined
		String		businessObjectType
		String		businessObjectId = createInfo.id_bo
		Integer		ID_BO_TYPE = createInfo.id_bo_type
		Dynamic 	requestObj = createInfo.request
		Dynamic		result
		Assoc		retval
		
		retval.OK = true
		retval.value = Undefined
		
		if( IsDefined(createInfo.id_bo) )
			
			// create by CreateSimpleEcmWorkspace
			businessObjectId	= createInfo.id_bo
			ID_BO_TYPE			= createInfo.id_bo_type
			
		elseif(IsDefined(createInfo.sapObjectKey))
			
			// create by CreateOrUpdateWorkspace
			businessObjectId	= createInfo.sapObjectKey
			ID_BO_TYPE			= createInfo.id_bo_type
			
		elseif(IsDefined(requestObj))
			
			// create by EcmWorkspace.WebNode.Action-Create2.Create2
			if (IsFeature(requestObj,'SAP_OBJECT_ID') && IsFeature(requestObj,'id_bo_type') )
				if(Length(requestObj.SAP_OBJECT_ID) > 0)
					businessObjectId = requestObj.SAP_OBJECT_ID
				else
					businessObjectId = Undefined
				end
				
				if(requestObj.id_bo_type != 'NONE')
					ID_BO_TYPE = Str.StringToValue(requestObj.id_bo_type)
				else
					ID_BO_TYPE = Undefined
				end
				
			end
			
		end
		
		if (IsUndefined(businessObjectId) || IsUndefined(ID_BO_TYPE) ) // EARLY WORKSPACE
			return retVal
		end
		
		result = CAPI.Exec( connect, "select * from ECMLINK_CONFIG_ALL where ID_BO_TYPE=:A1", ID_BO_TYPE)
		
		if IsError( result )
			retval.OK		= false
			retval.errMsg	= Str.String( result )
			prgCtx.fDBConnect.CheckError( result )
		end
		
		if retval.OK
			Record rec = undefined
			RecArray records = result
			
			for rec in records
				//repositoryId  = rec.ID_EXTSYSTEM
				businessObjectType=rec.BUSINESS_OBJECT_TYPE
			end
			retval.value = businessObjectType
		end
		
		return retval
		
	end
end
