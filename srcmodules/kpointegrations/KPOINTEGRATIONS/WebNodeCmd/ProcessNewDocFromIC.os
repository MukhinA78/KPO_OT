package KPOINTEGRATIONS::WebNodeCmd

public object ProcessNewDocFromIC inherits KPOINTEGRATIONS::WebNodeCmd::WebNodeCmd
	override	Boolean	fEnabled = TRUE
	override	Dynamic	fName = "Process from IC"
	override	Integer	fMenuSectionID = 2
	override	String	fQueryString = 'func=kpointegrations.ProcessNewDocFromIC&nodeID=%1'
	override	Boolean	fIncludeNextURL = TRUE
	
	override function List _Nodetypes()
	
		return	{ 144 }
	end
	
	override function String _QueryString(\
		Record		args, \
		Dynamic		node )
		
		String		queryString
		
		queryString = Str.Format( .fQueryString, node.dataID )
		
		return queryString
	end
	
	override function Boolean _SubclassIsEnabled(\
		Object	prgCtx,\				//	Program session.
		Dynamic	node,\					//	WebNodes view row.
		Dynamic	parent = Undefined )	//	WebNodes view row.
		Assoc res
		
		res = $KPOINTEGRATIONS.ICUtils.getICSettings(prgCtx)
		if !res.ok
			return false
		end
		RecArray settings = res.data
		//check path by parent nickname
		if !($KPOINTEGRATIONS.ICUtils.checkDocPath(prgCtx, node.ParentID, res))
			return false
		end
		//check edit permissions
		object llNode = $LLIAPI.LLNodeSubsystem.GetItem( node.SubType )
		if isDefined( llNode ) && isNotError( llNode )
			res = llNode.IsEditable(prgCtx.DSession(), node, { $PModify })
			if !res.ok
				return FALSE
			end
		else
			return false
		end
		//check two categories in node: source and target
		dapinode nodeAsDapinode = DAPI.GetNodeById( prgCtx.DSession().fSession, DAPI.BY_DATAID, node.DataID )
		if( isError( nodeAsDapinode ) )
			return false
		end
		
		Assoc nodeData
		nodeData = llnode.NodeCategoriesGet( nodeAsDapinode )
		List defineDocCategories
		if( nodeData.OK )
			defineDocCategories  = nodeData.AttrData.AttrGroupList()
			List categoryDefinition, categoryDefinitionWithoutVers = {}
			for categoryDefinition in defineDocCategories
				categoryDefinitionWithoutVers = {@categoryDefinitionWithoutVers, categoryDefinition[1]}
			end
			if settings[1].Attr_FromCategory in categoryDefinitionWithoutVers &&
				settings[1].Attr_ToCategory in categoryDefinitionWithoutVers
				
				return true
			else
				return false
			end
		else
			return false
		end
		
		return true
	end
end