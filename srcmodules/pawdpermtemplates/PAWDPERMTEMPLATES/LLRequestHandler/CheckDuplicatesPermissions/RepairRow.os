package PAWDPERMTEMPLATES::LLRequestHandler::CheckDuplicatesPermissions

public object RepairRow inherits PAWDPERMTEMPLATES::LLRequestHandler::PAWDPermTemplatesLLRequestHandler
	override	List	fPrototype = {	{ 'nodeID', 2, 'nodeID', FALSE }, 
										{ 'permType', 2, 'permType', FALSE },
										{ 'rightID', 2, 'rightID', FALSE },
										{ 'permMask', 2, 'permMask', FALSE } 
									 }
	override function Dynamic Execute( \
		Dynamic		ctxIn, \
		Dynamic		ctxOut, \
		Record		r )
		
		Object		prgCtx	 = $sscommon.Utils.GetAdminPrgCtx()
		
		DAPINODE	node = DAPI.GetNodeByID( prgCtx.fDSession.fSession, r.nodeID )
		if !IsDefined ( node ) || IsError ( node )
			return Assoc{"ok":false, "errMsg": "Can't get node by ID="+str.string( r.nodeID ) }
		end
		Object llNode = $LLIAPI.LLNodeSubSystem.getItem( node.pSubType )						
		Assoc	ret = llNode._RemoveDuplicateACLPermissions( node, r.rightID, r.permMask )
		return $SSCOMMON.Utils.sendJSON( ctxOut, this, Web.ToJSON( ret ) )
	end
end
