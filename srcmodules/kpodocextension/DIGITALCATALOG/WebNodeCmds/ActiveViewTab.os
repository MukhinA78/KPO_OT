package DIGITALCATALOG::WebNodeCmds

public Object ActiveViewTab inherits DIGITALCATALOG::WebNodeCmds::WebNoneCmds
	override	Boolean	fEnabled = true
	override	String	fName = "ActiveViewTab"
	override	Integer	fMenuSectionID = 4
	override	String	fQueryString = 'func=ll&objID=%1&objAction=ActiveViewTab'
	override	Boolean	fIncludeNextURL = TRUE
	
	override function List _Nodetypes()
		
		return	{ $TypeCompoundDoc }
	end
	
	override function List _CmdTypes()
		
		return	{ \
					'Info' \
				}
	end
end
