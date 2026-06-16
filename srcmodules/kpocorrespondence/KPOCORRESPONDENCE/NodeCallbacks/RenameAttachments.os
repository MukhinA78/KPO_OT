package KPOCORRESPONDENCE::NodeCallbacks

public object RenameAttachments inherits KPOCORRESPONDENCE::NodeCallbacks
	override	Boolean	fEnabled = true // Before installing the base modules must be able to "false"
	override	List	fSubTypes = {144}
	
	override function Assoc CBRename( \
			Object		dapiCtx, \
			DAPINODE	node, \
			Dynamic		newName, \
			Dynamic		context )
			
			Assoc		rtnVal
			String		errMsg
			Dynamic		apiError
			
			Boolean		ok = TRUE
			
			Object prgCtx = $sscommon.Utils.GetAdminPrgCtx()
			Dynamic res
			
			res = CAPI.IniGet( prgCtx.fDbConnect.fLogin, 'kpocorrespondence', 'CorrSettings' )
				
			if IsUndefined( res ) or IsError( res )
				rtnVal.ok = false
				rtnVal.errMsg = "Cannot read settings 'kpocorrespondence'"
				return rtnVal
			end		
							
			res = $KPOCORRESPONDENCE.Utils.GetXReferenses(prgCtx, node.pID, 'CORRESP_ATTACHMENT')
			if (!res.ok)
				rtnVal.ok = false
				rtnVal.errMsg = "Cannot get XReferences 'CORRESP_ATTACHMENT' " + res.errMsg
				return rtnVal
			end	
			List attachNodeIDs = res.value
			Assoc newNames
			Integer attachNodeID
			for attachNodeID in attachNodeIDs
				DAPINODE attachNode = DAPI.GetNodeByID(prgCtx.DapiSess(), DAPI.BY_DATAID, attachNodeID)
				String postfix = Str.Elements(attachNode.pNAME, '_')[-1]
				newNames = Assoc.Copy(context.renameInfo.names)
				String key
				for key in Assoc.Keys(newNames)
					newNames.(key) = newNames.(key) + '_' + postfix
				end
				DAPI.RenameNode(attachNode, newNames)								
			end
			
		
			if IsUndefined( rtnVal.OK )	
				rtnVal.OK = ok
				rtnVal.ErrMsg = errMsg
				rtnVal.ApiError = apiError
			end
			
			return rtnVal
		end

end
