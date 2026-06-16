package KPOINTEGRATIONS::NodeCallbacks::OTUserHome

public Object OTUserHome inherits KPOINTEGRATIONS::NodeCallbacks
	
	override	Boolean	fEnabled = true
	override	List	fSubTypes = {142}
	
	override function Assoc CBCreate(\
		Object			dapiCtx,\
		DAPINODE		node,\
		Assoc			createInfo,\
		Dynamic			context )
		
		Object	admPrgCtx = $SSCommon.Utils.getAdminPrgCtx()
				//,prgCtx = dapiCtx.fPrgCtx
		
		Object		llnode = $LLIApi.LLNodeSubsystem.GetItem( node.pSubType )
		
		// set public perm
		integer	perm
			perm |= $PRemoveNode |
			$PSee |
			$PSeeContents |
			$PModify |
			$PEditAtts |
			//$PEditPerms |
			$PDeleteVersions |
			$PDelete |
			$PCheckout |
			$PCreateNode
		
		assoc	result = $SAPDMUTILS.AccessUtils.PermissionsClearAll( admPrgCtx, node )
		result = $LLIApi.NodeUtil.WorldPermDisable( admPrgCtx.DSession(), node )
		llnode.NodeRightRemove( node, DAPI.PERMTYPE_GROUP )
		llnode.NodeRightRemove( node, DAPI.PERMTYPE_WORLD )
		//result = llnode.NodeRightUpdate( node, DAPI.PERMTYPE_WORLD, $WorldRight, 0 )
		result = llnode.NodeRightUpdate( node, DAPI.PERMTYPE_USER, node.pUSERID, perm )
		
		echo( result )
		
		return assoc{ "ok" : true, "errMsg" : "", "apiError" : "" }
	end
end
