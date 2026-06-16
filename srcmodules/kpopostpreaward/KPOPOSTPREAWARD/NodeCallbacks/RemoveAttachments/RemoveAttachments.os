package KPOPOSTPREAWARD::NodeCallbacks::RemoveAttachments

public Object RemoveAttachments inherits KPOPOSTPREAWARD::NodeCallbacks::NodeCallbacks

	override	List	fSubTypes = {0}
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
		
		dynamic parentNode = DAPI.GetNodeByID( prgCtx.DapiSess(), DAPI.BY_DATAID, node.pParentID )
		if( isNotError( parentNode ) && isDefined( isDefined( parentNode ) ) && parentNode.pSubType != 800100 )
			return rtnVal
		end
		
		string sqlStr = "update [KPO_PPA_ScoresData] set [AttachID] = NULL where AttachID = %1"
		sqlStr = str.format( sqlStr, node.pID )
		$SSCOMMON.Utils.execSQL( prgCtx, this, sqlStr, true )
		return rtnVal
	end
end
