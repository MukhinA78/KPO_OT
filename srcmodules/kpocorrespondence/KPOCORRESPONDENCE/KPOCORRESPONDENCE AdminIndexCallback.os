package KPOCORRESPONDENCE

public object #'KPOCORRESPONDENCE AdminIndexCallback'# inherits WEBADMIN::AdminIndexCallback
	override	Boolean	fEnabled = TRUE

	override function Assoc Execute( \
				Object	prgCtx, \
				Record	request )
				
				Dynamic		apiError
				String		errMsg
				Assoc		retVal
				Assoc		sections	
				
				Boolean		ok = TRUE
				String		scriptName = request.SCRIPT_NAME	
				Assoc		section_kpocorrespondence = ._NewSection()
				
				section_kpocorrespondence.anchorName = "kpocorrespondence_"
				section_kpocorrespondence.heading = [KPOCORRESPONDENCE.HeaderSettings]
				sections.( section_kpocorrespondence.heading ) = section_kpocorrespondence
					
				Assoc section_kpocorrespondence_1 = ._NewSection()
				section_kpocorrespondence_1.anchorHREF = scriptName + "?func=kpocorrespondence.AFESetup"
				section_kpocorrespondence_1.text = [KPOCORRESPONDENCE.AFESetupDescr]
				section_kpocorrespondence_1.heading = [KPOCORRESPONDENCE.AFESetupTitle]
				section_kpocorrespondence.sections.( section_kpocorrespondence_1.heading ) = section_kpocorrespondence_1
				
				Assoc section_kpocorrespondence_2 = ._NewSection()
				section_kpocorrespondence_2.anchorHREF = scriptName + "?func=kpocorrespondence.AFEAgentSetup"
				section_kpocorrespondence_2.text = [KPOCORRESPONDENCE.AFEAgentSetupDescr]
				section_kpocorrespondence_2.heading = [KPOCORRESPONDENCE.AFEAgentSetupTitle]
				section_kpocorrespondence.sections.( section_kpocorrespondence_2.heading ) = section_kpocorrespondence_2
				
				Assoc section_kpocorrespondence_3 = ._NewSection()
				section_kpocorrespondence_3.anchorHREF = scriptName + "?func=kpocorrespondence.CorrSetup"
				section_kpocorrespondence_3.text = [KPOCORRESPONDENCE.CorrSetupDescr]
				section_kpocorrespondence_3.heading = [KPOCORRESPONDENCE.CorrSetupTitle]
				section_kpocorrespondence.sections.( section_kpocorrespondence_3.heading ) = section_kpocorrespondence_3
				
				Assoc section_kpocorrespondence_4 = ._NewSection()
				section_kpocorrespondence_4.anchorHREF = scriptName + "?func=kpocorrespondence.DBSettings"
				section_kpocorrespondence_4.text = [KPOCORRESPONDENCE.DBSettings]
				section_kpocorrespondence_4.heading = [KPOCORRESPONDENCE.DBSettings]
				section_kpocorrespondence.sections.( section_kpocorrespondence_4.heading ) = section_kpocorrespondence_4
					
				if ( IsUndefined( retVal.ok ) )
						
					retVal.ok = ok
					retVal.apiError = apiError
					retVal.errMsg = errMsg
					retVal.sections = sections		
				end
				
				return retVal
			end

end
