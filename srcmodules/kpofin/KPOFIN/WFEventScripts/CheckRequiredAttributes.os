package KPOFIN::WFEventScripts

public object CheckRequiredAttributes inherits KPOFIN::WFEventScripts::EventScripts
	public		String	fKPO_CheckRequiredAttributesForFCApproval = 'KPO FIN: Check required attributes for FC Approval'
	override	Boolean	fEnabled = true
	
	public script KPO_CheckRequiredAttributesForFCApproval
	
		function assoc KPO_CheckRequiredAttributesForFCApproval( \
			Object		prgCtx, \
			WAPIWORK	work, \
			Integer		workID, \
			Integer		subWorkID, \
			Integer		taskID, \
			Integer		returnSubWorkID, \
			Integer		returnTaskID, \
			Dynamic		extraData = Undefined )
			
			
			dynamic dispositionData = $WFMain.WAPIPkg.GetDispositionData( prgCtx,	workID,	taskID )
			string disposition = dispositionData[1].Value
			if( disposition == 'Cancel' )
				return assoc{"ok" : true, "errMsg" : "" } 
			end
			recarray	workPackages = $WFMain.WAPIPkg.LoadWorkData( prgCtx, work )
			
			assoc userData, attrVals
			list attrDefs
			dynamic r
			if !isError( workPackages ) && isDefined( workPackages ) && Length( workPackages ) > 0
				for r in workPackages
					Object dataType = $WFMain.WFPackageSubsystem.GetItem( { r.TYPE, r.SUBTYPE } )
					if ( IsDefined( dataType ) )
						if( dataType.OSName == 'WFAttributes' )
							userData = r.USERDATA
							attrDefs = userData.StepData.AttrDefinition.Children
							attrVals = userData.StepData.AttrData.Values[ 1 ]
						end
					end
				end
			end
			for r in attrDefs
				if( r.Name in { "Doc_type", "Category_of_Memo" } )
					if( isUndefined( attrVals.( r.ID ).Values[ 1 ] ) )
						return assoc{ "ok":false, "errMsg" : str.format( "Attribute (%1) isn't filled.", r.DisplayName ) }
					end
				end
			end
			
			return assoc{"ok" : true, "errMsg" : "" }
		end
	endscript
end