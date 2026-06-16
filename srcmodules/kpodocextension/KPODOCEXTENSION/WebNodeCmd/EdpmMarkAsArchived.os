package KPODOCEXTENSION::WebNodeCmd

public object EdpmMarkAsArchived inherits KPODOCEXTENSION::WebNodeCmd::WebNodeCmd
	
	override boolean fEnabled = False
	override string fName = [KPODOCEXTENSION.MarkAsArchived]
	override string fQueryString = 'func=ll&objID=%1&objAction=EdpmMarkAsArchived&nextURL=%2'
	override boolean fIsPromoteable = false
	override integer fMenuSectionID = 8
	
	override function list _Nodetypes()
		
		return { $TypeCompoundDoc }
	end
	
	string fCurrentRevision
	
	override function boolean _SubclassIsEnabled(\
			object	prgCtx,\				//	Program session.
			dynamic	node,\					//	WebNodes view row.
			dynamic	parent = Undefined )	//	WebNodes view row.
		
		DAPINODE n = DAPI.getNodeById(prgCtx.DSession().fSession, node.DataID)
		if isError(n)
			prgCtx.DSession().checkError(n)
			return false
		end
		
		dynamic status = KPODOCEXTENSION::Utils::SysUtils.isControlledDocument(prgCtx, n.pID) 
		if status.ok
			return status.value
		else
			return false
		end
	end
	
	override function String _QueryString(\
			Record		args, \
			Dynamic		node )
			
		return Str.Format(.fQueryString, node.dataId, Web.Escape(args.nextUrl))
	end
	
end

