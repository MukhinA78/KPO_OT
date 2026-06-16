package KPODOCEXTENSION::WebNodeCmd

public object BulkUploadCmd inherits KPODOCEXTENSION::WebNodeCmd::WebNodeCmd
	
	override boolean fEnabled = true
	override string fName = [KPODOCEXTENSION.Bulk_upload]
	override string fQueryString = 'func=kpodocex.importDocumentPackages&action=checkPackage&sourceType=%3&nextUrl=%2&packageId=%1'
	override boolean fIsPromoteable = false
	override integer fMenuSectionID = 8
	override boolean fOpenInNewTab = false
	
	string fPackageType
	
	override function list _Nodetypes()
		return {0}
	end
	
	override function boolean _SubclassIsEnabled(object prgCtx, dynamic node, dynamic parent = Undefined)
			
		string query = Str.Format(
			"select p1.Name as foldername, s1.Name as neighbor, a.DataID as is_extranet " + 
			"from DTree dt " + 
			"inner join DTree p1 on p1.DataID = dt.ParentID and p1.ParentID != -1 " + 
			"inner join DTree s1 on s1.ParentID = p1.ParentID " + 
			"inner join Nickname n on (n.Nickname = 'CONTRACTORSFOLDER' or n.Nickname ='BULKUPLAOD_FOLDER') " + //'BULKUPLAOD_FOLDER'
			"left join DTreeAncestors a on a.DataID = dt.DataID and a.AncestorID = n.ID " + 
			"where dt.DataID = %1", node.DataID
		)
		
		dynamic dbr = Capi.exec(prgCtx.fDBConnect.fConnection, query)
		if(isError(dbr))
			return false
		end
		
		// 1.
		list neighbors = RecArray.ColumnToList(dbr, 'neighbor')
		boolean b = true
		if(length(dbr)==0)
			b = false
		elseif dbr[1].foldername != 'Incoming' && dbr[1].foldername != 'Packages'
			b = false
		elseif ('Processed' in neighbors) == 0 || (node.name == 'Packages' && ('Rejected' in neighbors) == 0)
			b = false
		end
		if(b)
			if(isUnDefined(dbr[1].is_extranet))
				.fPackageType = 'local'
			else
				.fPackageType = 'external'
			end
		end
		if(!b)
			return b
		end
		
		// 2.
		query = Str.Format("select STATUS, START_DATE from EDPM_BULKPKGS_QUEUE q where q.PACKAGE_ID = %1", node.DataID)
		dbr = Capi.exec(prgCtx.fDBConnect.fConnection, query)
		if(isError(dbr))
			return false
		end
		if(length(dbr) == 0)
			.fName = [KPODOCEXTENSION.Bulk_upload]
		elseif(dbr[1].status == 'WAITING')
			.fName = [KPODOCEXTENSION.Waiting_for_processing]
		elseif(dbr[1].status == 'PROCESSING')
			.fName = Str.format(
				[KPODOCEXTENSION.Process_started_at_], 
				isDefined(dbr[1].Start_date) ? Date.DateToString(dbr[1].Start_date, "%d-%m-%Y %H:%M") : ''
			)
		elseif(dbr[1].status == 'ERROR')
			.fName = [KPODOCEXTENSION.Package_contains_errors]
		else
			b = false
		end
		.fName = 'EDPM ' + .fName
		
		return b
	end
	
	override function string _QueryString(record args, dynamic node)
			
		string queryString
		string nextUrl
		if isFeature(args, 'nextUrl')
			nextUrl = args.nextUrl
		else
			nextUrl = Str.format("%1?func=ll&objID=%2&objAction=browse", args.script_name, args.objID) //node.dataID
		end
		queryString = Str.Format(.fQueryString, node.dataID, Web.EncodeForURL(nextUrl), .fPackageType)
		return queryString
	end
	
end
