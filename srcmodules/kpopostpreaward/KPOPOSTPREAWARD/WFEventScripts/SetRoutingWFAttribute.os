package KPOPOSTPREAWARD::WFEventScripts

public object SetRoutingWFAttribute inherits KPOPOSTPREAWARD::WFEventScripts::EventScript
	public		String	fKPO_SetRoutingWFAttribute = 'KPO : MIVQ Set routing attribute.'
	override	Boolean	fEnabled = true
	
	public Script KPO_SetRoutingWFAttribute
		function assoc KPO_SetRoutingWFAttributeExecute( \
			Object		prgCtx, \
			WAPIWORK	work, \
			Integer		workID, \
			Integer		subWorkID, \
			Integer		taskID, \
			Integer		returnSubWorkID, \
			Integer		returnTaskID, \
			Dynamic		extraData = Undefined )
			
			Object	wapiCtx = prgCtx.WSession()
			
			dynamic cs = $KPOPostPreAward.Utils.getCommonSettings( prgCtx )
			if( !isDefined( cs ) )
				return assoc{ "ok" : false, "errMsg" : "Module KPOPostPreAward is't configured." }
			end
			Dynamic		currentTaskInfo = wapiCtx.LoadTaskStatus( \
								WorkID, \
								SubWorkID, \
								TaskID )
								
			if IsError( currentTaskInfo )
				return assoc{ "ok" : false, "errMsg" : Str.String( currentTaskInfo ) }
			end
			
			assoc attrVals, data
			data.Id = workID
			list attrDefs
			dynamic attrPack = undefined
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
				dynamic r
				boolean isUser = false, isExpeditor = false
				
				string routingAttributeName = Str.Trim( cs.routingAttributeName )
				routingAttributeName = Str.ReplaceAll( routingAttributeName, ' ', '_' )
				
				//WFAgreementTypeAttributeName
				string agreementTypeAttribute = Str.Trim( cs.WFAgreementTypeAttributeName )
				agreementTypeAttribute = Str.ReplaceAll( agreementTypeAttribute, ' ', '_' )
				for r in attrDefs
					
					if( r.Name == agreementTypeAttribute )
						integer initialDocID = currentTaskInfo[1].Work_CustomData.wfinitiation.DocID
						assoc	res = $PAWDATTRIBUTES.Utils.getAttrValue(
										prgCtx,
										initialDocID, cs.AttributesCategoryID,
										cs.AgreementTypeAttributeID )
						string agreementTypeValue = ""
						if( res.ok && res.value[ 1 ] != undefined )
							agreementTypeValue = res.value[ 1 ]
						end
						attrVals.( r.ID ).Values = { agreementTypeValue }
					end
					
					if( r.Name == routingAttributeName )
						isUser = $KPOPostPreAward.Utils.userIsExistInGroup( prgCtx, cs.UserRoleID, prgCtx.fUSession.fUserID )
						isExpeditor = $KPOPostPreAward.Utils.userIsExistInGroup( prgCtx, cs.ExpeditorRoleID, prgCtx.fUSession.fUserID )
						if( isUser && !isExpeditor )
							attrVals.( r.ID ).Values = { true }
						elseif( !isUser && isExpeditor )
							attrVals.( r.ID ).Values = { false }
						elseif( isUser && isExpeditor )
							return assoc{ "ok" : false, "errMsg" : "Performer belong to both groups (Users and Expeditors). It's not allowed." }
						else
							return assoc{ "ok" : false, "errMsg" : "Performer is not belong for required groups." }
						end
					end
				end
				
				//check Agreement type prefixes ( start )
				if( isExpeditor && isDefined( attrPack) && length( attrDefs ) > 0 )
					for r in attrDefs
						dynamic av = attrVals.( r.ID ).Values[1]
						if( r.Name == agreementTypeAttribute && 
							( str.trim( av ) in { 'AP/C', 'AP/S', 'AP/Z', 'AP/X' } ) <= 0 )
							return assoc{ "ok" : false, "errMsg" : "Sorry, You cant not initiate WF for this Agreement type." }
						end
					end
				end
				//check Agreement type prefixes ( finish )
				dynamic attrPkg = $WFMain.WFPackageSubsystem.GetItemByName( 'WFAttributes' )
				
				if ( IsDefined( attrPkg ) )
					assoc retVal = attrPkg._UpdateAttributes( prgCtx, data )
					if( !retVal.ok )
						return retVal
					end
				end
			end
			
			return assoc{"ok":true,"errMsg":""}
		end
		
	endscript
end