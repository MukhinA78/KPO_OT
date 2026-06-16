package DIGITALCATALOG::Utils

public Object CompletionUtils inherits DIGITALCATALOG::DIGITALCATALOGRoot
	
	function list getStauses()
		
		return {
			assoc{ "id" : 1, "text" : "Started", "message" : "The process of copying documents and creating the resulting files has started." }, \
			assoc{ "id" : 2, "text" : "Success", "message" : "Process of copying successfully completed." }, \
			assoc{ "id" : 3, "text" : "Success", "message" : "Process creation XLSX successfully completed." }, \
			assoc{ "id" : 4, "text" : "Success", "message" : "Process creation ZIP successfully completed." }, \
			assoc{ "id" : 5, "text" : "Copying finished with error", "message" : "In process copying documents to Project occured ERROR : %1. Some documents were not copied." }, \
			assoc{ "id" : 6, "text" : "Compilation XLSX with error", "message" : "In process generation XLSX occured ERROR : %1. The document was not created" }, \
			assoc{ "id" : 7, "text" : "Compilation ZIP error", "message" : "In process generation ZIP occured ERROR : %1. The document was not created" } \
		}
	end
	
	function assoc getStatus( object prgCtx, integer compaundID )
		
		string sqlStr = "select StatusID, StatusTxt, Message from [KPO_DDCatalog_CompletionHistory] where NodeID = %1 order by eDate desc"
		sqlStr = str.format( sqlStr, compaundID )
		assoc res = $SSCOMMON.Utils.execSQL( prgCtx, this, sqlStr )
		if( !res.ok )
			return .err( str.format( "DIGITALCATALOG::Utils::CompletionUtils::getStatus->Error: ( %1 ) ", res.errMsg ) )
		end
		return .ok( res.data )
	end
	
	function assoc setInitialStatus( object prgCtx, integer compaundID )
		
		string sqlStr = "delete from [KPO_DDCatalog_CompletionHistory] where NodeID = %1"
		sqlStr = str.format( sqlStr, compaundID )
		$SSCOMMON.Utils.execSQL( prgCtx, this, sqlStr )
		
		return .setStatus( prgCtx, compaundID, 1 ) 
	end
	
	function assoc setStatus( object prgCtx, integer compaundID, integer status, string errMessage = "" )
		string sqlStr = "insert into [KPO_DDCatalog_CompletionHistory] ( NodeID, StatusID, StatusTxt, Message ) values ( %1, %2, N'%3', N'%4') "
		list statuses = .getStauses()
		integer i = 1
		for( i = 1; i <= length( statuses ); i+=1 )
			if( status == i )
				break
			end
		end
		string message = str.format( statuses[ i ].message, errMessage )
		message = Str.ReplaceAll( message, "'", "''" )
		sqlStr = str.format( sqlStr,
			compaundID,
			statuses[ i ].id,
			statuses[ i ].text,
			message )
		
		assoc res = $SSCOMMON.Utils.execSQL( prgCtx, this, sqlStr )
		if( !res.ok )
			return .err( str.format( "DIGITALCATALOG::Utils::CompletionUtils::setStatus->Error: ( %1 : SQL : %2) ", res.errMsg, sqlStr ) )
		end
		
		return .ok()
	end
end
