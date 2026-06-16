package KPOWFEXTENTION

public object WebModule inherits WEBDSP::WebModule

	override	List	fDependencies = { { 'kernel', 16, 2 }, { 'webadmin', 16, 2 }, { 'webnode', 16, 2 }, { 'webnotify', 16, 2 }, { 'sscommon',21,4 } }
	override	Boolean	fEnabled = TRUE
	override	String	fModuleName = 'kpowfextention'
	override	String	fName = 'KPO WF Extention'
	override	List	fOSpaces = { 'kpowfextention' }
	override	String	fSetUpQueryString = 'func=kpowfextention.configure&module=kpowfextention&nextUrl=%1'
	public		Boolean	fSettingsInheritFromLL = TRUE
	public		String	fSettingsPrefix = 'kpowfextention'
	override	List	fVersion = { '21', '4', 'r', '0' }


end
