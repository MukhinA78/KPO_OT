package KPOJOC::Patches

public object Email inherits WFMAIN::WFUtils::Email
	
	override function Assoc GetTaskAttachments(\
			Object		prgCtx,\
			Integer		userID,\
			Record		taskInfo,\
			RecArray	packages = Undefined )

		Assoc		retval
		Assoc		result
		Integer		folderid
		RecArray	attachments


		// Are the packages passed in?

		if ( IsUndefined( packages ) )

			// No. Get the work packages for this task.
			result = .GetPackagesFromTaskRec( prgCtx, taskInfo )

			if ( result.ok )

				packages = result.Packages

			else

				return result

			end

		end

		folderid = .GetAttachmentsFolder( prgCtx, packages )

		if ( IsDefined( folderid ) )
			
			integer SubWork_MapID = taskInfo.SubWork_MapID
			string	sqlStr = ""
			sqlStr += "select wm.[Map_MapObjID] as [MapID], dt.[Name] from WMap wm "
			sqlStr += "inner join [DTree] dt on dt.[DataID] = wm.[Map_MapObjID] "
			sqlStr += "where wm.Map_MapID = %1 "
			sqlStr = str.format( sqlStr, SubWork_MapID )
			assoc dbRes = $SSCOMMON.Utils.execSQL( prgCtx, this, sqlStr )
			if( dbRes.ok && length( dbRes.data ) > 0 && \
				(	dbRes.data[1].Name == 'JOC Resolution' \
					|| dbRes.data[1].Name == 'ConCom Approvals' \
					|| dbRes.data[1].Name == 'OpCom Approvals' ) \ 
				&& isFeature( this, 'GetAttachmentsWithFiles' )
			)
				result = .GetAttachmentsWithFiles( prgCtx, userID, folderid )
			else
				result = .GetAttachments( prgCtx, userID, folderid )
			end

			if ( result.ok )

				attachments = result.attachments

			else

				return result

			end

		else

			result.ok = FALSE
			result.errMsg = Str.Format( [WFMAIN_ERRMSG.CouldNotFindTheAttachmentFolderForWorkflow123],\
									taskInfo.SubWorkTask_WorkID,\
									taskInfo.SubWorkTask_SubWorkID,\
									taskInfo.SubWork_Title )

			return result

		end

		retval.ok = TRUE
		retval.attachments = attachments

		return retval

	end

end

