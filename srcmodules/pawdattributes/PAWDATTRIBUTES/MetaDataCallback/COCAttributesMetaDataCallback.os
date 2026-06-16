package PAWDATTRIBUTES::MetaDataCallback

public object COCAttributesMetaDataCallback inherits INDEXLIBRARY::MetaDataCallback
	
	override	Boolean	fEnabled = true
	
	override function Assoc Registration()
		Assoc	a
		a.include = TRUE
		a.applTypes = {}
		a.nodetypes = {848}
		if isDefined( $ELSEARCH )
			a = .ExcludeELTypes( a )
		end
		return a
	end
	
	override function Assoc Execute( Object prgCtx, \
									 DAPINODE wkspNode, \
									 DAPIVERSION 	version = Undefined, \
									 Assoc 			dataPkg = Undefined )
		
		Assoc		retVal
		Boolean		ok = true
		String		errMsg
		Dynamic		apiError, res, item, CONNode
		
		Boolean		isCOC = $PAWDATTRIBUTES.Utils.isDocumentCOC ( prgCtx, wkspNode )
		//Boolean		isPOC = $PAWDATTRIBUTES.Utils.isDocumentPOC ( prgCtx, wkspNode )
		
		if( isCOC /*|| isPOC*/  )
			res = $otsapwksp.Utils.ListRelationships( prgCtx, wkspNode.pID, {}, TRUE, true )
			if ( res.ok ) &&  Length( res.Contents ) > 0
				for item in res.Contents
					CONNode = DAPI.GetNodeByID( prgCtx.DSession().fSession, item.DataID )
					if( IsNotError( CONNode ) )
						Boolean		isCON = $PAWDATTRIBUTES.Utils.isDocumentCON ( prgCtx, CONNode )
						if( isCON )
							CONNode.pModifyDate = Date.Now()
							DAPI.TouchNode( CONNode )
						end
					end
				end
			end
		end
		
		if ( IsUndefined( retVal.ok ) )
			retVal.ok = ok
			retVal.apiError = apiError
			retVal.errMsg = errMsg
			retVal.metaString = ''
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
