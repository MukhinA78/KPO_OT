package KPOPOSTPREAWARD::NodeCallbacks::Create

public Object CreatePostAwardFeedBack inherits KPOPOSTPREAWARD::NodeCallbacks::NodeCallbacks

	override	List	fSubTypes = {800100}
	override	Boolean	fEnabled = true
	
	
	override function Assoc CBCreate(\
		Object			dapiCtx,\
		DAPINODE		node,\
		Assoc			createInfo,\
		Dynamic			context )
		
		//Set permissions
		Object prgCtx = $sscommon.Utils.getAdminPrgCtx()
		string prefix = str.format( "Performer: %1(%2), callback[%3] :: ", 
			dapiCtx.fPrgCtx.fUSession.fUserName, dapiCtx.fPrgCtx.fUSession.fUserId,
			"KPOPOSTPREAWARD::NodeCallbacks::Create->CBCreate" )
		
		$SAPDMUTILS.AccessUtils.PermissionsClearAll( prgCtx, node )
		assoc cs = $KPOPostPreAward.Utils.getCommonSettings( prgCtx )
		if( isUndefined( cs ) )
			return assoc{ "ok" : false, "errMsg" : "Incorrect common settings for module KPOPOSTPREAWARD" }
		end
		$KPOPostPreAward.Utils.SetInitialPermissions( dapiCtx.fPrgCtx, node, cs )
		
		if( $KPOPOSTPREAWARD.fLoging )
			$KPOPOSTPREAWARD.log( prefix + str.format( "PostAward template ( %1 ) successfully created.", node.pName ) )
		end
		return assoc{ "ok" : true, "errMsg" : "" }
	end
	
	override function Assoc CBCategoriesUpdatePost(\
		Object			dapiCtx,\
		DAPINODE		node,\
		Assoc			updateInfo,\
		Dynamic			context )
		Object prgCtx = $sscommon.Utils.getAdminPrgCtx()
		
		assoc cs = $KPOPostPreAward.Utils.getCommonSettings( prgCtx )
		if( isUndefined( cs ) )
			return assoc{ "ok" : false, "errMsg" : "Incorrect common settings for module KPOPOSTPREAWARD" }
		end
		assoc ss = $KPOPostPreAward.Utils.getSAPSettings( prgCtx )
		if( isUndefined( ss ) )
			return assoc{ "ok" : false, "errMsg" : "Incorrect SAP settings for module KPOPOSTPREAWARD" }
		end
		
		
		dynamic key, item
		string contractNumber
		
		object llNode = $LLIAPI.LLNodeSubsystem.GetItem( math.abs(node.pSubType ) )
		
		if !isDefined( llNode )
			return assoc{ "ok" : false, "errMsg" : "Error get llnode for node or parent." }
		end
		assoc nodeData = llnode.NodeCategoriesGet( node )
		
		if( !nodeData.ok || !isFeature( nodeData, 'AttrData') )
			return assoc{ "ok" : false, "errMsg" : "Error get attrData." }
		end
		
		dynamic FPALVal
		for key in assoc.keys( nodeData.AttrData.fData )
			if( key[ 1 ] == cs.AttributesCategoryID )
				for item in nodeData.AttrData.fData.( key ).Values[1]
					
					if ( item.ID == cs.ContractNumberAttributeID )
						contractNumber = item.Values[ 1 ]
						break
					end
				end
			elseif( key[ 1 ] == cs.FeedBackCategoryID )
				for item in nodeData.AttrData.fData.( key ).Values[1]
					
					if ( item.ID == cs.FPALAttributeID )
						FPALVal = item.Values[ 1 ]
						break
					end
				end
			end
		end
		
		// call SAP
		
		if( contractNumber && !FPALVal )
			
			assoc FPalOwnerData = $KPOPostPreAward.Utils.GetVendorFPALFromSAP( prgCtx, contractNumber )
			if( FPalOwnerData.ok )
				string fVal = ""
				string fDescrVal = ""
				dynamic f
				integer i = 1
				for f in FPalOwnerData.SAPreturn.( ss.OutputParamName )
					if( i > 1 )
						fVal += ", "
						fDescrVal += ", "
					end
					fVal += f.FPAL
					fDescrVal += f.FPAL + " : " + f.FPAL_NAME
					i+=1
				end
				if( isUndefined( fVal ) || fVal == "" )
					fVal = "N/A"
				end
				if( isUndefined( fDescrVal ) || fDescrVal == "" )
					fDescrVal = "N/A"
				end
				
				$SSCOMMON.Utils.SetAttrValue(
							nodeData.AttrData,
							cs.FeedBackCategoryID,
							cs.FPALAttributeID,
							fVal )
				$SSCOMMON.Utils.SetAttrValue(
							nodeData.AttrData,
							cs.FeedBackCategoryID,
							cs.FPALDescrAttributeID,
							fDescrVal )
				
			end
			
			assoc res = llNode.NodeCategoriesUpdate( node, nodeData.AttrData )
			
			if( !res.ok )
				return res
			end
		end
		
		return assoc{ "ok" : true, "errMsg" : "" }
	end
end