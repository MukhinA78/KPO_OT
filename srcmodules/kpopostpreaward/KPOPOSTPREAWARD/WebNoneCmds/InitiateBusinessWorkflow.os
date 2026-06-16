package KPOPOSTPREAWARD::WebNoneCmds

public Object InitiateBusinessWorkflow inherits OTSAPWKSP::InitiateBusinessWorkflow

	override function Boolean _SubclassIsEnabled(\
		Object	prgCtx,\
		Dynamic	node,\
		Dynamic	parent = Undefined )
		if( node.SubType == 800100 )
			return false
		end
		return true
	end
end
