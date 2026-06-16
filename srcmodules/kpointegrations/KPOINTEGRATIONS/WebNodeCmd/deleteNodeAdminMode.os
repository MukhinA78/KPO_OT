package KPOINTEGRATIONS::WebNodeCmd

public object deleteNodeAdminMode inherits KPOINTEGRATIONS::WebNodeCmd::WebNodeCmd

	override	Boolean	fEnabled = TRUE
	override	Boolean	fIncludeNextURL = TRUE
	override	Integer	fMenuSectionID
	override	String	fName = "Delete ( admin mode )"
	override	Integer	fPerms
	override	String	fQueryString = "func=kpointegration.deleteNodeSADMmode&objID=%1"
	
	override script #'0 Setup'#	
		.fPerms = 0
		.fName = "Delete in admin mode"
		.fIncludeNextUrl = true
		.fMenuSectionId = 0
		.fQueryString = "func=kpointegration.deleteNodeADMmode&objID=%1"
		
	endscript
	
	override function List _Nodetypes()
		return	{ 144, 31066, 749 }
	end
	
	override function Boolean _SubclassIsEnabled( \
		Object	prgCtx,\				//	Program session.
		Dynamic	node,\					//	WebNodes view row.
		Dynamic	parent = Undefined )	//	WebNodes view row.
		
		if ( !IsDefined( prgCtx ) || !$LLIAPI.FactoryUtil.IsCreatable( prgCtx, $WebAdmin.WebAdminPrivilege.fID ) )
			return false 
		end
		
		return true
	end
end
