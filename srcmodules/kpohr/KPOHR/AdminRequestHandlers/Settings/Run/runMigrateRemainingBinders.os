package KPOHR::AdminRequestHandlers::Settings::Run

public object runMigrateRemainingBinders inherits KPOHR::#'KPOHR AdminLLRequestHandler'#
	override	Boolean	fEnabled = true
	override function Dynamic Execute( \
		Dynamic		ctxIn, \
		Dynamic		ctxOut, \
		Record		r )
		
		Object		prgCtx		=	.PrgSession()
		Assoc		res, ret
		/*
		 1. We will be work data form SAP. (What was created after SAP migration).
		 1.1 We will find matching binders in the old schema.
		 1.2 Then we'll update the missing attributes and copy the file content.
		
		 2. We update the data that is not in the SAP.
		 2.1 We will find matching binders in the old schema.
		 2.2 Create it to new schema
		 2.3 Copy the file content.
		*/
		res = $KPOHR.MigrateUtils.getDataRemainingBinders( prgCtx )
		if ( !res.ok )
			return res
		end
		list iterArr, groupIds
		recarray data = res.data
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
		
		ret.ok = true
		ret.count = len
		ret.data = groupIds
		
		return	$SSCOMMON.Utils.sendJSON( ctxOut, this, Web.toJSON( ret ) )
	end
end
