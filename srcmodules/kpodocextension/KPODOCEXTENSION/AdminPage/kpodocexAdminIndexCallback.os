package KPODOCEXTENSION::AdminPage

public object kpodocexAdminIndexCallback inherits WEBADMIN::AdminIndexCallback
	
	override boolean fEnabled = True
	
	override function Assoc Execute(Object prgCtx, Record request)
		
		dynamic apiError
		string errMsg
		assoc retVal
		assoc sections
		
		boolean ok = true
		string scriptName = request.SCRIPT_NAME
		
		//	Section 1.
		assoc section_kpodocextension = ._NewSection()
		section_kpodocextension.anchorName = "kpodocextension_"
		section_kpodocextension.heading = 'KPO: EDPM Docextension'
		sections.( section_kpodocextension.heading ) = section_kpodocextension
		
		// Section 1.1
		assoc section_kpodocextension_1 = ._NewSection()
		section_kpodocextension_1.anchorHREF = scriptName + "?func=kpodocex.UpdateCache"
		section_kpodocextension_1.heading = 'Update cache'
		section_kpodocextension_1.text = 'Update document information cache'
		section_kpodocextension.sections.( section_kpodocextension_1.heading ) = section_kpodocextension_1
		
		// Section 1.2
		assoc section_kpodocextension_2 = ._NewSection()
		section_kpodocextension_2.anchorHREF = scriptName + "?func=kpodocex.BulkUploadSettings"
		section_kpodocextension_2.text = "Bulk upload settings"
		section_kpodocextension_2.heading = "Bulk upload settings"
		section_kpodocextension.sections.( section_kpodocextension_2.heading ) = section_kpodocextension_2
		
		// Section 1.3
		assoc section_kpodocextension_3 = ._NewSection()
		section_kpodocextension_3.anchorHREF = scriptName + "?func=kpodocex.BulkPkgsQueueViewer"
		section_kpodocextension_3.text = "Bulk packages queue viewer"
		section_kpodocextension_3.heading = "Bulk packages queue viewer"
		section_kpodocextension.sections.( section_kpodocextension_3.heading ) = section_kpodocextension_3
		
		// Section 1.4
		assoc section_kpodocextension_4 = ._NewSection()
		section_kpodocextension_4.anchorHREF = scriptName + "?func=kpodocex.DatabaseAdministration"
		section_kpodocextension_4.text = "Database administration"
		section_kpodocextension_4.heading = "Database administration"
		section_kpodocextension.sections.( section_kpodocextension_4.heading ) = section_kpodocextension_4
		
		// Section 1.5
		assoc section_kpodocextension_5 = ._NewSection()
		section_kpodocextension_5.anchorHREF = scriptName + "?func=ddcatalog.settings"
		section_kpodocextension_5.text = "Digital Catalog Settings"
		section_kpodocextension_5.heading = "Digital Catalog Settings"
		section_kpodocextension.sections.( section_kpodocextension_5.heading ) = section_kpodocextension_5
		
		// Section 1.6
		assoc section_kpodocextension_6 = ._NewSection()
		section_kpodocextension_6.anchorHREF = scriptName + "?func=kpobrava.Settings"
		section_kpodocextension_6.text = "KPO Brava Settings"
		section_kpodocextension_6.heading = "KPO Brava Settings"
		section_kpodocextension.sections.( section_kpodocextension_6.heading ) = section_kpodocextension_6
		
		// Section 1.7
		assoc section_kpodocextension_7 = ._NewSection()
		section_kpodocextension_7.anchorHREF = scriptName + "?func=kpodocex.RestrictSettings"
		section_kpodocextension_7.text = "Restricted Nodes Settings"
		section_kpodocextension_7.heading = "Restricted Nodes Settings"
		section_kpodocextension.sections.( section_kpodocextension_7.heading ) = section_kpodocextension_7
		
		// Section 1.8
		assoc section_kpodocextension_8 = ._NewSection()
		section_kpodocextension_8.anchorHREF = scriptName + "?func=categoryeditor.settings"
		section_kpodocextension_8.text = "Category Editor Settings"
		section_kpodocextension_8.heading = "Category Editor Settings"
		section_kpodocextension.sections.( section_kpodocextension_8.heading ) = section_kpodocextension_8
		
		if ( IsUndefined( retVal.ok ) )
			retVal.ok = ok
			retVal.apiError = apiError
			retVal.errMsg = errMsg
			retVal.sections = sections
		end
			
		return retVal
	end
	
end
