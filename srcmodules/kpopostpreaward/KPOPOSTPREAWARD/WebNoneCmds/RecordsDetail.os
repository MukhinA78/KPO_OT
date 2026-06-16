package KPOPOSTPREAWARD::WebNoneCmds

public Object RecordsDetail inherits KPOPOSTPREAWARD::WebNoneCmds::WebNoneCmds
	override	Boolean	fEnabled = true
	override	String	fName = "RecordsDetail"
	//override	Boolean	fDataOnlyCommand = true
	override	Integer	fMenuSectionID = 4
	override	String	fQueryString = 'func=ll&objID=%1&objAction=RecordsDetail'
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
		
		return false
	end
end
