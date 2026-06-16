package KPODOCEXTENSION::WebNodeAction

public object getPackageFileNames inherits KPODOCEXTENSION::WebNodeAction::WebNodeAction
	
	override boolean fEnabled = True
	override String fWebScript = 'infoPackageFileNames.html'
	
	override function list _Nodetypes()
		
		return { $TypeFolder }
	end
	
	override function assoc _SubclassExecute(object webNode, record request)
		
		assoc response = ._NewResponse()
		object prgCtx = request.prgCtx
		dapinode node = request.node
		
		list packageFileNames
		string query = Str.Format(
			"select bs.DataID, tr.ParentID, tr.Name from DTreeAncestors bs " + 
			"left join DTree tr on tr.DataID = bs.DataID " + 
			"where bs.AncestorID = %1 " + 
			"and bs.AncestorID != bs.DataID " + 
			"and tr.SubType = 144 " +
			"order by tr.Name", node.pID
		)
		dynamic dbr = Capi.exec(prgCtx.fDBConnect.fConnection, query)
		if IsNotError(dbr) and Length(dbr) > 0
			record rec
			for rec in dbr
				integer iteration = 0
				integer folderId = rec.ParentID
				if rec.ParentID == node.pID and IsDefined(Str.LocateI(rec.Name, 'template'))
					continue
				end
				while folderId != node.pID or iteration == 10
					dynamic parent = DAPI.GetNodeByID(prgCtx.DSession().fSession, rec.ParentID)
					if IsError(parent)
						break
					end
					folderId = parent.pParentID
					rec.Name = parent.pName + '\' + rec.Name
					iteration += 1
				end
				packageFileNames = {@packageFileNames, rec.Name}
			end
		end
		
		/*
		if isFeature(request,'NextURL')
			response.location = request.NextURL
		else
			response.location = Str.format("%1?func=ll&objId=%2&objAction=browse", request.SCRIPT_NAME, node.pVolumeID)
		end */
		
		response.packageFileNames = packageFileNames
		return response
	end
	
end
