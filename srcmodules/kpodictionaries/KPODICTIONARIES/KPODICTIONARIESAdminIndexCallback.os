package KPODICTIONARIES

public object KPODICTIONARIESAdminIndexCallback inherits WEBADMIN::AdminIndexCallback
	
	override	Boolean	fEnabled = true
	override function Assoc Execute(Object	prgCtx, Record	request)
		
		Dynamic		apiError
		String		errMsg
		Assoc		retVal
		Assoc		sections
		
		Boolean		ok = TRUE
		String		script_Name = request.SCRIPT_NAME
		Assoc		section_kpodictionaries = ._NewSection()
		
		section_kpodictionaries.anchorName = "kpodictionaries_"
		section_kpodictionaries.heading = [KPODICTIONARIES.HeaderSettings] 
		sections.(section_kpodictionaries.heading) = section_kpodictionaries
		//
		Assoc section_kpodictionaries_1 = ._NewSection()
		section_kpodictionaries_1.anchorHREF = script_Name + "?func=kpodictionaries.dbSettings"
		section_kpodictionaries_1.text = [KPODICTIONARIES.DictionarySettingsDescr]
		section_kpodictionaries_1.heading = "1. " + [KPODICTIONARIES.DictionarySettings]
		section_kpodictionaries.sections.(section_kpodictionaries_1.heading) = section_kpodictionaries_1
		//
		Assoc section_kpodictionaries_2 = ._NewSection()
		section_kpodictionaries_2.anchorHREF = script_Name + "?func=kpodictionaries.DictsAppV2"
		section_kpodictionaries_2.text = [KPODICTIONARIES.DictionarySetupDescr]
		section_kpodictionaries_2.heading = "2. " + [KPODICTIONARIES.DictionarySetup]
		section_kpodictionaries.sections.(section_kpodictionaries_2.heading) = section_kpodictionaries_2
		//
		Assoc section_kpodictionaries_3 = ._NewSection()
		section_kpodictionaries_3.anchorHREF = script_Name + "?func=kpodictionaries.DictionaryGlobalFuncSetup"
		section_kpodictionaries_3.text = [KPODICTIONARIES.DictionaryGlobalFuncSetupDescr]
		section_kpodictionaries_3.heading = "3. " + [KPODICTIONARIES.DictionaryGlobalFuncSetup]
		section_kpodictionaries.sections.(section_kpodictionaries_3.heading) = section_kpodictionaries_3 
		//
		Assoc section_kpodictionaries_4 = ._NewSection()
		section_kpodictionaries_4.anchorHREF = script_Name + "?func=kpodictionaries.LiveSearchSetup"
		section_kpodictionaries_4.text = [KPODICTIONARIES.MapDictionariesFieldForLiveSearchSetup]
		section_kpodictionaries_4.heading = "4. " + [KPODICTIONARIES.MapDictionariesFieldForLiveSearchSetup]
		section_kpodictionaries.sections.(section_kpodictionaries_4.heading) = section_kpodictionaries_4
		//
		Assoc section_kpodictionaries_5 = ._NewSection()
		section_kpodictionaries_5.anchorHREF = script_Name + "?func=kpodictionaries.EditAccssesGroups"
		section_kpodictionaries_5.text = [KPODICTIONARIES.AccesGroupForEditDictsContentSetup]
		section_kpodictionaries_5.heading =  "5. " + [KPODICTIONARIES.AccesGroupForEditDictsContentSetup]
		section_kpodictionaries.sections.(section_kpodictionaries_5.heading) = section_kpodictionaries_5
		//
		Assoc section_kpodictionaries_6 = ._NewSection()
		section_kpodictionaries_6.anchorHREF = script_Name + "?func=kpodictionaries.MultiDictRegionsSettings"
		section_kpodictionaries_6.text = [KPODICTIONARIES.AdditionalMultiDictRegionsSettings]
		section_kpodictionaries_6.heading =  "6. " + [KPODICTIONARIES.AdditionalMultiDictRegionsSettings]
		section_kpodictionaries.sections.(section_kpodictionaries_6.heading) = section_kpodictionaries_6
		//
		Assoc section_kpodictionaries_7 = ._NewSection()
		section_kpodictionaries_7.anchorHREF = script_Name + "?func=kpodictionaries.UserAccessRightsGonfigure"
		section_kpodictionaries_7.text = [KPODICTIONARIES.UserAccessRightsGonfigure]
		section_kpodictionaries_7.heading =  "7. " + [KPODICTIONARIES.UserAccessRightsGonfigure]
		section_kpodictionaries.sections.(section_kpodictionaries_7.heading) = section_kpodictionaries_7
		//
		Assoc section_kpodictionaries_8 = ._NewSection()
		section_kpodictionaries_8.anchorHREF = script_Name + "?func=kpodictionaries.IntegrationSettings"
		section_kpodictionaries_8.text = [KPODICTIONARIES.IntegrationSettings]
		section_kpodictionaries_8.heading =  "8. " + [KPODICTIONARIES.IntegrationSettings]
		section_kpodictionaries.sections.(section_kpodictionaries_8.heading) = section_kpodictionaries_8
		//
		if (IsUndefined(retVal.ok))
			
			retVal.ok = ok
			retVal.apiError = apiError
			retVal.errMsg = errMsg
			retVal.sections = sections
		end
		return retVal
	end
end
