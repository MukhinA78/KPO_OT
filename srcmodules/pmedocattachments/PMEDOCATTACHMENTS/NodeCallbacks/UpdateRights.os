package PMEDOCATTACHMENTS::NodeCallbacks

public object UpdateRights inherits PMEDOCATTACHMENTS::NodeCallbacks::NodeCallbacks
	override 	Boolean fEnabled = true
	override	List fApplTypes = {144}
	override function Assoc CBRightsUpdatePost( \
		Object		dapiCtx, \
		DAPINODE	node, \
		List		changeList, \
		Assoc		permFlags )
	
		Assoc		rtnVal
		String		errMsg
		Dynamic		apiError
		
		Boolean		ok = TRUE
		Object		prgCtx = $sscommon.Utils.GetAdminPrgCtx()//dapiCtx.fPrgCtx
		Assoc 		permAssoc
		if( node &&  node.pID )
			permAssoc = $PMEDOCATTACHMENTS.Utils.setAttachPermission( prgCtx, node.pID )
			if !permAssoc.ok
				ok = FALSE
				errMsg = permAssoc.errMsg
			end
		end
		rtnVal.OK = ok
		rtnVal.ErrMsg = errMsg
		rtnVal.ApiError = apiError
		
		return rtnVal
	end
end
