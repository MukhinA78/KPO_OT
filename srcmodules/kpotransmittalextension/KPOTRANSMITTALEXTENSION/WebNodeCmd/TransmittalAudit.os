package KPOTRANSMITTALEXTENSION::WebNodeCmd

public object TransmittalAudit inherits WEBNODE::WebNodeCmd
	override	Boolean	fEnabled = true
	override	String	fName = "Transmittal audit"
	//override	Boolean	fDataOnlyCommand = true
	override	Integer	fMenuSectionID = -1
	override	String	fQueryString = 'func=ll&objID=%1&objAction=TransmittalAudit'
	override	Boolean	fIncludeNextURL = true
	
	override function List _Nodetypes()
		
		return	{ 31401 }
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
