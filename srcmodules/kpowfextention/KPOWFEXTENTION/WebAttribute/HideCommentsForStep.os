package KPOWFEXTENTION::WebAttribute

public object HideCommentsForStep inherits WEBATTRIBUTE::WebAttribute::#'Integer'#
	override	Boolean	fEnabled = TRUE
	public		String	fName = [KPOWFEXTENTION.SelectFWStepXLATEMsg]
	override	Integer	fType = 750
	override	String	fAttrPainterHTML = 'attrs/selectFWStep.html'
	override	String	fAttrRunTimeHTML = 'attrs/selectFWStep.html'
end
