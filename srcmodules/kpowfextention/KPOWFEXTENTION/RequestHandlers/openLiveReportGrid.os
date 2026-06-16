package KPOWFEXTENTION::RequestHandlers

public object openLiveReportGrid inherits KPOWFEXTENTION::RequestHandlers::RequestHandler

	override	Boolean	fEnabled = TRUE
	override	String	fHTMLFile = 'livereports.html'
	override	List	fPrototype = { { 'workID', integerType, 'workID', FALSE } }
	public		Integer	fWorkID
	
	override function Dynamic Execute( \
		Dynamic		ctxIn, \
		Dynamic		ctxOut, \
		Record		request )
		
		.fWorkID = request.workID
		
		return Undefined
	end
end
