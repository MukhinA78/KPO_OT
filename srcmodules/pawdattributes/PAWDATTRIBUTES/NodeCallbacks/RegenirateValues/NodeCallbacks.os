package PAWDATTRIBUTES::NodeCallbacks::RegenirateValues

public object NodeCallbacks inherits LLIAPI::NodeCallbacks
	override	Boolean	fEnabled = true
	override	List	fSubTypes = {144, 136, 848, 0, 1, 31066, 128, 749, 751}
	
	// We have next the goals
	// 1.) Regenerate unique value if value alreaty specified other node.
	override function Assoc CBCreate( \
		Object		dapiCtx, \
		DAPINODE	node, \
		Assoc		createInfo, \
		Dynamic		context )
		
		Assoc		rtnVal = assoc{"ok":true, "errMsg":"", "apiError":undefined }
		
		dynamic		llnode, attrData, attrDefData, cat, attrDef, res
		list		defineDocCategories
		boolean		attrsIsFind = false
		llnode = $LLIApi.LLNodeSubsystem.GetItem( node.pSubType )
		if( IsError( llnode ) )
			return rtnVal
		end
		assoc nodeData = llnode.NodeCategoriesGet( node )
		if( nodeData.OK )
			attrData = nodeData.AttrData.fData
			attrDefData = nodeData.AttrData.fDefinitions
			defineDocCategories  = nodeData.AttrData.AttrGroupList()
			attrsIsFind = true
		else
			return rtnVal
		end
		boolean needUpdate = false
		if( attrsIsFind )
			for cat in defineDocCategories
				for attrDef in  attrDefData.( cat ).Children
					if( attrDef.Type == $PAWDATTRIBUTES_String_NickName )
						
						list _values = attrData.( cat ).Values[1].( attrDef.ID ).Values
						// checking the need for regeneration
						integer nodeID = node.pID
						string chSql =	"select top 1 * from LLAttrData " +
										"where abs(ID) <> abs(%1) and AttrType = %3 and ( ValStr = N'%2' or ValStr = N'N%2')" +
										" and DefID = %4 and AttrID = %5"
						string existValue = attrData.( cat ).Values[1].( attrDef.ID ).Values[1] 
						chSql = str.format( chSql, nodeID, existValue, $PAWDATTRIBUTES_String_NickName, cat[1],  attrDef.ID )
						res = $SSCOMMON.Utils.execSQL( dapiCtx.fPrgCtx, this, chSql, true )
						if( res.ok && length( res.data ) > 0 )
							
							_values = { 'N' + str.string( $PMEDOCATTACHMENTS.Utils.GeneraneUniqueNickNameNumber( dapiCtx.fPrgCtx ) ) }
							nodeData.AttrData.fData.( cat ).Values[1].( attrDef.ID ).Values = _values
							$Nickname.NicknameUtils.UpdateNickname( dapiCtx.fPrgCtx, node.pID, _values[1] )
							needUpdate = true
						end
					end
				end
			end
		end
		if( needUpdate )
			llnode.NodeCategoriesUpdate ( node, nodeData.AttrData )
		end
		return rtnVal
	end
	
	override function Assoc CBCopyPost( Object dapiCtx, DAPINODE node, Assoc copyInfo, Dynamic context )
		
		Assoc		rtnVal = assoc{"ok":true, "errMsg":"", "apiError":undefined }
		
		DAPINODE	newNode = copyInfo.NewNode
		Dynamic		cat, nodeData,
					attrData, defineDocCategories, attrDefData, attrDef,
					llnode = $LLIApi.LLNodeSubsystem.GetItem( newNode.pSubType )
		
		if( IsError( llnode ) )
			return rtnVal
		end
		nodeData = llnode.NodeCategoriesGet( newNode )
		if( nodeData.ok )
			if( isFeature( nodeData.AttrData, "fDefinitions" ) )
				attrData = nodeData.AttrData
				attrDefData = nodeData.AttrData.fDefinitions
				attrData = attrData.fData
				defineDocCategories  = nodeData.AttrData.AttrGroupList()
			end
		else
			return rtnVal
		end
		
		boolean needUpdate = false
		for cat in defineDocCategories
			for attrDef in  attrDefData.( cat ).Children
				if( attrDef.Type == $PAWDATTRIBUTES_String_NickName )
					
					list _values = { 'N' + str.string( $PMEDOCATTACHMENTS.Utils.GeneraneUniqueNickNameNumber( dapiCtx.fPrgCtx ) ) }
					nodeData.AttrData.fData.( cat ).Values[1].( attrDef.ID ).Values = _values
					$Nickname.NicknameUtils.UpdateNickname( dapiCtx.fPrgCtx, node.pID, _values[1] )
					needUpdate = true
				end
			end
		end 
		if( needUpdate )
			llnode.NodeCategoriesUpdate ( newNode, nodeData.AttrData )
		end
		
		return rtnval
	end
end