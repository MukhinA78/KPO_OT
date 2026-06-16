package PAWDATTRIBUTES::WebNodeCmd

public object ProcurmentsContractProfile inherits PAWDATTRIBUTES::WebNodeCmd::PAWDAttributesCmd 

	override	Boolean	fEnabled = TRUE
	override	Boolean	fIncludeNextURL = TRUE
	override	Integer	fMenuSectionID
	override	String	fName = [PAWDATTRIBUTES_HTML_LABEL.MailContractXLATEMsg]
	override	Integer	fPerms
	override	String	fQueryString = "func=pawdattributes.mailContract&objID=%1"
	
	override script #'0 Setup'#	
		.fPerms = 0
		.fName = [PAWDATTRIBUTES_HTML_LABEL.MailContractXLATEMsg]
		.fIncludeNextUrl = true
		.fMenuSectionId = 0
		.fQueryString = "func=pawdattributes.mailContract&objID=%1"
	endscript
	
	override function List _Nodetypes()
		return	{ 144 }
	end
	
	override function Boolean _SubclassIsEnabled(\
		Object	prgCtx,\
		Dynamic	node,\
		Dynamic	parent = Undefined )
		
		Dynamic		classification, classifications, settings
		
		if( node && IsNotError( node ) )
			settings = $PAWDATTRIBUTES.Utils.getProcurementContractsProfileCatSettings( prgCtx )
			if( settings && IsNotError( settings ) )
				
				classifications = $Doctemplates.Util.GetClassificationNodesByNodeId(prgCtx, node.DataID, TRUE)
				
				if( classifications.ok  && Length( classifications.data ) > 0 )
					for classification in classifications.data
						if ( classification.pID == settings.ContractDistributionAdministrationICPClass )
							return true;
						end
					end
				end
			end
		end
		
		return false
	end
end