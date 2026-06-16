package PAWDNOTIFICATIONS

public object PAWDNOTIFICATIONS_AdminIndexCallback inherits WEBADMIN::AdminIndexCallback
	override	Boolean	fEnabled = true;
	override function Assoc Execute( \
		Object	prgCtx, \
		Record	request )		
		
		Assoc	retVal
		Assoc	sections
		Dynamic	apiError
		String	errMsg
		String	scriptName = request.SCRIPT_NAME
		
		
		Boolean	ok = TRUE
		Assoc	section_0 	= ._NewSection()
		Assoc	section_1 = ._NewSection()
		Assoc	section_2 = ._NewSection()
		Assoc	section_3 = ._NewSection()
		Assoc	section_4 = ._NewSection()
		Assoc	section_5 = ._NewSection()
		

		section_0.anchorName = "section_0"
		section_0.heading = [PAWD_NOTIFICATIONS.HeaderSettings]
		sections.( section_0.heading ) = section_0	
	
		section_1.anchorHREF = scriptName + "?func=pawdnotificationsadmin.dbsettings"
		section_1.heading = [PAWD_NOTIFICATIONS.dbSettings]
		section_1.text = [PAWD_NOTIFICATIONS.dbSettingsDescr]
		section_0.sections.( section_1.heading ) = section_1
		
		section_2.anchorHREF = scriptName + "?func=pawdnotificationsadmin.notificationsettings"
		section_2.heading = "2. " + [PAWD_NOTIFICATIONS.notificationSettings]
		section_2.text = [PAWD_NOTIFICATIONS.notificationSettings]		
		section_0.sections.( section_2.heading ) = section_2
		
		section_3.anchorHREF = scriptName + "?func=pawdnotificationsadmin.sendlog"
		section_3.heading = "3. " + [PAWD_NOTIFICATIONS.sendlog]
		section_3.text = [PAWD_NOTIFICATIONS.sendlog]
		section_0.sections.( section_3.heading ) = section_3
		
		section_4.anchorHREF = scriptName + "?func=pawdnotificationsadmin.errorlog"
		section_4.heading = "4. " + [PAWD_NOTIFICATIONS.errorlog]
		section_4.text = [PAWD_NOTIFICATIONS.errorlog]
		section_0.sections.( section_4.heading ) = section_4
		
		section_5.anchorHREF = scriptName + "?func=pawdnotificationsadmin.constantssettings"
		section_5.heading = "5. " + [PAWD_NOTIFICATIONS.constantssettings]
		section_5.text = [PAWD_NOTIFICATIONS.constantssettings]
		section_0.sections.( section_5.heading ) = section_5
		
		if ( IsUndefined( retVal.ok ) )
			retVal.ok = ok
			retVal.apiError = apiError
			retVal.errMsg = errMsg
			retVal.sections = sections
		end
		return retVal
	end
end
