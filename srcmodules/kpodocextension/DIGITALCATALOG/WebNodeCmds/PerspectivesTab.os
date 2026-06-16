package DIGITALCATALOG::WebNodeCmds

public Object PerspectivesTab inherits DIGITALCATALOG::WebNodeCmds::WebNoneCmds
	override	Boolean	fEnabled = true
	override	String	fName = "PerspectivesTab"
	override	Integer	fMenuSectionID = 4
	override	String	fQueryString = 'func=ll&objID=%1&objAction=PerspectivesTab'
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
