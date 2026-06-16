package TLDOCNUMBERING

public object #'FormatText WebAttribute'# inherits WEBATTRIBUTE::WebAttribute::StringField

	override	String	fAttrCreateHTML = 'attreditaggr.html'
	override	String	fAttrEditHTML = 'attreditaggr.html'
	override	String	fAttrPainterHTML = 'attraggr.html'
	override	String	fAttrRunTimeHTML = 'attraggr.html'
	override	Boolean	fEnabled = TRUE
	override	Boolean	fLabelValignTop = FALSE
	override	List	fPrototypeSubclassAttrCreate
	override	List	fPrototypeSubclassAttrCreate2 = { { 'AttrLength', 2, 'The max text length', FALSE }, '__LL_CheckPost__' }
	override	List	fPrototypeSubclassAttrEdit
	override	List	fPrototypeSubclassAttrEdit2 = { { 'AttrLength', 2, 'The max text length', FALSE }, '__LL_CheckPost__' }
	override	Integer	fType = 10887

	override script #'0 Setup'#
			
		.fAttrCreateHTML = 'attreditaggr.html'
		
		.fAttrEditHTML = 'attreditaggr.html'
		
		.fAttrPainterHTML = 'attraggr.html'
		
		.fAttrRunTimeHTML = 'attraggr.html'
		
		.fLabelValignTop = FALSE
		
		
		.fPrototypeSubclassAttrCreate = \
			{ \
			}
			
		.fPrototypeSubclassAttrCreate2 = \
			{ \
				{ 'AttrLength', IntegerType, 'The max text length', FALSE }, \
				$WebDsp.kCheckPost \
			}
		
		.fPrototypeSubclassAttrEdit = \
			{ \
			}
			
		.fPrototypeSubclassAttrEdit2 = \
			{ \
				{ 'AttrLength', IntegerType, 'The max text length', FALSE }, \
				$WebDsp.kCheckPost \
			}
	
	endscript

end