package KPOWFEXTENTION::RequestHandlers

public object openDocumentsRemarksEditor inherits KPOWFEXTENTION::RequestHandlers::RequestHandler

	override	Boolean	fEnabled = TRUE
	public		Integer	fGroupID
	override	String	fHTMLFile = 'remarks.html'
	override	List	fPrototype = { \
		{ 'groupID', integerType, 'groupID', FALSE }, \
		{ 'taskID', integerType, 'taskID', FALSE }, \
		{ 'workID', integerType, 'workID', FALSE }, \
		{ 'groupStep', integerType, 'groupStep', FALSE } \
	}
	public		Integer	fUserID
	public		Integer	fWorkID
	public		Integer	groupStep
	public		Integer	taskID
	
	override function Dynamic Execute( \
		Dynamic		ctxIn, \
		Dynamic		ctxOut, \
		Record		request )
		Integer		groupID = request.groupID, workID = request.workID
		Object		prgCtx	= .PrgSession() 
		 
		.fGroupID = groupID
		.fWorkID = workID
		.fUserID = prgCtx.fUSession.fUserId
		.groupStep = request.groupStep
		.taskID = request.taskID
		
		return Undefined
	end
end
