package KPOTRANSMITTALEXTENSION::WebNodeCmd

public object CheckNotReceivedDocuments inherits KPOTRANSMITTALEXTENSION::WebNodeCmd::WebNodeCmd
	
	override boolean fEnabled = True 
	override string fName = 'EDPM Check Not Received Documents'
	override string fQueryString = 'func=ll&objID=%1&objAction=CheckNotReceivedDocuments&nextURL=%2' 
	override integer fMenuSectionID = 8
	
	override function list _Nodetypes()
		
		return { $TyppeDocument }
	end
	
	override function boolean _SubclassIsEnabled(object prgCtx, dynamic node, dynamic parent = Undefined)
		if  node.Name[:6] == '0. DDM' 
			return true
		end
		return false
	end
	
	override function string _QueryString(record args, dynamic node)
		
		return Str.Format(.fQueryString, node.dataId, Web.Escape(args.nextUrl))
	end

end