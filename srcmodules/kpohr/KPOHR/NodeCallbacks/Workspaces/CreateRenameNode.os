package KPOHR::NodeCallbacks::Workspaces

public object CreateRenameNode inherits KPOHR::NodeCallbacks
	
	override	Boolean	fEnabled = true
	override	List	fSubTypes = {144, 848} // Document, Workspace
	
	override function Assoc CBMovePost( \
		Object		dapiCtx, \
		DAPINODE	node, \
		Assoc		moveInfo, \
		Dynamic		context )
		
		// add check for Admin for massive upgrade categories without renaming
		//if dapiCtx.fSession.Login.UserID == 1000
		//	return assoc{ "ok":true, "errMsg":"", "ApiError":"" }
		//end
		
		if Math.Abs(node.pVolumeID) == Math.Abs($Doctemplates.fDocTemplateVolID)
			return assoc{ "ok":true, "errMsg":"" } //we check if this node is template
		end
		
		//Object prgCtx = $sscommon.Utils.GetAdminPrgCtx()
		Object prgCtx = dapiCtx.fPrgCtx
		dynamic res = $KPOHR.Utils.GetEmployeeRegisterSettings( prgCtx )
			
		if IsUndefined( res ) or IsError( res )
			return assoc{ "ok":false, "errMsg":"Cannot read settings 'kpohr > Employee register settings'"}
		end
		
		Assoc	settings = Assoc.Copy(res)
		
		Object	llNode = $LLIApi.LLNodeSubsystem.GetItem( node.pSubtype )
		
		if( isNotError( llNode ) )
			Assoc	nodeData = llnode.NodeCategoriesGet( node )
			if( nodeData.ok )
				$KPOHR.Utils.doRenameEmployee( prgCtx, node,  nodeData.attrData, settings )
			end
		end
		
		return assoc{ "ok":true, "errMsg":"" }
	end
end