package KPOTRANSMITTALEXTENSION::LLRequestHandlers

public object setReturnCode inherits KPOTRANSMITTALEXTENSION::LLRequestHandler
	
	override function Dynamic Execute( Dynamic ctxIn, Dynamic ctxOut, Record request )
		//TODO TEM changes apply without task saving when we change return code
		Object		prgCtx		 = .PrgSession()
		Assoc		ret
		DAPINODE	rendition, original, revisionDocument
		Dynamic		status
		String		sqlStr
		Integer		revisionObjId, revisionDocumentId, catID
		Object		llcompound = $LLIAPI.LLNodeSubsystem.GetItem( $TypeCompoundDoc ),
					admPrgCtx = $CMBASE.Utils.GetAdminPrgCtx(),
					attrData
		
		ret.ok = true 
		
		if !IsFeature(request, 'value') || !IsFeature(request, 'originalID') || !IsFeature(request, 'renditionID')
			ret.ok = false
			ret.errMsg = 'There is no parameter in request'
		end		
		
		if ret.ok
			status = DAPI.GetNodeByID(admPrgCtx.fDsession.fSession, Str.StringToInteger(request.renditionID))
			if IsError(status)
				ret.ok = false
				ret.errMsg = 'Could not get Rendition Node'
			else
				rendition = status
			end
		end
		
		if ret.ok
			status = DAPI.GetNodeByID(admPrgCtx.fDsession.fSession, Str.StringToInteger(request.originalID))
			if IsError(status)
				ret.ok = false
				ret.errMsg = 'Could not get Original Node'
			else
				original = status
			end
		end
		
		if ret.ok
			sqlStr = 'select * from DTree where OwnerID = :A1 and ParentID = :A2 and Major = :A3 and Minor = :A4'
			status = CAPI.Exec(prgCtx.fDbConnect.fConnection, sqlStr, original.pID, -original.pID, rendition.pMajor, rendition.pMinor)
			if (!IsError(status) && Length(status) == 1) 
				revisionObjId = status[1].DataID
			else
				ret.ok = false
				ret.errMsg = Str.Format('SQL ERROR: Could not retrieve revision name [%1, :A1 = %2, :A2 = %3, :A3 = %4, :A4 = %5]', sqlStr, original.pID, -original.pID, rendition.pMajor, rendition.pMinor)
			end
		end
		
		if ret.ok
			sqlStr = 'select * from DTreeCore where ParentID = :A1'
			status = CAPI.Exec(prgCtx.fDbConnect.fConnection, sqlStr, revisionObjId)
			if (IsError(status) || Length(status) == 0) 
				ret.ok = false
				ret.errMsg = Str.Format('SQL ERROR: Could not retrieve revision document [%1, :A1 = %2]', sqlStr, revisionObjId)
			else
				revisionDocumentId = status[1].DataID
			end
		end
		
		if ret.ok
			status = DAPI.GetNodeByID(admPrgCtx.fDsession.fSession, revisionDocumentId) 
			if IsError(status)
				ret.ok = false
				ret.errMsg = 'Could not get Revision Document Node'
			else
				revisionDocument = status
			end
		end
		
		if ret.ok 
			catID = $KPOTRANSMITTALEXTENSION.Utils.GetCategoryIDByDocID( prgCtx, original.pID );
			attrData = $KPOTRANSMITTALEXTENSION.AttrData.New( admPrgCtx, original.pID, original.pVersionNum )
			attrData.DBGet() 
			attrData.ValueSetByAttrName(catID, [TRANSMITTALEXTENSION_ATTRNAME.ReturnCode], { Str.StringToInteger(request.value) })
			status = llcompound.NodeCategoriesUpdate( original, attrData )
			
			catID = $KPOTRANSMITTALEXTENSION.Utils.GetCategoryIDByDocID( prgCtx, revisionDocument.pID );
			attrData = $KPOTRANSMITTALEXTENSION.AttrData.New( admPrgCtx, revisionDocument.pID, revisionDocument.pVersionNum )
			attrData.DBGet()
			attrData.ValueSetByAttrName(catID, [TRANSMITTALEXTENSION_ATTRNAME.ReturnCode], { Str.StringToInteger(request.value) })
			revisionDocument.pEXATT1 = Undefined
			status = llcompound.NodeCategoriesUpdate( revisionDocument, attrData )
		end
		
		return $SSCOMMON.Utils.sendJSON( ctxOut, this, Web.ToJSON( ret ) )
	end
end
