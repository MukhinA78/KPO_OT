package KPOPOSTPREAWARD::WFPerformerEventScripts

public object SetUserAssign inherits KPOPOSTPREAWARD::WFPerformerEventScripts::WFPerformerEventScript
	public		String	fSetUserAssign = 'KPO : MIVQ Set user assign.'
	override	Boolean	fEnabled = true
	script SetUserAssign
		function Integer SetUserAssign( \
			Object		prgCtx, \
			WAPIWORK	work, \
			Integer		workID, \
			Integer		subWorkID, \
			Integer		taskID, \
			Integer		returnSubWorkID, \
			Integer		returnTaskID, \
			Integer		performerID = Undefined )
			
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
				return $KPOPostPreAward.Utils.getUserGroup( prgCtx, depGrID )
			else
				return undefined
			end
		end
	endscript
end
