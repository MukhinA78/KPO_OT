package KPODOCEXTENSION::WebNodeCmd

public object EdpmCreateGeneration inherits KPODOCEXTENSION::WebNodeCmd::WebNodeCmd
	
	override boolean fEnabled = True
	override string fName = [KPODOCEXTENSION.Create_generation] //'Bind to workpack'
	override string fQueryString = 'func=ll&objType=%1&objAction=Create&sourceID=%2&parentID=%3'
	override boolean fIsPromoteable = false
	override integer fMenuSectionID = 8
	override boolean fIncludeNextURL = true
	
	override function list _Nodetypes()
		
		return { 136 }
	end
	
	override function boolean _SubclassIsEnabled(\
			object	prgCtx,\				//	Program session.
			dynamic	node,\					//	WebNodes view row.
			dynamic	parent = Undefined )	//	WebNodes view row.
			
		Boolean		enabled
		Object		dapiCtx = prgCtx.DSession()
		Object		webNode = $WebNode.WebNodes.GetItem( node.SubType )
		
		enabled = \
			( !webNode.LLNode().IsReleasedNode( dapiCtx, node ) ) && \
			( webNode.Generationed() ) && \
			( ( node.VersionNum > 0 ) || ( $ApplTypeCompoundDoc in webNode.LLNode().fApplTypes ) ) && \
			( $LLIAPI.FactoryUtil.IsCreatable( prgCtx, $TypeGeneration ) )
			
		if enabled
			assoc res = KPODOCEXTENSION::Utils::SysUtils.isControlledByType(prgCtx, node.DataID, {"CON1", "CON2", "CON3", "VEN", "KPO"})
			if !res.ok or !res.value
				enabled = false
			end
		end
		
		return enabled
	end
	
	override function String _QueryString(\
			Record		args, \
			Dynamic		node )
			
		object prgCtx = args.prgCtx
		assoc res = NICKNAME::NicknameUtils.FindNode(prgCtx, 'WORKPACKS_FOLDER')
		integer sourceWorkPack = res.OK ? res.Node.pID : node.ParentID
		string queryString = Str.Format( .fQueryString, $TypeGeneration, node.DataID, sourceWorkPack )
		return queryString
	end
end
