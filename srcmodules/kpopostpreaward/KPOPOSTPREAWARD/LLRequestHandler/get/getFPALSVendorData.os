package KPOPOSTPREAWARD::LLRequestHandler::get

public Object getFPALSVendorData inherits KPOPOSTPREAWARD::LLRequestHandler::LLRequestHandler
	override	Boolean	fEnabled = true
	override	List fPrototype = \
			{\
				{ "contractNumber", stringType, "contractNumber", false }
			}
	override function Dynamic Execute(\
			Dynamic		ctxIn,\
			Dynamic		ctxOut,\
			Record		r )
		
		object		prgCtx = .PrgSession()
		Dynamic		ss	=	$KPOPOSTPREAWARD.Utils.getSAPSettings( prgCtx )
		string		contractNumber = r.contractNumber
		assoc		FPalOwnerData = $KPOPostPreAward.Utils.GetVendorFPALFromSAP( prgCtx, contractNumber )
		assoc		ret	= assoc{ "ok" : true, "errMsg" : "", "data" : assoc{ "fpals" : {}, "conOwner" : "" } }
		integer coUID = 0
		if( FPalOwnerData.ok )
			
			ret.data.fpals = FPalOwnerData.SAPreturn.( ss.OutputParamName )
			
			// ContractOwner_name, ContractOwner_title
			string uLogin = FPalOwnerData.SAPreturn.( ss.OutputParamName2 )
			Object	aPrgCtx = $sscommon.Utils.getAdminPrgCtx()
			dynamic	coData = $KPOPOSTPREAWARD.Utils.GetUserByLoginName( aPrgCtx, uLogin )
			if( coData.ok )
				coUID = coData.data.ID
			end
			
		end
		if( coUID )
			assoc res = $KPOPOSTPREAWARD.Utils.getUserData( prgCtx, coUID )
			if( res.ok )
				ret.data.conOwner = res.data
			else
				return .err( ctxOut, res.errMsg )
			end
		end
		return .ok( ctxOut, ret.data )
	end
end