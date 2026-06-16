package KPOJOC::Agents

public object UsersProxy inherits LLAGENT::LLAgentObjects::Agents
	override	Integer	fAgentID = 9028
	override	Boolean	fEnabled = true
	public		Integer	fUserID = 1000
	
	override function Assoc Execute()
		
		Object prgCtx = $sscommon.Utils.GetAdminPrgCtx()
		return $KPOJOC.Utils.RemoveProxyAssign( prgCtx )
	end
end
