package PAWDPERMTEMPLATES::LLRequestHandler::UserAndGroupsAdmin

public object getGroupsForUser inherits PAWDPERMTEMPLATES::LLRequestHandler::PAWDPermTemplatesLLRequestHandler
	override	List	fPrototype = { { 'userID', IntegerType, 'userID', FALSE } }
	override function Dynamic Execute( \
		Dynamic		ctxIn, \
		Dynamic		ctxOut, \
		Record		r )
		
		Object		prgCtx	= $SSCommon.Utils.getAdminPrgCtx()
		Assoc		groupsData = $PAWDATTRIBUTES.Utils.getUserGroups(prgCtx,r.userID )
		
		list		groupsIDs = { -100000000 }
		integer		i, len = Length( groupsData )
		RecArray	data = RecArray.Create( { "groupID", "oName","alreadyAdded", "type", "exDate" } )
		for( i = 1; i<=len; i+=1 )
			
			assoc ltExData = $PAWDPERMTEMPLATES.utils.getUExclusionDate( prgCtx, r.userID, groupsData[i].id )
			dynamic exDate = (ltExData.ok && length( ltExData.data )>0)?ltExData.data[ 1 ].ToDate : undefined
			
			string strExDate
			if( exDate )
				strExDate = Date.DateToString( exDate, '%Y-%m-%d' )
			end
			recarray.AddRecord( data, { str.string( groupsData[i].id ), groupsData[i].name, true,
				undefined,
				strExDate
			} )
			
			groupsIDs = list.setAdd( groupsIDs, groupsData[i].id )
		end
		/*
		assoc typesData = $PAWDPERMTEMPLATES.Utils.getLicenseTypes( prgCtx, groupsIDs )
		recarray types
		if!( typesData.ok && length( typesData.data[2] ) > 0 )
			return .err( ctxOut, "Error getting groups types.")
		end
		
		types = typesData.data[2]
		dynamic g, t
		for g in data
			for t in types
				if( g.groupID == t.ID )
					g.type = t.AccessType
				end
			end
		end 
		*/
		if( Length( data ) > 0 )
			recarray.Sort(data, "oName", true)
			return .ok( ctxOut, data )
		else
			return .err( ctxOut, "Groups isn't found." )
		end
	end
end
