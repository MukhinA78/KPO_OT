package KPOHR::AdminRequestHandlers::Settings::Run

public object runMigrateDifference inherits KPOHR::#'KPOHR AdminLLRequestHandler'#
	override	Boolean	fEnabled = true
	override function Dynamic Execute( \
		Dynamic		ctxIn, \
		Dynamic		ctxOut, \
		Record		r )
		
		Object		prgCtx	=	.PrgSession()
		Assoc		res, ret
		
		res = $KPOHR.MigrateUtils.getDifferenceDataAfterMigrate( prgCtx )
		if ( !res.ok )
			return res
		end
		
		list bindersData = .setGroup( res.data )
		
		ret.ok = true
		ret.count = length( res.data )
		ret.data = bindersData
		
		return 		$SSCOMMON.Utils.sendJSON( ctxOut, this, Web.toJSON( ret ) )
	end
	
	function list setGroup( dynamic data )
		list iterArr, groupIds
		integer len, groupCount = 1, i = 1, j = 1
		len = Length( data )
		len = ( len>0 ) ? len : 0
		for( i = 1; i<=len; i+=1 )
			if( j < groupCount && i < Length( data ) )
				iterArr = List.SetAdd( iterArr, data[i] )
			else
				iterArr = List.SetAdd( iterArr, data[i] )
				groupIds = List.setAdd( groupIds, iterArr )
				j = 0
				iterArr = {}
			end
			j+=1
		end
		return groupIds
	end
end
