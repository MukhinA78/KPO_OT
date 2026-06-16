package KPOPOSTPREAWARD::WebNoneCmds

public Object Scores inherits KPOPOSTPREAWARD::WebNoneCmds::WebNoneCmds
	override	Boolean	fEnabled = true
	override	String	fName = "Scores"
	//override	Boolean	fDataOnlyCommand = true
	override	Integer	fMenuSectionID = 4
	override	String	fQueryString = 'func=ll&objID=%1&objAction=Scores'
	override	Boolean	fIncludeNextURL = false
	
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
		
		return true
	end
end
