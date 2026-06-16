package KPOMARKETING::Functions

public Object CdtsLoader inherits KPOMARKETING::KPOMarketingRoot
	
	Boolean _Running = false
	Object _Logger = undefined
	Object _CdtsApiWrapper = undefined
	Boolean _DebugLogOn = undefined
	String _LoggerName = "kpomarketing_cdts_loader"
	
	function Assoc _SetSettings(Object prgCtx = $sscommon.Utils.getAdminPrgCtx() )
		
		dynamic settings = CAPI.IniGet( prgCtx.fDbConnect.fLogin, 'KPOMARKETING', $KPOMARKETING.CdtsSettings_AttrName )
		if !IsDefined( settings ) || isError( settings )
			._Logger = .GetLogger(prgCtx, false)
			String errorMessage = "Settings for CDTS Integration is not found."
			._Logger.ErrorLog(errorMessage)
			return .ERR(errorMessage)
		end 
		
		._DebugLogOn = settings.DebugLogOn
		if( !IsDefined(._DebugLogOn) )
			._DebugLogOn = FALSE
		end
		._Logger = .GetLogger(prgCtx, ._DebugLogOn)

		if( !IsDefined(settings.BaseUrl) || settings.BaseUrl == '')
			settings.BaseUrl = 'cdtsapitst'
		end
		
		if( !IsDefined(settings.Login) || settings.Login == '')
			settings.Login = 'ECM'
		end
		
		if( !IsDefined(settings.Password) || settings.Password == '')
			settings.Password = '54634rhgdfh@$$dsfdJHKGK'
		end
		
		settings.LogPrefix = ._LoggerName
		._CdtsApiWrapper = .GetApiWrapper(settings) 
		return .OK() 
	end
	
	function Assoc Execute( Object prgCtx = $sscommon.Utils.getAdminPrgCtx() )
		
		Assoc	res, retVal
		Dynamic dbResult, recs
		Integer cdtsLastId
		Integer maxItemId
		String 	errorMessage
		
		res = ._SetSettings(prgCtx)
		if(!res.ok)
			return res
		end
		
		._Logger.DebugLog("start script cdtsint_run.e")
		
		//wait prev process completed
		if(._Running)
			errorMessage = 'CDTSIntegration is running, waiting completed'
			._Logger.DebugLog(errorMessage)
			retVal.ok = FALSE
			retVal.errMsg = errorMessage
			return retVal
		end
		
		._Running = true
		//cdtsLastId = CAPI.IniGet(prgCtx.fDbConnect.fLogin, 'KPOMARKETING', $KPOMARKETING.CdtsLastIdSuccessfullIntegration_AttrName, undefined)
		cdtsLastId = LLIAPI::SystemDataUtil.Get(prgCtx.fDbConnect.fLogin, 'KPOMARKETING', $KPOMARKETING.CdtsLastIdSuccessfullIntegration_AttrName, undefined)
		
		//get from CDTS
		List  data
		res = ._CdtsApiWrapper.GetReplicationJournal(prgCtx, cdtsLastId)
		
		if(!res.ok)
			._Running = false
			return res
		end
		
		data = res.value
		if(!IsDefined(data))
			errorMessage = 'Data from CDTS is invalid'
			._Logger.ErrorLog(errorMessage)
			retVal.ok = FALSE
			retVal.errMsg = errorMessage
			._Running = false
			return retVal
			
		end
		
		//begin trans
		CAPI.StartTransaction(prgCtx.fDbConnect.fconnection)
		
		if( Length(data) > 0)	
				String sqlQuery = "SET IDENTITY_INSERT [dbo].[CDTS_Integration] ON " +
				"insert into [CDTS_Integration] ([Id], [CDTS_Id], [CreateDate], [ActionDate], [ModifyType], [Type], [Tenant], [UpdateDate]) values " + 
				"(:A1, :A2, :A3, :A4, :A5, :A6, :A7, :A8)"+
				" SET IDENTITY_INSERT [dbo].[CDTS_Integration] OFF"
				
				recs = RecArray.Create( { "Id", "CDTS_Id", "CreateDate", "ActionDate", "ModifyType", "Type", "Tenant", "UpdateDate" } )
				Dynamic item
				for item in data
					RecArray.AddRecord( recs, { item.Id, item.DocumentId, Date.now(), item.ActionDate, item.ModifyType, item.Type, item.Tenant, Date.now()} )	
				end
				
			dbResult = CAPI.ExecN(prgCtx.fDBConnect.fConnection, sqlQuery, recs )
			if(IsError(dbResult))
				errorMessage = Str.Format('Save CDTS data is failed: %1. Error sql query: %2', dbResult, sqlQuery)
				._Logger.ErrorLog(errorMessage)
				
				retVal.ok = FALSE
				retVal.errMsg = dbResult
				CAPI.EndTransaction(prgCtx.fDbConnect.fconnection, CAPI.ROLLBACK)
				._Running = false	
				return retVal
			end
		else
			maxItemId = cdtsLastId
		end
		
		//get maxItemId
		Dynamic current
		for current in data
			if !IsDefined(maxItemId) || maxItemId < current.Id
				maxItemId = current.Id
			end
		end
		
		res = ._SaveState(prgCtx, $KPOMARKETING.CdtsIntegrationDate_AttrName, Date.now())
		if ( !res.Ok )
			CAPI.EndTransaction(prgCtx.fDbConnect.fconnection, CAPI.ROLLBACK)
			._Running = false
			return res
		end
			
		res = ._SaveState(prgCtx, $KPOMARKETING.CdtsLastIdSuccessfullIntegration_AttrName, maxItemId)
		if ( !res.Ok )
			CAPI.EndTransaction(prgCtx.fDbConnect.fconnection, CAPI.ROLLBACK)
			._Running = false
			return res
		end

		CAPI.EndTransaction(prgCtx.fDbConnect.fconnection, CAPI.COMMIT)	
		._Running = false
		
		._Logger.DebugLog("script cdtsint_run.e complete successfully.")
		return .OK()

	end

	function Assoc _SaveState(Object prgCtx, String attrName, Dynamic attrValue)
		
		String errorMessage
		Assoc retVal
		
		//Dynamic kiniRes = CAPI.IniPut( prgCtx.fDbConnect.fLogin, 'KPOMARKETING', attrName, attrValue )
		Dynamic res = LLIAPI::SystemDataUtil.Put( prgCtx.fDbConnect.fLogin, 'KPOMARKETING', attrName, attrValue )
		
		if ( res == 0 )
			retVal.ok = TRUE
			retVal.errMsg = ''
		else
			errorMessage = Str.Format('Save "%2" CDTS integration is failed: %1.', Error.ErrorToString( res ), attrName)
			._Logger.ErrorLog(errorMessage)
			retVal.ok = FALSE
			retVal.errMsg = errorMessage
		end
		
		return retVal
	end
		
	function void _Test()
		Object prgCtx = $sscommon.Utils.GetAdminPrgCtx()
		Assoc res = .Execute(prgCtx)
		if(!res.ok)
			echo("test cdts load fail")
			return
		end
		echo("test cdts load success")
	end	
	
	function Object GetLogger(Object prgCtx, Boolean debugOn)
		
		Integer logLevel = debugOn ? Logging.LEVEL_DEBUG :Logging.LEVEL_ERROR
		
		if(!IsDefined(._Logger))
			._Logger = $KPOMARKETING.Logger.New(logLevel, ._LoggerName)
		else
			._Logger.SetLevel(logLevel)
		end
		
		return ._Logger
	end
	
	function Object GetApiWrapper(Assoc settings)
		
		if(!IsDefined(._CdtsApiWrapper))
			._CdtsApiWrapper = $KPOMARKETING.CdtsApiUtils.New(settings)
		else
			._CdtsApiWrapper.UpdateSettings(settings)
		end
		
		return ._CdtsApiWrapper
	end
end
