package PMEDOCATTACHMENTS::MetaDataCallbacks

public object CountAttachments inherits INDEXLIBRARY::MetaDataCallback
	override	Boolean	fEnabled = true
	
	override function Assoc Registration()
		Assoc	a
		a.include = TRUE
		a.applTypes = {}
		a.nodetypes = {144}
		if isDefined( $ELSEARCH )
			a = .ExcludeELTypes( a )
		end
		return a
	end	
	
	override function Assoc Execute( Object prgCtx, \
									 DAPINODE wkspNode, \
									 DAPIVERSION 	version = Undefined, \
									 Assoc 			dataPkg = Undefined )
		
		Assoc 		retVal
		Boolean		ok = true
		String		errMsg
		Dynamic		apiError
		integer 	countAttach = 0
		if IsDefined( wkspNode )
			countAttach = $PMEDOCATTACHMENTS.Utils.getCountAttachments( prgCtx, wkspNode.pID )
		end
		string metaString = $IndexObject.IndexObjectUtils.MetaString( 'KPO_CountAttachments', countAttach, dataPkg )
		if ( IsUndefined( retVal.ok ) )
			retVal.ok = ok
			retVal.apiError = apiError
			retVal.errMsg = errMsg
			retVal.metaString = metaString
		end
		return retVal
	end	
		
	private function void _Test()
		//Dynamic prgCtx = $Doctemplates.Util.getPrgCtx()
		////DAPINODE node = DAPI.GetNodeByID( prgCtx.DSession().fSession, 1565904 /* COC */ ) // CON 1943925
		//assoc res = .Execute(prgCtx,node )
		Dynamic prgCtx = $Doctemplates.Util.getPrgCtx()
		DAPINODE node = DAPI.GetNodeByID( prgCtx.DSession().fSession, 2710758 )
					
		DAPI.TouchNode( node )
	end
end
