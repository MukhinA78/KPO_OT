package KPOPOSTPREAWARD::WFPerformerEventScripts

public object SetUserManagerAssign inherits KPOPOSTPREAWARD::WFPerformerEventScripts::WFPerformerEventScript
	public		String	fSetUserManagerAssign = 'KPO : MIVQ Set user manager assign.'
	override	Boolean	fEnabled = true
	public		String  fAdditionalParams
	script SetUserManagerAssign
		function Integer SetUserManagerAssign( \
			Object		prgCtx, \
			WAPIWORK	work, \
			Integer		workID, \
			Integer		subWorkID, \
			Integer		taskID, \
			Integer		returnSubWorkID, \
			Integer		returnTaskID, \
			Integer		performerID = Undefined )
			
			Object	admPrgCtx = $SSCommon.Utils.getAdminPrgCtx()
			Object	wapiCtx = prgCtx.WSession()
			object	dapiCtx	= prgCtx.DSession()
			dynamic cs = $KPOPostPreAward.Utils.getCommonSettings( prgCtx )
			if( !isDefined( cs ) )
				return undefined
			end
			
			assoc attrVals, data
			list attrDefs
			dynamic previewPerformer, attrPack = undefined
			recarray	workPackages = $WFMain.WAPIPkg.LoadWorkData( prgCtx, work )
			if !isError( workPackages ) && isDefined( workPackages ) && Length( workPackages ) > 0
				dynamic pack
				for pack in workPackages
					//Object dataType = $WFMain.WFPackageSubsystem.GetItem( { pack.TYPE, pack.SUBTYPE } )
					if( pack.Type == 1 and pack.SubType == 3 ) //attributes
						data.content = pack.USERDATA.Content
						attrDefs = data.content.RootSet.Children
						attrVals = data.content.RootSet.ValueTemplate.Values[ 1 ]
						attrPack = pack
						break
					end
				end
			end
			
			if( isDefined( attrPack) && length( attrDefs ) > 0 )
				
				string	routingAttributeName = Str.Trim( cs.UserStepPerformerAttributeName )
						routingAttributeName = Str.ReplaceAll( routingAttributeName, ' ', '_' )
				dynamic r
				for r in attrDefs
					if( r.Name == routingAttributeName )
						previewPerformer = attrVals.( r.ID ).Values[ 1 ]
					end
				end
			end
			
			integer depGrID = $KPOPostPreAward.Utils.getPerformerDepartment( prgCtx, cs, previewPerformer )
			
			if( depGrID )
				
				Dynamic		currentTaskInfo = wapiCtx.LoadTaskStatus( \
								WorkID, \
								SubWorkID, \
								TaskID )
								
				if IsError( currentTaskInfo )
					return undefined
				end
				
				integer	mainDocID = currentTaskInfo[1].Work_CustomData.wfinitiation.DocID
				dapinode mainDoc = DAPI.GetNodeByID(dapiCtx.fSession, DAPI.BY_DATAID, mainDocID)
				if isUndefined( mainDoc ) or isError ( mainDoc )
					
					return undefined
				end
				
				if isUndefined( mainDoc ) or isError ( mainDoc )
			
					return undefined
				end
				assoc mainNodeCatData = $DOCTEMPLATES.Util.GetCategoriesForNode( prgCtx, mainDoc, TRUE )
				if !mainNodeCatData.ok
					return undefined
				end
				
				dynamic attrData = mainNodeCatData.AttrData
				if( isUndefined( .fAdditionalParams ) )
					return undefined
				end
				dynamic cnAattrID = cs.ContractNumberAttributeID
				dynamic performedUMID = cs.PerformedManagerUserAttributeID
				
				assoc mainNodeAttrFBValues = $SSCOMMON.Utils.GetAttrValues( attrData, cs.FeedBackCategoryID )
				assoc mainNodeAttrValues = $SSCOMMON.Utils.GetAttrValues( attrData, cs.AttributesCategoryID )
				
				if!(isFeature(mainNodeAttrValues, cnAattrID ) )
					return undefined
				end
				
				dynamic cnAattrValue = mainNodeAttrValues.( cnAattrID )[ 1 ]
				dynamic performedUMAttrValue = mainNodeAttrFBValues.( performedUMID )[ 1 ]
				
				if( performedUMAttrValue )
					return $KPOPostPreAward.Utils.getUMRoleGroup( admPrgCtx, depGrID, performedUMAttrValue, cs )
				end
					
				if( .fAdditionalParams != "fromContract" )
					
					assoc	FPalOwnerData = $KPOPostPreAward.Utils.GetVendorFPALFromSAP( prgCtx, Str.Trim( cnAattrValue ) )
					if( !FPalOwnerData.ok )
						return undefined
					end
					Dynamic		ss	=	$KPOPOSTPREAWARD.Utils.getSAPSettings( prgCtx )
					string uLogin = FPalOwnerData.SAPreturn.( ss.OutputParamName2 )
					Object	aPrgCtx = $sscommon.Utils.getAdminPrgCtx()
					dynamic	coData = $KPOPOSTPREAWARD.Utils.GetUserByLoginName( aPrgCtx, uLogin )
					
					if( coData.ok )
						return coData.data.ID
					end
					return undefined
				else
					return $KPOPostPreAward.Utils.getManagerGroup( prgCtx, depGrID )
				end
			else
				return undefined
			end
		end
	endscript
end
