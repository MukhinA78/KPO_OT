package PAWDNOTIFICATIONS

public object PAWDNotificationsWebModule inherits WEBDSP::WebModule

	override	Boolean	fEnabled = TRUE
	override	String	fModuleName = 'pawdnotifications'
	override	String	fName = 'PAWDNotifications'
	override	List	fOSpaces = { 'pawdnotifications' }
	override	String	fSetUpQueryString = 'func=pawdnotifications.configure&module=pawdnotifications&nextUrl=%1'
	override	List	fVersion = { '21', '4', 'r', '0' }
	override	List	fDependencies = { \
		{ 'kernel', 16, 2 },
		{ 'sscommon',21,4 }}

end
