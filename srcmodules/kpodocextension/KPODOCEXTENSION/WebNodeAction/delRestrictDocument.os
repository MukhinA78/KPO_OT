package KPODOCEXTENSION::WebNodeAction

public Object delRestrictDocument inherits KPODOCEXTENSION::WebNodeAction::WebNodeAction
	
	override boolean fEnabled = True
	
	override function list _Nodetypes() 
		
		return { $TypeDocument }
		
	end
	
	override function Assoc _SubclassExecute(\
		Object		webNode,\
		Record		request )
		
		Assoc		response = ._NewResponse()
		Object prgCtx = $sscommon.Utils.getAdminPrgCtx()
		Dapinode	node = request.node
		
		assoc settings = $Kpodocextension.RestrictUtils.getRestrictedSettings( prgCtx )
		if( settings && settings.RestrictingClassificationID )
			
			$Classification.ClassificationUtils.RemoveClassifications( prgCtx,	node.pID, FALSE, { settings.RestrictingClassificationID }, {199, 196} )
			$PMEDOCATTACHMENTS.Utils.CopyPermissions( prgCtx, node.pID, settings.RestrictedFolderID )
		end
		
		response.location = request.NextURL
		return response
	end
end