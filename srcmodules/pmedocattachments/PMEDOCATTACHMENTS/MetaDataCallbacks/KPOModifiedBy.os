package PMEDOCATTACHMENTS::MetaDataCallbacks
// Create Date last attachment
public object KPOModifiedBy inherits INDEXLIBRARY::MetaDataCallback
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
		Assoc	  	ld
		string 		metaString
		if IsDefined( wkspNode )
			ld = $PMEDOCATTACHMENTS.Utils.getKPOKPOModifiedBy( prgCtx, wkspNode.pID )
		end
		if( ld.ok )
			metaString = $IndexObject.IndexObjectUtils.MetaString( 'KPOModifiedBy', ld.data.ModifiedBy, dataPkg )
		end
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
		DAPINODE node = DAPI.GetNodeByID( prgCtx.DSession().fSession, 2169532 )
					
		DAPI.TouchNode( node )
	end
end
