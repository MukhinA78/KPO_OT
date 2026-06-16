package KPOPOSTPREAWARD::WebNoneCmds

public Object Classifications inherits KPOPOSTPREAWARD::WebNoneCmds::WebNoneCmds
	override	Boolean	fEnabled = true
	override	String	fName = "Classifications"
	//override	Boolean	fDataOnlyCommand = true
	override	Integer	fMenuSectionID = 4
	override	String	fQueryString = 'func=ll&objID=%1&objAction=Classifications'
	override	Boolean	fIncludeNextURL = TRUE
	
	override function List _Nodetypes()
		
		return	{ $TypePostAwardFeedBack }
	end
	
	override function List _CmdTypes()
		
		return	{ \
					'Info' \
				}
	end
	
	override function Boolean _SubclassIsEnabled(\
			Object	prgCtx,\
			Dynamic	node,\
			Dynamic	parent = Undefined )
		boolean isAdmin = $LLIAPI.FactoryUtil.IsCreatable( prgCtx, $WebAdmin.WebAdminPrivilege.fID )
		if( !isAdmin ) 
			return false
		else
			return true
		end
	end
end
