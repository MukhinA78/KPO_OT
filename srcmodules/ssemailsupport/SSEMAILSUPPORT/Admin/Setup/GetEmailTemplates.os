package SSEMAILSUPPORT::Admin::Setup

public object GetEmailTemplates inherits SSEMAILSUPPORT::Admin::AdminLLRequestHandler

	override	Boolean	fEnabled = true
	override	List	fPrototype = { \
		{ 'limit', IntegerType, 'Limit on page', true }, \
		{ 'page', IntegerType, 'Page number', true }, \
		{ 'start', IntegerType, 'Start', true }, \
		{ 'filtersData', StringType, 'Start', true } \
	}
	
	override function Dynamic Execute( \
		Dynamic		ctxIn, \
		Dynamic		ctxOut, \
		Record		r )
		
		Object		prgCtx	= .PrgSession()
		
		Assoc res = Assoc.CreateAssoc()
		res.ok = true
		integer startRow = 1
		integer endRow = -1
		if( isDefined( r.page ) && isDefined( r.limit ) )
			startRow = (r.page)*r.limit - r.limit + 1
			endRow = (r.page)*r.limit
		end
		dynamic filtersData
		if( r.filtersData )
			
			filtersData = Web.FromJSON( r.filtersData )
		end
		string whereStr = ""
		if( isDefined( filtersData ) && length( filtersData ) > 0 )
			
			integer i = 1
			dynamic filter
			for( i = 1; i <= length( filtersData ); i+=1 )
				filter = filtersData[ i ]
				if( filter.( 'TemplateID' ) )
					whereStr += str.format( "and [TemplateID] like (N'%%%1%%') ", filter.( 'TemplateID' ) )
				end
				if( filter.( 'TemplateName' ) )
					whereStr += str.format( "and [Name] like (N'%%%1%%') ", filter.( 'TemplateName' ) )
				end
			end
			startRow = 1
			endRow = 1000
		end
		String	query =	"with T as ( " + \
						"SELECT ROW_NUMBER() over( order by " + "[TemplateID], [Name]" + " ) as rownumber, " + \
						"ID, TemplateID, Name, Subject, Message  FROM SSEmailTemplates " + \
						") " + \
						"select * from T where rownumber between %1 and %2 " + whereStr,
			queryTotal ="SELECT count(*) totalCount FROM SSEmailTemplates " + whereStr
			
		query = str.format( query, startRow, endRow)
			
		Dynamic dbResults = $SSCommon.Utils.execSQL(prgCtx, this, query)
		
		if( !dbResults.ok )
			res = dbResults
		else
			res.ok = true
			res.data = dbResults.data
			dbResults = $SSCommon.Utils.execSQL( prgCtx, this, queryTotal )
			
			if( dbResults.ok )
				res.totalCount = dbResults.data[1].totalCount
			end
		end
		
		String strJSON = Web.ToJSON( res )
		$SSCommon.Utils.sendJSON(ctxOut, this, strJSON)
		
		return Undefined
	end
end
