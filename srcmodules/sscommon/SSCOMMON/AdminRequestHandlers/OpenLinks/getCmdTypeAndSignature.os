package SSCOMMON::AdminRequestHandlers::OpenLinks

public object getCmdTypeAndSignature inherits SSCOMMON::SSCommonAdminLLRequestHandler
	override	List	fPrototype = {
		{ 'subtype', IntegerType, 'SubType', false } 
	}
	override function Dynamic Execute( \
		Dynamic		ctxIn, \
		Dynamic		ctxOut, \
		Record		r )
		
		dynamic key, skey, webnode = $WebNode.WebNodes.GetItem( r.subtype )
		assoc cmds =  webnode._Cmds()
		list retKeys, retSKeys, keys = Assoc.Keys( cmds )
		assoc signaturesData
		for key in keys
			retKeys = list.setAdd( retKeys, assoc{ "id" : key, "name" : key } )
			list sKeys = assoc.keys( cmds.( key ) )
			for skey in sKeys
				retSKeys = list.setAdd( retSKeys, assoc{ "id" : skey, "name" : skey } )
			end
			signaturesData.( key ) = retSKeys;
		end
		assoc ret = assoc{"ok" : true, "data" : assoc{ "cmds":retKeys, "signatures": signaturesData } }
		return $SSCOMMON.Utils.sendJSON( ctxOut, this, Web.ToJSON( ret ) )
	end
end
