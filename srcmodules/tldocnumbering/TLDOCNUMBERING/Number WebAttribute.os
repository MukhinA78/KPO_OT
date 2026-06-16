package TLDOCNUMBERING

public object #'Number WebAttribute'# inherits WEBATTRIBUTE::WebAttribute

	override	String	fAttrCreateHTML = 'attreditstring.html'
	override	String	fAttrEditHTML = 'attreditstring.html'
	override	String	fAttrPainterHTML = 'attrstring.html'
	override	String	fAttrRunTimeHTML = 'attrstring.html'
	override	Boolean	fEnabled = TRUE
	override	Boolean	fLabelValignTop = FALSE
	override	List	fPrototypeSubclassAttrCreate
	override	List	fPrototypeSubclassAttrCreate2 = { { 'ManualSeqNo1', 5, 'Enable sequence number manual enter', TRUE, FALSE }, { 'ManualSubdrawing1', 5, 'Enable subdrawing manual enter', TRUE, FALSE }, { 'AttrLength', 2, 'The max text length', FALSE }, { 'AttrDisplayLen', 2, 'The display text length', FALSE }, '__LL_CheckPost__' }
	override	List	fPrototypeSubclassAttrEdit
	override	List	fPrototypeSubclassAttrEdit2 = { { 'ManualSeqNo1', 5, 'Enable sequence number manual enter', TRUE, FALSE }, { 'ManualSubdrawing1', 5, 'Enable subdrawing manual enter', TRUE, FALSE }, { 'AttrLength', 2, 'The max text length', FALSE }, { 'AttrDisplayLen', 2, 'The display text length', FALSE }, '__LL_CheckPost__' }
	override	Integer	fType = 10888


	override script #'0 Setup'#
		
		.fAttrCreateHTML = 'attreditstring.html'
		
		.fAttrEditHTML = 'attreditstring.html'
		
		.fAttrPainterHTML = 'attrstring.html'
		
		.fAttrRunTimeHTML = 'attrstring.html'
		
		
		.fLabelValignTop = FALSE
		
		
		.fPrototypeSubclassAttrCreate = \
			{ \
			}
			
		.fPrototypeSubclassAttrCreate2 = \
			{ \
				{ 'AttrLength', IntegerType, 'The max text length', FALSE }, \
				{ 'AttrDisplayLen', IntegerType, 'The display text length', FALSE }, \
				$WebDsp.kCheckPost \
			}
		
		.fPrototypeSubclassAttrEdit = \
			{ \
			}
			
		.fPrototypeSubclassAttrEdit2 = \
			{ \
				{ 'AttrLength', IntegerType, 'The max text length', FALSE }, \
				{ 'AttrDisplayLen', IntegerType, 'The display text length', FALSE }, \
				$WebDsp.kCheckPost \
			}
	endscript
	
	override function Assoc SubclassAttrCreate( \
		Object		prgCtx, \
		Record		request, \
		Assoc		response )
		
		Assoc		rtnval
		Dynamic		apiError
		String		errMsg
		
		Boolean		ok = TRUE
				
			
		if IsUndefined( rtnval.OK )
			rtnval.OK = ok
			rtnval.ErrMsg = errMsg
			rtnval.ApiError = apiError
		end
		
		return rtnval
	end
	
	override function Assoc SubclassAttrEdit( \
		Object		prgCtx, \
		Record		request, \
		Assoc		response )
		
		Assoc		rtnval
		Dynamic		apiError
		String		errMsg
		
		Boolean		ok = TRUE
		
		if IsUndefined( rtnval.OK )
			rtnval.OK = ok
			rtnval.ErrMsg = errMsg
			rtnval.ApiError = apiError
		end
		
		return rtnval
	end
end
