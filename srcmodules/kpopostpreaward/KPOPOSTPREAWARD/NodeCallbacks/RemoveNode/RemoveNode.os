package KPOPOSTPREAWARD::NodeCallbacks::RemoveNode

public Object RemoveNode inherits KPOPOSTPREAWARD::NodeCallbacks::NodeCallbacks
	
	override	List	fSubTypes = {800100}
	override	Boolean	fEnabled = true
	
	override function Assoc CBDeletePre(\
		DAPINODE		node,\
		Dynamic			deleteInfo		= UNDEFINED,\
		Dynamic			context			= UNDEFINED )
		
		Assoc	rtnVal
		String	errMsg
		Dynamic	apiError
		
		Integer status = DAPI.OK
		Boolean ok = TRUE
		Boolean reallyDelete = TRUE
		Object prgCtx = $sscommon.Utils.getAdminPrgCtx()
		
		if IsUndefined( rtnVal.OK )
			
			rtnVal.OK = ok
			rtnVal.ReallyDelete = reallyDelete
			rtnVal.ErrMsg = errMsg
			rtnVal.ApiError = apiError
			rtnVal.Status = status
		end
		
		string sqlStr = "delete from [KPO_PPA_ScoresData] where NodeID = %1"
		sqlStr = str.format( sqlStr, node.pID )
		$SSCOMMON.Utils.execSQL( prgCtx, this, sqlStr, true )
		return rtnVal
	end
end
