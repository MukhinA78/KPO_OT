package DIGITALCATALOG::Agents

public object MDRCreation inherits LLAGENT::LLAgentObjects::Agents
	override	Integer	fAgentID = 9033
	override	Boolean	fEnabled = true
	public		String	fName = 'KPO_Digital_Catalog_MDR_Creation_Agent'
	public		Integer	fUserID = 1000
	
	override function Assoc Execute()
		Object prgCtx = $sscommon.Utils.GetAdminPrgCtx()
		Dynamic		settings	=	CAPI.IniGet( prgCtx.fDbConnect.fLogin, 'kpopostPreAward', 'KPODigitalCatalogMDRCreationAgentSettings' )
		if( settings && IsNotError( settings ) )
			if( settings.agentEnabled )
				$DIGITALCATALOG.Utils.runAgentMDRCreation( prgCtx, .fAgentID )
			end
		end
		
		return assoc{ "ok":true, "errMsg":Undefined }
	end
end
