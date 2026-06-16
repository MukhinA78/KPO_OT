package KPODOCEXTENSION

public object kpodocextensionWebModule inherits WEBDSP::WebModule

	override	Boolean	fEnabled = TRUE
	override	String	fModuleName = 'kpodocextension'
	override	String	fName = 'kpodocextension'
	override	List	fOSpaces = { 'kpodocextension', 'digitalcatalog', 'kpobravaextension', 'kpoedpm', 'categoryeditor', 'kpoddm' }
	override	String	fSetUpQueryString = 'func=kpodocextension.configure&module=kpodocextension&nextUrl=%1'
	override	List	fVersion = { '21', '4', 'r', '0' }
	override	List	fDependencies = { \
		{ 'kernel', 16, 2 },
		{ 'sscommon',21,4 }}

end
