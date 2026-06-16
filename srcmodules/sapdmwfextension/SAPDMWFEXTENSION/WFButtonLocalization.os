package SAPDMWFEXTENSION

public object WFButtonLocalization inherits SAPDMWFEXTENSION::SapdmwfextensionRoot

	/* abramov - ???????? ??????? ??? ??? ?????? ?????????? ? ????????? */
	
	public function String GetDispButtonLongName(String shortName, Object prgCtx)
		String longName
		
		CAPICONNECT	LLConnect = prgCtx.fDBConnect.fConnection
		
		//Dynamic checkVal = UAPI.GetUILanguageByUserID( LLConnect, prgCtx.fUSession.fUserId )
		
		String locale = $sapdmutils.UserUtils.GetLocale(prgCtx)	
		String sqlTemplate = "select LONG_NAME from SAPDM_WF_DISP_BUTTONS t where SHORT_NAME = :A1 and LOCALE = :A2"
		
		Dynamic result = CAPI.Exec(LLConnect, sqlTemplate, shortName, locale)
	
		if (IsNotError(result) && Length(result) == 1)
			longName = result[1].LONG_NAME
		else
			longName = shortName
		end
	
		return longName
	end

end
