package KPOINTEGRATIONS::RestAPIs2::DocProvider::SubSystem

public object getParentForTravelRequest inherits KPOINTEGRATIONS::RestAPIs2::DocProvider::SubSystem::Pre::AddDocumentPre
	override		Boolean	fEnabled = true
	override		String	MethodName = "Get Parent For Travel Request"
	override		integer methodID = 1
	
	override function Assoc Execute(
		Object prgCtx,
		integer parent_id, string documentName, string bytesData, string _type, string _data )
		if( _type != "TR" )
			return Assoc{ "ok" : true, "data" : assoc{ "parent_id" : undefined } }
		end
		dynamic data = Web.FromJSON( Web.Unescape( _data ) )
		if!( isFeature( data, "FI" ) && isDefined( data.FI ) )
			return Assoc{ "ok" : true, "data" : undefined, "errMsg" : "Parameter [FI] is required." }
		end
		if!( isFeature( data, "PostingYear" ) && isDefined( data.PostingYear ) )
			return Assoc{ "ok" : true, "data" : undefined, "errMsg" : "Parameter [PostingYear] is required." }
		end
		
		assoc res = $Kpofin.Utils.checkExistInvoiceByFIPostingYear( prgCtx, data.FI, data.PostingYear )
		if( res.ok && length( res.data ) > 0 )
			return Assoc{ "ok" : true, "data" : assoc{ "parent_id" : res.data[ 1 ].ParentID } }
		else
			return Assoc{ "ok" : false, "data" : undefined, "errMsg" : "Invoice isn't created." }
		end
	end
	
	function void test()
		dynamic a = $Kpofin.Utils.checkExistInvoiceByFIPostingYear( $SSCommon.Utils.getAdminPrgCtx(), '5100550021', '2019' )
		echo( a )
	end
end