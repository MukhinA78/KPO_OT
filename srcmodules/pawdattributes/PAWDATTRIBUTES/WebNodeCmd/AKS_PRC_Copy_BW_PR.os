package PAWDATTRIBUTES::WebNodeCmd

public object AKS_PRC_Copy_BW_PR inherits PAWDATTRIBUTES::WebNodeCmd::PAWDAttributesCmd 
	
	override	Boolean	fEnabled = TRUE
	override	Boolean	fIncludeNextURL = TRUE
	override	Integer	fMenuSectionID
	override	String	fName = [PAWDATTRIBUTES_HTML_LABEL.CopyBWStructureXLATEMsg]
	override	Integer	fPerms 
	override	String	fQueryString = "func=pawdattributes.copyBWStructure&objID=%1"
	
	override script #'0 Setup'#	
		.fPerms = 0
		.fName = [PAWDATTRIBUTES_HTML_LABEL.CopyBWStructureXLATEMsg]
		.fIncludeNextUrl = true
		.fMenuSectionId = 0
		.fQueryString = "func=pawdattributes.copyBWStructure&objID=%1"
	endscript
	
	override function List _Nodetypes()
		return	{ 848, 0 }
	end
	
	override function Boolean _SubclassIsEnabled(\
		Object	prgCtx,\
		Dynamic	node,\
		Dynamic	parent = Undefined )
		
		Dynamic settings = CAPI.IniGet( prgCtx.fDbConnect.fLogin, 'PAWDATTRIBUTES', 'AksPrcCopyBWPRSettings' )
		DAPINODE currentNode = DAPI.GetNodeByID(  prgCtx.fDSession.fSession, node.DataID )
		Dynamic catData
		Dynamic docCategories
		Dynamic category
		
		if( settings && IsNotError( settings ))
			catData = $DOCTEMPLATES.Util.GetCategoriesForNode(prgCtx, currentNode, true)
			
			if( catData.ok )
				docCategories = catData.attrData.AttrGroupList();
				if( docCategories && Length( docCategories ) > 0)
					for category in docCategories
						if ( category[1] == settings.permitedCategory )
							
							Integer	dualBindersGroupID = ( Type( settings.DualBindersGroupID ) == StringType )? Str.StringToValue( settings.DualBindersGroupID ): settings.DualBindersGroupID
							Dynamic userGroups = $PAWDATTRIBUTES.Utils.getUserGroups( prgCtx, prgCtx.fUSession.fUserId )
							
							if( dualBindersGroupID && IsFeature( userGroups, DualBindersGroupID) ) 
								return true
							end
							
							break
						end
					end
				end
			end
		end
		
		return false
	end
end