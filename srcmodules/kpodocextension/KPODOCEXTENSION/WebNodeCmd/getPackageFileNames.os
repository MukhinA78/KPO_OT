package KPODOCEXTENSION::WebNodeCmd

public object getPackageFileNames inherits KPODOCEXTENSION::WebNodeCmd::WebNodeCmd
	
	override boolean fEnabled = True 
	override string fName = 'EDPM Expand package'
	override string fQueryString = 'func=ll&objID=%1&objAction=getPackageFileNames&nextURL=%2' 
	override integer fMenuSectionID = 8
	
	override function list _Nodetypes()
		
		return { $TypeFolder }
	end
	
	override function boolean _SubclassIsEnabled(object prgCtx, dynamic node, dynamic parent = Undefined)
		
		if IsDefined(parent) and parent.Name == 'Packages'
			return true
		end
		return false
	end
	
	override function string _QueryString(record args, dynamic node)
		
		return Str.Format(.fQueryString, node.dataId, Web.Escape(args.nextUrl))
	end
	
end
