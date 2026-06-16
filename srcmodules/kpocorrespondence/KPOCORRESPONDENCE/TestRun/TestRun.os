package KPOCORRESPONDENCE::TestRun

public object TestRun inherits KPOCORRESPONDENCE::KpocorrespondenceRoot
	
	function TestChangePermissionsAFE()
		Object prgCtx = $sscommon.Utils.GetAdminPrgCtx()
		Dynamic res
		res = CAPI.IniGet( prgCtx.fDbConnect.fLogin, 'kpocorrespondence', 'AFESettings' )
		Integer nodeID = res.testNodeID
		$KPOCORRESPONDENCE.AFEUtils.ChangePermissionsAFE(prgCtx, nodeID)
		
	end
	
	function TestError()
	
		echo("Error = ", Error.IntToError(662241287)) //E1048772612
		
	end
	/*
	function TestInsertAndRead()
		Assoc retVal = Assoc.CreateAssoc()
		retVal.ok = false
		retVal.errMsg = UNDEFINED
		Dynamic			dbResults, res
		Object prgCtx = $sscommon.Utils.GetAdminPrgCtx()
		DAPISESSION		dSession = prgCtx.DapiSess()
		Object			dbConnect = prgCtx.fDbConnect
		CAPICONNECT 	LLConnect = dbConnect.fConnection
		if ( dbConnect.StartTrans() )
		
			String sqlInsertOut = 	"insert into KPO_TEST_1(ID, Name) VALUES (44, 'Demina')"
			dbResults = CAPI.Exec( LLConnect, sqlInsertOut)
			
			if ( dbConnect.StartTrans() )
				String sqlInsert = 	"insert into KPO_TEST_1(ID, Name) VALUES (16, 'Mukhin')"
				dbResults = CAPI.Exec( LLConnect, sqlInsert)
				
				String sqlSelect = 	"select * from KPO_TEST_1"
				dbResults = CAPI.Exec( LLConnect, sqlSelect)
				
				if ( dbConnect.EndTrans( true ) != TRUE )
						Boolean ok = FALSE
				end
			end
			
			if ( dbConnect.EndTrans( true ) != TRUE )
				Boolean ok = FALSE
			end
		end
	end
	*/
end
