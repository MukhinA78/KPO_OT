package KPODICTIONARIES

public object WebModule inherits WEBDSP::WebModule
	
	override	List	fDependencies = {\
		{'kernel', 16, 2},
		{'webadmin', 16, 2},
		{'webnode', 16, 2},
		{'webnotify', 16, 2},
		{'sscommon',21,4},
		{'pawdattributes', 21, 4}}
		
	override	Boolean	fEnabled = TRUE
	override	String	fModuleName = 'KPODICTIONARIES'
	override	String	fName = '(KPODICTIONARIES) Dictionaries support module'
	override	List	fOSpaces = {'kpodictionaries'}
	override	String	fSetUpQueryString = 'func=kpodictionaries.configure&module=kpodictionaries&nextUrl=%1'
	public		Boolean	fSettingsInheritFromLL = TRUE
	public		String	fSettingsPrefix
	override	List	fVersion = {'21', '4', 'r', '0'}
end
