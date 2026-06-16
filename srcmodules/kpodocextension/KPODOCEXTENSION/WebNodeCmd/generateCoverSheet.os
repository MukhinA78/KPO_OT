package KPODOCEXTENSION::WebNodeCmd

public object generateCoverSheet inherits KPODOCEXTENSION::WebNodeCmd::WebNodeCmd
	
	override boolean fEnabled = True 
	override string fName = 'EDPM generate cover sheet'
	override string fQueryString = 'func=ll&objID=%1&objAction=generateCoverSheet&nextURL=%2' 
	override integer fMenuSectionID = 8
	
	override function list _Nodetypes()
		
		return { $TypeCompoundDoc }
	end
	
	override function boolean _SubclassIsEnabled(\
		object	prgCtx,\				//	Program session.
		dynamic	node,\					//	WebNodes view row.
		dynamic	parent = Undefined )	//	WebNodes view row.
		
		/*
		dynamic userRec = prgCtx.fDbConnect.UserInfo()
		boolean isAdmin = ((userRec.UserPrivileges & UAPI.PRIV_PERM_BYPASS) == UAPI.PRIV_PERM_BYPASS)
		if not isAdmin
			return false
		end */
		
		if node.ExAtt1 == 'R'
			return false
		end
		
		assoc res = KPODOCEXTENSION::Utils::SysUtils.isControlledByType(prgCtx, node.DataID, {"CON1", "VEN", "CON3"})
		if res.ok and res.value
			return true
		end
		
		return false
	end
	
	override function string _QueryString(record args, dynamic node)
		
		return Str.Format(.fQueryString, node.dataId, Web.Escape(args.nextUrl))
	end
	
end
