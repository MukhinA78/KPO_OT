package KPODOCEXTENSION::WebNodeAction

public Object setRestrictDocument inherits KPODOCEXTENSION::WebNodeAction::WebNodeAction
	
	override boolean fEnabled = True
	
	override function list _Nodetypes() 
		
		return { $TypeDocument }
		
	end
	
	override function Assoc _SubclassExecute(\
		Object		webNode,\
		Record		request )

		Assoc			response = ._NewResponse()
		
		Object prgCtx = $sscommon.Utils.getAdminPrgCtx()
		Dapinode node = DAPI.GetNodeByID( prgCtx.DSession().fSession, DAPI.BY_DATAID, request.node.pID )
		
		assoc settings = $Kpodocextension.RestrictUtils.getRestrictedSettings( prgCtx )
		if( settings && settings.RestrictingClassificationID )
			$CLASSIFICATION.ClassificationUtils.ApplyClassifications( prgCtx,node.pID, { settings.RestrictingClassificationID }, { 199, 196 } )
			
			object	llNode = $LLIAPI.LLNodeSubsystem.GetItem( node.pSubType )
			llnode.NodeRightRemove( node, DAPI.PERMTYPE_USER )
			llnode.NodeRightRemove( node, DAPI.PERMTYPE_GROUP )
			llnode.NodeRightRemove( node, DAPI.PERMTYPE_WORLD )
			$Sapdmutils.AccessUtils.PermissionsClearAll( prgCtx, node )
			
			Integer	perm = $PSee | $PSeeContents | $PModify | $PEditAtts | $PCheckout | $PCreateNode | $PDelete | $PDeleteVersions
			
			Assoc	addEntry = Assoc.CreateAssoc()
			addEntry.Type = $LLIApi.UpdateRightAdd	//	Add ACL.
			addEntry.PermType = DAPI.PERMTYPE_ACL
			addEntry.RightID = settings.restrictGroupID
			addEntry.Permissions = perm
				
			List changeList = { addEntry }
			llnode.NodeRightsUpdate( node, changeList )
		end
		response.location = request.NextURL
		return response
	end
end