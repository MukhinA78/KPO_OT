package PAWDPERMTEMPLATES::LLRequestHandler::Requests

public object getPermTemplates inherits PAWDPERMTEMPLATES::LLRequestHandler::PAWDPermTemplatesLLRequestHandler
	override	List	fPrototype = { { 'currentPage', IntegerType, 'currentPage', FALSE } }
	override function Dynamic Execute( \
		Dynamic		ctxIn, \
		Dynamic		ctxOut, \
		Record		r )
		
		Object		prgCtx	 = .PrgSession()
		Assoc		ret
		Integer		currentPage = 1, countRecordOnPage = 30, startRow = 1, endRow = 1;
		String		resultStr, sqlStr, filter = ( IsFeature( r, 'filter') && r.filter ) ? r.filter : ""
		
		filter = Web.Unescape( filter )
		if( IsFeature( r, 'currentPage' ) && IsDefined( r.currentPage ) )
			currentPage = r.currentPage;
		else
			currentPage = 1; 
		end		
		endRow = countRecordOnPage;		
		startRow = ( currentPage - 1) * countRecordOnPage + 1;
		endRow = startRow + countRecordOnPage - 1;		
		
		sqlStr = "with AllRecords as ";
		sqlStr += "( " 
		sqlStr += "select distinct DENSE_RANK() OVER ( ORDER BY [TemplateName] desc ) as [Iter], [TemplateID], [TemplateName], [TemplateDescription] from [PAWDPermTemplatesData]";
		sqlStr += "where Upper([TemplateName]) like( Upper(N'%" + filter + "%'))"
		sqlStr += ") "		
		sqlStr += "select * from AllRecords as t  "
		sqlStr += "where [Iter] BETWEEN " + Str.String( startRow )+ " AND " + Str.String( endRow )+ " "
		
		ret = $SSCOMMON.Utils.execSQL( prgCtx, this, sqlStr ); 
		resultStr = $SSCOMMON.Utils.toJSON( ret );
		return 		$SSCOMMON.Utils.sendJSON( ctxOut, this, resultStr );
	end
end
