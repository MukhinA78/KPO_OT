package KPOTRANSMITTALEXTENSION

public object KPOTransmittalExtensionWebModule inherits WEBDSP::WebModule

	override	Boolean	fEnabled = TRUE
	override	String	fModuleName = 'kpotransmittalextension'
	override	String	fName = 'KPO Transmittal Extension'
	override	List	fOSpaces = { 'kpotransmittalextension' }
	override	String	fSetUpQueryString = 'func=kpotransmittalextension.configure&module=kpotransmittalextension&nextUrl=%1'
	override	List	fVersion = { '21', '4', 'r', '0' } 
	override	List	fDependencies = { \
		{ 'kernel', 16, 2 },
		{ 'sscommon',21,4 }}

end
