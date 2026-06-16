package KPODDM

public object KPODDMAdminIndexCallback inherits WEBADMIN::AdminIndexCallback
	override Boolean fEnabled = true
	
	override function Assoc Execute(Object prgCtx, Record request)
		String scriptName = request.SCRIPT_NAME
		
		Assoc sectionKPODDM = ._NewSection()
		sectionKPODDM.anchorName = "kpoddm_"
		sectionKPODDM.heading = [KPODDM.HeaderSettings]
		
		Assoc sections
		sections.(sectionKPODDM.heading) = sectionKPODDM
		
		Assoc dbSettingsSection = ._NewSection()
		dbSettingsSection.anchorHREF = scriptName + "?func=kpoddm.dbSettings"
		dbSettingsSection.text = [KPODDM.DBSettingsDescr]
		dbSettingsSection.heading = "1. " + [KPODDM.DBSettings]
		sectionKPODDM.sections.(dbSettingsSection.heading) = dbSettingsSection
		
		return $KPODDM.ok(undefined, assoc{"sections": sections})
	end
end