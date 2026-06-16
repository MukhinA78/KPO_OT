package KPOTRANSMITTALEXTENSION::LLRequestHandlers

public Object getTaskListsData inherits KPOTRANSMITTALEXTENSION::LLRequestHandler


	override function Dynamic Execute(
		Dynamic		ctxIn,
		Dynamic		ctxOut,
		Record		request )

		Object		prgCtx		 = .PrgSession()
		//add conditions
		Assoc		result = $KPOTransmittalExtension.Utils.getEmpReportData(prgCtx)
		
		return $SSCOMMON.Utils.sendJSON( ctxOut, this, Web.ToJSON( result ) )

	end

end
