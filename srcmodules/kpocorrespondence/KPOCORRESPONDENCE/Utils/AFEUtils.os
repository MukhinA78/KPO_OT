package KPOCORRESPONDENCE::Utils

public object AFEUtils inherits KPOCORRESPONDENCE::KpocorrespondenceRoot
	
	/*	Created: 03.04.2018,	Last modified: 03.04.2018
	*	Purpose: Function reassigns the permissions for documents AFE
	*	Parameters:	<prgCtx> - program context
	*				<nodeID> - Node ID
	*	Return: Success confirmation or error message
	*	Remark: <>
	*/
	public function Assoc ChangePermissionsAFE(Object prgCtx, Integer nodeID, Integer AFEFundValue = Undefined)
		Assoc retVal
		retVal.ok = false
		retVal.errMsg = Undefined
		retVal.value = Undefined
		
		if IsUndefined(prgCtx)
			prgCtx	 = $sscommon.Utils.GetAdminPrgCtx()
		end
		
		Dynamic res
		
		res = CAPI.IniGet( prgCtx.fDbConnect.fLogin, 'kpocorrespondence', 'AFESettings' )
				
		if IsUndefined( res ) or IsError( res )
			retVal.ok = false
			retVal.errMsg = "Cannot read settings"
			return retVal
		end
		
		Assoc settings = Assoc.Copy( res )
		Integer categoryID 	= settings.categoryID
		Integer attrID 		= settings.attrID
		Integer attrValue
		
		If IsDefined(AFEFundValue)
			attrValue = AFEFundValue
		else
			res = $PAWDATTRIBUTES.Utils.getAttrValue ( prgCtx, nodeID, categoryID, attrID )
			
			if IsUndefined( res ) or IsError( res ) or !res.ok or Length(res.value) == 0
				retVal.ok = false
				retVal.errMsg = "Cannot read value from category"
				return retVal
			end	
			
			attrValue = res.value[1]
		end
		
		DAPINODE node = DAPI.GetNodeByID(prgCtx.fDSession.fSession, nodeID)
		
		if IsError( node ) || !IsDefined( node )
				retVal.ok = FALSE
				retVal.errMsg = "Cannot get DAPINODE"
				return retVal
		end 
		
		Dynamic nodeRigths = DAPI.GetNodeRights(node)
		
		if IsError( nodeRigths ) || !IsDefined( nodeRigths )
				retVal.ok = FALSE
				retVal.errMsg = "Cannot get node rigths"
				return retVal
		end
		
		Integer groupID
		Integer permMask = 0
		
		// get status from dictionary
		String stmt = "select a.Attr_AFE_Status from KPO_KPO_AFE_Fund a" + \
						" where a.Attr_RecordID = " + Str.String(attrValue)
		res = $SSCOMMON.Utils.execSQL(prgCtx, this, stmt)
		if !res.ok or Length(res.data) == 0
			retVal.ok = false
			retVal.errMsg = "Cannot get permission status from dictionary"
			return retVal
		end
		
		String status = res.data[1].Attr_AFE_Status
		
		//check current permissions
		Assoc accessLevel = $LLIApi.LLNode.NodeRightsGet( node )
		Dynamic	acl
		Assoc currentPerms = Assoc{}
		if accessLevel.ok
			for acl in accessLevel.Rights
				if acl.PermType == 0
					currentPerms.(acl.RightID) = acl.Permissions
				end
			end
		else
			retVal.ok = false
			retVal.errMsg = "Cannot read permissions"
			return retVal	
		end
		
		Boolean isSameRight = true
		if Length(settings.Perms.(status)) == Length(currentPerms)
			for groupID in Assoc.Keys(settings.Perms.(status))
				if settings.Perms.(status).(groupID) == currentPerms.(groupID)
					continue
				else
					isSameRight = false
					break
				end
			end
		else
			isSameRight = false
		end
		
		
		if (isSameRight)
			retVal.ok = true // I think, it is not a real error
			retVal.errMsg = "The document has the necessary rights, skip"
		else
			// clear perms
			res = $SAPDMUTILS.AccessUtils.PermissionsClearAll(prgCtx, node)
			if IsUndefined( res ) or IsError( res ) or !res.ok
				retVal.ok = false
				retVal.errMsg = "Cannot clear permissions"
				return retVal
			end
			//set new perms
			for groupID in Assoc.Keys(settings.Perms.(status))
				permMask = settings.Perms.(status).(groupID)
				res = $SAPDMUTILS.AccessUtils.PermissionsSet(prgCtx, node, {groupID}, permMask)
				if IsUndefined( res ) or IsError( res ) or !res.ok
					retVal.ok = false
					retVal.errMsg = "Cannot set permissions"
					return retVal
				end
			end
		end
		//for logging
		retVal.value = Assoc.CreateAssoc()
		retVal.value.nodeID = nodeID
		retVal.value.nodeName = node.pNAME
		retVal.value.attrValue = attrValue
		retVal.value.status = status
		retVal.value.perms = Str.ValueToString(settings.Perms.(status))
		
		retVal.ok = true
		return retVal
	end
	
end