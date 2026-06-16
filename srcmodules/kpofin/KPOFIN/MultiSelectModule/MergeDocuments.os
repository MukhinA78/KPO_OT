package KPOFIN::MultiSelectModule

public object MergeDocuments inherits WEBNODE::MultiSelectModule
	override	Dynamic	fAction = "kpofin.mergeDocuments"
	override	String	fDisplayName = "Merge documents"
	override	Boolean	fEnabled = TRUE
	override	Dynamic	fName = "MergeDocuments"
	override	Integer	fOrder = 319
	override	String	fType = "mergedocuments"
	override	Boolean	fSingleSprite = TRUE
	override	Dynamic	fImageXPos = 3
	override	Dynamic	fImageYPos = 3
	override	String	fImageMap = "kpofin/img/merge_documents.gif"
	override	String	fSpriteCSSClass = ''
	
	override function Boolean IsEnabled(Object prgCtx = Undefined, 
										Record request = Undefined, 
										Assoc response = Undefined )
		
		
		Assoc res
		if( IsFeature( request, "node" ) )
			if request.node.pSubType != 136 //compound
				return FALSE
			end
			object llNode = $LLIAPI.LLNodeSubsystem.GetItem( request.node.pSubType )
			if isDefined( llNode ) && isNotError( llNode )
				res = llNode.IsEditable(prgCtx.DSession(), request.node, { $PModify | $PDelete})
				if !res.ok
					return FALSE
				end
				Dynamic settings = $KPOFIN.Utils.getSettings(prgCtx)
				if !(IsDefined(settings) && IsFeature(settings, "FinanceCompoundInvoicesClassificationID"))
					return FALSE
				end	
				res = $SSCOMMON.Utils.getNodeClassifications(prgCtx, request.node.pID)
				if !res.ok
					return FALSE
				end
				if settings.FinanceCompoundInvoicesClassificationID in res.value
					return TRUE
				else
					return FALSE
				end
			else
				return FALSE
			end
		end
		return FALSE

	end

end
